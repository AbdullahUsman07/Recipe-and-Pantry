
import '../sample_data.dart';

abstract class FavoritesRepository {
  Stream<Set<String>> watchFavoriteIds();
  Future<void> toggleFavorite(PantryItem item);
  Future<void> removeFavorite(String itemId);
}