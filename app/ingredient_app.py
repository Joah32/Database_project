#!/usr/bin/python3
import json
import mysql.connector
from mysql.connector import errorcode
from flask import Flask, abort, render_template, request, redirect, url_for
UNITS = ("g", "ml")
SMALLINT_MAX = 65535  # largest value a smallint unsigned column holds


def getConnection():
    with open(".secrets.json", "r") as secretFile:
        creds = json.load(secretFile)["mysqlCredentials"]
    return mysql.connector.connect(**creds)


def getIdArg(source, name):
    """Return an int id from request.args or request.form, or None if absent."""
    value = source.get(name)
    if value is None:
        return None
    if not value.isdigit():
        abort(400)
    return int(value)


def getOptionalInt(source, name):
    """Return an int from an optional field, or None if it is blank or absent."""
    value = source.get(name, "").strip()
    if value == "":
        return None
    if not value.isdigit():
        abort(400)
    return int(value)


def getStepForm():
    """Read and check the RecipeStep fields sent by a POST form."""
    # Browsers send textarea line breaks as \r\n, which would count twice against varchar(1000)
    instruction = request.form.get("instruction", "").strip().replace("\r\n", "\n")
    durationMin = getOptionalInt(request.form, "duration_min")
    targetTemp = getOptionalInt(request.form, "target_temp_F")
    # A multi-select sends one equipment_id per chosen piece (none if nothing is chosen)
    equipmentValues = request.form.getlist("equipment_id")
    if not all(value.isdigit() for value in equipmentValues):
        abort(400)
    equipmentIds = sorted({int(value) for value in equipmentValues})
    # An unchecked checkbox sends nothing, so a missing value means not make-ahead
    isMakeAhead = 1 if request.form.get("is_make_ahead") else 0
    if not instruction or len(instruction) > 1000:
        abort(400)
    # chk_recipestep_duration requires duration_min > 0
    if durationMin is not None and not 1 <= durationMin <= SMALLINT_MAX:
        abort(400)
    if targetTemp is not None and targetTemp > SMALLINT_MAX:
        abort(400)
    return instruction, durationMin, targetTemp, isMakeAhead, equipmentIds


def saveStepEquipment(cursor, recipeId, stepNumber, equipmentIds):
    """Replace a step's StepEquipment rows with equipmentIds. The caller commits."""
    cursor.execute(
        "delete from StepEquipment where recipe_id=%s and step_number=%s",
        (recipeId, stepNumber),
    )
    if equipmentIds:
        cursor.executemany(
            "insert into StepEquipment (recipe_id, step_number, equipment_id) "
            "values (%s, %s, %s)",
            [(recipeId, stepNumber, equipmentId) for equipmentId in equipmentIds],
        )


def getIngredientForm():
    """Read and check the ingredient fields sent by a POST form."""
    name = request.form.get("name", "").strip()
    category = request.form.get("category", "").strip()
    baseUnit = request.form.get("base_unit")
    # An unchecked checkbox sends nothing, so a missing value means no gluten
    containsGluten = 1 if request.form.get("contains_gluten") else 0
    if not name or not category or baseUnit not in UNITS:
        abort(400)
    return name, category, baseUnit, containsGluten

def getEquipmentForm():
    """Read and check the Equipment fields sent by a POST form."""
    name = request.form.get("name", "").strip()
    equipment_type = request.form.get("equipment_type", "").strip()
    size_or_capacity = request.form.get("size_or_capacity")
    return name, equipment_type, size_or_capacity
    
app = Flask(__name__)

# Homepage

@app.route("/", methods=["GET"])
def home():
    return render_template("home.html")

# Ingredient (single table)


@app.route("/showIngredient", methods=["GET"])
def showIngredients():
    with getConnection() as connection:
        cursor = connection.cursor()
        cursor.execute(
            "select ingredient_id, name, category, base_unit, contains_gluten "
            "from Ingredient order by ingredient_id"
        )
        rows = cursor.fetchall()

    return render_template("ingredient-list.html", collection=rows)


