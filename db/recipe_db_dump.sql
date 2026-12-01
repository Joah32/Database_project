-- MySQL dump 10.13  Distrib 8.4.13, for Linux (aarch64)
--
-- Host: localhost    Database: recipe_db
-- ------------------------------------------------------
-- Server version	8.4.13-0ubuntu0.26.04.2

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `Batch`
--

DROP TABLE IF EXISTS `Batch`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Batch` (
  `recipe_id` int unsigned NOT NULL,
  `batch_number` int unsigned NOT NULL,
  `batch_date` date NOT NULL,
  `scale_factor` decimal(4,2) NOT NULL DEFAULT '1.00',
  `outcome` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`recipe_id`,`batch_number`),
  CONSTRAINT `fk_batch_recipe` FOREIGN KEY (`recipe_id`) REFERENCES `Recipe` (`recipe_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Batch`
--

LOCK TABLES `Batch` WRITE;
/*!40000 ALTER TABLE `Batch` DISABLE KEYS */;
INSERT INTO `Batch` VALUES (1,1,'2026-08-02',1.00,'Good spread, slightly overbaked at 12 minutes'),(1,2,'2026-08-16',2.00,'Double batch, needed a second pan, even bake'),(2,1,'2026-08-23',1.00,'Dense crumb, proofed too short'),(2,2,'2026-09-06',1.00,'Good rise and crust'),(3,1,'2026-09-13',0.50,'Half batch in a small loaf pan, moist');
/*!40000 ALTER TABLE `Batch` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Equipment`
--

