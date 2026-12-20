import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_pantry/domain/entities.dart';
import 'package:recipe_pantry/domain/usecases/recipe_deduction.dart';

PantryItem _pantryItem({
  required String id,
  required String name,
  required String quantity,
  required List<PantryBatch> batches,
}) => PantryItem(
  id: id,
  name: name,
  quantity: quantity,
  zone: 'Pantry',
  expiryLabel: 'No expiry date',
  status: FreshnessStatus.fresh,
  batches: batches,
);

void main() {
  group('buildDeductionCandidates', () {
    test('converts recipe measures to the pantry unit', () {
      final candidates = buildDeductionCandidates(
        ingredients: [('Milk', '500 ml')],
        pantryItems: [
          _pantryItem(
            id: 'milk',
            name: 'Milk',
            quantity: '2 L',
            batches: [const PantryBatch(quantity: '2 L')],
          ),
        ],
      );

      expect(candidates.single.pantryUnit, 'L');
      expect(candidates.single.suggestedAmount, 0.5);
      expect(candidates.single.availableAmount, 2);
    });

    test(
      'uses ingredient density for supported volume-to-mass conversions',
      () {
        final candidates = buildDeductionCandidates(
          ingredients: [('Sugar', '1 tbsp')],
          pantryItems: [
            _pantryItem(
              id: 'sugar',
              name: 'Sugar',
              quantity: '1 kg',
              batches: [const PantryBatch(quantity: '1 kg')],
            ),
          ],
        );

        expect(candidates.single.pantryUnit, 'kg');
        expect(candidates.single.suggestedAmount, closeTo(0.0125, 0.00001));
      },
    );

    test('parses Unicode fractions and count-unit measures', () {
      final candidates = buildDeductionCandidates(
        ingredients: [('Sugar', '½ cup'), ('Eggs', '2 eggs')],
        pantryItems: [
          _pantryItem(
            id: 'sugar',
            name: 'Sugar',
            quantity: '1 kg',
            batches: [const PantryBatch(quantity: '1 kg')],
          ),
          _pantryItem(
            id: 'eggs',
            name: 'Eggs',
            quantity: '12 pcs',
            batches: [const PantryBatch(quantity: '12 pcs')],
          ),
        ],
      );

      expect(candidates[0].suggestedAmount, closeTo(0.1, 0.00001));
      expect(candidates[1].suggestedAmount, 2);
      expect(candidates[1].pantryUnit, 'pcs');
    });

    test('leaves ambiguous measures for the user to enter or skip', () {
      final candidates = buildDeductionCandidates(
        ingredients: [('Flour', 'to taste')],
        pantryItems: [
          _pantryItem(
            id: 'flour',
            name: 'Flour',
            quantity: '500 g',
            batches: [const PantryBatch(quantity: '500 g')],
          ),
        ],
      );

      expect(candidates.single.suggestedAmount, isNull);
      expect(candidates.single.details, contains('Enter an amount'));
    });

    test('limits a short pantry item to its available quantity', () {
      final candidates = buildDeductionCandidates(
        ingredients: [('Butter', '1 kg')],
        pantryItems: [
          _pantryItem(
            id: 'butter',
            name: 'Butter',
            quantity: '500 g',
            batches: [const PantryBatch(quantity: '500 g')],
          ),
        ],
      );

      expect(candidates.single.suggestedAmount, 500);
      expect(candidates.single.details, contains('only 500 g is available'));
    });
  });

  group('deductFifoBatches', () {
    test('deducts from the earliest-expiring batch first', () {
      final result = deductFifoBatches(
        batches: [
          PantryBatch(quantity: '10 L', expiresAt: DateTime(2026, 12, 24)),
          PantryBatch(quantity: '1 L', expiresAt: DateTime(2026, 12, 20)),
        ],
        amount: 1.5,
        unit: 'L',
        ingredientName: 'Milk',
        today: DateTime(2026, 12, 19),
      );

      expect(result, hasLength(1));
      expect(result.single.quantity, '9.5 L');
      expect(result.single.expiresAt, DateTime(2026, 12, 24));
    });

    test('does not consume expired batches', () {
      final expired = PantryBatch(
        quantity: '1 L',
        expiresAt: DateTime(2026, 12, 18),
      );
      final fresh = PantryBatch(
        quantity: '2 L',
        expiresAt: DateTime(2026, 12, 24),
      );

      final result = deductFifoBatches(
        batches: [fresh, expired],
        amount: 1,
        unit: 'L',
        ingredientName: 'Milk',
        today: DateTime(2026, 12, 19),
      );

      expect(result, hasLength(2));
      expect(result[0].quantity, '1 L');
      expect(result[0].expiresAt, DateTime(2026, 12, 24));
      expect(result[1].quantity, expired.quantity);
      expect(result[1].expiresAt, expired.expiresAt);
    });
  });
}