@app.route("/addIngredient", methods=["POST"])
def addIngredient():
    values = getIngredientForm()

    with getConnection() as connection:
        cursor = connection.cursor()
        try:
            # ingredient_id is left out so MySQL assigns the next AUTO_INCREMENT value
            cursor.execute(
                "insert into Ingredient (name, category, base_unit, contains_gluten) "
                "values (%s, %s, %s, %s)",
                values,
            )
            connection.commit()
        except mysql.connector.IntegrityError as err:
            connection.rollback()
            if err.errno != errorcode.ER_DUP_ENTRY:
                raise
            return redirect(url_for("showIngredients", error="dup_name"))

    return redirect(url_for("showIngredients"))


@app.route("/deleteIngredient", methods=["POST"])
def deleteIngredient():
    ingredientId = getIdArg(request.form, "id")
    if ingredientId is None:
        abort(400)

    with getConnection() as connection:
        cursor = connection.cursor()
        try:
            cursor.execute(
                "delete from Ingredient where ingredient_id=%s", (ingredientId,)
            )
            connection.commit()
        except mysql.connector.IntegrityError as err:
            connection.rollback()
            # RecipeIngredient references this ingredient, so MySQL blocks the delete
            if err.errno != errorcode.ER_ROW_IS_REFERENCED_2:
                raise
            return redirect(url_for("showIngredients", error="in_use"))

    return redirect(url_for("showIngredients"))


@app.route("/updateIngredient", methods=["GET", "POST"])
def updateIngredient():
    # GET shows the form filled with the current row. POST saves the new values.
    source = request.form if request.method == "POST" else request.args
    ingredientId = getIdArg(source, "id")
    if ingredientId is None:
        abort(400)

    with getConnection() as connection:
        cursor = connection.cursor()

        if request.method == "POST":
            name, category, baseUnit, containsGluten = getIngredientForm()
            try:
                cursor.execute(
                    "update Ingredient set name=%s, category=%s, base_unit=%s, "
                    "contains_gluten=%s where ingredient_id=%s",
                    (name, category, baseUnit, containsGluten, ingredientId),
                )
                connection.commit()
            except mysql.connector.IntegrityError as err:
                connection.rollback()
                if err.errno != errorcode.ER_DUP_ENTRY:
                    raise
                return redirect(
                    url_for("updateIngredient", id=ingredientId, error="dup_name")
                )
            return redirect(url_for("showIngredients"))

        cursor.execute(
            "select name, category, base_unit, contains_gluten "
            "from Ingredient where ingredient_id=%s",
            (ingredientId,),
        )
        row = cursor.fetchone()
        if row is None:
            abort(404)

    existingName, existingCategory, existingUnit, existingGluten = row
    return render_template(
        "ingredient-update.html",
        id=ingredientId,
        existingName=existingName,
        existingCategory=existingCategory,
        existingUnit=existingUnit,
        existingGluten=existingGluten,
    )

# Equipment

@app.route("/showEquipment", methods=["GET"])
def showEquipment():
    with getConnection() as connection:
        cursor = connection.cursor()
        cursor.execute(
            "select equipment_id, name, equipment_type, size_or_capacity "
            "from Equipment order by equipment_id"
        )
        rows = cursor.fetchall()

    return render_template("equipment-list.html", collection=rows)

@app.route("/addEquipment", methods=["POST"])
def addEquipment():
    values = getEquipmentForm()

    with getConnection() as connection:
        cursor = connection.cursor()
        try:
            # Equipment_id is left out so MySQL assigns the next AUTO_INCREMENT value
            cursor.execute(
                "insert into Equipment (name, equipment_type, size_or_capacity) "
                "values (%s, %s, %s)",
                values,
            )
            connection.commit()
        except mysql.connector.IntegrityError as err:
            connection.rollback()
            if err.errno != errorcode.ER_DUP_ENTRY:
                raise
            return redirect(url_for("showEquipment", error="dup_name"))

    return redirect(url_for("showEquipment"))


