import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/app_providers.dart';
import '../widgets/primary_button.dart';
import '../widgets/shared_components.dart';

class ShoppingListScreen extends ConsumerStatefulWidget {
  const ShoppingListScreen({super.key});

  @override
  ConsumerState<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends ConsumerState<ShoppingListScreen> {
  final _addController = TextEditingController();

  @override
  void dispose() {
    _addController.dispose();
    super.dispose();
  }

  void _addNewItem() {
    final text = _addController.text.trim();
    if (text.isEmpty) return;
    ref.read(shoppingListProvider.notifier).add(text);
    _addController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final items = ref.watch(shoppingListProvider);
    final toBuy = items.where((e) => !e.checked).toList();
    final inTrolley = items.where((e) => e.checked).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping list'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Chip(
              label: Text('${inTrolley.length} of ${items.length} checked'),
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
            child: items.isEmpty
                ? const Center(
                    child: Text('Your shopping list is empty. Add an item above.'),
                  )
                : ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      SectionTitle(title: 'TO BUY (${toBuy.length})'),
                      ...toBuy.map(
                        (item) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: CheckboxListTile(
                            controlAffinity: ListTileControlAffinity.leading,
                            value: false,
                            onChanged: (_) => ref
                                .read(shoppingListProvider.notifier)
                                .toggle(item.id),
                            title: Text(
                              item.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(item.quantity),
                            secondary: item.fromRecipe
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
                      SectionTitle(
                          title: 'IN THE TROLLEY (${inTrolley.length})'),
                      ...inTrolley.map(
                        (item) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: CheckboxListTile(
                            controlAffinity: ListTileControlAffinity.leading,
                            value: true,
                            onChanged: (_) => ref
                                .read(shoppingListProvider.notifier)
                                .toggle(item.id),
                            title: Text(
                              item.name,
                              style: TextStyle(
                                decoration: TextDecoration.lineThrough,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            subtitle: Text(item.quantity),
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
                    final count = inTrolley.length;
                    ref.read(pantryProvider.notifier).addFromShopping(inTrolley);
                    ref.read(shoppingListProvider.notifier).removeChecked();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Moved $count items to Pantry'),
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