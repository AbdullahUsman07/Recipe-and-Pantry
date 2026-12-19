import 'sample_data.dart';
import 'pantry_batch_utils.dart';

class PantryDeduction {
  final String itemId;
  final String ingredientName;
  final double amount;
  final String unit;

  const PantryDeduction({
    required this.itemId,
    required this.ingredientName,
    required this.amount,
    required this.unit,
  });
}

class DeductionCandidate {
  final String ingredientName;
  final String recipeMeasure;
  final PantryItem? pantryItem;
  final String? pantryUnit;
  final double availableAmount;
  final double? suggestedAmount;
  final String details;

  const DeductionCandidate({
    required this.ingredientName,
    required this.recipeMeasure,
    required this.pantryItem,
    required this.pantryUnit,
    required this.availableAmount,
    required this.suggestedAmount,
    required this.details,
  });
}

class _Measure {
  final double amount;
  final String unit;

  const _Measure(this.amount, this.unit);
}

class _Unit {
  final String family;
  final double factor;

  const _Unit(this.family, this.factor);
}

const _knownUnits = <String, _Unit>{
  'g': _Unit('mass', 1),
  'gram': _Unit('mass', 1),
  'grams': _Unit('mass', 1),
  'kg': _Unit('mass', 1000),
  'kilogram': _Unit('mass', 1000),
  'kilograms': _Unit('mass', 1000),
  'oz': _Unit('mass', 28.3495),
  'ounce': _Unit('mass', 28.3495),
  'ounces': _Unit('mass', 28.3495),
  'lb': _Unit('mass', 453.592),
  'lbs': _Unit('mass', 453.592),
  'pound': _Unit('mass', 453.592),
  'pounds': _Unit('mass', 453.592),
  'ml': _Unit('volume', 1),
  'milliliter': _Unit('volume', 1),
  'milliliters': _Unit('volume', 1),
  'millilitre': _Unit('volume', 1),
  'millilitres': _Unit('volume', 1),
  'l': _Unit('volume', 1000),
  'liter': _Unit('volume', 1000),
  'liters': _Unit('volume', 1000),
  'litre': _Unit('volume', 1000),
  'litres': _Unit('volume', 1000),
  'cup': _Unit('volume', 240),
  'cups': _Unit('volume', 240),
  'tbsp': _Unit('volume', 15),
  'tablespoon': _Unit('volume', 15),
  'tablespoons': _Unit('volume', 15),
  'tsp': _Unit('volume', 5),
  'teaspoon': _Unit('volume', 5),
  'teaspoons': _Unit('volume', 5),
  'pc': _Unit('count', 1),
  'pcs': _Unit('count', 1),
  'piece': _Unit('count', 1),
  'pieces': _Unit('count', 1),
  'count': _Unit('count', 1),
  'egg': _Unit('count', 1),
  'eggs': _Unit('count', 1),
  'clove': _Unit('count', 1),
  'cloves': _Unit('count', 1),
};

final _measurePattern = RegExp(
  r'^((?:\d+(?:\.\d+)?\s+)?\d+\s*/\s*\d+|\d+(?:\.\d+)?)\s*(.*?)$',
);

const _unicodeFractions = {
  '½': '1/2',
  '⅓': '1/3',
  '⅔': '2/3',
  '¼': '1/4',
  '¾': '3/4',
  '⅕': '1/5',
  '⅖': '2/5',
  '⅗': '3/5',
  '⅘': '4/5',
  '⅙': '1/6',
  '⅚': '5/6',
  '⅛': '1/8',
  '⅜': '3/8',
  '⅝': '5/8',
  '⅞': '7/8',
};

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

_Measure? _parseMeasure(String raw, String ingredientName) {
  var normalized = raw.trim();
  for (final entry in _unicodeFractions.entries) {
    normalized = normalized.replaceAll(entry.key, ' ${entry.value}');
  }
  normalized = normalized.replaceAll(RegExp(r'\s+'), ' ').trim();
  final match = _measurePattern.firstMatch(normalized);
  if (match == null) return null;

  final amount = _parseAmount(match[1]!);
  if (amount == null || amount <= 0) return null;
  var unit = match[2]!.trim().toLowerCase();
  if (unit.endsWith('.')) unit = unit.substring(0, unit.length - 1);
  if (unit.isEmpty) {
    unit = 'pcs';
  } else if (!_knownUnits.containsKey(unit) &&
      _singularize(unit) == _singularize(ingredientName.trim().toLowerCase())) {
    unit = 'pcs';
  }
  return _Measure(amount, _displayUnit(unit));
}

