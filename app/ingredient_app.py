#!/usr/bin/python3
import json
import mysql.connector
from mysql.connector import errorcode
from flask import Flask, abort, render_template, request, redirect, url_for
UNITS = ("g", "ml")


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


app = Flask(__name__)


# Ingredient (single table)


@app.route("/", methods=["GET"])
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
    ingredientId = getIdArg(request.args, "ingredient_id")

    with getConnection() as connection:
        cursor = connection.cursor()

        if ingredientId is None:
            cursor.execute(
                "select recipe_id, name, recipe_category from Recipe order by recipe_id"
            )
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
            "select r.recipe_id, r.name, r.recipe_category "
            "from Recipe r join RecipeIngredient ri on r.recipe_id=ri.recipe_id "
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
            "select recipe_id, name from Recipe where recipe_id=%s", (recipeId,)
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

    return render_template(
        "recipe-ingredients.html",
        pageTitle=f"Showing all ingredients in {recipe[1]}",
        collection=ingredients,
        recipe=recipe,
        otherIngredients=otherIngredients,
    )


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