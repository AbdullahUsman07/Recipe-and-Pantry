import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_pantry/data/repositories/local_guest_pantry_repository.dart';
import 'package:recipe_pantry/domain/entities.dart';
import 'package:recipe_pantry/domain/repositories/pantry_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('adds, updates, restores, and removes guest pantry items', () async {
    final repository = LocalGuestPantryRepository();
    addTearDown(repository.dispose);

    await repository.add(
      name: 'Milk',
      quantity: '1 L',
      zone: 'Fridge',
      expiryLabel: 'Expires on 22/12/2026',
      status: FreshnessStatus.expiringSoon,
    );

    var item = (await repository.watchAll().first).single;
    expect(item.name, 'Milk');
    expect(item.batches.single.quantity, '1 L');

    item = item.copyWith(name: 'Oat Milk', quantity: '750 ml');
    await repository.update(item);
    expect((await repository.getAllOnce()).single.name, 'Oat Milk');

    await repository.remove(item.id);
    expect(await repository.getAllOnce(), isEmpty);

    await repository.restore(item);
    expect((await repository.getAllOnce()).single.id, item.id);
  });

  test('merges items and exposes offline sync state', () async {
    final repository = LocalGuestPantryRepository();
    addTearDown(repository.dispose);
    final item = PantryItem(
      id: 'egg',
      name: 'Egg',
      quantity: '6 pcs',
      zone: 'Fridge',
      expiryLabel: 'No expiry date',
      status: FreshnessStatus.fresh,
      batches: const [PantryBatch(quantity: '6 pcs')],
    );

    await repository.mergeItems([item]);
    final merged = (await repository.watchAll().first).single;
    expect(merged.id, item.id);
    expect(merged.name, item.name);
    expect(await repository.watchSyncState().first, PantrySyncState.offline);

    await expectLater(repository.syncNow(), throwsStateError);
  });

  test('restocks existing items by name and adds restock batches', () async {
    final repository = LocalGuestPantryRepository();
    addTearDown(repository.dispose);
    await repository.add(
      name: 'Rice',
      quantity: '1 kg',
      zone: 'Pantry',
      expiryLabel: 'No expiry date',
      status: FreshnessStatus.fresh,
    );
    final existing = (await repository.getAllOnce()).single;

    await repository.addFromShopping([
      PantryRestock(
        item: ShoppingItem(
          id: 'shopping-rice',
          name: ' rice ',
          quantity: '500 g',
        ),
        zone: 'Pantry',
        expiresAt: DateTime(2026, 12, 30),
      ),
    ]);

    final restocked = (await repository.getAllOnce()).single;
    expect(restocked.id, existing.id);
    expect(restocked.quantity, '1.5 kg');
    expect(restocked.batches, hasLength(2));
  });

  test('deducts quantities FIFO and reports depleted items', () async {
    final repository = LocalGuestPantryRepository();
    addTearDown(repository.dispose);
    await repository.add(
      name: 'Milk',
      quantity: '2 L',
      zone: 'Fridge',
      expiryLabel: 'Expires on 30/12/2026',
      status: FreshnessStatus.fresh,
    );
    final item = (await repository.getAllOnce()).single;

    final depleted = await repository.deductFromPantry([
      PantryDeduction(
        itemId: item.id,
        ingredientName: 'Milk',
        amount: 2,
        unit: 'L',
      ),
    ]);

    expect(depleted, {item.id});
    expect(await repository.getAllOnce(), isEmpty);
  });

  test('rejects an update or deduction for a missing item', () async {
    final repository = LocalGuestPantryRepository();
    addTearDown(repository.dispose);
    final item = PantryItem(
      id: 'missing',
      name: 'Missing',
      quantity: '1 pcs',
      zone: 'Pantry',
      expiryLabel: 'No expiry date',
      status: FreshnessStatus.fresh,
    );

    await expectLater(repository.update(item), throwsStateError);
    await expectLater(
      repository.deductFromPantry([
        PantryDeduction(
          itemId: item.id,
          ingredientName: 'Missing',
          amount: 1,
          unit: 'pcs',
        ),
      ]),
      throwsStateError,
    );
  });

  test('clearAll removes persisted guest data', () async {
    final repository = LocalGuestPantryRepository();
    addTearDown(repository.dispose);
    await repository.add(
      name: 'Bread',
      quantity: '1 pcs',
      zone: 'Pantry',
      expiryLabel: 'No expiry date',
      status: FreshnessStatus.fresh,
    );

    await repository.clearAll();

    expect(await repository.getAllOnce(), isEmpty);
  });
}