@app.route("/deleteEquipment", methods=["POST"])
def deleteEquipment():
    equipmentId = getIdArg(request.form, "id")
    if equipmentId is None:
        abort(400)

    with getConnection() as connection:
        cursor = connection.cursor()
        try:
            cursor.execute(
                "delete from Equipment where equipment_id=%s", (equipmentId,)
            )
            connection.commit()
        except mysql.connector.IntegrityError as err:
            connection.rollback()
            if err.errno != errorcode.ER_ROW_IS_REFERENCED_2:
                raise
            return redirect(url_for("showEquipment", error="in_use"))

    return redirect(url_for("showEquipment"))


@app.route("/updateEquipment", methods=["GET", "POST"])
def updateEquipment():
    # GET shows the form filled with the current row. POST saves the new values.
    source = request.form if request.method == "POST" else request.args
    equipmentId = getIdArg(source, "id")
    if equipmentId is None:
        abort(400)

    with getConnection() as connection:
        cursor = connection.cursor()

        if request.method == "POST":
            name, equipment_type, size_or_capacity = getEquipmentForm()
            try:
                cursor.execute(
                    "update Equipment set name=%s, equipment_type=%s, size_or_capacity=%s " 
                    "where equipment_id=%s",
                    (name, equipment_type, size_or_capacity, equipmentId),
                )
                connection.commit()
            except mysql.connector.IntegrityError as err:
                connection.rollback()
                if err.errno != errorcode.ER_DUP_ENTRY:
                    raise
                return redirect(
                    url_for("updateEquipment", id=equipmentId, error="dup_name")
                )
            return redirect(url_for("showEquipment"))

        cursor.execute(
            "select name, equipment_type, size_or_capacity "
            "from Equipment where equipment_id=%s",
            (equipmentId,),
        )
        row = cursor.fetchone()
        if row is None:
            abort(404)

    existingName, existingEquipment_type, existingSize_or_capacity = row
    return render_template(
        "equipment-update.html",
        id=equipmentId,
        existingName=existingName,
        existingEquipment_type=existingEquipment_type,
        existingSize_or_capacity=existingSize_or_capacity,
    )

# Recipe (insert only)


@app.route("/addRecipe", methods=["POST"])
def addRecipe():
    name = request.form.get("name", "").strip()
    category = request.form.get("recipe_category", "").strip()
    equipmentId = getIdArg(request.form, "equipment_id")
    prepTime = getIdArg(request.form, "prep_time_min")
    bakeTime = getIdArg(request.form, "bake_time_min")
    bakeTemp = getIdArg(request.form, "bake_temp_F")
    if not name or not category or None in (equipmentId, prepTime, bakeTime, bakeTemp):
        abort(400)

    with getConnection() as connection:
        cursor = connection.cursor()
        try:
            cursor.execute(
                "insert into Recipe (equipment_id, name, recipe_category, "
                "prep_time_min, bake_time_min, bake_temp_F) "
                "values (%s, %s, %s, %s, %s, %s)",
                (equipmentId, name, category, prepTime, bakeTime, bakeTemp),
            )
            connection.commit()
        except mysql.connector.IntegrityError as err:
            connection.rollback()
            if err.errno == errorcode.ER_DUP_ENTRY:
                return redirect(url_for("showRecipes", error="dup_name"))
            if err.errno == errorcode.ER_NO_REFERENCED_ROW_2:
                abort(400)  # an equipment_id that doesn't exist
            raise

    return redirect(url_for("showRecipes"))


# Many-to-many: Recipe <-> Ingredient through RecipeIngredient


