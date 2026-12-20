import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities.dart';
import '../../domain/repositories/pantry_repository.dart';
import '../../domain/usecases/pantry_batch_utils.dart';
import '../../domain/usecases/recipe_deduction.dart';
import '../mappers/pantry_batch_mapper.dart';

class FirestorePantryRepository implements PantryRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  FirestorePantryRepository(this._firestore, this._auth);

  CollectionReference<Map<String, dynamic>> get _col {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('No signed-in user. Tap Continue as guest or Sign in.');
    }
    return _firestore.collection('users').doc(uid).collection('pantry');
  }

  FreshnessStatus _parseStatus(String? raw) {
    return FreshnessStatus.values.firstWhere(
      (e) => e.name == raw,
      orElse: () => FreshnessStatus.fresh,
    );
  }

  PantryItem _docToItem(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    return _mapToItem(doc.id, doc.data());
  }

  PantryItem _mapToItem(String id, Map<String, dynamic> m) {
    final rawBatches = m['batches'];
    return PantryItem(
      id: id,
      name: m['name'] as String? ?? '',
      quantity: m['quantity'] as String? ?? '1 pcs',
      zone: m['zone'] as String? ?? 'Pantry',
      expiryLabel: m['expiryLabel'] as String? ?? 'No expiry date',
      status: _parseStatus(m['status'] as String?),
      batches: rawBatches is List
          ? rawBatches
                .whereType<Map>()
                .map(
                  (batch) =>
                      pantryBatchFromMap(Map<String, dynamic>.from(batch)),
                )
                .toList()
          : const [],
    );
  }

  DateTime? _latestExpiry(List<PantryBatch> batches) {
    DateTime? latest;
    for (final batch in batches) {
      final expiresAt = batch.expiresAt;
      if (expiresAt != null && (latest == null || expiresAt.isAfter(latest))) {
        latest = expiresAt;
      }
    }
    return latest;
  }

  Map<String, dynamic> _pantryFields(PantryItem item) => {
    'name': item.name,
    'quantity': item.quantity,
    'zone': item.zone,
    'expiryLabel': item.expiryLabel,
    'status': item.status.name,
    'batches': item.batches.map(pantryBatchToMap).toList(),
  };

  Map<String, dynamic> _itemToMap(PantryItem item) => {
    ..._pantryFields(item),
    'createdAt': FieldValue.serverTimestamp(),
  };

  @override
  Stream<List<PantryItem>> watchAll() => _col
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map(_docToItem).toList());

  @override
  Future<List<PantryItem>> getAllOnce() async {
    final query = _col.orderBy('createdAt', descending: true);
    try {
      final snap = await query.get();
      return snap.docs.map(_docToItem).toList();
    } on FirebaseException {
      final snap = await query.get(const GetOptions(source: Source.cache));
      return snap.docs.map(_docToItem).toList();
    }
  }

  @override
  Stream<PantrySyncState> watchSyncState() =>
      _col.snapshots(includeMetadataChanges: true).map((snap) {
        if (snap.metadata.hasPendingWrites) {
          return PantrySyncState.pending;
        }
        if (snap.metadata.isFromCache) {
          return PantrySyncState.offline;
        }
        return PantrySyncState.synced;
      });

  @override
  Future<void> syncNow() async {
    await _firestore.enableNetwork();
    await _firestore.waitForPendingWrites().timeout(
      const Duration(seconds: 8),
      onTimeout: () =>
          throw TimeoutException('Still offline — will sync when online.'),
    );
  }

  Future<void> _commitWrite(Future<void> writeFuture) async {
    try {
      await writeFuture.timeout(const Duration(milliseconds: 300));
    } on TimeoutException {
      // Queued in Firestore offline cache; will auto-sync when online
    }
  }

  @override
  Future<void> add({
    required String name,
    required String quantity,
    required String zone,
    required String expiryLabel,
    required FreshnessStatus status,
  }) {
    final collection = _col;
    return _commitWrite(
      collection.add({
        'name': name,
        'quantity': quantity,
        'zone': zone,
        'expiryLabel': expiryLabel,
        'status': status.name,
        'createdAt': FieldValue.serverTimestamp(),
      }),
    );
  }

  @override
  Future<void> update(PantryItem item) {
    final collection = _col;
    return _commitWrite(
      collection.doc(item.id).update({..._pantryFields(item)}),
    );
  }

  @override
  Future<void> remove(String id) => _col.doc(id).delete();

  @override
  Future<void> restore(PantryItem item) =>
      _col.doc(item.id).set(_itemToMap(item));

  @override
  Future<void> mergeItems(List<PantryItem> items) async {
    if (items.isEmpty) return;
    final collection = _col;
    const maxBatchSize = 450;
    for (var i = 0; i < items.length; i += maxBatchSize) {
      final end = (i + maxBatchSize < items.length)
          ? i + maxBatchSize
          : items.length;
      final batch = _firestore.batch();
      for (final item in items.sublist(i, end)) {
        // Preserve document IDs so local Drift favorites remain linked.
        batch.set(collection.doc(item.id), _itemToMap(item));
      }
      await _commitWrite(batch.commit());
    }
  }

  @override
  Future<void> addFromShopping(List<PantryRestock> restocks) async {
    if (restocks.isEmpty) return;

    final collection = _col;
    final existingItems = await getAllOnce();
    final itemsByName = <String, PantryItem>{};
    for (final item in existingItems) {
      itemsByName.putIfAbsent(item.name.trim().toLowerCase(), () => item);
    }
    final updatedItems = <String, PantryItem>{};
    final newItemIds = <String>{};

    for (final restock in restocks) {
      final name = restock.item.name.trim();
      final key = name.toLowerCase();
      final existing = itemsByName[key];
      final incomingBatch = PantryBatch(
        quantity: restock.item.quantity,
        expiresAt: restock.expiresAt,
      );
      final batches = existing == null
          ? [incomingBatch]
          : [...batchesFor(existing), incomingBatch];
      final latestExpiry = _latestExpiry(batches);
      final id = existing?.id ?? collection.doc().id;
      final updated = PantryItem(
        id: id,
        name: existing?.name ?? name,
        quantity: totalBatchQuantity(batches),
        zone: restock.zone,
        expiryLabel: expiryLabelFor(latestExpiry),
        status: freshnessStatusFor(latestExpiry),
        isFavorite: existing?.isFavorite ?? false,
        batches: batches,
      );
      itemsByName[key] = updated;
      updatedItems[id] = updated;
      if (existing == null) newItemIds.add(id);
    }

    const maxBatchSize = 450;
    final items = updatedItems.values.toList();
    for (var i = 0; i < items.length; i += maxBatchSize) {
      final end = (i + maxBatchSize < items.length)
          ? i + maxBatchSize
          : items.length;
      final writeBatch = _firestore.batch();
      for (final item in items.sublist(i, end)) {
        final ref = collection.doc(item.id);
        final fields = _pantryFields(item);
        if (newItemIds.contains(item.id)) {
          fields['createdAt'] = FieldValue.serverTimestamp();
        }
        writeBatch.set(ref, fields, SetOptions(merge: true));
      }
      await _commitWrite(writeBatch.commit());
    }
  }

  @override
  Future<Set<String>> deductFromPantry(List<PantryDeduction> deductions) async {
    if (deductions.isEmpty) return const {};

    final collection = _col;
    final deductionsByItem = <String, List<PantryDeduction>>{};
    for (final deduction in deductions) {
      deductionsByItem.putIfAbsent(deduction.itemId, () => []).add(deduction);
    }

    return _firestore.runTransaction<Set<String>>((transaction) async {
      final references = {
        for (final id in deductionsByItem.keys) id: collection.doc(id),
      };
      final snapshots = <String, DocumentSnapshot<Map<String, dynamic>>>{};
      for (final entry in references.entries) {
        snapshots[entry.key] = await transaction.get(entry.value);
      }

      final items = <String, PantryItem>{};
      for (final entry in snapshots.entries) {
        final snapshot = entry.value;
        final data = snapshot.data();
        if (!snapshot.exists || data == null) {
          throw StateError(
            'A pantry item changed before preparation. Refresh and try again.',
          );
        }
        items[entry.key] = _mapToItem(entry.key, data);
      }

      for (final entry in deductionsByItem.entries) {
        final item = items[entry.key]!;
        var batches = batchesFor(item);
        for (final deduction in entry.value) {
          final available = availableAmountInUnit(
            batches: batches,
            unit: deduction.unit,
            ingredientName: deduction.ingredientName,
          );
          if (deduction.amount > available + 0.000001) {
            throw StateError(
              'Not enough ${deduction.ingredientName} remains in the pantry. '
              'Only ${formatDeductionAmount(available, deduction.unit)} is available.',
            );
          }
          batches = deductFifoBatches(
            batches: batches,
            amount: deduction.amount,
            unit: deduction.unit,
            ingredientName: deduction.ingredientName,
          );
        }
        final latestExpiry = _latestExpiry(batches);
        items[entry.key] = item.copyWith(
          quantity: totalBatchQuantity(batches),
          expiryLabel: expiryLabelFor(latestExpiry),
          status: freshnessStatusFor(latestExpiry),
          batches: batches,
        );
      }

      final depletedIds = <String>{};
      for (final entry in items.entries) {
        final reference = references[entry.key]!;
        if (entry.value.batches.isEmpty) {
          transaction.delete(reference);
          depletedIds.add(entry.key);
        } else {
          transaction.set(
            reference,
            _pantryFields(entry.value),
            SetOptions(merge: true),
          );
        }
      }
      return depletedIds;
    });
  }
}
