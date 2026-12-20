import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;

import '../local/app_database.dart';
import '../../domain/repositories/barcode_repository.dart';

class DriftBarcodeRepository implements BarcodeRepository {
  final AppDatabase _database;
  final http.Client _client;

  DriftBarcodeRepository(this._database, this._client);

  void close() => _client.close();

  @override
  Future<BarcodeProduct?> lookup(String barcode) async {
    final normalizedBarcode = barcode.trim();
    if (normalizedBarcode.isEmpty) return null;

    final cached = await (_database.select(
      _database.barcodeCacheRows,
    )..where((row) => row.barcode.equals(normalizedBarcode))).getSingleOrNull();
    if (cached != null) {
      return BarcodeProduct(
        barcode: normalizedBarcode,
        name: cached.productName,
        source: BarcodeLookupSource.cache,
      );
    }

    final uri = Uri.https(
      'world.openfoodfacts.org',
      '/api/v2/product/$normalizedBarcode.json',
    );
    late final http.Response response;
    try {
      response = await _client
          .get(uri, headers: const {'User-Agent': 'RecipePantry/1.0'})
          .timeout(const Duration(seconds: 8));
    } on http.ClientException {
      return null;
    } on TimeoutException {
      return null;
    }

    if (response.statusCode != 200) {
      throw BarcodeLookupException(
        'Open Food Facts returned HTTP ${response.statusCode}.',
      );
    }

    final body = jsonDecode(response.body);
    if (body is! Map<String, dynamic> || body['status'] != 1) return null;
    final product = body['product'];
    if (product is! Map<String, dynamic>) return null;

    final productName =
        [
              product['product_name_en'],
              product['product_name'],
              product['generic_name_en'],
              product['generic_name'],
            ]
            .whereType<String>()
            .map((name) => name.trim())
            .firstWhere((name) => name.isNotEmpty, orElse: () => '');
    if (productName.isEmpty) return null;

    await cacheProductName(normalizedBarcode, productName);
    return BarcodeProduct(
      barcode: normalizedBarcode,
      name: productName,
      source: BarcodeLookupSource.openFoodFacts,
    );
  }

  @override
  Future<void> cacheProductName(String barcode, String productName) async {
    final normalizedBarcode = barcode.trim();
    final normalizedName = productName.trim();
    if (normalizedBarcode.isEmpty || normalizedName.isEmpty) {
      throw ArgumentError('Barcode and product name must not be empty.');
    }

    await _database
        .into(_database.barcodeCacheRows)
        .insertOnConflictUpdate(
          BarcodeCacheRowsCompanion.insert(
            barcode: normalizedBarcode,
            productName: normalizedName,
            updatedAt: Value(DateTime.now()),
          ),
        );
  }
}