@app.route("/showRecipes", methods=["GET"])
def showRecipes():
    # With ?ingredient_id=N, show only the recipes that use that ingredient.
    # With ?equipment_id=N, show only the recipes that need that equipment.
    ingredientId = getIdArg(request.args, "ingredient_id")
    equipmentId = getIdArg(request.args, "equipment_id")

    # Every recipe list shows the equipment the recipe is baked in
    recipeColumns = (
        "select r.recipe_id, r.name, r.recipe_category, e.name "
        "from Recipe r join Equipment e on r.equipment_id=e.equipment_id "
    )

    with getConnection() as connection:
        cursor = connection.cursor()

        if equipmentId is not None:
            cursor.execute(
                "select equipment_id, name from Equipment where equipment_id=%s",
                (equipmentId,),
            )
            equipmentItem = cursor.fetchone()
            if equipmentItem is None:
                abort(404)

            # Needed as the baking equipment, as extra equipment, or by one of the steps
            cursor.execute(
                recipeColumns
                + "where r.equipment_id=%s "
                "or r.recipe_id in (select recipe_id from StepEquipment where equipment_id=%s) "
                "or r.recipe_id in (select recipe_id from RecipeEquipment where equipment_id=%s) "
                "order by r.recipe_id",
                (equipmentId, equipmentId, equipmentId),
            )
            recipes = cursor.fetchall()
            return render_template(
                "recipe-list.html",
                pageTitle=f"Showing all recipes that need the {equipmentItem[1]}",
                collection=recipes,
                ingredient=None,
                equipmentItem=equipmentItem,
                otherRecipes=None,
                equipment=None,
            )

        if ingredientId is None:
            cursor.execute(recipeColumns + "order by r.recipe_id")
            recipes = cursor.fetchall()
            # Equipment choices for the add-recipe form
            cursor.execute(
                "select equipment_id, name, size_or_capacity from Equipment order by name"
            )
            equipment = cursor.fetchall()
            return render_template(
                "recipe-list.html",
                pageTitle="Showing all recipes",
                collection=recipes,
                ingredient=None,
                equipmentItem=None,
                otherRecipes=None,
                equipment=equipment,
            )

        cursor.execute(
            "select ingredient_id, name from Ingredient where ingredient_id=%s",
            (ingredientId,),
        )
        ingredient = cursor.fetchone()
        if ingredient is None:
            abort(404)

        cursor.execute(
            recipeColumns
            + "join RecipeIngredient ri on r.recipe_id=ri.recipe_id "
            "where ri.ingredient_id=%s order by r.recipe_id",
            (ingredientId,),
        )
        recipes = cursor.fetchall()

        # Recipes that do not use this ingredient yet, for the insert form
        cursor.execute(
            "select recipe_id, name from Recipe "
            "where recipe_id not in "
            "(select recipe_id from RecipeIngredient where ingredient_id=%s) "
            "order by name",
            (ingredientId,),
        )
        otherRecipes = cursor.fetchall()

        return render_template(
            "recipe-list.html",
            pageTitle=f"Showing all recipes that use {ingredient[1]}",
            collection=recipes,
            ingredient=ingredient,
            equipmentItem=None,
            otherRecipes=otherRecipes,
            equipment=None,
        )


