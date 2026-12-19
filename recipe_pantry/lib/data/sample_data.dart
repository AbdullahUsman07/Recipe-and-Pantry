enum FreshnessStatus { expired, expiringSoon, fresh, noExpiry }

class PantryBatch {
  final String quantity;
  final DateTime? expiresAt;

  const PantryBatch({required this.quantity, this.expiresAt});

  Map<String, dynamic> toMap() => {
        'quantity': quantity,
        'expiresAt': expiresAt?.toIso8601String(),
      };

  factory PantryBatch.fromMap(Map<String, dynamic> map) {
    final expiresAt = map['expiresAt'];
    return PantryBatch(
      quantity: map['quantity'] as String? ?? '',
      expiresAt: expiresAt is String ? DateTime.tryParse(expiresAt) : null,
    );
  }
}

class PantryItem{
  final String id;
  final String name;
  final String quantity;
  final String zone; // Fridge, Freezer, Pantry, Spices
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

class RecipeItem{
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

class MyRecipeEntry{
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

class ShoppingItem{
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

const List<PantryItem> samplePantryItems = [
  PantryItem(
    id: '1',
    name: 'Yoghurt',
    quantity: '400 g',
    zone: 'Fridge',
    expiryLabel: 'Expired 1 day ago',
    status: FreshnessStatus.expired,
  ),
  PantryItem(
    id: '2',
    name: 'Milk',
    quantity: '1 L',
    zone: 'Fridge',
    expiryLabel: 'Expires in 1 day',
    status: FreshnessStatus.expiringSoon,
  ),
  PantryItem(
    id: '3',
    name: 'Chicken breast',
    quantity: '500 g',
    zone: 'Fridge',
    expiryLabel: 'Expires in 2 days',
    status: FreshnessStatus.expiringSoon,
  ),
  PantryItem(
    id: '4',
    name: 'Butter',
    quantity: '2 pcs',
    zone: 'Fridge',
    expiryLabel: 'Expires in 12 days',
    status: FreshnessStatus.fresh,
  ),
  PantryItem(
    id: '5',
    name: 'Basmati rice',
    quantity: '5 kg',
    zone: 'Pantry',
    expiryLabel: 'No expiry date',
    status: FreshnessStatus.noExpiry,
  ),
  PantryItem(
    id: '6',
    name: 'Chickpeas',
    quantity: '2 pcs',
    zone: 'Pantry',
    expiryLabel: 'Expires in 240 days',
    status: FreshnessStatus.fresh,
  ),
];

const List<RecipeItem> sampleRecipes = [
  RecipeItem(
    id: 'r1',
    title: 'Chicken Alfredo Primavera',
    category: 'Chicken',
    area: 'Italian',
    matchPercent: 78,
    totalIngredients: 9,
    availableCount: 7,
    usesSummary: 'Uses: chicken breast, milk, butter',
    inPantryIngredients: [
      'Chicken breast',
      'Milk',
      'Butter',
      'Garlic',
      'Olive oil',
      'Salt',
      'Black pepper',
    ],
    missingIngredients: [
      ('Fettuccine', '400 g'),
      ('Parmesan', '1 cup'),
    ],
    instructions:
        '1. Season diced chicken breast with salt and black pepper, then sear in olive oil until golden.\n\n'
        '2. Boil fettuccine in salted water until al dente.\n\n'
        '3. Melt butter with minced garlic, pour in milk, and simmer gently until thickened.\n\n'
        '4. Toss pasta and chicken in the sauce, top with grated parmesan, and serve warm.',
  ),
  RecipeItem(
    id: 'r2',
    title: 'Milk Pudding',
    category: 'Dessert',
    area: 'International',
    matchPercent: 90,
    totalIngredients: 10,
    availableCount: 9,
    usesSummary: 'Uses: milk, sugar, rice',
    inPantryIngredients: [
      'Milk',
      'Basmati rice',
      'Sugar',
      'Butter',
      'Cardamom',
      'Salt',
      'Water',
      'Vanilla',
      'Raisins',
    ],
    missingIngredients: [
      ('Pistachios', '30 g'),
    ],
    instructions:
        '1. Rinse basmati rice and simmer with milk over low heat, stirring frequently.\n\n'
        '2. Add sugar and crushed cardamom once the grains soften.\n\n'
        '3. Chill for 2 hours and garnish with chopped pistachios.',
  ),
  RecipeItem(
    id: 'r3',
    title: 'Rogan Josh',
    category: 'Beef',
    area: 'Kashmiri',
    matchPercent: 62,
    totalIngredients: 13,
    availableCount: 8,
    usesSummary: 'Uses: yoghurt, rice, spices',
    inPantryIngredients: [
      'Yoghurt',
      'Basmati rice',
      'Garlic',
      'Olive oil',
      'Salt',
      'Black pepper',
      'Turmeric',
      'Cumin',
    ],
    missingIngredients: [
      ('Lamb shoulder', '600 g'),
      ('Kashmiri chilli', '2 tbsp'),
      ('Fennel powder', '1 tsp'),
      ('Ginger paste', '1 tbsp'),
      ('Garam masala', '1 tsp'),
    ],
    instructions:
        '1. Sear meat in oil with whole spices until browned.\n\n'
        '2. Whisk yoghurt with Kashmiri chilli and fennel powder, then stir into the pot.\n\n'
        '3. Simmer covered until tender and serve over steamed basmati rice.',
  ),
];

const List<ShoppingItem> sampleShoppingItems = [
  ShoppingItem(id: 's1',name: 'Fettuccine', quantity: '400 g', fromRecipe: true, checked: false),
  ShoppingItem(id: 's2',name: 'Parmesan', quantity: '1 cup', fromRecipe: true, checked: false),
  ShoppingItem(id: 's3',name: 'Eggs', quantity: '12 pcs', fromRecipe: false, checked: false),
  ShoppingItem(id: 's4',name: 'Tomatoes', quantity: '1 kg', fromRecipe: false, checked: false),
  ShoppingItem(id:'s5',name: 'Milk', quantity: '2 L', fromRecipe: false, checked: true),
  ShoppingItem(id:'s6',name: 'Butter', quantity: '2 pcs', fromRecipe: false, checked: true),
  ShoppingItem(id:'s7',name: 'Yoghurt', quantity: '400 g', fromRecipe: false, checked: true),
];

const List<String> sampleIngredientSuggestions = [
  'Chicken',
  'Chicken Breast',
  'Chicken Stock',
  'Milk',
  'Yoghurt',
  'Butter',
  'Basmati rice',
  'Chickpeas',
  'Fettuccine',
  'Parmesan',
];
