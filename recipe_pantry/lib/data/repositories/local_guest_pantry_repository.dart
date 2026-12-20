import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities.dart';
import '../../domain/repositories/pantry_repository.dart';
import '../../domain/usecases/pantry_batch_utils.dart';
import '../../domain/usecases/recipe_deduction.dart';
import '../mappers/pantry_batch_mapper.dart';

class LocalGuestPantryRepository implements PantryRepository {
  static const _storageKey = 'offlineGuestPantryItems';

  final StreamController<List<PantryItem>> _changes =
      StreamController<List<PantryItem>>.broadcast();
  Future<void> _writeQueue = Future<void>.value();
  Future<SharedPreferences>? _preferences;

  Future<SharedPreferences> get _prefs =>
      _preferences ??= SharedPreferences.getInstance();

  @override
  Stream<List<PantryItem>> watchAll() async* {
    yield await getAllOnce();
    yield* _changes.stream;
  }

  @override
  Stream<PantrySyncState> watchSyncState() =>
      Stream.value(PantrySyncState.offline);

  @override
  Future<void> syncNow() async {
    throw StateError(
      'Guest pantry data is saved on this device. Sign in when online to sync it.',
    );
  }

  @override
  Future<void> add({
    required String name,
    required String quantity,
    required String zone,
    required String expiryLabel,
    required FreshnessStatus status,
  }) {
    return _mutate((items) {
      final item = PantryItem(
        id: _newId(),
        name: name,
        quantity: quantity,
        zone: zone,
        expiryLabel: expiryLabel,
        status: status,
        batches: [
          PantryBatch(
            quantity: quantity,
            expiresAt: parseExpiryLabel(expiryLabel),
          ),
        ],
      );
      return [item, ...items];
    });
  }

  @override
  Future<void> update(PantryItem item) {
    return _mutate((items) {
      final index = items.indexWhere((existing) => existing.id == item.id);
      if (index == -1) {
        throw StateError('The pantry item no longer exists.');
      }
      return [...items]..[index] = item;
    });
  }

  @override
  Future<void> remove(String id) =>
      _mutate((items) => items.where((item) => item.id != id).toList());

  @override
  Future<void> restore(PantryItem item) {
    return _mutate((items) {
      final index = items.indexWhere((existing) => existing.id == item.id);
      if (index == -1) return [item, ...items];
      return [...items]..[index] = item;
    });
  }

  @override
  Future<void> addFromShopping(List<PantryRestock> restocks) {
    if (restocks.isEmpty) return Future<void>.value();
    return _mutate((items) {
      final updated = [...items];
      for (final restock in restocks) {
        final key = restock.item.name.trim().toLowerCase();
        final index = updated.indexWhere(
          (item) => item.name.trim().toLowerCase() == key,
        );
        final existing = index == -1 ? null : updated[index];
        final batches = [
          if (existing != null) ...batchesFor(existing),
          PantryBatch(
            quantity: restock.item.quantity,
            expiresAt: restock.expiresAt,
          ),
        ];
        final latestExpiry = _latestExpiry(batches);
        final item = PantryItem(
          id: existing?.id ?? _newId(),
          name: existing?.name ?? restock.item.name.trim(),
          quantity: totalBatchQuantity(batches),
          zone: restock.zone,
          expiryLabel: expiryLabelFor(latestExpiry),
          status: freshnessStatusFor(latestExpiry),
          isFavorite: existing?.isFavorite ?? false,
          batches: batches,
        );
        if (index == -1) {
          updated.insert(0, item);
        } else {
          updated[index] = item;
        }
      }
      return updated;
    });
  }

  @override
  Future<Set<String>> deductFromPantry(List<PantryDeduction> deductions) async {
    if (deductions.isEmpty) return const {};
    final depletedIds = <String>{};
    await _mutate((items) {
      final updated = [...items];
      final grouped = <String, List<PantryDeduction>>{};
      for (final deduction in deductions) {
        grouped.putIfAbsent(deduction.itemId, () => []).add(deduction);
      }

      for (final entry in grouped.entries) {
        final index = updated.indexWhere((item) => item.id == entry.key);
        if (index == -1) {
          throw StateError(
            'A pantry item changed before preparation. Refresh and try again.',
          );
        }
        final item = updated[index];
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
        if (batches.isEmpty) {
          updated.removeAt(index);
          depletedIds.add(item.id);
          continue;
        }
        final latestExpiry = _latestExpiry(batches);
        updated[index] = item.copyWith(
          quantity: totalBatchQuantity(batches),
          expiryLabel: expiryLabelFor(latestExpiry),
          status: freshnessStatusFor(latestExpiry),
          batches: batches,
        );
      }
      return updated;
    });
    return depletedIds;
  }

  @override
  Future<List<PantryItem>> getAllOnce() async {
    await _writeQueue;
    return _readItems();
  }

  @override
  Future<void> mergeItems(List<PantryItem> itemsToMerge) {
    if (itemsToMerge.isEmpty) return Future<void>.value();
    return _mutate((items) {
      final updated = [...items];
      for (final item in itemsToMerge) {
        final index = updated.indexWhere((existing) => existing.id == item.id);
        if (index == -1) {
          updated.insert(0, item);
        } else {
          updated[index] = item;
        }
      }
      return updated;
    });
  }

  Future<void> clearAll() => _mutate((_) => const <PantryItem>[]);

  Future<void> dispose() => _changes.close();

  Future<void> _mutate(List<PantryItem> Function(List<PantryItem>) change) {
    final operation = _writeQueue.then((_) async {
      final items = change(await _readItems());
      await _writeItems(items);
      _changes.add(items);
    });
    _writeQueue = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return operation;
  }

  Future<List<PantryItem>> _readItems() async {
    final raw = (await _prefs).getString(_storageKey);
    if (raw == null || raw.isEmpty) return const [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw const FormatException('Saved offline pantry data is invalid.');
    }
    return decoded
        .whereType<Map>()
        .map((item) => _itemFromMap(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<void> _writeItems(List<PantryItem> items) async {
    final saved = await (await _prefs).setString(
      _storageKey,
      jsonEncode(items.map(_itemToMap).toList()),
    );
    if (!saved) {
      throw StateError('Could not save guest pantry data on this device.');
    }
  }

  Map<String, dynamic> _itemToMap(PantryItem item) => {
    'id': item.id,
    'name': item.name,
    'quantity': item.quantity,
    'zone': item.zone,
    'expiryLabel': item.expiryLabel,
    'status': item.status.name,
    'isFavorite': item.isFavorite,
    'batches': item.batches.map(pantryBatchToMap).toList(),
  };

  PantryItem _itemFromMap(Map<String, dynamic> map) {
    final rawBatches = map['batches'];
    final status = FreshnessStatus.values.firstWhere(
      (value) => value.name == map['status'],
      orElse: () => FreshnessStatus.fresh,
    );
    return PantryItem(
      id: map['id'] as String,
      name: map['name'] as String? ?? '',
      quantity: map['quantity'] as String? ?? '1 pcs',
      zone: map['zone'] as String? ?? 'Pantry',
      expiryLabel: map['expiryLabel'] as String? ?? 'No expiry date',
      status: status,
      isFavorite: map['isFavorite'] as bool? ?? false,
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

  String _newId() =>
      'local-${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(1 << 32)}';

  DateTime? _latestExpiry(List<PantryBatch> batches) {
    DateTime? latest;
    for (final batch in batches) {
      final expiry = batch.expiresAt;
      if (expiry != null && (latest == null || expiry.isAfter(latest))) {
        latest = expiry;
      }
    }
    return latest;
  }
}
