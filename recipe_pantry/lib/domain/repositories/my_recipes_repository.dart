import '../entities.dart';

abstract class MyRecipesRepository {
  Stream<List<MyRecipeEntry>> watchAll();
  Future<void> setFavorite(RecipeItem recipe, bool isFavorite);
  Future<void> markPrepared(RecipeItem recipe);
}
