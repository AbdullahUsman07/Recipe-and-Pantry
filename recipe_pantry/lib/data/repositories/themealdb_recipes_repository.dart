import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../sample_data.dart';
import 'recipes_repository.dart';

typedef JsonMap = Map<String, dynamic>;

class TheMealDbRecipesRepository implements RecipesRepository {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';
  static const Duration _timeout = Duration(seconds: 10);

  final http.Client _client;
  final Map<String, JsonMap> _mealJsonCache = {};

  TheMealDbRecipesRepository({http.Client? client})
      : _client = client ?? http.Client();

  Future<JsonMap> _getJson(String path) async {
    final uri = Uri.parse('$_baseUrl/$path');
    try {
      final response = await _client.get(uri).timeout(_timeout);
      if (response.statusCode != 200) {
        throw RecipeApiException(
          'Recipe service error (HTTP ${response.statusCode}).',
        );
      }
      final decoded = jsonDecode(response.body);
      if (decoded is JsonMap) {
        return decoded;
      }
      throw RecipeApiException('Unexpected response from TheMealDB.');
    } on TimeoutException {
      throw RecipeApiException('Request timed out. Check your connection.');
    } on http.ClientException {
      throw RecipeApiException('Offline — unable to reach TheMealDB.');
    }
  }

  Future<List<String>> _fetchMealIdsByIngredient(String rawName) async {
    final normalized = rawName.trim().toLowerCase().replaceAll(' ', '_');
    if (normalized.isEmpty) return const [];

    final data = await _getJson(
      'filter.php?i=${Uri.encodeQueryComponent(normalized)}',
    );
    var meals = data['meals'];

    // Fallback to last word (e.g., "Basmati rice" -> "rice") if phrase has no hit
    if (meals == null && rawName.trim().contains(' ')) {
      final lastWord = rawName.trim().split(RegExp(r'\s+')).last.toLowerCase();
      final fallback = await _getJson(
        'filter.php?i=${Uri.encodeQueryComponent(lastWord)}',
      );
      meals = fallback['meals'];
    }

    if (meals is! List) return const [];
    return meals
        .map((m) => (m as JsonMap)['idMeal']?.toString() ?? '')
        .where((id) => id.isNotEmpty)
        .take(5)
        .toList();
  }

  Future<JsonMap?> _fetchMealDetailJson(String id) async {
    if (_mealJsonCache.containsKey(id)) {
      return _mealJsonCache[id];
    }
    final data = await _getJson('lookup.php?i=${Uri.encodeQueryComponent(id)}');
    final meals = data['meals'];
    if (meals is List && meals.isNotEmpty) {
      final mealMap = meals.first as JsonMap;
      _mealJsonCache[id] = mealMap;
      return mealMap;
    }
    return null;
  }

  @override
  Future<List<RecipeItem>> getRecipesForPantry(
    List<PantryItem> pantryItems,
  ) async {
    // Prioritize non-expired pantry items (expired items are excluded)
    final usable = pantryItems
        .where((p) => p.status != FreshnessStatus.expired)
        .toList();

    if (usable.isEmpty) {
      return searchRecipes('', pantryItems);
    }

    // Query up to 3 pantry ingredients to keep network requests fast
    final seedIngredients = usable.take(3).map((e) => e.name).toList();
    final idLists = await Future.wait(
      seedIngredients.map(_fetchMealIdsByIngredient),
    );

    final uniqueIds = <String>{};
    for (final list in idLists) {
      uniqueIds.addAll(list);
      if (uniqueIds.length >= 8) break;
    }

    if (uniqueIds.isEmpty) {
      return searchRecipes('', pantryItems);
    }

    final rawMeals = await Future.wait(
      uniqueIds.take(8).map(_fetchMealDetailJson),
    );

    final recipes = rawMeals
        .whereType<JsonMap>()
        .map((m) => _mapMealToRecipe(m, pantryItems))
        .toList()
      ..sort((a, b) => b.matchPercent.compareTo(a.matchPercent));

    return recipes;
  }