@app.route("/recipeIngredients", methods=["GET"])
def recipeIngredients():
    recipeId = getIdArg(request.args, "recipe_id")
    if recipeId is None:
        abort(400)

    with getConnection() as connection:
        cursor = connection.cursor()

        cursor.execute(
            "select recipe_id, name, equipment_id from Recipe where recipe_id=%s",
            (recipeId,),
        )
        recipe = cursor.fetchone()
        if recipe is None:
            abort(404)

        cursor.execute(
            "select i.ingredient_id, i.name, i.category, i.base_unit, i.contains_gluten "
            "from Ingredient i join RecipeIngredient ri on i.ingredient_id=ri.ingredient_id "
            "where ri.recipe_id=%s order by i.ingredient_id",
            (recipeId,),
        )
        ingredients = cursor.fetchall()

        # Ingredients this recipe does not list yet, for the insert form
        cursor.execute(
            "select ingredient_id, name from Ingredient "
            "where ingredient_id not in "
            "(select ingredient_id from RecipeIngredient where recipe_id=%s) "
            "order by name",
            (recipeId,),
        )
        otherIngredients = cursor.fetchall()

        # Equipment required, from three places: the baking equipment, the extra
        # equipment in RecipeEquipment, and any equipment a step uses.
        # Column 4 lists where each piece is needed, e.g. "Baking, Step 2".
        # Column 5 is 1 when the piece is in RecipeEquipment, so it can be removed.
        cursor.execute(
            "select e.equipment_id, e.name, e.equipment_type, e.size_or_capacity, "
            "group_concat(u.used_for order by u.sort_key separator ', '), "
            "max(u.is_extra) "
            "from ("
            "  select equipment_id, 'Baking' as used_for, 0 as sort_key, 0 as is_extra "
            "  from Recipe where recipe_id=%s "
            "  union all "
            "  select equipment_id, 'General', 1, 1 "
            "  from RecipeEquipment where recipe_id=%s "
            "  union all "
            "  select equipment_id, concat('Step ', step_number), step_number + 1, 0 "
            "  from StepEquipment where recipe_id=%s"
            ") u join Equipment e on u.equipment_id=e.equipment_id "
            "group by e.equipment_id, e.name, e.equipment_type, e.size_or_capacity "
            "order by min(u.sort_key), e.name",
            (recipeId, recipeId, recipeId),
        )
        requiredEquipment = cursor.fetchall()

        # Choices for changing the baking equipment
        cursor.execute(
            "select equipment_id, name, size_or_capacity from Equipment order by name"
        )
        allEquipment = cursor.fetchall()

        # Equipment not yet on this recipe, for the add-equipment form
        cursor.execute(
            "select equipment_id, name, size_or_capacity from Equipment "
            "where equipment_id<>%s and equipment_id not in "
            "(select equipment_id from RecipeEquipment where recipe_id=%s) "
            "order by name",
            (recipe[2], recipeId),
        )
        otherEquipment = cursor.fetchall()

    return render_template(
        "recipe-ingredients.html",
        pageTitle=recipe[1],
        collection=ingredients,
        recipe=recipe,
        otherIngredients=otherIngredients,
        requiredEquipment=requiredEquipment,
        allEquipment=allEquipment,
        otherEquipment=otherEquipment,
    )


@app.route("/updateRecipeEquipment", methods=["POST"])
def updateRecipeEquipment():
    # Change which equipment a recipe is baked in
    recipeId = getIdArg(request.form, "recipe_id")
    equipmentId = getIdArg(request.form, "equipment_id")
    if recipeId is None or equipmentId is None:
        abort(400)

    with getConnection() as connection:
        cursor = connection.cursor()
        try:
            cursor.execute(
                "update Recipe set equipment_id=%s where recipe_id=%s",
                (equipmentId, recipeId),
            )
            connection.commit()
        except mysql.connector.IntegrityError as err:
            connection.rollback()
            if err.errno == errorcode.ER_NO_REFERENCED_ROW_2:
                abort(400)  # an equipment_id that doesn't exist
            raise
        if cursor.rowcount == 0:
            # rowcount is also 0 when the equipment didn't change, so check the recipe exists
            cursor.execute("select 1 from Recipe where recipe_id=%s", (recipeId,))
            if cursor.fetchone() is None:
                abort(404)

    return redirect(url_for("recipeIngredients", recipe_id=recipeId))


