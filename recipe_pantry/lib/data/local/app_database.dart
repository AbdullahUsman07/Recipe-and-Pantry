import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import '../sample_data.dart';

part 'app_database.g.dart';

@DataClassName('FavoriteRow')
class FavoriteRows extends Table {
  TextColumn get itemId => text()();
  TextColumn get name => text()();
  TextColumn get zone => text()();
  DateTimeColumn get savedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {itemId};
}

@DataClassName('ShoppingItemRow')
class ShoppingItemRows extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get quantity => text().withDefault(const Constant('1 pc'))();
  BoolColumn get fromRecipe => boolean().withDefault(const Constant(false))();
  BoolColumn get checked => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [FavoriteRows, ShoppingItemRows])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          for (final item in sampleShoppingItems) {
            await into(shoppingItemRows).insert(
              ShoppingItemRowsCompanion.insert(
                id: item.id,
                name: item.name,
                quantity: Value(item.quantity),
                fromRecipe: Value(item.fromRecipe),
                checked: Value(item.checked),
              ),
            );
          }
        },
      );
}

QueryExecutor _openConnection() => driftDatabase(
      name: 'recipe_pantry_db',
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    );
    