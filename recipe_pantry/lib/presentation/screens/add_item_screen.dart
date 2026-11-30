import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../data/sample_data.dart';
import '../widgets/primary_button.dart';
import '../widgets/shared_components.dart';

class AddItemScreen extends StatefulWidget {
  const AddItemScreen({super.key});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _nameController = TextEditingController(text: 'Chicken Breast');
  int _quantity = 1;
  String _unit = 'pcs';
  String _selectedZone = 'Fridge';
  bool _noExpiry = false;

  static const _zones = ['Fridge', 'Freezer', 'Pantry', 'Spices'];
  static const _units = ['pcs', 'g', 'kg', 'L', 'ml'];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
        title: const Text('Add item'),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('Save', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionTitle(title: 'NAME (REQUIRED)'),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              hintText: 'e.g., Chicken Breast, Milk',
              prefixIcon: Icon(Icons.search),
            ),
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
            enabled: !_noExpiry,
            initialValue: '18/11/2026',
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
            label: 'Save Item',
            icon: Icons.check,
            onPressed: () => context.pop(),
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
    );
  }
}