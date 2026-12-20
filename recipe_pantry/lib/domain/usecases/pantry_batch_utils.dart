import '../entities.dart';

final _quantityPattern = RegExp(
  r'^((?:\d+(?:\.\d+)?\s+)?\d+/\d+|\d+(?:\.\d+)?)\s*([^\s]+)$',
);
final _expiryDatePattern = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$');
final _relativeExpiryPattern = RegExp(r'^Expires in (\d+) days?$');
final _pastExpiryPattern = RegExp(r'^Expired (\d+) days? ago$');

class _Unit {
  final String family;
  final double factor;

  const _Unit(this.family, this.factor);
}

const _knownUnits = <String, _Unit>{
  'g': _Unit('mass', 1),
  'kg': _Unit('mass', 1000),
  'oz': _Unit('mass', 28.3495),
  'ounce': _Unit('mass', 28.3495),
  'ounces': _Unit('mass', 28.3495),
  'lb': _Unit('mass', 453.592),
  'lbs': _Unit('mass', 453.592),
  'pound': _Unit('mass', 453.592),
  'pounds': _Unit('mass', 453.592),
  'ml': _Unit('volume', 1),
  'l': _Unit('volume', 1000),
  'cup': _Unit('volume', 240),
  'cups': _Unit('volume', 240),
  'tbsp': _Unit('volume', 15),
  'tsp': _Unit('volume', 5),
  'pc': _Unit('count', 1),
  'pcs': _Unit('count', 1),
  'piece': _Unit('count', 1),
  'pieces': _Unit('count', 1),
};

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime? parseExpiryLabel(String label) {
  const prefix = 'Expires on ';
  if (label.startsWith(prefix)) {
    final match = _expiryDatePattern.firstMatch(label.substring(prefix.length));
    if (match == null) return null;
    final date = DateTime(
      int.parse(match[3]!),
      int.parse(match[2]!),
      int.parse(match[1]!),
    );
    if (date.year != int.parse(match[3]!) ||
        date.month != int.parse(match[2]!) ||
        date.day != int.parse(match[1]!)) {
      return null;
    }
    return date;
  }

  final relative = _relativeExpiryPattern.firstMatch(label);
  if (relative != null) {
    return _dateOnly(
      DateTime.now(),
    ).add(Duration(days: int.parse(relative[1]!)));
  }
  final past = _pastExpiryPattern.firstMatch(label);
  if (past != null) {
    return _dateOnly(
      DateTime.now(),
    ).subtract(Duration(days: int.parse(past[1]!)));
  }
  return null;
}

String expiryLabelFor(DateTime? expiresAt) {
  if (expiresAt == null) return 'No expiry date';
  final day = expiresAt.day.toString().padLeft(2, '0');
  final month = expiresAt.month.toString().padLeft(2, '0');
  return 'Expires on $day/$month/${expiresAt.year}';
}

String latestBatchExpiryLabel(PantryItem item) {
  if (item.batches.isEmpty) return item.expiryLabel;
  DateTime? latestExpiry;
  for (final batch in item.batches) {
    final expiresAt = batch.expiresAt;
    if (expiresAt != null &&
        (latestExpiry == null || expiresAt.isAfter(latestExpiry))) {
      latestExpiry = expiresAt;
    }
  }
  return expiryLabelFor(latestExpiry);
}

FreshnessStatus freshnessStatusFor(DateTime? expiresAt, {DateTime? today}) {
  if (expiresAt == null) return FreshnessStatus.noExpiry;
  final days = _dateOnly(
    expiresAt,
  ).difference(_dateOnly(today ?? DateTime.now())).inDays;
  if (days < 0) return FreshnessStatus.expired;
  if (days <= 3) return FreshnessStatus.expiringSoon;
  return FreshnessStatus.fresh;
}

FreshnessStatus freshnessStatusForItem(PantryItem item, {DateTime? today}) {
  final expiries = expiryDatesForItem(item);
  return freshnessStatusFor(
    expiries.isEmpty ? null : expiries.first,
    today: today,
  );
}

