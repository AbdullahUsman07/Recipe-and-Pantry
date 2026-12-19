import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/spacing.dart';
import '../../data/app_providers.dart';
import '../../data/sample_data.dart';
import '../widgets/screen_body.dart';
import '../widgets/shared_components.dart';

class RecipesScreen extends ConsumerStatefulWidget {
  const RecipesScreen({super.key});

  @override
  ConsumerState<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends ConsumerState<RecipesScreen> {
  String _query = '';
  String _selectedCategory = 'Pantry';
  static const _categories = [
    'Pantry',
    'Chicken',
    'Dessert',
    'Vegetarian',
    'Beef',
  ];

  Widget _buildRecipeCard(
    BuildContext context,
    RecipeItem recipe,
    ColorScheme scheme,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: Gap.m),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push('/recipe-detail/${recipe.id}'),
        child: Padding(
          padding: const EdgeInsets.all(Gap.m),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 64,
                  height: 64,
                  color: scheme.secondaryContainer,
                  child: recipe.imageUrl != null
                      ? Image.network(
                          recipe.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Icon(
                            Icons.restaurant_menu,
                            color: scheme.onSecondaryContainer,
                          ),
                        )
                      : Icon(
                          Icons.restaurant_menu,
                          color: scheme.onSecondaryContainer,
                        ),
                ),
              ),
              const SizedBox(width: Gap.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      recipe.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      recipe.usesSummary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${recipe.availableCount} of ${recipe.totalIngredients} ingredients • missing ${recipe.missingIngredients.length}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Gap.s),
              Chip(
                label: Text(
                  '${recipe.matchPercent}%',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                backgroundColor: scheme.primaryContainer,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final queryKey = RecipeQuery(search: _query, category: _selectedCategory);
    final recipesAsync = ref.watch(filteredRecipesProvider(queryKey));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipes'),
        actions: [
          IconButton(
            tooltip: 'My recipes',
            icon: const Icon(Icons.bookmarks_outlined),
            onPressed: () => context.push('/my-recipes'),
          ),
          Padding(
            padding: const EdgeInsets.only(right: Gap.m),
            child: ActionChip(
              tooltip: 'Visit TheMealDB',
              label: Text(
                recipesAsync.hasError ? 'OFFLINE' : 'THEMEALDB',
                style: Theme.of(context).textTheme.labelSmall,
              ),
              backgroundColor: recipesAsync.hasError
                  ? scheme.errorContainer
                  : scheme.primaryContainer,
              visualDensity: VisualDensity.compact,
              onPressed: () => openExternalWebsite(
                context,
                Uri.https('www.themealdb.com'),
              ),
            ),
          ),
        ],
      ),
      body: ScreenBody(
        maxWidth: 1000,
        child: ListView(
          padding: const EdgeInsets.all(Gap.m),
          children: [
            TextField(
              decoration: const InputDecoration(
                hintText: 'Search recipes...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (val) => setState(() => _query = val),
            ),
            const SizedBox(height: Gap.m),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _categories.map((cat) {
                  return Padding(
                    padding: const EdgeInsets.only(right: Gap.s),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: _selectedCategory == cat,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = cat),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: Gap.s),
            SectionTitle(
              title: _selectedCategory == 'Pantry'
                  ? 'FROM YOUR PANTRY — BEST MATCHES FIRST'
                  : '${_selectedCategory.toUpperCase()} RECIPES',
            ),
            recipesAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(Gap.l),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => Padding(
                padding: const EdgeInsets.symmetric(vertical: Gap.l),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Could not load: $e', textAlign: TextAlign.center),
                      const SizedBox(height: Gap.s),
                      FilledButton(
                        onPressed: () =>
                            ref.invalidate(filteredRecipesProvider(queryKey)),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
              data: (filteredRecipes) {
                if (filteredRecipes.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: Gap.l),
                    child: Center(child: Text('No matching recipes found.')),
                  );
                }
                return LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = constraints.maxWidth > 900
                        ? 3
                        : constraints.maxWidth > 600
                            ? 2
                            : 1;
                    if (cols == 1) {
                      return Column(
                        children: filteredRecipes
                            .map((r) => _buildRecipeCard(context, r, scheme))
                            .toList(),
                      );
                    }
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cols,
                        crossAxisSpacing: Gap.s,
                        mainAxisSpacing: Gap.s,
                        mainAxisExtent: 128,
                      ),
                      itemCount: filteredRecipes.length,
                      itemBuilder: (context, i) => _buildRecipeCard(
                        context,
                        filteredRecipes[i],
                        scheme,
                      ),
                    );
                  },
                );
              },
            ),
            const AttributionFooter(),
          ],
        ),
      ),
    );
  }
}
