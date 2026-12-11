import 'package:flutter/material.dart';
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
  final _expiryController = TextEditingController(text: '18/11/2026');
  int _quantity = 1;
  String _unit = 'pcs';
  String _selectedZone = 'Fridge';
  bool _noExpiry = false;
  bool _saving = false;
  PantryItem? _existingItem;

  static const _zones = ['Fridge', 'Freezer', 'Pantry', 'Spices'];
  static const _units = ['pcs', 'g', 'kg', 'L', 'ml'];

  @override
  void initState() {
    super.initState();
    if (widget.itemId != null) {
      final items = ref.read(pantryProvider).value ?? [];
      final idx = items.indexWhere((i) => i.id == widget.itemId);
      if (idx != -1) {
        final existing = items[idx];
        _existingItem = existing;
        _nameController.text = existing.name;
        _selectedZone = _zones.contains(existing.zone) ? existing.zone : 'Pantry';
        _noExpiry = existing.status == FreshnessStatus.noExpiry;
        final parts = existing.quantity.split(' ');
        if (parts.length == 2) {
          _quantity = int.tryParse(parts[0]) ?? 1;
          if (_units.contains(parts[1])) _unit = parts[1];
        }
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _expiryController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final name = _nameController.text.trim();
    final quantityStr = '$_quantity $_unit';
    final expiryText = _expiryController.text.trim();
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
              children: [
                IconButton.outlined(
                  onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                  icon: const Icon(Icons.remove),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    '$_quantity',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton.outlined(
                  onPressed: () => setState(() => _quantity++),
                  icon: const Icon(Icons.add),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _unit,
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
              decoration: const InputDecoration(
                labelText: 'Expiry date',
                suffixIcon: Icon(Icons.calendar_today),
              ),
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