@app.route("/addRecipeEquipment", methods=["POST"])
def addRecipeEquipment():
    # Insert one row into RecipeEquipment, then go back to the recipe page
    recipeId = getIdArg(request.form, "recipe_id")
    equipmentId = getIdArg(request.form, "equipment_id")
    if recipeId is None or equipmentId is None:
        abort(400)

    with getConnection() as connection:
        cursor = connection.cursor()
        try:
            cursor.execute(
                "insert into RecipeEquipment (recipe_id, equipment_id) values (%s, %s)",
                (recipeId, equipmentId),
            )
            connection.commit()
        except mysql.connector.IntegrityError as err:
            connection.rollback()
            if err.errno == errorcode.ER_NO_REFERENCED_ROW_2:
                abort(404)  # the recipe or the equipment doesn't exist
            # A double submit or a stale page: the link already exists, so there is nothing to add
            if err.errno != errorcode.ER_DUP_ENTRY:
                raise

    return redirect(url_for("recipeIngredients", recipe_id=recipeId))


@app.route("/removeRecipeEquipment", methods=["POST"])
def removeRecipeEquipment():
    # Delete one row from RecipeEquipment. The recipe and the equipment both stay.
    recipeId = getIdArg(request.form, "recipe_id")
    equipmentId = getIdArg(request.form, "equipment_id")
    if recipeId is None or equipmentId is None:
        abort(400)

    with getConnection() as connection:
        cursor = connection.cursor()
        cursor.execute(
            "delete from RecipeEquipment where recipe_id=%s and equipment_id=%s",
            (recipeId, equipmentId),
        )
        connection.commit()

    return redirect(url_for("recipeIngredients", recipe_id=recipeId))


# RecipeStep 


@app.route("/recipeSteps", methods=["GET"])
def recipeSteps():
    recipeId = getIdArg(request.args, "recipe_id")

    # No recipe chosen, list recipes to pick from
    if recipeId is None:
        if "recipe_id" in request.args:
            abort(400)
        with getConnection() as connection:
            cursor = connection.cursor()
            cursor.execute(
                "select r.recipe_id, r.name, count(s.step_number) "
                "from Recipe r left join RecipeStep s on r.recipe_id=s.recipe_id "
                "group by r.recipe_id, r.name order by r.name"
            )
            recipes = cursor.fetchall()
        return render_template(
            "steps-index.html", pageTitle="Recipe Steps", collection=recipes
        )

    with getConnection() as connection:
        cursor = connection.cursor()

        cursor.execute(
            "select recipe_id, name from Recipe where recipe_id=%s", (recipeId,)
        )
        recipe = cursor.fetchone()
        if recipe is None:
            abort(404)

        # LEFT JOINs because a step doesn't have to use any equipment.
        # Column 4 lists all of a step's equipment, e.g. "Mixer, Sheet pan".
        cursor.execute(
            "select s.step_number, s.instruction, s.duration_min, s.target_temp_F, "
            "group_concat(e.name order by e.name separator ', '), s.is_make_ahead "
            "from RecipeStep s "
            "left join StepEquipment se "
            "  on s.recipe_id=se.recipe_id and s.step_number=se.step_number "
            "left join Equipment e on se.equipment_id=e.equipment_id "
            "where s.recipe_id=%s "
            "group by s.step_number, s.instruction, s.duration_min, s.target_temp_F, "
            "s.is_make_ahead "
            "order by s.step_number",
            (recipeId,),
        )
        steps = cursor.fetchall()

        # Equipment choices for the add-step form
        cursor.execute(
            "select equipment_id, name, size_or_capacity from Equipment order by name"
        )
        equipment = cursor.fetchall()

    return render_template(
        "recipe-steps.html",
        pageTitle=f"Steps for {recipe[1]}",
        recipe=recipe,
        collection=steps,
        equipment=equipment,
    )


