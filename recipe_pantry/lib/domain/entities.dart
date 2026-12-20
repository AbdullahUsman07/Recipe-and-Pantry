enum FreshnessStatus { expired, expiringSoon, fresh, noExpiry }

class PantryBatch {
  final String quantity;
  final DateTime? expiresAt;

  const PantryBatch({required this.quantity, this.expiresAt});
}

class PantryItem {
  final String id;
  final String name;
  final String quantity;
  final String zone;
  final String expiryLabel;
  final FreshnessStatus status;
  final bool isFavorite;
  final List<PantryBatch> batches;

  const PantryItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.zone,
    required this.expiryLabel,
    required this.status,
    this.isFavorite = false,
    this.batches = const [],
  });

  PantryItem copyWith({
    String? id,
    String? name,
    String? quantity,
    String? zone,
    String? expiryLabel,
    FreshnessStatus? status,
    bool? isFavorite,
    List<PantryBatch>? batches,
  }) {
    return PantryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      zone: zone ?? this.zone,
      expiryLabel: expiryLabel ?? this.expiryLabel,
      status: status ?? this.status,
      isFavorite: isFavorite ?? this.isFavorite,
      batches: batches ?? this.batches,
    );
  }
}

class RecipeItem {
  final String id;
  final String title;
  final String category;
  final String area;
  final int matchPercent;
  final int totalIngredients;
  final int availableCount;
  final String usesSummary;
  final List<String> inPantryIngredients;
  final List<(String name, String qty)> missingIngredients;
  final List<(String name, String qty)> ingredients;
  final String instructions;
  final String? imageUrl;

  const RecipeItem({
    required this.id,
    required this.title,
    required this.category,
    required this.area,
    required this.matchPercent,
    required this.totalIngredients,
    required this.availableCount,
    required this.usesSummary,
    required this.inPantryIngredients,
    required this.missingIngredients,
    this.ingredients = const [],
    required this.instructions,
    this.imageUrl,
  });
}

class MyRecipeEntry {
  final RecipeItem recipe;
  final bool isFavorite;
  final int preparedCount;
  final DateTime? lastPreparedAt;

  const MyRecipeEntry({
    required this.recipe,
    required this.isFavorite,
    required this.preparedCount,
    required this.lastPreparedAt,
  });

  bool get isPrepared => preparedCount > 0;
}

class ShoppingItem {
  final String id;
  final String name;
  final String quantity;
  final bool fromRecipe;
  final bool checked;

  const ShoppingItem({
    required this.id,
    required this.name,
    required this.quantity,
    this.fromRecipe = false,
    this.checked = false,
  });

  ShoppingItem copyWith({
    String? id,
    String? name,
    String? quantity,
    bool? fromRecipe,
    bool? checked,
  }) {
    return ShoppingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      fromRecipe: fromRecipe ?? this.fromRecipe,
      checked: checked ?? this.checked,
    );
  }
}

class PantryRestock {
  final ShoppingItem item;
  final String zone;
  final DateTime? expiresAt;

  const PantryRestock({
    required this.item,
    required this.zone,
    required this.expiresAt,
  });
}

class PantryDeduction {
  final String itemId;
  final String ingredientName;
  final double amount;
  final String unit;

  const PantryDeduction({
    required this.itemId,
    required this.ingredientName,
    required this.amount,
    required this.unit,
  });
}

class AppSettings {
  final bool expiryAlertsEnabled;
  final String alertTime;
  final List<int> expiryLeadDays;
  final String lastSynced;

  const AppSettings({
    required this.expiryAlertsEnabled,
    required this.alertTime,
    this.expiryLeadDays = const [3, 1],
    required this.lastSynced,
  });

  AppSettings copyWith({
    bool? expiryAlertsEnabled,
    String? alertTime,
    List<int>? expiryLeadDays,
    String? lastSynced,
  }) {
    return AppSettings(
      expiryAlertsEnabled: expiryAlertsEnabled ?? this.expiryAlertsEnabled,
      alertTime: alertTime ?? this.alertTime,
      expiryLeadDays: expiryLeadDays ?? this.expiryLeadDays,
      lastSynced: lastSynced ?? this.lastSynced,
    );
  }
}
