import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_pantry/domain/entities.dart';
import 'package:recipe_pantry/domain/usecases/pantry_batch_utils.dart';

void main() {
  group('formatBatchSummary', () {
    test('shows earlier batch expiries and omits the latest expiry', () {
      final today = DateTime(2026, 12, 19);
      final item = PantryItem(
        id: 'milk',
        name: 'Milk',
        quantity: '13 L',
        zone: 'Fridge',
        expiryLabel: 'Expires on 27/12/2026',
        status: FreshnessStatus.fresh,
        batches: [
          PantryBatch(quantity: '1 L', expiresAt: DateTime(2026, 12, 20)),
          PantryBatch(quantity: '10 L', expiresAt: DateTime(2026, 12, 24)),
          PantryBatch(quantity: '2 L', expiresAt: DateTime(2026, 12, 27)),
        ],
      );

      expect(
        formatBatchSummary(item, today: today),
        '1 L (1D E), 10 L (5D E), 2 L',
      );
    });

    test('orders batches by expiry date before formatting', () {
      final item = PantryItem(
        id: 'milk',
        name: 'Milk',
        quantity: '11 L',
        zone: 'Fridge',
        expiryLabel: 'Expires on 20/12/2026',
        status: FreshnessStatus.expiringSoon,
        batches: [
          PantryBatch(quantity: '10 L', expiresAt: DateTime(2026, 12, 24)),
          PantryBatch(quantity: '1 L', expiresAt: DateTime(2026, 12, 20)),
        ],
      );

      expect(
        formatBatchSummary(item, today: DateTime(2026, 12, 19)),
        '1 L (1D E), 10 L',
      );
    });
  });

  test(
    'latest batch freshness uses the greatest expiry date, not list order',
    () {
      final item = PantryItem(
        id: 'milk',
        name: 'Milk',
        quantity: '11 L',
        zone: 'Fridge',
        expiryLabel: 'Expires on 20/12/2026',
        status: FreshnessStatus.expiringSoon,
        batches: [
          PantryBatch(quantity: '10 L', expiresAt: DateTime(2026, 12, 24)),
          PantryBatch(quantity: '1 L', expiresAt: DateTime(2026, 12, 20)),
        ],
      );

      expect(latestBatchExpiryLabel(item), 'Expires on 24/12/2026');
    },
  );

  test('sums compatible batch units and preserves separate unit families', () {
    expect(
      totalBatchQuantity([
        PantryBatch(quantity: '1 L'),
        PantryBatch(quantity: '500 ml'),
      ]),
      '1.5 L',
    );
    expect(
      totalBatchQuantity([
        PantryBatch(quantity: '1 cup'),
        PantryBatch(quantity: '500 g'),
      ]),
      '1 cup + 500 g',
    );
    expect(
      totalBatchQuantity([
        PantryBatch(quantity: '1/2 cup'),
        PantryBatch(quantity: '1 1/2 cup'),
      ]),
      '2 cup',
    );
    expect(
      totalBatchQuantity([
        PantryBatch(quantity: '1 L'),
        PantryBatch(quantity: 'to taste'),
      ]),
      '1 L + to taste',
    );
  });

  test('converts legacy expiry labels to dates for the first new batch', () {
    expect(parseExpiryLabel('Expires on 21/12/2026'), DateTime(2026, 12, 21));
    expect(parseExpiryLabel('No expiry date'), isNull);
  });

  group('freshnessStatusFor', () {
    final today = DateTime(2026, 12, 19);

    test('classifies expired, expiring, and fresh dates at the boundaries', () {
      expect(
        freshnessStatusFor(DateTime(2026, 12, 18), today: today),
        FreshnessStatus.expired,
      );
      expect(
        freshnessStatusFor(today, today: today),
        FreshnessStatus.expiringSoon,
      );
      expect(
        freshnessStatusFor(DateTime(2026, 12, 22), today: today),
        FreshnessStatus.expiringSoon,
      );
      expect(
        freshnessStatusFor(DateTime(2026, 12, 23), today: today),
        FreshnessStatus.fresh,
      );
    });

    test('uses the earliest batch expiry for the item freshness state', () {
      final item = PantryItem(
        id: 'milk',
        name: 'Milk',
        quantity: '11 L',
        zone: 'Fridge',
        expiryLabel: 'Expires on 27/12/2026',
        status: FreshnessStatus.fresh,
        batches: [
          PantryBatch(quantity: '10 L', expiresAt: DateTime(2026, 12, 27)),
          PantryBatch(quantity: '1 L', expiresAt: DateTime(2026, 12, 22)),
        ],
      );

      expect(
        freshnessStatusForItem(item, today: today),
        FreshnessStatus.expiringSoon,
      );
    });

    test('falls back to the legacy expiry label when batches lack dates', () {
      final item = PantryItem(
        id: 'bread',
        name: 'Bread',
        quantity: '1 pcs',
        zone: 'Pantry',
        expiryLabel: 'Expires on 22/12/2026',
        status: FreshnessStatus.fresh,
        batches: [PantryBatch(quantity: '1 pcs')],
      );

      expect(
        freshnessStatusForItem(item, today: today),
        FreshnessStatus.expiringSoon,
      );
      expect(expiryDatesForItem(item), [DateTime(2026, 12, 22)]);
    });
  });
}
