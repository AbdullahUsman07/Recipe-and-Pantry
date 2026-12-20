import 'dart:convert';

import 'package:drift/drift.dart';
import '../local/app_database.dart';
import '../../domain/entities.dart';
import '../../domain/repositories/my_recipes_repository.dart';

class DriftMyRecipesRepository implements MyRecipesRepository {
  final AppDatabase _db;

  DriftMyRecipesRepository(this._db);

  @override
  Stream<List<MyRecipeEntry>> watchAll() =>
      (_db.select(_db.myRecipeRows)
            ..orderBy([(row) => OrderingTerm.desc(row.updatedAt)]))
          .watch()
          .map((rows) => rows.map(_rowToEntry).toList());

  @override
  Future<void> setFavorite(RecipeItem recipe, bool isFavorite) =>
      _db.transaction(() async {
        final existing = await (_db.select(
          _db.myRecipeRows,
        )..where((row) => row.id.equals(recipe.id))).getSingleOrNull();
        if (existing == null && !isFavorite) return;
        if (existing != null && !isFavorite && existing.preparedCount == 0) {
          await (_db.delete(
            _db.myRecipeRows,
          )..where((row) => row.id.equals(recipe.id))).go();
          return;
        }

        final now = DateTime.now();
        if (existing == null) {
          await _db
              .into(_db.myRecipeRows)
              .insert(
                MyRecipeRowsCompanion.insert(
                  id: recipe.id,
                  snapshot: _encodeRecipe(recipe),
                  isFavorite: Value(isFavorite),
                  updatedAt: Value(now),
                ),
              );
        } else {
          await (_db.update(
            _db.myRecipeRows,
          )..where((row) => row.id.equals(recipe.id))).write(
            MyRecipeRowsCompanion(
              snapshot: Value(_encodeRecipe(recipe)),
              isFavorite: Value(isFavorite),
              updatedAt: Value(now),
            ),
          );
        }
      });

  @override
  Future<void> markPrepared(RecipeItem recipe) => _db.transaction(() async {
    final existing = await (_db.select(
      _db.myRecipeRows,
    )..where((row) => row.id.equals(recipe.id))).getSingleOrNull();
    final now = DateTime.now();
    if (existing == null) {
      await _db
          .into(_db.myRecipeRows)
          .insert(
            MyRecipeRowsCompanion.insert(
              id: recipe.id,
              snapshot: _encodeRecipe(recipe),
              preparedCount: const Value(1),
              lastPreparedAt: Value(now),
              updatedAt: Value(now),
            ),
          );
    } else {
      await (_db.update(
        _db.myRecipeRows,
      )..where((row) => row.id.equals(recipe.id))).write(
        MyRecipeRowsCompanion(
          snapshot: Value(_encodeRecipe(recipe)),
          preparedCount: Value(existing.preparedCount + 1),
          lastPreparedAt: Value(now),
          updatedAt: Value(now),
        ),
      );
    }
  });

  String _encodeRecipe(RecipeItem recipe) => jsonEncode({
    'id': recipe.id,
    'title': recipe.title,
    'category': recipe.category,
    'area': recipe.area,
    'matchPercent': recipe.matchPercent,
    'totalIngredients': recipe.totalIngredients,
    'availableCount': recipe.availableCount,
    'usesSummary': recipe.usesSummary,
    'inPantryIngredients': recipe.inPantryIngredients,
    'missingIngredients': recipe.missingIngredients
        .map((ingredient) => {'name': ingredient.$1, 'qty': ingredient.$2})
        .toList(),
    'ingredients': recipe.ingredients
        .map((ingredient) => {'name': ingredient.$1, 'qty': ingredient.$2})
        .toList(),
    'instructions': recipe.instructions,
    'imageUrl': recipe.imageUrl,
  });

  MyRecipeEntry _rowToEntry(MyRecipeRow row) {
    final decoded = jsonDecode(row.snapshot);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Saved recipe snapshot is not an object.');
    }

    return MyRecipeEntry(
      recipe: RecipeItem(
        id: _string(decoded, 'id'),
        title: _string(decoded, 'title'),
        category: _string(decoded, 'category'),
        area: _string(decoded, 'area'),
        matchPercent: _integer(decoded, 'matchPercent'),
        totalIngredients: _integer(decoded, 'totalIngredients'),
        availableCount: _integer(decoded, 'availableCount'),
        usesSummary: _string(decoded, 'usesSummary'),
        inPantryIngredients: _stringList(decoded, 'inPantryIngredients'),
        missingIngredients: _ingredientList(decoded, 'missingIngredients'),
        ingredients: _ingredientList(decoded, 'ingredients'),
        instructions: _string(decoded, 'instructions'),
        imageUrl: decoded['imageUrl'] as String?,
      ),
      isFavorite: row.isFavorite,
      preparedCount: row.preparedCount,
      lastPreparedAt: row.lastPreparedAt,
    );
  }

  String _string(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is String) return value;
    throw FormatException('Saved recipe field "$key" is missing or invalid.');
  }

  int _integer(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is int) return value;
    throw FormatException('Saved recipe field "$key" is missing or invalid.');
  }

  List<String> _stringList(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is List && value.every((item) => item is String)) {
      return value.cast<String>();
    }
    throw FormatException('Saved recipe field "$key" is missing or invalid.');
  }

  List<(String name, String qty)> _ingredientList(
    Map<String, dynamic> map,
    String key,
  ) {
    final value = map[key];
    if (value is! List) {
      throw FormatException('Saved recipe field "$key" is missing or invalid.');
    }
    return value.map((entry) {
      if (entry is! Map<String, dynamic> ||
          entry['name'] is! String ||
          entry['qty'] is! String) {
        throw FormatException('Saved recipe field "$key" is invalid.');
      }
      return (entry['name'] as String, entry['qty'] as String);
    }).toList();
  }
}
