import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/providers.dart';
import '../../domain/entities.dart';
import '../../domain/usecases/pantry_batch_utils.dart';
import '../widgets/primary_button.dart';
import '../widgets/shared_components.dart';

class ItemDetailScreen extends ConsumerWidget {
  final String itemId;

  const ItemDetailScreen({super.key, required this.itemId});

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    PantryItem item,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete this item?'),
        content: Text('Remove "${item.name}" from your pantry?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (ok == true && context.mounted) {
      context.pop();
      await ref.read(pantryRepositoryProvider).remove(item.id);
      await ref.read(favoritesRepositoryProvider).removeFavorite(item.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(pantryProvider).value ?? [];
    final index = items.indexWhere((i) => i.id == itemId);

    if (index == -1) {
      return Scaffold(
        appBar: AppBar(title: const Text('Item Detail')),
        body: const Center(child: Text('Item not found')),
      );
    }

    final item = items[index];
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(item.name),
        actions: [
          IconButton(
            tooltip: item.isFavorite ? 'Unmark staple' : 'Mark as staple',
            icon: Icon(
              item.isFavorite ? Icons.star : Icons.star_border,
              color: item.isFavorite ? scheme.tertiary : null,
            ),
            onPressed: () =>
                ref.read(favoritesRepositoryProvider).toggleFavorite(item),
          ),
          IconButton(
            tooltip: 'Edit item',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push('/edit-item/${item.id}'),
          ),
          IconButton(
            tooltip: 'Delete item',
            icon: Icon(Icons.delete_outline, color: scheme.error),
            onPressed: () => _confirmDelete(context, ref, item),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Chip(label: Text(item.zone)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const SectionTitle(title: 'DETAILS'),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.scale_outlined),
                    title: const Text('Quantity'),
                    trailing: Text(
                      item.quantity,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  if (item.batches.length > 1)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.inventory_2_outlined),
                      title: const Text('Stock batches'),
                      subtitle: Text(formatBatchSummary(item)),
                    ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.schedule),
                    title: const Text('Latest batch freshness'),
                    trailing: Text(
                      latestBatchExpiryLabel(item),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: item.isFavorite ? 'Unmark Staple' : 'Mark as Staple',
            icon: item.isFavorite ? Icons.star : Icons.star_border,
            isOutlined: true,
            onPressed: () =>
                ref.read(favoritesRepositoryProvider).toggleFavorite(item),
          ),
          const SizedBox(height: 8),
          PrimaryButton(
            label: 'Edit Item',
            icon: Icons.edit,
            onPressed: () => context.push('/edit-item/${item.id}'),
          ),
        ],
      ),
    );
  }
}