@app.route("/addStep", methods=["POST"])
def addStep():
    recipeId = getIdArg(request.form, "recipe_id")
    if recipeId is None:
        abort(400)
    instruction, durationMin, targetTemp, isMakeAhead, equipmentIds = getStepForm()

    with getConnection() as connection:
        cursor = connection.cursor()

        cursor.execute("select 1 from Recipe where recipe_id=%s", (recipeId,))
        if cursor.fetchone() is None:
            abort(404)

        try:
            # The new step goes after the recipe's last step (step 1 if it has none)
            cursor.execute(
                "select coalesce(max(step_number), 0) + 1 from RecipeStep "
                "where recipe_id=%s",
                (recipeId,),
            )
            stepNumber = cursor.fetchone()[0]
            cursor.execute(
                "insert into RecipeStep (recipe_id, step_number, instruction, "
                "duration_min, target_temp_F, is_make_ahead) "
                "values (%s, %s, %s, %s, %s, %s)",
                (recipeId, stepNumber, instruction, durationMin, targetTemp,
                 isMakeAhead),
            )
            saveStepEquipment(cursor, recipeId, stepNumber, equipmentIds)
            # One commit, so the step and its equipment are saved together or not at all
            connection.commit()
        except mysql.connector.IntegrityError as err:
            connection.rollback()
            if err.errno == errorcode.ER_NO_REFERENCED_ROW_2:
                abort(400)  # an equipment_id that doesn't exist
            # Two adds at the same moment picked the same step number; nothing was saved
            if err.errno != errorcode.ER_DUP_ENTRY:
                raise

    return redirect(url_for("recipeSteps", recipe_id=recipeId))


@app.route("/updateStep", methods=["GET", "POST"])
def updateStep():
    # GET shows the form filled with the current row. POST saves the new values.
    # step_number is the step's identity, so it can't be edited here.
    source = request.form if request.method == "POST" else request.args
    recipeId = getIdArg(source, "recipe_id")
    stepNumber = getIdArg(source, "step_number")
    if recipeId is None or stepNumber is None:
        abort(400)

    with getConnection() as connection:
        cursor = connection.cursor()

        if request.method == "POST":
            instruction, durationMin, targetTemp, isMakeAhead, equipmentIds = getStepForm()

            # Check the step exists first, so a missing step is a 404 rather than
            # a foreign key error when its equipment is inserted
            cursor.execute(
                "select 1 from RecipeStep where recipe_id=%s and step_number=%s",
                (recipeId, stepNumber),
            )
            if cursor.fetchone() is None:
                abort(404)

            try:
                cursor.execute(
                    "update RecipeStep set instruction=%s, duration_min=%s, "
                    "target_temp_F=%s, is_make_ahead=%s "
                    "where recipe_id=%s and step_number=%s",
                    (instruction, durationMin, targetTemp, isMakeAhead,
                     recipeId, stepNumber),
                )
                saveStepEquipment(cursor, recipeId, stepNumber, equipmentIds)
                # One commit, so the step and its equipment are saved together or not at all
                connection.commit()
            except mysql.connector.IntegrityError as err:
                connection.rollback()
                if err.errno == errorcode.ER_NO_REFERENCED_ROW_2:
                    abort(400)  # an equipment_id that doesn't exist
                raise
            return redirect(url_for("recipeSteps", recipe_id=recipeId))

        cursor.execute(
            "select r.name, s.instruction, s.duration_min, s.target_temp_F, "
            "s.is_make_ahead "
            "from RecipeStep s join Recipe r on s.recipe_id=r.recipe_id "
            "where s.recipe_id=%s and s.step_number=%s",
            (recipeId, stepNumber),
        )
        row = cursor.fetchone()
        if row is None:
            abort(404)

        cursor.execute(
            "select equipment_id, name, size_or_capacity from Equipment order by name"
        )
        equipment = cursor.fetchall()

        # The step's current equipment, so the form can pre-select it
        cursor.execute(
            "select equipment_id from StepEquipment where recipe_id=%s and step_number=%s",
            (recipeId, stepNumber),
        )
        existingEquipment = {equipmentRow[0] for equipmentRow in cursor.fetchall()}

    recipeName, existingInstruction, existingDuration, existingTemp, existingMakeAhead = row
    return render_template(
        "recipe-step-update.html",
        recipeId=recipeId,
        stepNumber=stepNumber,
        recipeName=recipeName,
        existingInstruction=existingInstruction,
        existingDuration=existingDuration,
        existingTemp=existingTemp,
        existingEquipment=existingEquipment,
        existingMakeAhead=existingMakeAhead,
        equipment=equipment,
    )


