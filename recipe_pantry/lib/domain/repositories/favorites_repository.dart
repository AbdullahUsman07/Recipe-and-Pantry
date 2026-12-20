import '../entities.dart';

abstract class FavoritesRepository {
  Stream<Set<String>> watchFavoriteIds();
  Future<void> toggleFavorite(PantryItem item);
  Future<void> removeFavorite(String itemId);
}
