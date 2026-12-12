

import '../sample_data.dart';

class RecipeApiException implements Exception{
  final String message;
  RecipeApiException(this.message);

  @override
  String toString() => message;
}

abstract class RecipesRepository{
  Future<List<RecipeItem>> getRecipesForPantry(List<PantryItem> pantryItems);

  Future<List<RecipeItem>> searchRecipes(
    String query,
    List<PantryItem> pantryItems,
  );

  Future<List<RecipeItem>> getRecipesByCategory(
    String category,
    List<PantryItem> pantryItems,
  );

  Future<RecipeItem?> getRecipeById(
    String id,
    List<PantryItem> pantryItems,
  );
}

