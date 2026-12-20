import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:http/http.dart' as http;
import 'package:recipe_pantry/data/repositories/themealdb_recipes_repository.dart';
import 'package:recipe_pantry/domain/entities.dart';

void main() {
  test(
    'preserves measures for both owned and missing recipe ingredients',
    () async {
      final client = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'meals': [
              {
                'idMeal': '123',
                'strMeal': 'Milk Soup',
                'strIngredient1': 'Milk',
                'strMeasure1': '250 ml',
                'strIngredient2': 'Sugar',
                'strMeasure2': '1 tbsp',
              },
            ],
          }),
          200,
        );
      });
      final repository = TheMealDbRecipesRepository(client: client);
      final recipe = (await repository.searchRecipes('', [
        const PantryItem(
          id: 'milk',
          name: 'Milk',
          quantity: '1 L',
          zone: 'Fridge',
          expiryLabel: 'No expiry date',
          status: FreshnessStatus.noExpiry,
        ),
      ])).single;

      expect(recipe.inPantryIngredients, ['Milk']);
      expect(recipe.missingIngredients, [('Sugar', '1 tbsp')]);
      expect(recipe.ingredients, [('Milk', '250 ml'), ('Sugar', '1 tbsp')]);
    },
  );
}
