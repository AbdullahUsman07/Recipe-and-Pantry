import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:recipe_pantry/app/providers.dart';
import 'package:recipe_pantry/data/local/app_database.dart';
import 'package:recipe_pantry/data/repositories/drift_my_recipes_repository.dart';
import 'package:recipe_pantry/domain/entities.dart';
import 'package:recipe_pantry/domain/repositories/recipes_repository.dart';

void main() {
  RecipeItem recipe([String id = 'meal-1', String title = 'Milk Soup']) =>
      RecipeItem(
        id: id,
        title: title,
        category: 'Soup',
        area: 'British',
        matchPercent: 80,
        totalIngredients: 5,
        availableCount: 4,
        usesSummary: 'Uses: milk, flour',
        inPantryIngredients: const ['Milk', 'Flour'],
        missingIngredients: const [('Salt', '1 tsp')],
        ingredients: const [('Milk', '250 ml'), ('Salt', '1 tsp')],
        instructions: 'Mix and simmer.',
        imageUrl: 'https://example.test/soup.jpg',
      );

  test(
    'persists favorite and preparation history on one recipe entry',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      final repository = DriftMyRecipesRepository(database);

      await repository.setFavorite(recipe(), true);
      await repository.markPrepared(recipe());
      await repository.markPrepared(recipe());

      var entry = (await repository.watchAll().first).single;
      expect(entry.isFavorite, isTrue);
      expect(entry.isPrepared, isTrue);
      expect(entry.preparedCount, 2);
      expect(entry.lastPreparedAt, isNotNull);
      expect(entry.recipe.title, 'Milk Soup');
      expect(entry.recipe.ingredients, [('Milk', '250 ml'), ('Salt', '1 tsp')]);
      expect(entry.recipe.instructions, 'Mix and simmer.');
      expect(entry.recipe.imageUrl, 'https://example.test/soup.jpg');

      await repository.setFavorite(recipe(), false);
      entry = (await repository.watchAll().first).single;
      expect(entry.isFavorite, isFalse);
      expect(entry.isPrepared, isTrue);
    },
  );

  test('removing an unprepared favorite removes it from My Recipes', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = DriftMyRecipesRepository(database);

    await repository.setFavorite(recipe(), true);
    await repository.setFavorite(recipe(), false);

    expect(await repository.watchAll().first, isEmpty);
  });

  test('hides favorite and prepared recipes from suggestions', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final myRecipes = DriftMyRecipesRepository(database);
    await myRecipes.setFavorite(recipe(), true);
    await myRecipes.markPrepared(recipe('meal-2', 'Prepared Soup'));

    final suggestions = [
      recipe(),
      recipe('meal-2', 'Prepared Soup'),
      recipe('meal-3', 'Suggested Soup'),
    ];
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(database),
        recipesRepositoryProvider.overrideWithValue(
          _TestRecipesRepository(suggestions),
        ),
        pantryProvider.overrideWith((ref) => const AsyncData(<PantryItem>[])),
      ],
    );
    addTearDown(container.dispose);
    final entriesSubscription = container.listen(
      myRecipeEntriesProvider,
      (_, _) {},
      fireImmediately: true,
    );
    addTearDown(entriesSubscription.close);

    await container.read(myRecipeEntriesProvider.future);
    final fromCategory = await container.read(
      filteredRecipesProvider(
        const RecipeQuery(search: '', category: 'Pantry'),
      ).future,
    );
    final fromSearch = await container.read(
      filteredRecipesProvider(
        const RecipeQuery(search: 'soup', category: 'Pantry'),
      ).future,
    );
    final cookNow = await container.read(cookNowRecipesProvider.future);

    expect(fromCategory.map((item) => item.id), ['meal-3']);
    expect(fromSearch.map((item) => item.id), ['meal-3']);
    expect(cookNow.map((item) => item.id), ['meal-3']);
  });
}

class _TestRecipesRepository implements RecipesRepository {
  final List<RecipeItem> suggestions;

  _TestRecipesRepository(this.suggestions);

  @override
  Future<List<RecipeItem>> getRecipesForPantry(List<PantryItem> pantryItems) =>
      Future.value(suggestions);

  @override
  Future<List<RecipeItem>> getRecipesByCategory(
    String category,
    List<PantryItem> pantryItems,
  ) => Future.value(suggestions);

  @override
  Future<List<RecipeItem>> searchRecipes(
    String query,
    List<PantryItem> pantryItems,
  ) => Future.value(suggestions);

  @override
  Future<RecipeItem?> getRecipeById(
    String id,
    List<PantryItem> pantryItems,
  ) async => null;
}
