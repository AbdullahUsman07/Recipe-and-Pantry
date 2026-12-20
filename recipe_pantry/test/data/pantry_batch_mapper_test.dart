import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_pantry/data/mappers/pantry_batch_mapper.dart';
import 'package:recipe_pantry/domain/entities.dart';

void main() {
  test('maps pantry batches with ISO dates and parses invalid data', () {
    final batch = PantryBatch(
      quantity: '500 g',
      expiresAt: DateTime(2026, 12, 30),
    );

    final map = pantryBatchToMap(batch);
    expect(map['quantity'], '500 g');
    expect(pantryBatchFromMap(map).quantity, '500 g');
    expect(pantryBatchFromMap(map).expiresAt, DateTime(2026, 12, 30));

    final fallback = pantryBatchFromMap({
      'quantity': null,
      'expiresAt': 'not-a-date',
    });
    expect(fallback.quantity, '');
    expect(fallback.expiresAt, isNull);
  });
}
