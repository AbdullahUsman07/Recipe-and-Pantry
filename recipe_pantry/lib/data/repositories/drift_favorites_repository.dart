import '../local/app_database.dart';
import '../../domain/entities.dart';
import '../../domain/repositories/favorites_repository.dart';

class DriftFavoritesRepository implements FavoritesRepository {
  final AppDatabase _db;

  DriftFavoritesRepository(this._db);

  @override
  Stream<Set<String>> watchFavoriteIds() => _db
      .select(_db.favoriteRows)
      .watch()
      .map((rows) => rows.map((r) => r.itemId).toSet());

  @override
  Future<void> toggleFavorite(PantryItem item) async {
    if (item.isFavorite) {
      await removeFavorite(item.id);
    } else {
      await _db
          .into(_db.favoriteRows)
          .insertOnConflictUpdate(
            FavoriteRowsCompanion.insert(
              itemId: item.id,
              name: item.name,
              zone: item.zone,
            ),
          );
    }
  }

  @override
  Future<void> removeFavorite(String itemId) => (_db.delete(
    _db.favoriteRows,
  )..where((t) => t.itemId.equals(itemId))).go();
}
