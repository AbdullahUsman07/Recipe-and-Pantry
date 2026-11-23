

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../data/sample_data.dart';
import '../widgets/primary_button.dart';
import '../widgets/shared_components.dart';

class RecipeDetailScreen extends StatelessWidget {
  const RecipeDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final recipe = sampleRecipes.first;
    final scheme = Theme.of(context).colorScheme;


    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Detail'),
        actions: [
          IconButton(
            tooltip: 'Bookmark offline',
            icon: const Icon(Icons.bookmark_border),
            onPressed: (){
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Recipe saved for offline access')),
            );
          }, 
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ImagePlaceholder(
            icon: Icons.restaurant,
            badgeText: '${recipe.matchPercent}% match',
          ),
          const SizedBox(height: 16),
          Text(
            recipe.title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            '${recipe.category} • ${recipe.area} • ${recipe.totalIngredients} ingredients',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 16),
          SectionTitle(
            title: 'IN YOUR PANTRY (${recipe.inPantryIngredients.length})',
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: recipe.inPantryIngredients
                .map(
                  (ing) => Chip(
                    avatar: Icon(Icons.check, size: 16, color: scheme.primary),
                    label: Text(ing),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          SectionTitle(
            title: 'MISSING (${recipe.missingIngredients.length})',
          ),
          ...recipe.missingIngredients.map(
            (item) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.shopping_cart_outlined, color: scheme.error),
              title: Text(item.$1),
              trailing: Text(
                item.$2,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 8),
          PrimaryButton(
            label: 'Add ${recipe.missingIngredients.length} missing to shopping list',
            icon: Icons.add_shopping_cart,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Missing ingredients added to Shopping List')),
              );
              context.go('/shopping-list');
            },
          ),
          const SizedBox(height: 20),
          const SectionTitle(title: 'INSTRUCTIONS'),
          Text(
            recipe.instructions,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
          ),
          const AttributionFooter(),
        ],
      ),
    );
  }
}