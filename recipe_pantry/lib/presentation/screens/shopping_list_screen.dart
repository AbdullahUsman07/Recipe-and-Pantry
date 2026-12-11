import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/spacing.dart';
import '../../data/app_providers.dart';
import '../widgets/primary_button.dart';
import '../widgets/screen_body.dart';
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

  Future<void> _addNewItem() async {
    final text = _addController.text.trim();
    if (text.isEmpty) return;
    try {
      await ref.read(shoppingRepositoryProvider).add(text);
      _addController.clear();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final shoppingAsync = ref.watch(shoppingListProvider);
    final items = shoppingAsync.value ?? [];
    final toBuy = items.where((e) => !e.checked).toList();
    final inTrolley = items.where((e) => e.checked).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping list'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: Gap.m),
            child: Chip(
              label: Text('${inTrolley.length} of ${items.length} checked'),
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
      body: ScreenBody(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Gap.m, Gap.s, Gap.m, Gap.s),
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
              child: shoppingAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Could not load: $e'),
                      const SizedBox(height: Gap.s),
                      FilledButton(
                        onPressed: () => ref.invalidate(shoppingListProvider),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
                data: (allItems) {
                  if (allItems.isEmpty) {
                    return const Center(
                      child: Text(
                        'Your shopping list is empty. Add an item above.',
                      ),
                    );
                  }
                  return ListView(
                    padding: const EdgeInsets.symmetric(horizontal: Gap.m),
                    children: [
                      SectionTitle(title: 'TO BUY (${toBuy.length})'),
                      ...toBuy.map(
                        (item) => Card(
                          margin: const EdgeInsets.only(bottom: Gap.s),
                          child: CheckboxListTile(
                            controlAffinity: ListTileControlAffinity.leading,
                            value: false,
                            onChanged: (_) => ref
                                .read(shoppingRepositoryProvider)
                                .toggle(item),
                            title: Text(
                              item.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(item.quantity),
                            secondary: item.fromRecipe
                                ? Chip(
                                    label: Text(
                                      'RECIPE',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall,
                                    ),
                                    backgroundColor: scheme.secondaryContainer,
                                    visualDensity: VisualDensity.compact,
                                  )
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(height: Gap.s),
                      SectionTitle(
                        title: 'IN THE TROLLEY (${inTrolley.length})',
                      ),
                      ...inTrolley.map(
                        (item) => Card(
                          margin: const EdgeInsets.only(bottom: Gap.s),
                          child: CheckboxListTile(
                            controlAffinity: ListTileControlAffinity.leading,
                            value: true,
                            onChanged: (_) => ref
                                .read(shoppingRepositoryProvider)
                                .toggle(item),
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
                      const SizedBox(height: Gap.m),
                    ],
                  );
                },
              ),
            ),
            if (inTrolley.isNotEmpty)
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(Gap.m),
                  child: PrimaryButton(
                    label: 'Move ${inTrolley.length} checked items to pantry',
                    icon: Icons.kitchen,
                    onPressed: () async {
                      final count = inTrolley.length;
                      await ref
                          .read(pantryRepositoryProvider)
                          .addFromShopping(inTrolley);
                      await ref
                          .read(shoppingRepositoryProvider)
                          .removeChecked();
                      if (!context.mounted) return;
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
      ),
    );
  }
}