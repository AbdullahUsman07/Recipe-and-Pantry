import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:recipe_pantry/data/app_providers.dart';
import '../../data/sample_data.dart';
import '../widgets/app_card.dart';
import '../widgets/primary_button.dart';
import '../widgets/shared_components.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pantryItems = ref.watch(pantryProvider);
    final recipes = ref.watch(recipesProvider);
    final expiringItems = pantryItems.take(4).toList();
    final cookNowRecipes = recipes.take(2).toList();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Chip(
              label: const Text('SYNCED', style: TextStyle(fontSize: 11)),
              backgroundColor: scheme.primaryContainer,
              visualDensity: VisualDensity.compact,
            ),
          ),
          IconButton(
            tooltip: 'Settings & Credits',
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionTitle(
            title: 'EXPIRING SOON (${expiringItems.length})',
            actionLabel: 'See all',
            onAction: () => context.go('/pantry'),
          ),
          if (expiringItems.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Nothing in your pantry yet. Tap "Add an item" below to get started.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            )
          else
          ...expiringItems.map((item) {
            final isExpired = item.status == FreshnessStatus.expired;
            return AppCard(
              title: item.isFavorite ? '★ ${item.name}' : item.name,
              subtitle: '${item.quantity} • ${item.zone}',
              icon: isExpired ? Icons.error_outline : Icons.schedule,
              iconColor: isExpired ? scheme.error : scheme.tertiary,
              trailing: Chip(
                label: Text(
                  isExpired
                      ? 'EXPIRED'
                      : item.expiryLabel.replaceFirst('Expires in ', ''),
                  style: TextStyle(
                    fontSize: 12,
                    color: isExpired ? scheme.onErrorContainer : null,
                  ),
                ),
                backgroundColor: isExpired ? scheme.errorContainer : null,
              ),
              onTap: () => context.push('/item-detail/${item.id}'),
            );
          }),
          const SizedBox(height: 16),
          SectionTitle(
            title: 'COOK NOW — USES WHAT EXPIRES FIRST',
            actionLabel: 'All recipes',
            onAction: () => context.go('/recipes'),
          ),
          ...cookNowRecipes.map(
            (recipe) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => context.push('/recipe-detail/${recipe.id}'),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ImagePlaceholder(
                        icon: Icons.dinner_dining,
                        aspectRatio: 16 / 7,
                        badgeText: '${recipe.matchPercent}% match',
                      ),
                      const SizedBox(height: 8),
                      Text(
                        recipe.title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${recipe.matchPercent}% match • missing ${recipe.missingIngredients.length}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          PrimaryButton(
            label: 'Scan a Barcode',
            icon: Icons.qr_code_scanner,
            onPressed: () => context.push('/scan'),
          ),
          const SizedBox(height: 8),
          PrimaryButton(
            label: 'Add an item',
            icon: Icons.add,
            isOutlined: true,
            onPressed: () => context.push('/add-item'),
          ),
          const AttributionFooter(),
        ],
      ),
    );
  }
}
