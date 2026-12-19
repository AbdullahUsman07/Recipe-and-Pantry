import '../sample_data.dart';
import '../recipe_deduction.dart';

enum PantrySyncState { synced, pending, offline }

abstract class PantryRepository {
  Stream<List<PantryItem>> watchAll();
  Stream<PantrySyncState> watchSyncState();
  Future<void> syncNow();

  Future<void> add({
    required String name,
    required String quantity,
    required String zone,
    required String expiryLabel,
    required FreshnessStatus status,
  });

  Future<void> update(PantryItem item);
  Future<void> remove(String id);
  Future<void> restore(PantryItem item);
  Future<void> addFromShopping(List<PantryRestock> restocks);
  Future<Set<String>> deductFromPantry(List<PantryDeduction> deductions);
  Future<List<PantryItem>> getAllOnce();
  Future<void> mergeItems(List<PantryItem> items);
}
