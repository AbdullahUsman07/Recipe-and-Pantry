import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'local/app_database.dart';
import 'repositories/auth_repository.dart';
import 'repositories/drift_favorites_repository.dart';
import 'repositories/drift_shopping_repository.dart';
import 'repositories/favorites_repository.dart';
import 'repositories/firebase_auth_repository.dart';
import 'repositories/firestore_pantry_repository.dart';
import 'repositories/pantry_repository.dart';
import 'repositories/shopping_repository.dart';
import 'sample_data.dart';
import 'repositories/recipes_repository.dart';
import 'repositories/themealdb_recipes_repository.dart';

// ---- Path A: Drift Database & Repositories (Favourites + Shopping List) ----
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final favoritesRepositoryProvider = Provider<FavoritesRepository>(
  (ref) => DriftFavoritesRepository(ref.watch(databaseProvider)),
);

final favoriteIdsProvider = StreamProvider<Set<String>>(
  (ref) => ref.watch(favoritesRepositoryProvider).watchFavoriteIds(),
);

final shoppingRepositoryProvider = Provider<ShoppingRepository>(
  (ref) => DriftShoppingRepository(ref.watch(databaseProvider)),
);

final shoppingListProvider = StreamProvider<List<ShoppingItem>>(
  (ref) => ref.watch(shoppingRepositoryProvider).watchAll(),
);

// ---- Path B: Firebase Auth & Firestore (Users + Cloud Pantry) ----
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthRepository(FirebaseAuth.instance),
);

final authStateProvider = StreamProvider<AppUser?>(
  (ref) => ref.watch(authRepositoryProvider).watchAuthState(),
);

final pantryRepositoryProvider = Provider<PantryRepository>(
  (ref) => FirestorePantryRepository(
    FirebaseFirestore.instance,
    FirebaseAuth.instance,
  ),
);

final pantryStreamProvider = StreamProvider<List<PantryItem>>((ref) {
  final authAsync = ref.watch(authStateProvider);
  final uid = authAsync.value?.uid ?? FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) {
    return Stream.value(const <PantryItem>[]);
  }
  return ref.watch(pantryRepositoryProvider).watchAll();
});

// Combines Firestore pantry items with Drift favorite IDs into one AsyncValue
final pantryProvider = Provider<AsyncValue<List<PantryItem>>>((ref) {
  final pantryAsync = ref.watch(pantryStreamProvider);
  final favIds = ref.watch(favoriteIdsProvider).value ?? const <String>{};

  return pantryAsync.whenData(
    (items) => items
        .map((item) => item.copyWith(isFavorite: favIds.contains(item.id)))
        .toList(),
  );
});

final pantrySyncStateProvider = StreamProvider<PantrySyncState>((ref) {
  final authAsync = ref.watch(authStateProvider);
  final uid = authAsync.value?.uid ?? FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) {
    return Stream.value(PantrySyncState.offline);
  }
  return ref.watch(pantryRepositoryProvider).watchSyncState();
});

// ---- Settings & Recipes (Recipes move to TheMealDB REST API in Step 3) ----
class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => const AppSettings(
        expiryAlertsEnabled: true,
        alertTime: '09:00',
        lastSynced: 'Live (Firestore)',
      );

  void toggleExpiryAlerts(bool enabled) {
    state = state.copyWith(expiryAlertsEnabled: enabled);
  }

  void syncNow() {
    state = state.copyWith(lastSynced: 'Just now');
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

// ----  TheMealDB REST API (Recipes Matched to Pantry) ----
final recipesRepositoryProvider = Provider<RecipesRepository>(
  (ref) => TheMealDbRecipesRepository(),
);

class RecipeQuery{
  final String search;
  final String category;

  const RecipeQuery({required this.search, required this.category});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecipeQuery &&
          search == other.search &&
          category == other.category;

  @override
  int get hashCode => Object.hash(search, category);
}

final cookNowRecipesProvider = FutureProvider<List<RecipeItem>>((ref) async {
  final pantryItems = ref.watch(pantryProvider).value ?? const <PantryItem>[];
  return ref.watch(recipesRepositoryProvider).getRecipesForPantry(pantryItems);
});

final filteredRecipesProvider =
    FutureProvider.family<List<RecipeItem>, RecipeQuery>((ref, query) async {
  final pantryItems = ref.watch(pantryProvider).value ?? const <PantryItem>[];
  final repo = ref.watch(recipesRepositoryProvider);

  if (query.search.trim().isNotEmpty) {
    final results = await repo.searchRecipes(query.search, pantryItems);
    if (query.category == 'Pantry') return results;
    return results
        .where((r) => r.category.toLowerCase() == query.category.toLowerCase())
        .toList();
  }

  return repo.getRecipesByCategory(query.category, pantryItems);
});

final recipeDetailProvider =
    FutureProvider.family<RecipeItem?, String>((ref, recipeId) async {
  final pantryItems = ref.watch(pantryProvider).value ?? const <PantryItem>[];
  return ref
      .watch(recipesRepositoryProvider)
      .getRecipeById(recipeId, pantryItems);
});