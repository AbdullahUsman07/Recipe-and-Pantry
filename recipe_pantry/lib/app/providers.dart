import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/expiry_notification_service.dart';
import '../data/local/app_database.dart';
import '../data/repositories/drift_barcode_repository.dart';
import '../data/repositories/drift_favorites_repository.dart';
import '../data/repositories/drift_my_recipes_repository.dart';
import '../data/repositories/drift_shopping_repository.dart';
import '../data/repositories/firebase_auth_repository.dart';
import '../data/repositories/firestore_pantry_repository.dart';
import '../data/repositories/local_guest_pantry_repository.dart';
import '../data/repositories/themealdb_recipes_repository.dart';
import '../domain/entities.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/repositories/barcode_repository.dart';
import '../domain/repositories/favorites_repository.dart';
import '../domain/repositories/my_recipes_repository.dart';
import '../domain/repositories/pantry_repository.dart';
import '../domain/repositories/recipes_repository.dart';
import '../domain/repositories/shopping_repository.dart';
import '../domain/usecases/pantry_batch_utils.dart';

// ---- Path A: Drift Database & Repositories (Favourites + Shopping List) ----
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

const offlineGuestModePreferenceKey = 'offlineGuestMode';

final offlineGuestInitialValueProvider = Provider<bool>((ref) => false);

class OfflineGuestModeNotifier extends Notifier<bool> {
  @override
  bool build() => ref.watch(offlineGuestInitialValueProvider);

  Future<void> enable() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setBool(
      offlineGuestModePreferenceKey,
      true,
    );
    if (!saved) throw StateError('Could not save offline guest mode.');
    state = true;
  }

  Future<void> disable() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setBool(
      offlineGuestModePreferenceKey,
      false,
    );
    if (!saved) throw StateError('Could not clear offline guest mode.');
    state = false;
  }
}

final offlineGuestModeProvider =
    NotifierProvider<OfflineGuestModeNotifier, bool>(
      OfflineGuestModeNotifier.new,
    );

final barcodeRepositoryProvider = Provider<BarcodeRepository>((ref) {
  final client = http.Client();
  final repository = DriftBarcodeRepository(
    ref.watch(databaseProvider),
    client,
  );
  ref.onDispose(repository.close);
  return repository;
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

final myRecipesRepositoryProvider = Provider<MyRecipesRepository>(
  (ref) => DriftMyRecipesRepository(ref.watch(databaseProvider)),
);

final myRecipeEntriesProvider = StreamProvider<List<MyRecipeEntry>>(
  (ref) => ref.watch(myRecipesRepositoryProvider).watchAll(),
);

final myRecipeIdsProvider = Provider<Set<String>>((ref) {
  final entries = ref.watch(myRecipeEntriesProvider).value ?? const [];
  return entries
      .where((entry) => entry.isFavorite || entry.isPrepared)
      .map((entry) => entry.recipe.id)
      .toSet();
});

// ---- Path B: Firebase Auth & Firestore (Users + Cloud Pantry) ----
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthRepository(FirebaseAuth.instance),
);

final authStateProvider = StreamProvider<AppUser?>(
  (ref) => ref.watch(authRepositoryProvider).watchAuthState(),
);

final deviceConnectivityProvider = StreamProvider<bool>((ref) async* {
  final connection = InternetConnection.createInstance(
    triggerStream: Connectivity().onConnectivityChanged,
  );
  ref.onDispose(() => unawaited(connection.dispose()));
  yield await connection.hasInternetAccess;
  yield* connection.onStatusChange.map(
    (status) => status == InternetStatus.connected,
  );
});

final cloudPantryRepositoryProvider = Provider<PantryRepository>(
  (ref) => FirestorePantryRepository(
    FirebaseFirestore.instance,
    FirebaseAuth.instance,
  ),
);

final localGuestPantryRepositoryProvider = Provider<LocalGuestPantryRepository>(
  (ref) {
    final repository = LocalGuestPantryRepository();
    ref.onDispose(repository.dispose);
    return repository;
  },
);

final pantryRepositoryProvider = Provider<PantryRepository>((ref) {
  if (ref.watch(offlineGuestModeProvider)) {
    return ref.watch(localGuestPantryRepositoryProvider);
  }
  return ref.watch(cloudPantryRepositoryProvider);
});

final pantryStreamProvider = StreamProvider<List<PantryItem>>((ref) {
  if (ref.watch(offlineGuestModeProvider)) {
    return ref.watch(localGuestPantryRepositoryProvider).watchAll();
  }
  final uid =
      ref.watch(authStateProvider.select((a) => a.value?.uid)) ??
      FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) {
    return Stream.value(const <PantryItem>[]);
  }
  return ref.watch(pantryRepositoryProvider).watchAll();
});

// Combines Firestore pantry items with Drift favorite IDs into one AsyncValue
final pantryProvider = Provider<AsyncValue<List<PantryItem>>>((ref) {
  final now = DateTime.now();
  final midnight = DateTime(now.year, now.month, now.day + 1);
  final freshnessTimer = Timer(midnight.difference(now), ref.invalidateSelf);
  ref.onDispose(freshnessTimer.cancel);

  final pantryAsync = ref.watch(pantryStreamProvider);
  final favIds = ref.watch(favoriteIdsProvider).value ?? const <String>{};

  return pantryAsync.whenData(
    (items) => items
        .map(
          (item) => item.copyWith(
            isFavorite: favIds.contains(item.id),
            status: freshnessStatusForItem(item),
          ),
        )
        .toList(),
  );
});