double? _parseAmount(String raw) {
  final parts = raw.trim().split(RegExp(r'\s+'));
  final fraction = parts.last.split('/');
  if (fraction.length == 1) return double.tryParse(raw.trim());
  final numerator = double.tryParse(fraction[0].trim());
  final denominator = double.tryParse(fraction[1].trim());
  final whole = parts.length == 2 ? double.tryParse(parts.first) : 0;
  if (numerator == null || denominator == null || denominator == 0 || whole == null) {
    return null;
  }
  return whole + numerator / denominator;
}

String _singularize(String value) =>
    value.endsWith('s') ? value.substring(0, value.length - 1) : value;

_Unit _unitFor(String unit) {
  final normalized = unit.toLowerCase();
  return _knownUnits[normalized] ?? _Unit('unknown:$normalized', 1);
}

String _displayUnit(String unit) {
  switch (unit) {
    case 'l':
    case 'liter':
    case 'liters':
    case 'litre':
    case 'litres':
      return 'L';
    case 'milliliter':
    case 'milliliters':
    case 'millilitre':
    case 'millilitres':
      return 'ml';
    case 'tablespoon':
    case 'tablespoons':
      return 'tbsp';
    case 'teaspoon':
    case 'teaspoons':
      return 'tsp';
    case 'piece':
    case 'pieces':
      return 'pcs';
    default:
      return unit;
  }
}

double? _densityGramsPerMl(String ingredientName) {
  final name = ingredientName.toLowerCase();
  if (name.contains('water') ||
      name.contains('milk') ||
      name.contains('stock') ||
      name.contains('broth')) {
    return 1;
  }
  if (name.contains('sugar')) return 200 / 240;
  if (name.contains('flour')) return 125 / 240;
  if (name.contains('butter')) return 227 / 240;
  return null;
}

double? _convertAmount(
  double amount,
  String fromUnit,
  String toUnit,
  String ingredientName,
) {
  final from = _unitFor(fromUnit);
  final to = _unitFor(toUnit);
  if (from.family == to.family) {
    return amount * from.factor / to.factor;
  }
  final density = _densityGramsPerMl(ingredientName);
  if (density == null) return null;
  if (from.family == 'volume' && to.family == 'mass') {
    return amount * from.factor * density / to.factor;
  }
  if (from.family == 'mass' && to.family == 'volume') {
    return amount * from.factor / density / to.factor;
  }
  return null;
}

List<DeductionCandidate> buildDeductionCandidates({
  required List<(String name, String qty)> ingredients,
  required List<PantryItem> pantryItems,
  DateTime? today,
}) {
  final currentDay = _dateOnly(today ?? DateTime.now());
  final remainingByItem = <String, ({String unit, double amount})>{};
  return ingredients.map((ingredient) {
    final (name, measure) = ingredient;
    final pantryItem = _findPantryItem(name, pantryItems);
    if (pantryItem == null) {
      return DeductionCandidate(
        ingredientName: name,
        recipeMeasure: measure,
        pantryItem: null,
        pantryUnit: null,
        availableAmount: 0,
        suggestedAmount: null,
        details: 'Not in pantry.',
      );
    }

    final batches = batchesFor(pantryItem);
    final parsedBatches = batches
        .where(
          (batch) =>
              batch.expiresAt == null ||
              !_dateOnly(batch.expiresAt!).isBefore(currentDay),
        )
        .map((batch) => (batch: batch, measure: _parseMeasure(batch.quantity, name)))
        .where((entry) => entry.measure != null)
        .toList();
    if (parsedBatches.isEmpty) {
      return DeductionCandidate(
        ingredientName: name,
        recipeMeasure: measure,
        pantryItem: pantryItem,
        pantryUnit: null,
        availableAmount: 0,
        suggestedAmount: null,
        details: 'No unexpired measurable quantity is available.',
      );
    }

    final pantryUnit = parsedBatches.first.measure!.unit;
    final reserved = remainingByItem[pantryItem.id];
    final available = reserved?.amount ??
        _availableAmount(
          parsedBatches,
          pantryUnit,
          name,
        );
    remainingByItem.putIfAbsent(
      pantryItem.id,
      () => (unit: pantryUnit, amount: available),
    );

    final recipeMeasure = _parseMeasure(measure, name);
    final amountNeeded = recipeMeasure == null
        ? null
        : _convertAmount(
            recipeMeasure.amount,
            recipeMeasure.unit,
            pantryUnit,
            name,
          );
    if (amountNeeded == null) {
      return DeductionCandidate(
        ingredientName: name,
        recipeMeasure: measure,
        pantryItem: pantryItem,
        pantryUnit: pantryUnit,
        availableAmount: available,
        suggestedAmount: null,
        details:
            'Could not convert "$measure". Enter an amount in $pantryUnit or skip.',
      );
    }

    final suggested = amountNeeded < available ? amountNeeded : available;
    final remaining = available - suggested;
    remainingByItem[pantryItem.id] = (unit: pantryUnit, amount: remaining);
    final details = amountNeeded > available
        ? 'Recipe needs ${formatDeductionAmount(amountNeeded, pantryUnit)}, but only ${formatDeductionAmount(available, pantryUnit)} is available.'
        : 'Recipe needs ${formatDeductionAmount(amountNeeded, pantryUnit)}; ${formatDeductionAmount(available, pantryUnit)} is available.';
    return DeductionCandidate(
      ingredientName: name,
      recipeMeasure: measure,
      pantryItem: pantryItem,
      pantryUnit: pantryUnit,
      availableAmount: available,
      suggestedAmount: suggested > 0 ? suggested : null,
      details: details,
    );
  }).toList();
}

