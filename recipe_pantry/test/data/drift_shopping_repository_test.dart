import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_pantry/data/local/app_database.dart';
import 'package:recipe_pantry/data/repositories/drift_shopping_repository.dart';

void main() {
  test('removes and restores a shopping item with its saved values', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = DriftShoppingRepository(database);

    await repository.add('Undo test item', quantity: '2 L', fromRecipe: true);
    var item = (await repository.watchAll().first).singleWhere(
      (item) => item.name == 'Undo test item',
    );
    await repository.toggle(item);
    item = (await repository.watchAll().first).singleWhere(
      (item) => item.name == 'Undo test item',
    );

    await repository.remove(item.id);
    expect(
      (await repository.watchAll().first).where((saved) => saved.id == item.id),
      isEmpty,
    );

    await repository.restore(item);
    final restored = (await repository.watchAll().first).singleWhere(
      (saved) => saved.id == item.id,
    );
    expect(restored.name, item.name);
    expect(restored.quantity, item.quantity);
    expect(restored.fromRecipe, isTrue);
    expect(restored.checked, isTrue);
  });
}
