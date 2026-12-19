import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/app_providers.dart';
import '../../data/sample_data.dart';
import '../widgets/primary_button.dart';
import '../widgets/shared_components.dart';

class AddItemScreen extends ConsumerStatefulWidget {
  final String? itemId;

  const AddItemScreen({super.key, this.itemId});

  @override
  ConsumerState<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends ConsumerState<AddItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  late final TextEditingController _expiryController;
  String _unit = 'pcs';
  String _selectedZone = 'Fridge';
  bool _noExpiry = false;
  bool _saving = false;
  PantryItem? _existingItem;

  static const _zones = ['Fridge', 'Freezer', 'Pantry', 'Spices'];
  static const _units = ['pcs', 'g', 'kg', 'L', 'ml'];

  String _formatQuantity(double qty) =>
      qty == qty.truncateToDouble() ? qty.toInt().toString() : qty.toString();

  double? get _parsedQuantity => double.tryParse(_quantityController.text.trim());

  void _stepQuantity(int delta) {
    final current = _parsedQuantity ?? 1;
    final next = current + delta;
    if (next <= 0) return;
    setState(() {
      _quantityController.text = _formatQuantity(next);
    });
  }

  DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  DateTime? _parseDate(String input) {
    final parts = input.trim().split('/');
    if (parts.length != 3) return null;
    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) return null;
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    final parsed = DateTime(year, month, day);
    if (parsed.year != year || parsed.month != month || parsed.day != day) {
      return null;
    }
    return parsed;
  }

  Future<void> _showExpiredDateDialog() {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Expired item'),
        content: const Text(
          "You can't enter expired items in the pantry. Please pick today or a future date.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickExpiryDate() async {
    final today = _today();
    final current = _parseDate(_expiryController.text);
    final initialDate = (current != null && !current.isBefore(today))
        ? current
        : today;

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(today.year + 20),
    );
    if (picked == null || !mounted) return;

    if (picked.isBefore(today)) {
      await _showExpiredDateDialog();
      return;
    }

    setState(() {
      _expiryController.text = _formatDate(picked);
    });
  }

  @override
  void initState() {
    super.initState();
    _expiryController = TextEditingController(text: _formatDate(_today()));
    if (widget.itemId != null) {
      final items = ref.read(pantryProvider).value ?? [];
      final idx = items.indexWhere((i) => i.id == widget.itemId);
      if (idx != -1) {
        final existing = items[idx];
        _existingItem = existing;
        _nameController.text = existing.name;
        _selectedZone = _zones.contains(existing.zone) ? existing.zone : 'Pantry';
        _noExpiry = existing.status == FreshnessStatus.noExpiry;
        if (existing.expiryLabel.startsWith('Expires on ')) {
          final existingDate =
              existing.expiryLabel.replaceFirst('Expires on ', '').trim();
          if (_parseDate(existingDate) != null) {
            _expiryController.text = existingDate;
          }
        }
        final parts = existing.quantity.split(' ');
        if (parts.length == 2) {
          final parsedQty = double.tryParse(parts[0]);
          if (parsedQty != null && parsedQty > 0) {
            _quantityController.text = _formatQuantity(parsedQty);
          }
          if (_units.contains(parts[1])) _unit = parts[1];
        }
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _expiryController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    final expiryText = _expiryController.text.trim();
    if (!_noExpiry && expiryText.isNotEmpty) {
      final parsedExpiry = _parseDate(expiryText);
      if (parsedExpiry != null && parsedExpiry.isBefore(_today())) {
        await _showExpiredDateDialog();
        return;
      }
    }

    setState(() => _saving = true);

    final name = _nameController.text.trim();
    final qtyValue = _parsedQuantity ?? 1;
    final quantityStr = '${_formatQuantity(qtyValue)} $_unit';
    final expiryLabel = _noExpiry || expiryText.isEmpty
        ? 'No expiry date'
        : 'Expires on $expiryText';
    final status =
        _noExpiry ? FreshnessStatus.noExpiry : FreshnessStatus.fresh;

    try {
      final repo = ref.read(pantryRepositoryProvider);
      if (widget.itemId != null && _existingItem != null) {
        await repo.update(
          _existingItem!.copyWith(
            name: name,
            quantity: quantityStr,
            zone: _selectedZone,
            expiryLabel: expiryLabel,
            status: status,
          ),
        );
      } else {
        await repo.add(
          name: name,
          quantity: quantityStr,
          zone: _selectedZone,
          expiryLabel: expiryLabel,
          status: status,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saved')),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.itemId != null;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
        title: Text(isEditing ? 'Edit item' : 'Add item'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Save', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SectionTitle(title: 'NAME (REQUIRED)'),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                hintText: 'e.g., Chicken Breast, Milk',
                prefixIcon: Icon(Icons.search),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Please enter a title' : null,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: sampleIngredientSuggestions.take(4).map((suggestion) {
                return ActionChip(
                  label: Text(suggestion),
                  onPressed: () => setState(() => _nameController.text = suggestion),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const SectionTitle(title: 'QUANTITY & UNIT'),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton.outlined(
                  onPressed: (_parsedQuantity ?? 1) > 1
                      ? () => _stepQuantity(-1)
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 84,
                  child: TextFormField(
                    controller: _quantityController,
                    textAlign: TextAlign.center,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*$')),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Qty',
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                    ),
                    onChanged: (_) => setState(() {}),
                    validator: (v) {
                      final parsed = double.tryParse((v ?? '').trim());
                      if (parsed == null || parsed <= 0) {
                        return '> 0';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.outlined(
                  onPressed: () => _stepQuantity(1),
                  icon: const Icon(Icons.add),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _unit,
                    decoration: const InputDecoration(labelText: 'Unit'),
                    items: _units
                        .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _unit = val);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const SectionTitle(title: 'STORAGE ZONE'),
            Wrap(
              spacing: 8,
              children: _zones.map((zone) {
                return ChoiceChip(
                  label: Text(zone),
                  selected: _selectedZone == zone,
                  onSelected: (_) => setState(() => _selectedZone = zone),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const SectionTitle(title: 'EXPIRY DATE (OPTIONAL)'),
            TextFormField(
              controller: _expiryController,
              enabled: !_noExpiry,
              keyboardType: TextInputType.datetime,
              decoration: InputDecoration(
                labelText: 'Expiry date',
                hintText: _formatDate(_today()),
                suffixIcon: IconButton(
                  tooltip: 'Select expiry date',
                  icon: const Icon(Icons.calendar_today),
                  onPressed: _noExpiry ? null : _pickExpiryDate,
                ),
              ),
              validator: (v) {
                if (_noExpiry || v == null || v.trim().isEmpty) return null;
                if (_parseDate(v) == null) {
                  return 'Please enter a valid date (DD/MM/YYYY)';
                }
                return null;
              },
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _noExpiry,
              title: const Text('This item does not expire'),
              onChanged: (val) => setState(() => _noExpiry = val ?? false),
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: isEditing ? 'Update Item' : 'Save Item',
              icon: Icons.check,
              onPressed: _save,
            ),
            const SizedBox(height: 8),
            PrimaryButton(
              label: 'Fill this in by scanning instead',
              icon: Icons.qr_code_scanner,
              isOutlined: true,
              onPressed: () => context.push('/scan'),
            ),
          ],
        ),
      ),
    );
  }
}