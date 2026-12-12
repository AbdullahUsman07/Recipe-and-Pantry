import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/spacing.dart';
import '../../data/app_providers.dart';
import '../widgets/primary_button.dart';
import '../widgets/screen_body.dart';
import '../widgets/shared_components.dart';

class RecipeDetailScreen extends ConsumerWidget {
  final String recipeId;

  const RecipeDetailScreen({super.key, required this.recipeId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipeAsync = ref.watch(recipeDetailProvider(recipeId));
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Detail'),
        actions: [
          IconButton(
            tooltip: 'Bookmark offline',
            icon: const Icon(Icons.bookmark_border),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Recipe cached for this session'),
                ),
              );
            },
          ),
        ],
      ),
      body: ScreenBody(
        child: recipeAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(Gap.m),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Could not load recipe: $e', textAlign: TextAlign.center),
                  const SizedBox(height: Gap.s),
                  FilledButton(
                    onPressed: () =>
                        ref.invalidate(recipeDetailProvider(recipeId)),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
          data: (recipe) {
            if (recipe == null) {
              return const Center(child: Text('Recipe not found'));
            }
            return ListView(
              padding: const EdgeInsets.all(Gap.m),
              children: [
                if (recipe.imageUrl != null)
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: AspectRatio(
                          aspectRatio: 16 / 9,
                          child: Image.network(
                            recipe.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => ImagePlaceholder(
                              icon: Icons.restaurant,
                              badgeText: '${recipe.matchPercent}% match',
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
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ),
                      ),
                    ],
                  )
                else
                  ImagePlaceholder(
                    icon: Icons.restaurant,
                    badgeText: '${recipe.matchPercent}% match',
                  ),
                const SizedBox(height: Gap.m),
                Text(
                  recipe.title,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  '${recipe.category} • ${recipe.area} • ${recipe.totalIngredients} ingredients',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: Gap.m),
                SectionTitle(
                  title:
                      'IN YOUR PANTRY (${recipe.inPantryIngredients.length})',
                ),
                if (recipe.inPantryIngredients.isEmpty)
                  Text(
                    'None of the ingredients are currently in your pantry.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  )
                else
                  Wrap(
                    spacing: Gap.s,
                    runSpacing: Gap.s,
                    children: recipe.inPantryIngredients
                        .map(
                          (ing) => Chip(
                            avatar: Icon(
                              Icons.check,
                              size: 16,
                              color: scheme.primary,
                            ),
                            label: Text(ing),
                          ),
                        )
                        .toList(),
                  ),
                const SizedBox(height: Gap.m),
                SectionTitle(
                  title: 'MISSING (${recipe.missingIngredients.length})',
                ),
                ...recipe.missingIngredients.map(
                  (item) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.shopping_cart_outlined,
                      color: scheme.error,
                    ),
                    title: Text(item.$1),
                    trailing: Text(
                      item.$2,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                if (recipe.missingIngredients.isNotEmpty) ...[
                  const SizedBox(height: Gap.s),
                  PrimaryButton(
                    label:
                        'Add ${recipe.missingIngredients.length} missing to shopping list',
                    icon: Icons.add_shopping_cart,
                    onPressed: () async {
                      await ref
                          .read(shoppingRepositoryProvider)
                          .addMissingIngredients(recipe.missingIngredients);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Missing ingredients added to Shopping List',
                          ),
                        ),
                      );
                      context.go('/shopping-list');
                    },
                  ),
                ],
                const SizedBox(height: Gap.l),
                const SectionTitle(title: 'INSTRUCTIONS'),
                Text(
                  recipe.instructions,
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(height: 1.5),
                ),
                const AttributionFooter(),
              ],
            );
          },
        ),
      ),
    );
  }
}
