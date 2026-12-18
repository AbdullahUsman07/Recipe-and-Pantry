import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../sample_data.dart';
import 'pantry_repository.dart';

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
    final m = doc.data();
    return PantryItem(
      id: doc.id,
      name: m['name'] as String? ?? '',
      quantity: m['quantity'] as String? ?? '1 pcs',
      zone: m['zone'] as String? ?? 'Pantry',
      expiryLabel: m['expiryLabel'] as String? ?? 'No expiry date',
      status: _parseStatus(m['status'] as String?),
    );
  }

  Map<String, dynamic> _itemToMap(PantryItem item) => {
        'name': item.name,
        'quantity': item.quantity,
        'zone': item.zone,
        'expiryLabel': item.expiryLabel,
        'status': item.status.name,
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
          onTimeout: () => throw TimeoutException('Still offline — will sync when online.'),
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
      collection.doc(item.id).update({
        'name': item.name,
        'quantity': item.quantity,
        'zone': item.zone,
        'expiryLabel': item.expiryLabel,
        'status': item.status.name,
      }),
    );
  }

  @override
  Future<void> remove(String id) => _col.doc(id).delete();

  @override
  Future<void> restore(PantryItem item) => _col.doc(item.id).set(_itemToMap(item));

  @override
  Future<void> mergeItems(List<PantryItem> items) async {
    if (items.isEmpty) return;
    final collection = _col;
    const maxBatchSize = 450;
    for (var i = 0; i < items.length; i += maxBatchSize) {
      final end = (i + maxBatchSize < items.length) ? i + maxBatchSize : items.length;
      final batch = _firestore.batch();
      for (final item in items.sublist(i, end)) {
        // Preserve document IDs so local Drift favorites remain linked.
        batch.set(collection.doc(item.id), _itemToMap(item));
      }
      await _commitWrite(batch.commit());
    }
  }

  @override
  Future<void> addFromShopping(List<ShoppingItem> boughtItems) async {
    final batch = _firestore.batch();
    for (final s in boughtItems) {
      final ref = _col.doc();
      batch.set(ref, {
        'name': s.name,
        'quantity': s.quantity,
        'zone': 'Pantry',
        'expiryLabel': 'Expires in 7 days',
        'status': FreshnessStatus.fresh.name,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    await _commitWrite(batch.commit());
  }
}