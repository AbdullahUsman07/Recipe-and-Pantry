import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:recipe_pantry/data/app_providers.dart';
import '../widgets/shared_components.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RecipesScreen extends ConsumerStatefulWidget {
  const RecipesScreen({super.key});

  @override
  ConsumerState<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends ConsumerState<RecipesScreen> {
  String _query = '';
  String _selectedCategory = 'Pantry';
  static const _categories = ['Pantry', 'Chicken', 'Dessert', 'Vegan', 'Beef'];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final recipes = ref.watch(recipesProvider);
    final filteredRecipes = recipes.where((r) {
      final matchesSearch =
          _query.isEmpty ||
          r.title.toLowerCase().contains(_query.toLowerCase());
      final matchesCategory =
          _selectedCategory == 'Pantry' || r.category == _selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipes'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Chip(
              label: const Text('ONLINE', style: TextStyle(fontSize: 11)),
              backgroundColor: scheme.primaryContainer,
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            decoration: const InputDecoration(
              hintText: 'Search recipes...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (val) => setState(() => _query = val),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories.map((cat) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: _selectedCategory == cat,
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          const SectionTitle(title: 'FROM YOUR PANTRY — EXPIRING ITEMS FIRST'),
          if (filteredRecipes.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: Text('No matching recipes found.')),
            )
          else
            ...filteredRecipes.map(
              (recipe) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => context.push('/recipe-detail/${recipe.id}'),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: scheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.restaurant_menu,
                            color: scheme.onSecondaryContainer,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                recipe.title,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                recipe.usesSummary,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${recipe.availableCount} of ${recipe.totalIngredients} ingredients • missing ${recipe.missingIngredients.length}',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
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
              ),
            ),
          const AttributionFooter(),
        ],
      ),
    );
  }
}
