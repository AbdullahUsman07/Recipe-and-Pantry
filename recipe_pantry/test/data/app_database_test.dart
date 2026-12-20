import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_pantry/data/local/app_database.dart';

void main() {
  test(
    'creates and queries favorite, shopping, recipe, and barcode rows',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);

      await database
          .into(database.favoriteRows)
          .insert(
            FavoriteRowsCompanion.insert(
              itemId: 'flour',
              name: 'Flour',
              zone: 'Pantry',
            ),
          );
      await database
          .into(database.shoppingItemRows)
          .insert(
            ShoppingItemRowsCompanion.insert(
              id: 'buy-milk',
              name: 'Milk',
              quantity: const Value('2 L'),
              checked: const Value(true),
            ),
          );
      await database
          .into(database.myRecipeRows)
          .insert(
            MyRecipeRowsCompanion.insert(
              id: 'meal-1',
              snapshot: '{"title":"Soup"}',
              isFavorite: const Value(true),
              preparedCount: const Value(3),
            ),
          );
      await database
          .into(database.barcodeCacheRows)
          .insert(
            const BarcodeCacheRowsCompanion(
              barcode: Value('123456'),
              productName: Value('Test Product'),
            ),
          );

      final favorites = await database.select(database.favoriteRows).get();
      final shopping = await database.select(database.shoppingItemRows).get();
      final recipes = await database.select(database.myRecipeRows).get();
      final barcodes = await database.select(database.barcodeCacheRows).get();

      expect(favorites.single.itemId, 'flour');
      expect(favorites.single.name, 'Flour');
      final buyMilk = shopping.singleWhere((row) => row.id == 'buy-milk');
      expect(buyMilk.checked, isTrue);
      expect(recipes.single.preparedCount, 3);
      expect(recipes.single.isFavorite, isTrue);
      expect(barcodes.single.barcode, '123456');
      expect(barcodes.single.productName, 'Test Product');
    },
  );

  test('updates and deletes Drift table rows', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);

    await database
        .into(database.shoppingItemRows)
        .insert(ShoppingItemRowsCompanion.insert(id: 'eggs', name: 'Eggs'));
    await (database.update(database.shoppingItemRows)
          ..where((row) => row.id.equals('eggs')))
        .write(const ShoppingItemRowsCompanion(name: Value('Large Eggs')));

    var eggs = await (database.select(
      database.shoppingItemRows,
    )..where((row) => row.id.equals('eggs'))).getSingle();
    expect(eggs.name, 'Large Eggs');

    await (database.delete(
      database.shoppingItemRows,
    )..where((row) => row.id.equals('eggs'))).go();
    final remainingEggRows = await (database.select(
      database.shoppingItemRows,
    )..where((row) => row.id.equals('eggs'))).get();
    expect(remainingEggRows, isEmpty);
  });

  test('supports conflict updates and watches table changes', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);

    await database
        .into(database.favoriteRows)
        .insertOnConflictUpdate(
          FavoriteRowsCompanion.insert(
            itemId: 'bread',
            name: 'Bread',
            zone: 'Pantry',
          ),
        );
    await database
        .into(database.favoriteRows)
        .insertOnConflictUpdate(
          FavoriteRowsCompanion.insert(
            itemId: 'bread',
            name: 'Wholegrain Bread',
            zone: 'Counter',
          ),
        );

    final bread = await database.select(database.favoriteRows).getSingle();
    expect(bread.name, 'Wholegrain Bread');
    expect(bread.zone, 'Counter');

    final streamed = await database.select(database.favoriteRows).watch().first;
    expect(streamed.single.itemId, 'bread');
  });
}