final pantrySyncStateProvider = StreamProvider<PantrySyncState>((ref) {
  if (ref.watch(offlineGuestModeProvider)) {
    return Stream.value(PantrySyncState.offline);
  }
  final uid =
      ref.watch(authStateProvider.select((a) => a.value?.uid)) ??
      FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) {
    return Stream.value(PantrySyncState.offline);
  }
  return ref.watch(pantryRepositoryProvider).watchSyncState();
});

// ---- Local Settings ----
class SettingsNotifier extends AsyncNotifier<AppSettings> {
  late SharedPreferences _preferences;

  @override
  Future<AppSettings> build() async {
    _preferences = await SharedPreferences.getInstance();
    final savedLeadDays = _preferences.getStringList('expiryAlertLeadDays');
    final leadDays =
        savedLeadDays
            ?.map(int.tryParse)
            .whereType<int>()
            .where((days) => days >= 0 && days <= 365)
            .toSet()
            .toList()
          ?..sort((a, b) => b.compareTo(a));
    final alertTime = _preferences.getString('expiryAlertTime') ?? '09:00';
    final timeParts = alertTime.split(':');
    final hour = timeParts.length == 2 ? int.tryParse(timeParts[0]) : null;
    final minute = timeParts.length == 2 ? int.tryParse(timeParts[1]) : null;
    final validTime =
        timeParts.length == 2 &&
        hour != null &&
        minute != null &&
        hour >= 0 &&
        hour <= 23 &&
        minute >= 0 &&
        minute <= 59;

    return AppSettings(
      expiryAlertsEnabled: _preferences.getBool('expiryAlertsEnabled') ?? true,
      alertTime: validTime ? alertTime : '09:00',
      expiryLeadDays: savedLeadDays == null ? const [3, 1] : leadDays ?? [],
      lastSynced: 'Live (Firestore)',
    );
  }

  Future<void> toggleExpiryAlerts(bool enabled) async {
    await _preferences.setBool('expiryAlertsEnabled', enabled);
    state = AsyncData(
      state.requireValue.copyWith(expiryAlertsEnabled: enabled),
    );
  }

  Future<void> setAlertTime(String time) async {
    await _preferences.setString('expiryAlertTime', time);
    state = AsyncData(state.requireValue.copyWith(alertTime: time));
  }

  Future<void> setExpiryLeadDays(List<int> days) async {
    final sortedDays = days.toSet().toList()..sort((a, b) => b.compareTo(a));
    await _preferences.setStringList(
      'expiryAlertLeadDays',
      sortedDays.map((day) => day.toString()).toList(),
    );
    state = AsyncData(state.requireValue.copyWith(expiryLeadDays: sortedDays));
  }

  void syncNow() {
    state = AsyncData(state.requireValue.copyWith(lastSynced: 'Just now'));
  }
}

final settingsProvider = AsyncNotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

final expiryNotificationServiceProvider = Provider<ExpiryNotificationService>((
  ref,
) {
  return ExpiryNotificationService();
});

final expiryNotificationSyncProvider = Provider<void>((ref) {
  final service = ref.watch(expiryNotificationServiceProvider);
  final pantry = ref.watch(pantryStreamProvider);
  final settings = ref.watch(settingsProvider);
  final items = pantry.value;
  final appSettings = settings.value;
  if (items == null || appSettings == null) return;

  unawaited(
    service.reconcile(items, appSettings).catchError((
      Object error,
      StackTrace stackTrace,
    ) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'expiry notification scheduling',
        ),
      );
    }),
  );
});

// ----  TheMealDB REST API (Recipes Matched to Pantry) ----
final recipesRepositoryProvider = Provider<RecipesRepository>(
  (ref) => TheMealDbRecipesRepository(),
);

class RecipeQuery {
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
  final hiddenIds = ref.watch(myRecipeIdsProvider);
  final recipes = await ref
      .watch(recipesRepositoryProvider)
      .getRecipesForPantry(pantryItems);
  return recipes.where((recipe) => !hiddenIds.contains(recipe.id)).toList();
});

final filteredRecipesProvider =
    FutureProvider.family<List<RecipeItem>, RecipeQuery>((ref, query) async {
      final pantryItems =
          ref.watch(pantryProvider).value ?? const <PantryItem>[];
      final hiddenIds = ref.watch(myRecipeIdsProvider);
      final repo = ref.watch(recipesRepositoryProvider);

      if (query.search.trim().isNotEmpty) {
        final results = await repo.searchRecipes(query.search, pantryItems);
        return results.where((recipe) {
          final matchesCategory =
              query.category == 'Pantry' ||
              recipe.category.toLowerCase() == query.category.toLowerCase();
          return matchesCategory && !hiddenIds.contains(recipe.id);
        }).toList();
      }

      final results = await repo.getRecipesByCategory(
        query.category,
        pantryItems,
      );
      return results.where((recipe) => !hiddenIds.contains(recipe.id)).toList();
    });

final recipeDetailProvider = FutureProvider.family<RecipeItem?, String>((
  ref,
  recipeId,
) async {
  final pantryItems = ref.watch(pantryProvider).value ?? const <PantryItem>[];
  final savedEntries = ref.watch(myRecipeEntriesProvider).value ?? const [];
  RecipeItem? savedRecipe;
  for (final entry in savedEntries) {
    if (entry.recipe.id == recipeId) {
      savedRecipe = entry.recipe;
      break;
    }
  }
  try {
    return await ref
            .watch(recipesRepositoryProvider)
            .getRecipeById(recipeId, pantryItems) ??
        savedRecipe;
  } on RecipeApiException {
    if (savedRecipe != null) return savedRecipe;
    rethrow;
  }
});
