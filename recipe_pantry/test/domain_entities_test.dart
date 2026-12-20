import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_pantry/domain/entities.dart';

void main() {
  test('copyWith preserves and replaces pantry item values', () {
    const original = PantryItem(
      id: 'milk',
      name: 'Milk',
      quantity: '1 L',
      zone: 'Fridge',
      expiryLabel: 'No expiry date',
      status: FreshnessStatus.fresh,
    );

    expect(original.copyWith().name, 'Milk');
    final changed = original.copyWith(
      id: 'oat',
      name: 'Oat Milk',
      quantity: '750 ml',
      zone: 'Pantry',
      expiryLabel: 'Expires on 22/12/2026',
      status: FreshnessStatus.expiringSoon,
      isFavorite: true,
      batches: const [PantryBatch(quantity: '750 ml')],
    );
    expect(changed.id, 'oat');
    expect(changed.name, 'Oat Milk');
    expect(changed.quantity, '750 ml');
    expect(changed.zone, 'Pantry');
    expect(changed.status, FreshnessStatus.expiringSoon);
    expect(changed.isFavorite, isTrue);
    expect(changed.batches, isNotEmpty);
  });

  test('copyWith preserves and replaces shopping and settings values', () {
    const shopping = ShoppingItem(id: 'rice', name: 'Rice', quantity: '1 kg');
    final changedShopping = shopping.copyWith(
      name: 'Brown Rice',
      quantity: '500 g',
      fromRecipe: true,
      checked: true,
    );
    expect(changedShopping.name, 'Brown Rice');
    expect(changedShopping.quantity, '500 g');
    expect(changedShopping.fromRecipe, isTrue);
    expect(changedShopping.checked, isTrue);
    expect(shopping.copyWith().name, 'Rice');

    const settings = AppSettings(
      expiryAlertsEnabled: true,
      alertTime: '09:00',
      expiryLeadDays: [3, 1],
      lastSynced: 'today',
    );
    final changedSettings = settings.copyWith(
      expiryAlertsEnabled: false,
      alertTime: '18:30',
      expiryLeadDays: const [7],
      lastSynced: 'now',
    );
    expect(changedSettings.expiryAlertsEnabled, isFalse);
    expect(changedSettings.alertTime, '18:30');
    expect(changedSettings.expiryLeadDays, [7]);
    expect(changedSettings.lastSynced, 'now');
  });

  test('recipe, restock, and deduction entities retain values', () {
    const recipe = RecipeItem(
      id: 'recipe',
      title: 'Soup',
      category: 'Soup',
      area: 'British',
      matchPercent: 75,
      totalIngredients: 3,
      availableCount: 2,
      usesSummary: 'Uses pantry items',
      inPantryIngredients: ['Milk'],
      missingIngredients: [('Salt', '1 tsp')],
      ingredients: [('Milk', '250 ml')],
      instructions: 'Cook',
    );
    expect(recipe.title, 'Soup');
    expect(recipe.inPantryIngredients, ['Milk']);
    expect(recipe.missingIngredients, [('Salt', '1 tsp')]);

    const restock = PantryRestock(
      item: ShoppingItem(id: 'milk', name: 'Milk', quantity: '1 L'),
      zone: 'Fridge',
      expiresAt: null,
    );
    expect(restock.item.name, 'Milk');
    expect(restock.zone, 'Fridge');

    const deduction = PantryDeduction(
      itemId: 'milk',
      ingredientName: 'Milk',
      amount: 0.5,
      unit: 'L',
    );
    expect(deduction.amount, 0.5);
  });
}
