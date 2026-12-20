import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:recipe_pantry/data/local/app_database.dart';
import 'package:recipe_pantry/data/repositories/drift_barcode_repository.dart';
import 'package:recipe_pantry/domain/repositories/barcode_repository.dart';

void main() {
  const barcode = '8964000201055';

  test('returns a local match without making an HTTP request', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = DriftBarcodeRepository(
      database,
      MockClient((_) async => throw StateError('Unexpected HTTP request')),
    );
    addTearDown(repository.close);

    await repository.cacheProductName(barcode, 'Milkpak');
    final product = await repository.lookup(barcode);

    expect(product?.name, 'Milkpak');
    expect(product?.source, BarcodeLookupSource.cache);
  });

  test('looks up and caches an Open Food Facts product', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    var requestCount = 0;
    final repository = DriftBarcodeRepository(
      database,
      MockClient((request) async {
        requestCount++;
        expect(request.url.path, '/api/v2/product/$barcode.json');
        return http.Response(
          jsonEncode({
            'status': 1,
            'product': {'product_name_en': 'Milkpak UHT Milk'},
          }),
          200,
        );
      }),
    );
    addTearDown(repository.close);

    final onlineProduct = await repository.lookup(barcode);
    final cachedProduct = await repository.lookup(barcode);

    expect(onlineProduct?.name, 'Milkpak UHT Milk');
    expect(onlineProduct?.source, BarcodeLookupSource.openFoodFacts);
    expect(cachedProduct?.source, BarcodeLookupSource.cache);
    expect(requestCount, 1);
  });

  test('returns no product when the lookup cannot reach the API', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = DriftBarcodeRepository(
      database,
      MockClient((_) async => throw http.ClientException('Offline')),
    );
    addTearDown(repository.close);

    expect(await repository.lookup(barcode), isNull);
  });

  test('returns no product when Open Food Facts has no match', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = DriftBarcodeRepository(
      database,
      MockClient((_) async => http.Response(jsonEncode({'status': 0}), 200)),
    );
    addTearDown(repository.close);

    expect(await repository.lookup(barcode), isNull);
  });
}
