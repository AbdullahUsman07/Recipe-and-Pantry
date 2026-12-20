import 'package:drift/drift.dart';
import '../local/app_database.dart';
import '../../domain/entities.dart';
import '../../domain/repositories/shopping_repository.dart';

class DriftShoppingRepository implements ShoppingRepository {
  final AppDatabase _db;

  DriftShoppingRepository(this._db);

  @override
  Stream<List<ShoppingItem>> watchAll() =>
      (_db.select(
        _db.shoppingItemRows,
      )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).watch().map(
        (rows) => rows
            .map(
              (r) => ShoppingItem(
                id: r.id,
                name: r.name,
                quantity: r.quantity,
                fromRecipe: r.fromRecipe,
                checked: r.checked,
              ),
            )
            .toList(),
      );

  @override
  Future<void> add(
    String name, {
    String quantity = '1 pc',
    bool fromRecipe = false,
  }) async {
    final id = 's_${DateTime.now().microsecondsSinceEpoch}';
    await _db
        .into(_db.shoppingItemRows)
        .insert(
          ShoppingItemRowsCompanion.insert(
            id: id,
            name: name,
            quantity: Value(quantity),
            fromRecipe: Value(fromRecipe),
          ),
        );
  }

  @override
  Future<void> addMissingIngredients(
    List<(String name, String qty)> missing,
  ) async {
    final existingRows = await _db.select(_db.shoppingItemRows).get();
    final existingNames = existingRows
        .map((e) => e.name.toLowerCase().trim())
        .toSet();

    int offset = 0;
    for (final (name, qty) in missing) {
      if (!existingNames.contains(name.toLowerCase().trim())) {
        final id = 's_${DateTime.now().microsecondsSinceEpoch}_${offset++}';
        await _db
            .into(_db.shoppingItemRows)
            .insert(
              ShoppingItemRowsCompanion.insert(
                id: id,
                name: name,
                quantity: Value(qty),
                fromRecipe: const Value(true),
              ),
            );
      }
    }
  }

  @override
  Future<void> update(ShoppingItem item) =>
      (_db.update(
        _db.shoppingItemRows,
      )..where((t) => t.id.equals(item.id))).write(
        ShoppingItemRowsCompanion(
          name: Value(item.name),
          quantity: Value(item.quantity),
        ),
      );

  @override
  Future<void> toggle(ShoppingItem item) =>
      (_db.update(_db.shoppingItemRows)..where((t) => t.id.equals(item.id)))
          .write(ShoppingItemRowsCompanion(checked: Value(!item.checked)));

  @override
  Future<void> remove(String id) =>
      (_db.delete(_db.shoppingItemRows)..where((t) => t.id.equals(id))).go();

  @override
  Future<void> restore(ShoppingItem item) => _db
      .into(_db.shoppingItemRows)
      .insertOnConflictUpdate(
        ShoppingItemRowsCompanion.insert(
          id: item.id,
          name: item.name,
          quantity: Value(item.quantity),
          fromRecipe: Value(item.fromRecipe),
          checked: Value(item.checked),
        ),
      );

  @override
  Future<void> removeChecked() => (_db.delete(
    _db.shoppingItemRows,
  )..where((t) => t.checked.equals(true))).go();
}