@app.route("/deleteStep", methods=["POST"])
def deleteStep():
    # Deleting a step also deletes its StepIngredient and StepEquipment rows
    recipeId = getIdArg(request.form, "recipe_id")
    stepNumber = getIdArg(request.form, "step_number")
    if recipeId is None or stepNumber is None:
        abort(400)

    with getConnection() as connection:
        cursor = connection.cursor()
        try:
            cursor.execute(
                "delete from RecipeStep where recipe_id=%s and step_number=%s",
                (recipeId, stepNumber),
            )
            if cursor.rowcount == 1:
                cursor.execute(
                    "update RecipeStep set step_number = step_number - 1 "
                    "where recipe_id=%s and step_number > %s order by step_number",
                    (recipeId, stepNumber),
                )
            # One commit, so the delete and the renumber are saved together or not at all
            connection.commit()
        except mysql.connector.Error:
            connection.rollback()
            raise

    return redirect(url_for("recipeSteps", recipe_id=recipeId))


@app.route("/addLink", methods=["POST"])
def addLink():
    # Insert one row into the bridge table, then go back to the page the form came from.
    recipeId = getIdArg(request.form, "recipe_id")
    ingredientId = getIdArg(request.form, "ingredient_id")
    if recipeId is None or ingredientId is None:
        abort(400)

    with getConnection() as connection:
        cursor = connection.cursor()

        cursor.execute("select 1 from Recipe where recipe_id=%s", (recipeId,))
        if cursor.fetchone() is None:
            abort(404)
        cursor.execute(
            "select 1 from Ingredient where ingredient_id=%s", (ingredientId,)
        )
        if cursor.fetchone() is None:
            abort(404)

        try:
            cursor.execute(
                "insert into RecipeIngredient (recipe_id, ingredient_id) values (%s, %s)",
                (recipeId, ingredientId),
            )
            connection.commit()
        except mysql.connector.IntegrityError as err:
            connection.rollback()
            # A double submit or a stale page: the link already exists, so there is nothing to add
            if err.errno != errorcode.ER_DUP_ENTRY:
                raise

    if request.form.get("from") == "ingredient":
        return redirect(url_for("showRecipes", ingredient_id=ingredientId))
    return redirect(url_for("recipeIngredients", recipe_id=recipeId))


@app.route("/removeLink", methods=["POST"])
def removeLink():
    # Delete one row from the bridge table. The recipe and the ingredient both stay.
    recipeId = getIdArg(request.form, "recipe_id")
    ingredientId = getIdArg(request.form, "ingredient_id")
    if recipeId is None or ingredientId is None:
        abort(400)

    extra = {}
    with getConnection() as connection:
        cursor = connection.cursor()
        try:
            cursor.execute(
                "delete from RecipeIngredient where recipe_id=%s and ingredient_id=%s",
                (recipeId, ingredientId),
            )
            connection.commit()
        except mysql.connector.IntegrityError as err:
            connection.rollback()
            # StepIngredient references this link, so MySQL blocks the delete
            if err.errno != errorcode.ER_ROW_IS_REFERENCED_2:
                raise
            extra["error"] = "in_use"

    if request.form.get("from") == "ingredient":
        return redirect(url_for("showRecipes", ingredient_id=ingredientId, **extra))
    return redirect(url_for("recipeIngredients", recipe_id=recipeId, **extra))


if __name__ == "__main__":
    app.run(port=8000, debug=True, host="0.0.0.0")