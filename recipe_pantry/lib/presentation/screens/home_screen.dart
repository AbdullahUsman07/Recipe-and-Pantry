import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/spacing.dart';
import '../../app/providers.dart';
import '../../domain/entities.dart';
import '../../domain/usecases/pantry_batch_utils.dart';
import '../widgets/app_card.dart';
import '../widgets/primary_button.dart';
import '../widgets/screen_body.dart';
import '../widgets/shared_components.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pantryAsync = ref.watch(pantryProvider);
    final recipesAsync = ref.watch(cookNowRecipesProvider);
    // final user = ref.watch(authStateProvider).value;
    //final cookNowRecipes = recipes.take(2).toList();
    final scheme = Theme.of(context).colorScheme;
    final connectivity = ref.watch(deviceConnectivityProvider);
    final statusLabel = connectivity.when(
      data: (hasConnection) => hasConnection ? 'ONLINE' : 'OFFLINE',
      loading: () => 'CHECKING',
      error: (_, _) => 'UNKNOWN',
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Chip(
              label: Text(
                statusLabel,
                style: Theme.of(context).textTheme.labelSmall,
              ),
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
      body: ScreenBody(
        maxWidth: 1000,
        child: ListView(
          padding: const EdgeInsets.all(Gap.m),
          children: [
            pantryAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(Gap.l),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(Gap.m),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Could not load: $e'),
                      const SizedBox(height: Gap.s),
                      FilledButton(
                        onPressed: () => ref.invalidate(pantryStreamProvider),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
              data: (pantryItems) {
                final expiringItems = pantryItems.take(4).toList();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionTitle(
                      title: 'EXPIRING SOON (${expiringItems.length})',
                      actionLabel: 'See all',
                      onAction: () => context.go('/pantry'),
                    ),
                    if (expiringItems.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(Gap.m),
                          child: Center(
                            child: Text('Nothing here yet. Tap + to add one.'),
                          ),
                        ),
                      )
                    else
                      ...expiringItems.map((item) {
                        final isExpired =
                            item.status == FreshnessStatus.expired;
                        return AppCard(
                          title: item.isFavorite ? '★ ${item.name}' : item.name,
                          subtitle:
                              '${item.batches.length > 1 ? formatBatchSummary(item) : item.quantity} • ${item.zone}',
                          icon: isExpired
                              ? Icons.error_outline
                              : Icons.schedule,
                          iconColor: isExpired ? scheme.error : scheme.tertiary,
                          trailing: Chip(
                            label: Text(
                              isExpired
                                  ? 'EXPIRED'
                                  : item.expiryLabel.replaceFirst(
                                      'Expires in ',
                                      '',
                                    ),
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: isExpired
                                        ? scheme.onErrorContainer
                                        : null,
                                  ),
                            ),
                            backgroundColor: isExpired
                                ? scheme.errorContainer
                                : null,
                          ),
                          onTap: () => context.push('/item-detail/${item.id}'),
                        );
                      }),
                  ],
                );
              },
            ),
            const SizedBox(height: Gap.m),
            SectionTitle(
              title: 'COOK NOW — USES WHAT EXPIRES FIRST',
              actionLabel: 'All recipes',
              onAction: () => context.go('/recipes'),
            ),
            recipesAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(Gap.l),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(Gap.m),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Could not load recipes: $e'),
                      const SizedBox(height: Gap.s),
                      FilledButton(
                        onPressed: () => ref.invalidate(cookNowRecipesProvider),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
              data: (recipes) {
                final cookNowRecipes = recipes.take(2).toList();
                if (cookNowRecipes.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(Gap.m),
                      child: Center(
                        child: Text('Add pantry items to get recipe matches.'),
                      ),
                    ),
                  );
                }
                return Column(
                  children: cookNowRecipes
                      .map(
                        (recipe) => Card(
                          margin: const EdgeInsets.only(bottom: Gap.m),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () =>
                                context.push('/recipe-detail/${recipe.id}'),
                            child: Padding(
                              padding: const EdgeInsets.all(Gap.m),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (recipe.imageUrl != null)
                                    Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          child: AspectRatio(
                                            aspectRatio: 16 / 7,
                                            child: Image.network(
                                              recipe.imageUrl!,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) =>
                                                  ImagePlaceholder(
                                                    icon: Icons.dinner_dining,
                                                    aspectRatio: 16 / 7,
                                                    badgeText:
                                                        '${recipe.matchPercent}% match',
                                                  ),
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          top: Gap.s,
                                          right: Gap.s,
                                          child: Chip(
                                            label: Text(
                                              '${recipe.matchPercent}% match',
                                              style: Theme.of(
                                                context,
                                              ).textTheme.labelSmall,
                                            ),
                                          ),
                                        ),
                                      ],
                                    )
                                  else
                                    ImagePlaceholder(
                                      icon: Icons.dinner_dining,
                                      aspectRatio: 16 / 7,
                                      badgeText:
                                          '${recipe.matchPercent}% match',
                                    ),
                                  const SizedBox(height: Gap.s),
                                  Text(
                                    recipe.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${recipe.matchPercent}% match • missing ${recipe.missingIngredients.length}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: scheme.onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                );
              },
            ),
            const SizedBox(height: Gap.s),
            PrimaryButton(
              label: 'Scan a Barcode',
              icon: Icons.qr_code_scanner,
              onPressed: () => context.push('/scan'),
            ),
            const SizedBox(height: Gap.s),
            PrimaryButton(
              label: 'Add an item',
              icon: Icons.add,
              isOutlined: true,
              onPressed: () => context.push('/add-item'),
            ),
            const AttributionFooter(),
          ],
        ),
      ),
    );
  }
}