  @override
  Future<List<RecipeItem>> searchRecipes(
    String query,
    List<PantryItem> pantryItems,
  ) async {
    final trimmed = query.trim();
    final data = await _getJson(
      'search.php?s=${Uri.encodeQueryComponent(trimmed)}',
    );
    final meals = data['meals'];
    if (meals is! List) return const [];

    return meals
        .take(10)
        .map((m) {
          final map = m as JsonMap;
          final id = map['idMeal']?.toString();
          if (id != null && id.isNotEmpty) {
            _mealJsonCache[id] = map;
          }
          return _mapMealToRecipe(map, pantryItems);
        })
        .toList()
      ..sort((a, b) => b.matchPercent.compareTo(a.matchPercent));
  }

  @override
  Future<List<RecipeItem>> getRecipesByCategory(
    String category,
    List<PantryItem> pantryItems,
  ) async {
    if (category == 'Pantry') {
      return getRecipesForPantry(pantryItems);
    }

    final data = await _getJson(
      'filter.php?c=${Uri.encodeQueryComponent(category)}',
    );
    final meals = data['meals'];
    if (meals is! List) return const [];

    final ids = meals
        .map((m) => (m as JsonMap)['idMeal']?.toString() ?? '')
        .where((id) => id.isNotEmpty)
        .take(8)
        .toList();

    final rawMeals = await Future.wait(ids.map(_fetchMealDetailJson));

    return rawMeals
        .whereType<JsonMap>()
        .map((m) => _mapMealToRecipe(m, pantryItems))
        .toList()
      ..sort((a, b) => b.matchPercent.compareTo(a.matchPercent));
  }

  @override
  Future<RecipeItem?> getRecipeById(
    String id,
    List<PantryItem> pantryItems,
  ) async {
    final mealMap = await _fetchMealDetailJson(id);
    if (mealMap == null) return null;
    return _mapMealToRecipe(mealMap, pantryItems);
  }

  RecipeItem _mapMealToRecipe(
    JsonMap meal,
    List<PantryItem> pantryItems,
  ) {
    final pantryNames = pantryItems
        .where((p) => p.status != FreshnessStatus.expired)
        .map((p) => p.name.trim().toLowerCase())
        .where((n) => n.isNotEmpty)
        .toList();

    final inPantry = <String>[];
    final missing = <(String name, String qty)>[];
    final ingredients = <(String name, String qty)>[];

    for (int i = 1; i <= 20; i++) {
      final rawIng = meal['strIngredient$i']?.toString().trim() ?? '';
      if (rawIng.isEmpty || rawIng.toLowerCase() == 'null') continue;

      final rawMeasure = meal['strMeasure$i']?.toString().trim() ?? '';
      final qty = (rawMeasure.isEmpty || rawMeasure.toLowerCase() == 'null')
          ? 'to taste'
          : rawMeasure;
      ingredients.add((rawIng, qty));

      final ingLower = rawIng.toLowerCase();
      final isOwned = pantryNames.any(
        (p) =>
            p == ingLower ||
            (p.length >= 3 && ingLower.contains(p)) ||
            (ingLower.length >= 3 && p.contains(ingLower)),
      );

      if (isOwned) {
        inPantry.add(rawIng);
      } else {
        missing.add((rawIng, qty));
      }
    }

    final total = inPantry.length + missing.length;
    final available = inPantry.length;
    final matchPercent = total == 0 ? 0 : ((available / total) * 100).round();

    final usesSummary = inPantry.isEmpty
        ? 'No current pantry items matched'
        : 'Uses: ${inPantry.take(3).map((e) => e.toLowerCase()).join(', ')}';

    return RecipeItem(
      id: meal['idMeal']?.toString() ?? '',
      title: meal['strMeal']?.toString() ?? 'Untitled Recipe',
      category: meal['strCategory']?.toString() ?? 'General',
      area: meal['strArea']?.toString() ?? 'International',
      matchPercent: matchPercent,
      totalIngredients: total,
      availableCount: available,
      usesSummary: usesSummary,
      inPantryIngredients: inPantry,
      missingIngredients: missing,
      ingredients: ingredients,
      instructions: meal['strInstructions']?.toString().trim() ??
          'No instructions provided.',
      imageUrl: meal['strMealThumb']?.toString(),
    );
  }
}