PantryItem? _findPantryItem(String ingredientName, List<PantryItem> pantryItems) {
  final ingredient = ingredientName.trim().toLowerCase();
  for (final item in pantryItems) {
    final pantryName = item.name.trim().toLowerCase();
    if (pantryName == ingredient ||
        (pantryName.length >= 3 && ingredient.contains(pantryName)) ||
        (ingredient.length >= 3 && pantryName.contains(ingredient))) {
      return item;
    }
  }
  return null;
}

double _availableAmount(
  List<({PantryBatch batch, _Measure? measure})> batches,
  String targetUnit,
  String ingredientName,
) {
  var available = 0.0;
  for (final entry in batches) {
    final measure = entry.measure!;
    final converted = _convertAmount(
      measure.amount,
      measure.unit,
      targetUnit,
      ingredientName,
    );
    if (converted != null) available += converted;
  }
  return available;
}

double availableAmountInUnit({
  required List<PantryBatch> batches,
  required String unit,
  required String ingredientName,
  DateTime? today,
}) {
  final currentDay = _dateOnly(today ?? DateTime.now());
  var available = 0.0;
  for (final batch in batches) {
    if (batch.expiresAt != null &&
        _dateOnly(batch.expiresAt!).isBefore(currentDay)) {
      continue;
    }
    final measure = _parseMeasure(batch.quantity, ingredientName);
    if (measure == null) continue;
    final converted = _convertAmount(
      measure.amount,
      measure.unit,
      unit,
      ingredientName,
    );
    if (converted != null) available += converted;
  }
  return available;
}

String formatDeductionAmount(double amount, String unit) =>
    '${_formatAmount(amount)} $unit';

List<PantryBatch> deductFifoBatches({
  required List<PantryBatch> batches,
  required double amount,
  required String unit,
  required String ingredientName,
  DateTime? today,
}) {
  if (amount <= 0) return batches;
  final currentDay = _dateOnly(today ?? DateTime.now());
  final updated = List<PantryBatch?>.from(batches);
  final fifo = batches.indexed.toList()
    ..sort((a, b) {
      final aExpiry = a.$2.expiresAt;
      final bExpiry = b.$2.expiresAt;
      if (aExpiry == null) return bExpiry == null ? 0 : 1;
      if (bExpiry == null) return -1;
      return _dateOnly(aExpiry).compareTo(_dateOnly(bExpiry));
    });

  var remaining = amount;
  for (final (index, batch) in fifo) {
    if (remaining <= 0) break;
    if (batch.expiresAt != null &&
        _dateOnly(batch.expiresAt!).isBefore(currentDay)) {
      continue;
    }
    final parsed = _parseMeasure(batch.quantity, ingredientName);
    if (parsed == null) continue;
    final availableInDeductionUnit = _convertAmount(
      parsed.amount,
      parsed.unit,
      unit,
      ingredientName,
    );
    if (availableInDeductionUnit == null || availableInDeductionUnit <= 0) {
      continue;
    }

    final consumed = remaining < availableInDeductionUnit
        ? remaining
        : availableInDeductionUnit;
    final consumedInBatchUnit =
        _convertAmount(consumed, unit, parsed.unit, ingredientName);
    if (consumedInBatchUnit == null) continue;
    final remainingInBatch = parsed.amount - consumedInBatchUnit;
    remaining -= consumed;
    updated[index] = remainingInBatch <= 0.000001
        ? null
        : PantryBatch(
            quantity: formatDeductionAmount(remainingInBatch, parsed.unit),
            expiresAt: batch.expiresAt,
          );
  }
  return updated.whereType<PantryBatch>().toList();
}

String _formatAmount(double value) {
  final rounded = value.toStringAsFixed(4);
  return rounded.replaceFirst(RegExp(r'\.?0+$'), '');
}
