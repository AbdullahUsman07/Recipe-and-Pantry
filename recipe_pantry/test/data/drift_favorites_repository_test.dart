import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_pantry/data/local/app_database.dart';
import 'package:recipe_pantry/data/repositories/drift_favorites_repository.dart';
import 'package:recipe_pantry/domain/entities.dart';

void main() {
  test('adds, watches, and removes favorite pantry items', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = DriftFavoritesRepository(database);

    const item = PantryItem(
      id: 'milk',
      name: 'Milk',
      quantity: '1 L',
      zone: 'Fridge',
      expiryLabel: 'No expiry date',
      status: FreshnessStatus.fresh,
    );

    await repository.toggleFavorite(item);
    expect(await repository.watchFavoriteIds().first, {'milk'});

    await repository.toggleFavorite(item.copyWith(isFavorite: true));
    expect(await repository.watchFavoriteIds().first, isEmpty);

    await repository.toggleFavorite(item);
    await repository.removeFavorite('milk');
    expect(await repository.watchFavoriteIds().first, isEmpty);
  });
}
