enum BarcodeLookupSource { cache, openFoodFacts }

class BarcodeProduct {
  final String barcode;
  final String name;
  final BarcodeLookupSource source;

  const BarcodeProduct({
    required this.barcode,
    required this.name,
    required this.source,
  });
}

class BarcodeLookupException implements Exception {
  final String message;

  const BarcodeLookupException(this.message);

  @override
  String toString() => message;
}

abstract class BarcodeRepository {
  Future<BarcodeProduct?> lookup(String barcode);
  Future<void> cacheProductName(String barcode, String productName);
}