List<DateTime> expiryDatesForItem(PantryItem item) {
  final expiries = batchesFor(item)
      .map((batch) => batch.expiresAt)
      .whereType<DateTime>()
      .map(_dateOnly)
      .toSet()
      .toList();
  if (expiries.isEmpty) {
    final legacyExpiry = parseExpiryLabel(item.expiryLabel);
    if (legacyExpiry != null) expiries.add(_dateOnly(legacyExpiry));
  }
  expiries.sort((a, b) => a.compareTo(b));
  return expiries;
}

List<PantryBatch> batchesFor(PantryItem item) {
  if (item.batches.isNotEmpty) return item.batches;
  return [
    PantryBatch(
      quantity: item.quantity,
      expiresAt: parseExpiryLabel(item.expiryLabel),
    ),
  ];
}

String formatBatchSummary(PantryItem item, {DateTime? today}) {
  if (item.batches.length < 2) return item.quantity;

  final batches = item.batches.toList()
    ..sort((a, b) {
      if (a.expiresAt == null) return b.expiresAt == null ? 0 : 1;
      if (b.expiresAt == null) return -1;
      return _dateOnly(a.expiresAt!).compareTo(_dateOnly(b.expiresAt!));
    });
  final currentDay = _dateOnly(today ?? DateTime.now());
  return batches.indexed
      .map((entry) {
        final (index, batch) = entry;
        if (index == batches.length - 1 || batch.expiresAt == null) {
          return batch.quantity;
        }
        final days = _dateOnly(batch.expiresAt!).difference(currentDay).inDays;
        final expiry = days < 0 ? 'EXPIRED' : '${days}D E';
        return '${batch.quantity} ($expiry)';
      })
      .join(', ');
}

({double amount, String unit})? parseQuantity(String quantity) {
  final match = _quantityPattern.firstMatch(quantity.trim());
  if (match == null) return null;
  final rawAmount = match[1]!.trim();
  final fractionParts = rawAmount.split('/');
  final amount = fractionParts.length == 1
      ? double.tryParse(rawAmount)
      : _parseFraction(fractionParts[0], fractionParts[1]);
  return amount == null ? null : (amount: amount, unit: match[2]!);
}

String totalBatchQuantity(List<PantryBatch> batches) {
  final groups = <String, ({String unit, double amount})>{};
  var containsUnparsedQuantity = false;
  for (final batch in batches) {
    final parsed = parseQuantity(batch.quantity);
    if (parsed == null) {
      containsUnparsedQuantity = true;
      continue;
    }
    final amount = parsed.amount;
    final unit = parsed.unit;
    final normalizedUnit = unit.toLowerCase();
    final unitInfo = _knownUnits[normalizedUnit];
    final family = unitInfo?.family ?? 'unit:$normalizedUnit';
    final baseAmount = amount * (unitInfo?.factor ?? 1);
    final current = groups[family];
    if (current == null) {
      groups[family] = (unit: unit, amount: baseAmount);
    } else {
      groups[family] = (
        unit: current.unit,
        amount: current.amount + baseAmount,
      );
    }
  }

  if (containsUnparsedQuantity) {
    return batches.map((batch) => batch.quantity).join(' + ');
  }
  if (groups.isEmpty) return batches.map((batch) => batch.quantity).join(' + ');
  return groups.values
      .map((group) {
        final unitInfo = _knownUnits[group.unit.toLowerCase()];
        final amount = group.amount / (unitInfo?.factor ?? 1);
        return '${_formatAmount(amount)} ${group.unit}';
      })
      .join(' + ');
}

double? _parseFraction(String numeratorText, String denominatorText) {
  final denominator = double.tryParse(denominatorText);
  if (denominator == null || denominator == 0) return null;
  final wholeAndNumerator = numeratorText.split(RegExp(r'\s+'));
  final whole = wholeAndNumerator.length == 2
      ? double.tryParse(wholeAndNumerator.first)
      : 0;
  final numerator = double.tryParse(wholeAndNumerator.last);
  if (whole == null || numerator == null) return null;
  return whole + numerator / denominator;
}

String _formatAmount(double value) {
  final rounded = value.toStringAsFixed(2);
  return rounded.replaceFirst(RegExp(r'\.?0+$'), '');
}
