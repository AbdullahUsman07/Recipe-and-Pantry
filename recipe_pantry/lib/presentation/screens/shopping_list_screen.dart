import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../data/sample_data.dart';
import '../widgets/primary_button.dart';
import '../widgets/shared_components.dart';

class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({super.key});

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  final _addController = TextEditingController();
  late List<ShoppingItem> _items;

  @override
  void initState() {
    super.initState();
    _items = List.of(sampleShoppingItems);
  }

  @override
  void dispose() {
    _addController.dispose();
    super.dispose();
  }

  void _toggleItem(int index) {
    final current = _items[index];
    setState(() {
      _items[index] = ShoppingItem(
        id: current.id,
        name: current.name,
        quantity: current.quantity,
        fromRecipe: current.fromRecipe,
        checked: !current.checked,
      );
    });
  }

  void _addNewItem() {
    final text = _addController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _items.insert(
        0,
        ShoppingItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: text,
          quantity: '1 pc',
          fromRecipe: false,
        ),
      );
      _addController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final toBuy = _items
        .asMap()
        .entries
        .where((e) => !e.value.checked)
        .toList();
    final inTrolley = _items
        .asMap()
        .entries
        .where((e) => e.value.checked)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping list'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Chip(
              label: Text('${inTrolley.length} of ${_items.length} checked'),
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _addController,
              onSubmitted: (_) => _addNewItem(),
              decoration: InputDecoration(
                hintText: 'Add an item...',
                prefixIcon: const Icon(Icons.add),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: _addNewItem,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                SectionTitle(title: 'TO BUY (${toBuy.length})'),
                ...toBuy.map(
                  (entry) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: CheckboxListTile(
                      controlAffinity: ListTileControlAffinity.leading,
                      value: false,
                      onChanged: (_) => _toggleItem(entry.key),
                      title: Text(
                        entry.value.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(entry.value.quantity),
                      secondary: entry.value.fromRecipe
                          ? Chip(
                              label: const Text(
                                'RECIPE',
                                style: TextStyle(fontSize: 10),
                              ),
                              backgroundColor: scheme.secondaryContainer,
                              visualDensity: VisualDensity.compact,
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SectionTitle(title: 'IN THE TROLLEY (${inTrolley.length})'),
                ...inTrolley.map(
                  (entry) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: CheckboxListTile(
                      controlAffinity: ListTileControlAffinity.leading,
                      value: true,
                      onChanged: (_) => _toggleItem(entry.key),
                      title: Text(
                        entry.value.name,
                        style: TextStyle(
                          decoration: TextDecoration.lineThrough,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      subtitle: Text(entry.value.quantity),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
          if (inTrolley.isNotEmpty)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: PrimaryButton(
                  label: 'Move ${inTrolley.length} checked items to pantry',
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Moved ${inTrolley.length} items to Pantry',
                        ),
                      ),
                    );
                    context.go('/pantry');
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
