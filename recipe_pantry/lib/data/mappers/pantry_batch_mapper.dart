import '../../domain/entities.dart';

Map<String, dynamic> pantryBatchToMap(PantryBatch batch) => {
  'quantity': batch.quantity,
  'expiresAt': batch.expiresAt?.toIso8601String(),
};

PantryBatch pantryBatchFromMap(Map<String, dynamic> map) {
  final expiresAt = map['expiresAt'];
  return PantryBatch(
    quantity: map['quantity'] as String? ?? '',
    expiresAt: expiresAt is String ? DateTime.tryParse(expiresAt) : null,
  );
}
