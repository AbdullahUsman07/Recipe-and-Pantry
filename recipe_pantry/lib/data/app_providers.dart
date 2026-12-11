import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:recipe_pantry/data/local/app_database.dart';
import 'sample_data.dart';
import 'repositories/drift_favorites_repository.dart';
import 'repositories/drift_shopping_repository.dart';
import 'repositories/favorites_repository.dart';
import 'repositories/shopping_repository.dart';


// ---- Drift Database and Repositories
final databaseProvider = Provider<AppDatabase>((ref){
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final favoritesRepositoryProvider = Provider<FavoritesRepository>(
  (ref) => DriftFavoritesRepository(ref.watch(databaseProvider))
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

class PantryNotifier extends Notifier<List<PantryItem>>{
  int _nextId =7;

  @override
  List<PantryItem> build() {
    ref.listen<AsyncValue<Set<String>>>(favoriteIdsProvider, (_, next) {
      final favIds = next.value;
      if (favIds == null) return;
      state = [
        for (final item in state)
          item.copyWith(isFavorite: favIds.contains(item.id)),
      ];
    });

    final initialFavs = ref.read(favoriteIdsProvider).value ?? const <String>{};
    return samplePantryItems
        .map((item) => item.copyWith(isFavorite: initialFavs.contains(item.id)))
        .toList();
  }

  void add({
    required String name,
    required String quantity,
    required String zone,
    required String expiryLabel,
    required FreshnessStatus status,
  }) {
    state = [
      PantryItem(
        id: '${_nextId++}',
        name: name,
        quantity: quantity,
        zone: zone,
        expiryLabel: expiryLabel,
        status: status,
      ),
      ...state,
    ];
  }

  void update(PantryItem updated) {
    state = [
      for (final item in state)
        if (item.id == updated.id) updated else item,
    ];
  }

  void remove(String id) {
    state = state.where((item) => item.id != id).toList();
  }

  void toggleFavorite(String id) {
    state = [
      for (final item in state)
        if (item.id == id) item.copyWith(isFavorite: !item.isFavorite) else item,
    ];
  }

  void restoreAt(int index, PantryItem item) {
    final copy = List<PantryItem>.of(state);
    final safeIndex = index.clamp(0, copy.length);
    copy.insert(safeIndex, item);
    state = copy;
  }

  void addFromShopping(List<ShoppingItem> boughtItems) {
    final added = boughtItems
        .map(
          (s) => PantryItem(
            id: '${_nextId++}',
            name: s.name,
            quantity: s.quantity,
            zone: 'Pantry',
            expiryLabel: 'Expires in 7 days',
            status: FreshnessStatus.fresh,
          ),
        )
        .toList();
    state = [...added, ...state];
  }
}

final pantryProvider = NotifierProvider<PantryNotifier, List<PantryItem>>(
  PantryNotifier.new,
);

class ShoppingListNotifier extends Notifier<List<ShoppingItem>>{
  int _nextId = 8;

  @override
  List<ShoppingItem> build() => List.of(sampleShoppingItems);

  void add(String name, {String quantity = '1 pc', bool fromRecipe = false}) {
    state = [
      ShoppingItem(
        id: 's${_nextId++}',
        name: name,
        quantity: quantity,
        fromRecipe: fromRecipe,
      ),
      ...state,
    ];
  }

  void addMissingIngredients(List<(String name, String qty)> missing) {
    final existingNames = state.map((e) => e.name.toLowerCase().trim()).toSet();
    final toInsert = <ShoppingItem>[];
    for (final (name, qty) in missing) {
      if (!existingNames.contains(name.toLowerCase().trim())) {
        toInsert.add(
          ShoppingItem(
            id: 's${_nextId++}',
            name: name,
            quantity: qty,
            fromRecipe: true,
          ),
        );
      }
    }
    state = [...toInsert, ...state];
  }

  void toggle(String id) {
    state = [
      for (final item in state)
        if (item.id == id) item.copyWith(checked: !item.checked) else item,
    ];
  }

  void removeChecked() {
    state = state.where((item) => !item.checked).toList();
  }
}

class SettingsNotifier extends Notifier<AppSettings>{
  @override
  AppSettings build() => const AppSettings(
        expiryAlertsEnabled: true,
        alertTime: '09:00',
        lastSynced: '2 minutes ago',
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

final recipesProvider = Provider<List<RecipeItem>>((ref) => sampleRecipes);