DROP TABLE IF EXISTS `Equipment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Equipment` (
  `equipment_id` int unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `equipment_type` varchar(50) NOT NULL,
  `size_or_capacity` varchar(50) NOT NULL,
  PRIMARY KEY (`equipment_id`)
) ENGINE=InnoDB AUTO_INCREMENT=24 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Equipment`
--

LOCK TABLES `Equipment` WRITE;
/*!40000 ALTER TABLE `Equipment` DISABLE KEYS */;
INSERT INTO `Equipment` VALUES (1,'Half sheet pan','pan','18x13 in'),(2,'Loaf pan','pan','9x5 in'),(3,'Stand mixer','mixer','5 qt'),(4,'Digital scale','scale','5 kg'),(5,'Cooling rack','rack','12x17 in'),(6,'Quarter sheet pan','pan','9x13 in'),(7,'Large Bowl','bowl','8 quarts'),(8,'Medium Bowl','bowl','4 quarts'),(9,'Whisk','utensil','10 in'),(10,'Plastic wrap','disposable','Varies'),(11,'Parchment paper','disposable','Varies'),(12,'Cookie Scoop','utensil','2 oz'),(13,'Spatula','utensil','10 in'),(14,'Small bowl','bowl','2 qt'),(15,'Small saucepan','pan','2 qt'),(16,'Medium saucepan','pan','3 qt'),(17,'Large Saucepan','pan','4 qt'),(18,'Muffin pan','pan','12 ct'),(19,'Muffin pan','pan','6 ct'),(20,'Jelly roll pan','pan','10x15 in'),(21,'Mixing bowl','bowl','large'),(22,'Oven-safe skillet','skillet','12 in'),(23,'Baking dish','pan','9x13 in');
/*!40000 ALTER TABLE `Equipment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Ingredient`
--

DROP TABLE IF EXISTS `Ingredient`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Ingredient` (
  `ingredient_id` int unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `category` varchar(50) NOT NULL,
  `base_unit` varchar(10) NOT NULL DEFAULT 'g',
  `contains_gluten` tinyint(1) NOT NULL,
  PRIMARY KEY (`ingredient_id`),
  UNIQUE KEY `uq_ingredient_name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=47 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Ingredient`
--

LOCK TABLES `Ingredient` WRITE;
/*!40000 ALTER TABLE `Ingredient` DISABLE KEYS */;
INSERT INTO `Ingredient` VALUES (1,'All-purpose flour','flour','g',1),(2,'Granulated sugar','sweetener','g',0),(3,'Unsalted butter','dairy','g',0),(4,'Egg','dairy','g',0),(5,'Baking soda','leavening','g',0),(6,'Chocolate chips','chocolate','g',0),(7,'Active dry yeast','leavening','g',0),(8,'Salt','seasoning','g',0),(9,'Brown Sugar','sugar','g',0),(11,'Vanilla extract','flavoring','ml',0),(12,'Powdered Sugar','sugar','g',0),(13,'Maple syrup','sweetener','ml',0),(14,'Maple extract','flavoring','ml',0),(15,'Pecans','nuts','g',0),(16,'Oats','grain','g',0),(17,'Applesauce','fruit','g',0),(18,'Cinnamon','spice','g',0),(19,'Allspice','spice','g',0),(20,'Nutmeg','spice','g',0),(21,'Apple','Fruit','g',0),(22,'Walnut','nuts','g',0),(23,'Pumpkin','fruit','g',0),(24,'Pumpkin pie spice','spice','g',0),(25,'Cream cheese','Dairy','g',0),(26,'Ground ginger','spice','g',0),(27,'Vegetable oil','oil','g',0),(28,'Milk','dairy','g',0),(29,'Baking powder','leavening','g',0),(30,'Peanut butter','nuts','g',0),(32,'Water','water','ml',0),(33,'Heavy cream','dairy','g',0),(34,'Sharp cheddar','dairy','g',0),(35,'Cornstarch','starch','g',0),(36,'Black pepper','spice','g',0),(37,'Yellow onion','produce','g',0),(38,'Carrot','produce','g',0),(39,'Garlic','produce','g',0),(40,'Broccoli florets','produce','g',0),(41,'Chicken broth','broth','g',0),(42,'Cooked chicken','meat','g',0),(43,'Puff pastry','pastry','g',1),(44,'Mashed banana','produce','g',0),(45,'Sour cream','dairy','g',0),(46,'Blueberries','produce','g',0);
/*!40000 ALTER TABLE `Ingredient` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Recipe`
--

DROP TABLE IF EXISTS `Recipe`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Recipe` (
  `recipe_id` int unsigned NOT NULL AUTO_INCREMENT,
  `equipment_id` int unsigned NOT NULL,
  `name` varchar(100) NOT NULL,
  `recipe_category` varchar(50) NOT NULL,
  `prep_time_min` smallint unsigned NOT NULL,
  `bake_time_min` smallint unsigned NOT NULL,
  `bake_temp_F` smallint unsigned NOT NULL,
  PRIMARY KEY (`recipe_id`),
  UNIQUE KEY `uq_recipe_name` (`name`),
  KEY `fk_recipe_equipment` (`equipment_id`),
  CONSTRAINT `fk_recipe_equipment` FOREIGN KEY (`equipment_id`) REFERENCES `Equipment` (`equipment_id`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Recipe`
--

LOCK TABLES `Recipe` WRITE;
/*!40000 ALTER TABLE `Recipe` DISABLE KEYS */;
INSERT INTO `Recipe` VALUES (1,1,'Chocolate chip cookies','cookie',20,14,325),(2,2,'Sandwich bread','bread',30,35,350),(3,2,'Vanilla pound cake','cake',25,50,350),(4,1,'Maple brown sugar cookies','cookie',145,13,350),(5,1,'Apple cinnamon oatmeal cookies','cookie',25,14,350),(6,18,'Pumpkin muffins','muffin',15,21,425),(7,1,'Pumpkin cookies','cookie',20,15,350),(8,1,'Peanut butter cookies','cookie',90,12,350),(9,20,'Pumpkin slab pie','pie',180,45,375),(10,22,'Broccoli cheddar chicken pot pie','pie',60,35,400),(11,2,'Banana bread','bread',10,65,350),(12,23,'Cinnamon rolls','roll',210,28,350),(13,18,'Blueberry muffins','muffin',15,24,425);
/*!40000 ALTER TABLE `Recipe` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_recipe_before_delete` BEFORE DELETE ON `Recipe` FOR EACH ROW DELETE FROM StepIngredient WHERE recipe_id = OLD.recipe_id */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `RecipeEquipment`
--

DROP TABLE IF EXISTS `RecipeEquipment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `RecipeEquipment` (
  `recipe_id` int unsigned NOT NULL,
  `equipment_id` int unsigned NOT NULL,
  PRIMARY KEY (`recipe_id`,`equipment_id`),
  KEY `fk_re_equipment` (`equipment_id`),
  CONSTRAINT `fk_recipeequipment_equipment` FOREIGN KEY (`equipment_id`) REFERENCES `Equipment` (`equipment_id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_recipeequipment_recipe` FOREIGN KEY (`recipe_id`) REFERENCES `Recipe` (`recipe_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `RecipeEquipment`
--

LOCK TABLES `RecipeEquipment` WRITE;
/*!40000 ALTER TABLE `RecipeEquipment` DISABLE KEYS */;
/*!40000 ALTER TABLE `RecipeEquipment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `RecipeIngredient`
--

DROP TABLE IF EXISTS `RecipeIngredient`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `RecipeIngredient` (
  `recipe_id` int unsigned NOT NULL,
  `ingredient_id` int unsigned NOT NULL,
  PRIMARY KEY (`recipe_id`,`ingredient_id`),
  KEY `fk_ri_ingredient` (`ingredient_id`),
  CONSTRAINT `fk_recipeingredient_ingredient` FOREIGN KEY (`ingredient_id`) REFERENCES `Ingredient` (`ingredient_id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_recipeingredient_recipe` FOREIGN KEY (`recipe_id`) REFERENCES `Recipe` (`recipe_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `RecipeIngredient`
--

LOCK TABLES `RecipeIngredient` WRITE;
/*!40000 ALTER TABLE `RecipeIngredient` DISABLE KEYS */;
INSERT INTO `RecipeIngredient` VALUES (1,1),(2,1),(3,1),(4,1),(5,1),(6,1),(7,1),(8,1),(9,1),(10,1),(11,1),(12,1),(13,1),(1,2),(2,2),(3,2),(5,2),(6,2),(7,2),(8,2),(9,2),(12,2),(13,2),(1,3),(2,3),(3,3),(4,3),(5,3),(7,3),(8,3),(9,3),(10,3),(11,3),(12,3),(13,3),(1,4),(3,4),(4,4),(6,4),(7,4),(8,4),(9,4),(10,4),(11,4),(12,4),(13,4),(1,5),(4,5),(6,5),(7,5),(8,5),(11,5),(13,5),(1,6),(2,7),(12,7),(1,8),(2,8),(3,8),(4,8),(5,8),(6,8),(7,8),(8,8),(9,8),(10,8),(11,8),(12,8),(13,8),(1,9),(4,9),(5,9),(6,9),(7,9),(8,9),(9,9),(11,9),(12,9),(13,9),(1,11),(3,11),(4,11),(7,11),(8,11),(9,11),(11,11),(12,11),(13,11),(3,12),(4,12),(5,12),(12,12),(4,13),(5,13),(7,13),(4,14),(4,15),(5,16),(5,17),(6,18),(7,18),(9,18),(11,18),(12,18),(13,18),(5,19),(5,20),(9,20),(10,20),(5,21),(5,22),(13,22),(6,23),(7,23),(9,23),(6,24),(7,24),(7,25),(12,25),(6,26),(7,26),(9,26),(6,27),(2,28),(3,28),(6,28),(7,28),(9,28),(10,28),(12,28),(13,28),(7,29),(13,29),(8,30),(2,32),(9,32),(9,33),(12,33),(10,34),(9,35),(9,36),(10,36),(10,37),(10,38),(10,39),(10,40),(10,41),(10,42),(10,43),(11,44),(11,45),(13,45),(13,46);
/*!40000 ALTER TABLE `RecipeIngredient` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `RecipeStep`
--

DROP TABLE IF EXISTS `RecipeStep`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `RecipeStep` (
  `recipe_id` int unsigned NOT NULL,
  `step_number` smallint unsigned NOT NULL,
  `instruction` varchar(1000) NOT NULL,
  `duration_min` smallint unsigned DEFAULT NULL,
  `target_temp_F` smallint unsigned DEFAULT NULL,
  `is_make_ahead` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`recipe_id`,`step_number`),
  CONSTRAINT `fk_recipestep_recipe` FOREIGN KEY (`recipe_id`) REFERENCES `Recipe` (`recipe_id`) ON DELETE CASCADE,
  CONSTRAINT `chk_recipestep_duration` CHECK (((`duration_min` is null) or (`duration_min` > 0))),
  CONSTRAINT `chk_recipestep_step_number` CHECK ((`step_number` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `RecipeStep`
--

LOCK TABLES `RecipeStep` WRITE;
/*!40000 ALTER TABLE `RecipeStep` DISABLE KEYS */;
INSERT INTO `RecipeStep` VALUES (1,1,'In a large bowl, whisk the flour, baking soda, cornstarch, and salt together. Set aside.',2,NULL,1),(1,2,'In a medium bowl, whisk the melted butter, brown sugar, and granulated sugar together until no lumps remain. Whisk in the egg and egg yolk until combined, then whisk in the vanilla extract. The mixture will be thin. Pour into dry ingredients and mix together with a large spoon or spatula. The dough will be very soft, thick, and shiny. Fold in the chocolate chips. The chocolate chips may not stick to the dough because of the melted butter, but do your best to combine them.',2,NULL,1),(1,3,'Cover the dough tightly and refrigerate for at least 2 hours or up to 3 days. I highly recommend chilling the cookie dough overnight to prevent overspreading.',120,NULL,0),(1,4,'Preheat the oven to 325°F (163°C). Line large baking sheets with parchment paper or silicone baking mats. If the dough has chilled for longer than 2 hours, let it sit at room temperature for about 15 minutes.',15,325,0),(1,5,'Using a cookie scoop or Tablespoon measuring spoon, scoop the chilled cookie dough, about 3 scant Tablespoons (about 2 ounces, or 60g) of dough for XL cookies or 2 heaping Tablespoons (about 1.75 ounces, or 50g) of dough for medium-large cookies. Roll into a ball, then use your fingers to shape the cookie dough so that it’s taller rather than wide—almost like a cylinder. This helps the cookies bake up thicker. Repeat with remaining dough. Arrange the cookies 3 inches apart on the prepared baking sheets.',10,NULL,0),(1,6,'Bake the cookies for 13–14 minutes or until the edges are very lightly browned. The centers will look very soft, but the cookies will continue to set as they cool. Cool on the baking sheet for 10 minutes before transferring to a cooling rack to cool completely. While the cookies are still warm, I like to press a few more chocolate chips into the tops—this is optional and only for looks!',25,325,0),(1,7,'Store tightly covered at room temperature for up to 1 week.',NULL,NULL,0),(2,1,'Prepare the dough: Whisk the warm water, warm milk, yeast, and sugar together in the bowl of your stand mixer fitted with a dough hook attachment. Cover and allow to sit for 5 minutes.',15,NULL,0),(2,2,'Add the butter, salt, and 1 cup flour. Beat on low speed for 30 seconds, scrape down the sides of the bowl with a silicone spatula, then add another cup of flour. Beat on medium speed until relatively incorporated (there may still be chunks of butter). Add the remaining flour and beat on medium speed until the dough comes together and pulls away from the sides of the bowl, about 2 minutes. *If you do not own a mixer, you can mix this dough with a large wooden spoon or silicone spatula. It will take a bit of arm muscle!*',5,NULL,0),(2,3,'Knead the dough: Keep the dough in the mixer and beat for an additional 5–8 full minutes, or knead by hand on a lightly floured surface for 5–8 full minutes. If the dough becomes too sticky during the kneading process, sprinkle 1 teaspoon of flour at a time on the dough or on the work surface/in the bowl to make a soft, slightly tacky dough. Do not add more flour than you need; you do not want a dry dough. After kneading, the dough should still feel a little soft. Poke it with your finger—if it slowly bounces back, your dough is ready to rise.',8,NULL,0),(2,4,'1st Rise: Lightly grease a large bowl with olive oil or nonstick spray. Place the dough in the bowl, turning it to coat all sides in the oil. Cover the bowl and allow the dough to rise in a relatively warm environment for 1-2 hours or until double in size. (I always let it rise on the counter. Takes about 2 hours. For a tiny reduction in rise time, see my answer to Where Should Dough Rise? in my Baking with Yeast Guide.)',120,NULL,0),(2,5,'Grease a 9×5-inch loaf pan.',NULL,NULL,0),(2,6,'Shape the bread: When the dough is ready, punch it down to release the air. Lightly flour a work surface, your hands, and a rolling pin. Roll the dough out into a large rectangle, about 8×15 inches.',10,NULL,0),(2,7,'Cover shaped loaf with aluminum foil, plastic wrap, or a clean kitchen towel. Allow to rise until it’s about 1 inch above the top of the loaf pan, about 1 hour.',60,NULL,0),(2,8,'Adjust oven rack to a lower position and preheat oven to 350°F (177°C). (It’s best to bake the bread towards the bottom of the oven so the top doesn’t burn.)',10,350,0),(2,9,'Bake the bread: Bake for 32-36 minutes or until golden brown on top. If you notice the top browning too quickly, loosely tent the pan with aluminum foil. (I usually add aluminum foil over the loaf around the 20 minute mark.) To test for doneness, if you gently tap on the loaf, it should sound hollow. For a more accurate test, the bread is done when an instant-read thermometer reads the center of the loaf as 195–200°F',36,200,0),(2,10,'Remove from the oven and allow bread to cool for a few minutes in the pan on a cooling rack before removing the bread from the pan and slicing. Feel free to let it cool completely before slicing, too.',5,NULL,0),(2,11,'Cover leftover bread tightly and store at room temperature for 6 days or in the refrigerator for up to 10 days.',NULL,NULL,0),(3,1,'Preheat oven to 350°F. Butter and line an 9x5-inch loaf pan with parchment paper, creating a sling.',10,350,0),(3,2,'In a large bowl with an electric hand mixer or in the bowl of a stand mixer, beat sugar, butter, and vanilla extract on medium high speed until light and fluffy, about 8 minutes. Scrape down the bowl. Beat for another 30 seconds.',10,NULL,0),(3,3,'Add eggs one at a time, waiting until each egg is fully incorporated and scraping down the bowl before adding the next egg.',4,NULL,0),(3,4,'With the mixer on low speed add in the flour and mix just until a batter is formed, but you still see some streaks of flour. Use a spatula to finish folding the dough together. It should be thick.',NULL,NULL,0),(3,5,'Scoop the batter into the prepared loaf pan and smooth the top. To loosen any air bubbles trapped in the thick batter, drag a table knife through the pan, then smooth the top again.\n\nBake for 40 to 50 minutes, or until a toothpick inserted in the center of the cake comes out clean.',50,350,0),(3,6,'Remove the cake from the oven. Run a thin knife around the edges while still warm, then cool for 15 minutes in the pan before unmolding. Allow to cool completely on a wire rack.',30,NULL,0),(3,7,'Whisk together the melted butter, sugar, and extract. Add the milk 1 tablespoon at a time until the glaze is a smooth, pourable consistency.',5,NULL,0),(3,8,'Pour the glaze over cooled cake. The cake can be served immediately, or you can wait for the glaze to dry, then cover with plastic wrap and store on the counter for up to 5 days. The cake can also be tightly in plastic and frozen for up to three months.',2,NULL,0),(4,1,'Make the cookies: In a medium bowl, whisk the flour, baking soda, and salt together. Set aside.',5,NULL,1),(4,2,'In a large bowl using a handheld mixer or a stand mixer fitted with a paddle attachment, beat the butter and brown sugar on medium-high speed until light and creamy, about 3 minutes. Add the egg and beat on high speed until combined, about 30 seconds. Scrape down the sides and bottom of the bowl as needed. Add the maple syrup, vanilla extract, and maple extract, then beat on high speed until combined, about 1 minute. Pour the dry ingredients into the wet ingredients and beat on low speed until combined. Add the pecans and beat on low speed until just incorporated. Dough will be creamy and soft.',10,NULL,1),(4,3,'Cover the dough and refrigerate it for at least 2 hours (and up to 3 days).',120,NULL,1),(4,4,'Preheat oven to 350°F (177°C). Line large baking sheets with parchment paper or silicone baking mats. If the dough has chilled for longer than 3 hours, let it sit at room temperature for about 30 minutes before shaping the cookies.',30,350,0),(4,5,'Scoop and roll cookie dough into balls, about 1.5 Tablespoons (35g) of dough per cookie. Arrange the cookies 3 inches apart on the prepared baking sheets.',5,NULL,0),(4,6,'Bake for 12–13 minutes or until the edges are lightly browned and set but the centers still look very soft. Cool the cookies on the baking sheets for 5 minutes before transferring to a cooling rack to cool completely.',13,NULL,0),(4,7,'Make the icing: In a small saucepan over low heat, melt the butter with the maple syrup, whisking occasionally. Once the butter has melted, remove from heat and whisk in the sifted confectioners’ sugar and salt. Taste. Drizzle over the cooled cookies. Icing will set after about 1 hour. Store cookies covered tightly at room temperature for up to 2 days or in the refrigerator for up to 1 week.',60,NULL,0),(5,1,'Reduce the applesauce: Place the applesauce in a medium saucepan over medium heat. Bring to a low boil and then simmer, stirring occasionally, until the amount is reduced by half (to 1/3 cup/80g). Transfer the applesauce to a heat-proof bowl and set aside to cool to room temperature.',10,NULL,0),(5,2,'Make the cookies: Preheat the oven to 350°F (177°C). Line large baking sheets with parchment paper or silicone baking mats.',2,350,0),(5,3,'Whisk the oats, flour, baking soda, salt, cinnamon, allspice, and nutmeg together in a large bowl. Set aside.',5,NULL,0),(5,4,'Using a handheld or stand mixer fitted with a paddle attachment, beat the butter, granulated sugar, and brown sugar on medium speed until creamed together, about 5 minutes.',5,NULL,0),(5,5,'Add in the dry ingredients and beat on low speed until combined. Finally, beat in the chopped apples and walnuts (if using). The cookie dough will be thick and sticky.',5,NULL,0),(5,6,'Using a medium cookie scoop, scoop mounds of cookie dough (about 1.5 Tbsp/35g of dough each) and arrange 3 inches apart on the prepared baking sheets.',5,NULL,0),(5,7,'Bake for 14–16 minutes or until lightly browned and set around the edges. The cookies will look very soft in the middle but will continue to set as they cool. Remove the cookies from the oven and allow to cool for 10 minutes on the baking sheet, then transfer to a cooling rack.',26,NULL,0),(5,8,'Make the icing: In a small saucepan over low heat, melt the butter and maple syrup together, whisking occasionally. Once the butter has melted, remove from heat and whisk in the sifted confectioners’ sugar. Taste. Add a pinch of salt, if desired. Drizzle over cookies. Icing will set after about 1 hour.',60,200,0),(5,9,'Store cookies in an airtight container at room temperature for up to 2 days, or in the refrigerator for up to 1 week.',NULL,NULL,0),(6,1,'Preheat oven to 425°F (218°C). Spray a 12-count muffin pan with nonstick spray or line with cupcake liners.',NULL,425,0),(6,2,'In a large bowl, whisk the flour, baking soda, cinnamon, pumpkin pie spice, ginger, and salt together until combined. Set aside.',7,NULL,0),(6,3,'In a medium bowl, whisk the oil, granulated sugar, brown sugar, pumpkin puree, eggs, and milk together until combined. Pour the wet ingredients into the dry ingredients, and then whisk everything together just until combined and no flour pockets remain. Fold in the chocolate chips, if using.',7,NULL,0),(6,4,'Spoon the batter into muffin pan, filling them all the way to the top.',5,NULL,0),(6,5,'Bake for 5 minutes at 425°F, then, keeping the muffins in the oven, reduce the oven temperature to 350°F (177°C). Bake for an additional 16–17 minutes or until a toothpick inserted in the center comes out clean. The total time these muffins take in the oven is about 21–22 minutes, give or take.',22,350,0),(6,6,'Allow the muffins to cool for 5 minutes in the muffin pan before enjoying. \nCover tightly and store at room temperature for up to 1 week.',5,NULL,0),(7,1,'In this recipe, it’s best to use pumpkin that has had some moisture removed. Blot the pumpkin with paper towels to rid excess moisture. No need to squeeze it completely dry. I usually place it in a paper towel lined bowl and let the paper towel soak up some moisture. A clean kitchen towel works too, but the pumpkin can stain. After ridding some moisture, you’ll have a little less than 1 and 1/2 cups of pumpkin—I usually have about 1 and 1/3 cups (315g). Using anywhere between 1.33 – 1.5 cups of pumpkin is fine. Set aside until step 4. Or cover and refrigerate for up to 1 day. It can be cold when you add it to the dough.',NULL,NULL,1),(7,2,'Preheat oven to 350°F (177°C). Line baking sheets with parchment paper or silicone baking mats. Set aside.',10,350,0),(7,3,'Whisk the flour, baking powder, baking soda, salt, pumpkin pie spice, cinnamon, and ginger together in a large bowl. Set aside.',5,NULL,0),(7,4,'Using a hand mixer or a stand mixer fitted with paddle attachment, cream the softened butter and both sugars together on medium speed until smooth, about 2 minutes. Add the egg and mix on high until combined, about 1 minute. Scrape down the sides and bottom of the bowl as needed. Add the maple syrup, vanilla, and blotted pumpkin and mix on high until combined. Mixture will look a little curdled—that’s ok.',5,NULL,0),(7,5,'Add the dry ingredients to the wet ingredients, then mix on low speed until combined. Dough is thick and sticky. Scoop or roll cookie dough, around 1.5 Tablespoons of dough per cookie, and place 3 inches apart on the baking sheets.',NULL,NULL,0),(7,6,'Bake for 14-15 minutes or until edges appear set. The centers will look soft. Remove from the oven and allow cookies to cool on the baking sheet for 5 minutes before transferring to a wire rack to cool completely. The longer the cookies cool, the better their flavor.',30,NULL,0),(7,7,'Optional Icing: Using a handheld or stand mixer fitted with a paddle or whisk attachment, beat the cream cheese in a medium bowl on medium-high speed until smooth and creamy. Beat in the butter until combined. Add the confectioners’ sugar, maple syrup, and a pinch of cinnamon (about 1/8 teaspoon), then beat on low speed until smooth and creamy. Taste. Add more cinnamon if desired. Dip the tops of the cooled cookies into icing or spread it onto each cookie with a knife.',10,NULL,0),(7,8,'Cover leftover iced cookies tightly and store at room temperature for up to 2 days or in the refrigerator for up to 1 week. Cookies without icing can be covered tightly and stored at room temperature for up to 1 week.',NULL,NULL,0),(8,1,'Whisk the flour, baking soda, and salt together in a medium bowl. Set aside.',2,NULL,1),(8,2,'Using a hand mixer or a stand mixer fitted with paddle attachment, beat the butter for 1 minute on high speed until creamy. Switch to medium-high speed and beat in the brown sugar and 1/4 cup (50g) granulated sugar until completely creamed and smooth, about 3 minutes. Add the egg and beat until combined, about 1 minute. Scrape down the sides and bottom of the bowl as needed. Add the peanut butter and vanilla extract and beat until combined.',10,NULL,1),(8,3,'Add the dry ingredients to the wet ingredients and beat on low speed until combined. The dough will be very creamy and soft. Cover and chill the cookie dough in the refrigerator for at least 1–2 hours, and up to 3 days.',120,NULL,1),(8,4,'Preheat oven to 350°F (177°C). Line large baking sheets with parchment paper or silicone baking mats.',NULL,350,0),(8,5,'Roll & coat the dough: Place remaining 1/2 cup (100g) of sugar into a bowl. Roll chilled cookie dough into balls, about 1 scant Tablespoon (5/8 ounce or 18g) of dough each. Roll each ball in the sugar and arrange on baking sheets about 2 inches apart. Use a fork to make a criss-cross indent on top of each. To prevent the cookies from over-spreading, after indenting the cookies, use your fingers to reshape into a thicker disc (since indenting the balls flattened them out)',10,NULL,0),(8,6,'Bake for 11–12 minutes or until the edges appear set and are very lightly browned. The centers will still look very soft.',12,NULL,0),(8,7,'Allow cookies to cool on the baking sheet for 5 minutes. After 5 minutes, transfer to a wire rack to cool completely.',20,NULL,0),(8,8,'Cookies stay fresh covered at room temperature for up to 1 week.',NULL,NULL,0),(9,1,'Mix flour, salt, and sugar. Cut in cold butter until it looks like coarse meal with some pea-sized pieces. Stir in ice water a tablespoon at a time until large clumps form. Knead briefly, split off about a quarter for the leaves, and flatten both pieces into 1-inch discs.',15,NULL,0),(9,2,'Wrap the dough discs and chill at least 2 hours, or up to 5 days.',120,NULL,1),(9,3,'Whisk all filling ingredients until smooth. Cover and refrigerate until needed.',10,NULL,0),(9,4,'Preheat the oven to 375 F.',NULL,375,0),(9,5,'Roll the large disc to about 18x13 inches and fit it into the pan, pressing into the corners. Crimp the edges and brush them with egg wash (egg beaten with milk); save the rest of the wash.',15,NULL,0),(9,6,'Spread the filling over the crust and bake until the center is only slightly jiggly, 35 to 45 minutes.',45,375,0),(9,7,'Cool the pie completely on a wire rack.',NULL,NULL,0),(9,8,'Roll the small disc 1/8 inch thick, cut leaf shapes, brush with the saved egg wash, and bake on a lined sheet at 350 F until lightly browned, about 10 minutes.',10,350,0),(9,9,'Top the cooled pie with the leaves and serve, with whipped cream if you like.',NULL,NULL,0),(10,1,'Preheat the oven to 400 F.',NULL,400,0),(10,2,'Melt the butter over medium heat. Cook the onion and carrots until soft, about 5 minutes, then add the garlic for 30 seconds.',6,NULL,0),(10,3,'Stir in the flour, salt, pepper, and nutmeg. Slowly whisk in the broth and milk, then simmer over medium-low, stirring, until thick.',10,NULL,0),(10,4,'Take the pan off the heat and stir in the cheese, chicken, and broccoli. Let it cool a little.',NULL,NULL,0),(10,5,'Roll the puff pastry about 1/8 inch thick, cut into 2.5 to 3 inch pieces, and lay them over the filling, overlapping slightly. Brush with egg wash (egg beaten with milk).',15,NULL,0),(10,6,'Bake until the pastry is puffed and deep golden and the filling bubbles, 30 to 35 minutes. Shield the edges with foil if they brown too fast.',35,400,0),(10,7,'Cool 10 minutes before serving.',10,NULL,0),(11,1,'Preheat the oven to 350 F with the rack in the lower third. Grease the loaf pan.',NULL,350,0),(11,2,'Whisk the flour, baking soda, salt, and cinnamon together.',2,NULL,0),(11,3,'Beat the butter and brown sugar on medium-high until light and creamy, about 3 minutes. Beat in the eggs one at a time, then the banana, sour cream, and vanilla.',5,NULL,0),(11,4,'Mix in the dry ingredients on low just until combined. The batter should be thick.',1,NULL,0),(11,5,'Spread the batter in the pan and bake until a toothpick in the center comes out with a few moist crumbs, 60 to 65 minutes. Cover loosely with foil halfway through.',65,350,0),(11,6,'Cool in the pan on a rack for 1 hour, then turn out and cool completely before slicing.',60,NULL,0),(12,1,'Stir the warm milk, 2 Tbsp of the sugar, and the yeast together and rest until foamy.',10,110,0),(12,2,'Beat in the rest of the sugar and the butter, then about 1 cup of flour, the eggs, and salt. Add the remaining flour and beat on medium until the dough pulls away from the bowl. It should be soft and slightly sticky.',3,NULL,0),(12,3,'Knead on low until the dough springs back when poked.',5,NULL,0),(12,4,'Cover the dough in a greased bowl and let it rise at room temperature until doubled, 1 1/2 to 2 hours.',120,NULL,0),(12,5,'Punch the dough down and roll it into a 12x18 inch rectangle. Spread with softened butter, sprinkle with brown sugar and cinnamon, roll into a tight 18 inch log, cut 12 rolls, and set them in the greased pan.',20,NULL,0),(12,6,'Cover and let rise until puffy, about 1 hour. To make ahead, refrigerate 8 to 16 hours instead, then let rise 1 to 2 hours at room temperature.',60,NULL,1),(12,7,'Preheat the oven to 350 F.',NULL,350,0),(12,8,'Bake until lightly browned, 25 to 28 minutes, turning the pan halfway. Tent with foil if the tops brown too fast.',28,350,0),(12,9,'Cool on a rack about 10 minutes.',10,NULL,0),(12,10,'Beat the cream cheese smooth, then beat in the confectioners\' sugar, cream, and vanilla. Spread over the warm rolls.',2,NULL,0),(13,1,'Preheat the oven to 425 F and line the muffin pan.',NULL,425,0),(13,2,'Mix the topping: brown sugar, walnuts, and cinnamon.',2,NULL,0),(13,3,'Whisk the flour, baking soda, baking powder, and salt.',2,NULL,0),(13,4,'Beat the butter and both sugars until creamy, about 3 minutes. Beat in the sour cream, eggs, and vanilla. Mix in the dry ingredients on low, then the milk. Fold in the blueberries.',6,NULL,0),(13,5,'Fill each liner to the top, press topping onto each muffin, and bake 5 minutes at 425 F.',5,425,0),(13,6,'Without opening the oven, lower it to 350 F and bake until a toothpick comes out clean, 16 to 19 minutes more.',19,350,0),(13,7,'Cool in the pan 5 to 10 minutes, then move the muffins to a rack to finish cooling.',10,NULL,0);
/*!40000 ALTER TABLE `RecipeStep` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `StepEquipment`
--

DROP TABLE IF EXISTS `StepEquipment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `StepEquipment` (
  `recipe_id` int unsigned NOT NULL,
  `step_number` smallint unsigned NOT NULL,
  `equipment_id` int unsigned NOT NULL,
  PRIMARY KEY (`recipe_id`,`step_number`,`equipment_id`),
  KEY `fk_se_equipment` (`equipment_id`),
  CONSTRAINT `fk_stepequipment_equipment` FOREIGN KEY (`equipment_id`) REFERENCES `Equipment` (`equipment_id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_stepequipment_step` FOREIGN KEY (`recipe_id`, `step_number`) REFERENCES `RecipeStep` (`recipe_id`, `step_number`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `StepEquipment`
--

LOCK TABLES `StepEquipment` WRITE;
/*!40000 ALTER TABLE `StepEquipment` DISABLE KEYS */;
INSERT INTO `StepEquipment` VALUES (1,4,1),(4,4,1),(5,2,1),(7,2,1),(8,4,1),(9,8,1),(2,5,2),(3,1,2),(11,1,2),(11,5,2),(2,1,3),(2,2,3),(3,2,3),(4,2,3),(5,4,3),(7,4,3),(7,5,3),(7,7,3),(8,2,3),(11,3,3),(11,4,3),(12,1,3),(12,2,3),(12,3,3),(12,10,3),(13,4,3),(2,10,5),(3,6,5),(4,6,5),(5,7,5),(7,6,5),(8,7,5),(9,7,5),(11,6,5),(12,9,5),(13,7,5),(1,1,7),(2,4,7),(5,3,7),(6,2,7),(6,3,7),(7,3,7),(1,2,8),(4,1,8),(6,3,8),(8,1,8),(1,1,9),(1,2,9),(3,7,9),(5,3,9),(6,2,9),(6,3,9),(7,3,9),(8,1,9),(1,3,10),(2,7,10),(4,3,10),(8,3,10),(1,4,11),(3,1,11),(4,4,11),(5,2,11),(7,2,11),(8,4,11),(1,5,12),(4,5,12),(5,6,12),(7,5,12),(4,7,13),(5,1,13),(6,4,13),(7,4,13),(3,7,14),(4,7,15),(5,8,15),(5,1,16),(6,1,18),(13,1,18),(13,5,18),(13,6,18),(9,5,20),(9,6,20),(9,1,21),(9,3,21),(11,2,21),(12,4,21),(13,2,21),(13,3,21),(10,2,22),(10,3,22),(10,4,22),(10,5,22),(10,6,22),(12,5,23),(12,6,23),(12,8,23);
/*!40000 ALTER TABLE `StepEquipment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `StepIngredient`
--

DROP TABLE IF EXISTS `StepIngredient`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `StepIngredient` (
  `recipe_id` int unsigned NOT NULL,
  `step_number` smallint unsigned NOT NULL,
  `ingredient_id` int unsigned NOT NULL,
  `quantity` decimal(10,2) NOT NULL,
  PRIMARY KEY (`recipe_id`,`step_number`,`ingredient_id`),
  KEY `fk_stepingredient_recipeingredient` (`recipe_id`,`ingredient_id`),
  CONSTRAINT `fk_stepingredient_recipeingredient` FOREIGN KEY (`recipe_id`, `ingredient_id`) REFERENCES `RecipeIngredient` (`recipe_id`, `ingredient_id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_stepingredient_step` FOREIGN KEY (`recipe_id`, `step_number`) REFERENCES `RecipeStep` (`recipe_id`, `step_number`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `chk_stepingredient_quantity` CHECK ((`quantity` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `StepIngredient`
--

LOCK TABLES `StepIngredient` WRITE;
/*!40000 ALTER TABLE `StepIngredient` DISABLE KEYS */;
INSERT INTO `StepIngredient` VALUES (1,1,1,280.00),(1,1,5,4.00),(1,1,8,5.00),(1,2,2,200.00),(1,2,3,227.00),(1,2,4,100.00),(1,2,6,340.00),(1,2,9,100.00),(1,2,11,10.00),(2,1,2,15.00),(2,1,7,7.00),(2,1,28,120.00),(2,1,32,120.00),(2,2,1,500.00),(2,2,3,30.00),(2,2,8,10.00),(3,2,2,300.00),(3,2,3,227.00),(3,2,11,10.00),(3,3,4,200.00),(3,4,1,240.00),(3,7,3,28.00),(3,7,11,2.50),(3,7,12,120.00),(3,7,28,30.00),(4,1,1,290.00),(4,1,5,5.00),(4,1,8,3.00),(4,2,3,170.00),(4,2,4,50.00),(4,2,9,200.00),(4,2,11,5.00),(4,2,13,80.00),(4,2,14,5.00),(4,2,15,125.00),(4,7,3,28.00),(4,7,8,0.50),(4,7,12,120.00),(4,7,13,80.00),(5,1,17,160.00),(5,3,1,190.00),(5,3,8,3.00),(5,3,16,255.00),(5,3,19,0.50),(5,3,20,0.50),(5,4,2,50.00),(5,4,3,170.00),(5,4,9,150.00),(5,5,21,125.00),(5,5,22,60.00),(5,8,3,28.00),(5,8,12,120.00),(5,8,13,60.00),(6,2,1,220.00),(6,2,5,5.00),(6,2,8,3.00),(6,2,18,5.00),(6,2,24,2.00),(6,2,26,1.00),(6,3,2,100.00),(6,3,4,100.00),(6,3,9,100.00),(6,3,23,340.00),(6,3,27,110.00),(6,3,28,60.00),(7,1,23,340.00),(7,3,1,280.00),(7,3,5,3.00),(7,3,8,3.00),(7,3,18,3.00),(7,3,24,3.00),(7,3,26,1.00),(7,3,29,4.00),(7,4,2,50.00),(7,4,3,170.00),(7,4,4,50.00),(7,4,9,150.00),(7,4,11,5.00),(7,4,13,30.00),(7,7,3,28.00),(7,7,13,15.00),(7,7,18,0.50),(7,7,25,115.00),(8,1,1,160.00),(8,1,5,5.00),(8,1,8,1.50),(8,2,2,50.00),(8,2,3,115.00),(8,2,4,50.00),(8,2,9,100.00),(8,2,11,5.00),(8,2,30,190.00),(8,5,2,100.00),(9,1,1,500.00),(9,1,2,4.00),(9,1,3,396.00),(9,1,8,9.00),(9,1,32,180.00),(9,3,4,200.00),(9,3,8,3.00),(9,3,9,400.00),(9,3,11,5.00),(9,3,18,5.00),(9,3,20,1.10),(9,3,23,900.00),(9,3,26,1.35),(9,3,28,62.00),(9,3,33,480.00),(9,3,35,16.00),(9,3,36,0.30),(9,5,4,50.00),(9,5,28,15.00),(10,2,3,56.00),(10,2,37,98.00),(10,2,38,195.00),(10,2,39,20.00),(10,3,1,62.00),(10,3,8,7.50),(10,3,20,0.30),(10,3,28,360.00),(10,3,36,1.20),(10,3,41,360.00),(10,4,34,226.00),(10,4,40,397.00),(10,4,42,454.00),(10,5,4,50.00),(10,5,28,15.00),(10,5,43,307.00),(11,2,1,250.00),(11,2,5,5.00),(11,2,8,1.50),(11,2,18,1.30),(11,3,3,113.00),(11,3,4,100.00),(11,3,9,150.00),(11,3,11,5.00),(11,3,44,345.00),(11,3,45,80.00),(12,1,2,25.00),(12,1,7,14.00),(12,1,28,240.00),(12,2,1,563.00),(12,2,2,108.00),(12,2,3,113.00),(12,2,4,100.00),(12,2,8,3.00),(12,5,3,113.00),(12,5,9,133.00),(12,5,18,12.00),(12,10,11,2.50),(12,10,12,120.00),(12,10,25,113.00),(12,10,33,15.00),(13,2,9,100.00),(13,2,18,2.60),(13,2,22,67.00),(13,3,1,219.00),(13,3,5,5.00),(13,3,8,3.00),(13,3,29,4.00),(13,4,2,100.00),(13,4,3,113.00),(13,4,4,100.00),(13,4,9,50.00),(13,4,11,7.50),(13,4,28,62.00),(13,4,45,120.00),(13,4,46,210.00);
/*!40000 ALTER TABLE `StepIngredient` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary view structure for view `recipe_ingredient_total`
--

DROP TABLE IF EXISTS `recipe_ingredient_total`;
/*!50001 DROP VIEW IF EXISTS `recipe_ingredient_total`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `recipe_ingredient_total` AS SELECT 
 1 AS `recipe_id`,
 1 AS `ingredient_id`,
 1 AS `total_quantity`*/;
SET character_set_client = @saved_cs_client;

--
-- Final view structure for view `recipe_ingredient_total`
--

/*!50001 DROP VIEW IF EXISTS `recipe_ingredient_total`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `recipe_ingredient_total` AS select `ri`.`recipe_id` AS `recipe_id`,`ri`.`ingredient_id` AS `ingredient_id`,sum(`si`.`quantity`) AS `total_quantity` from (`RecipeIngredient` `ri` left join `StepIngredient` `si` on(((`si`.`recipe_id` = `ri`.`recipe_id`) and (`si`.`ingredient_id` = `ri`.`ingredient_id`)))) group by `ri`.`recipe_id`,`ri`.`ingredient_id` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-28 17:42:28
