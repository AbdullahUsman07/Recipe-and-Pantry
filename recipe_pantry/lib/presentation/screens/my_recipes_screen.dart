import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/spacing.dart';
import '../../data/app_providers.dart';
import '../../data/sample_data.dart';
import '../widgets/screen_body.dart';

class MyRecipesScreen extends ConsumerWidget {
  const MyRecipesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipesAsync = ref.watch(myRecipeEntriesProvider);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My recipes'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'All'),
              Tab(text: 'Favorites'),
              Tab(text: 'Prepared'),
            ],
          ),
        ),
        body: ScreenBody(
          maxWidth: 1000,
          child: recipesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(Gap.m),
                child: Text('Could not load My Recipes: $error'),
              ),
            ),
            data: (entries) => TabBarView(
              children: [
                _MyRecipeList(entries: entries),
                _MyRecipeList(
                  entries: entries.where((entry) => entry.isFavorite).toList(),
                  emptyMessage: 'No favorite recipes yet.',
                ),
                _MyRecipeList(
                  entries: entries.where((entry) => entry.isPrepared).toList(),
                  emptyMessage: 'Prepared recipes will appear here.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MyRecipeList extends ConsumerWidget {
  final List<MyRecipeEntry> entries;
  final String emptyMessage;

  const _MyRecipeList({
    required this.entries,
    this.emptyMessage = 'Save or prepare a recipe to add it to My Recipes.',
  });

  Future<void> _toggleFavorite(
    BuildContext context,
    WidgetRef ref,
    MyRecipeEntry entry,
  ) async {
    try {
      await ref
          .read(myRecipesRepositoryProvider)
          .setFavorite(entry.recipe, !entry.isFavorite);
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update favorite: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (entries.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(Gap.l),
          child: Text(
            emptyMessage,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(Gap.m),
      itemCount: entries.length,
      separatorBuilder: (_, _) => const SizedBox(height: Gap.s),
      itemBuilder: (context, index) {
        final entry = entries[index];
        final recipe = entry.recipe;
        final scheme = Theme.of(context).colorScheme;
        final lastPreparedAt = entry.lastPreparedAt;
        final preparedText = entry.isPrepared
            ? [
                'Prepared ${entry.preparedCount} '
                    '${entry.preparedCount == 1 ? 'time' : 'times'}',
                if (lastPreparedAt != null)
                  MaterialLocalizations.of(context)
                      .formatMediumDate(lastPreparedAt),
              ].join(' · ')
            : null;
        return Card(
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: Gap.m,
              vertical: Gap.s,
            ),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 64,
                height: 64,
                child: recipe.imageUrl == null
                    ? ColoredBox(
                        color: scheme.secondaryContainer,
                        child: Icon(
                          Icons.restaurant_menu,
                          color: scheme.onSecondaryContainer,
                        ),
                      )
                    : Image.network(
                        recipe.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => ColoredBox(
                          color: scheme.secondaryContainer,
                          child: Icon(
                            Icons.restaurant_menu,
                            color: scheme.onSecondaryContainer,
                          ),
                        ),
                      ),
              ),
            ),
            title: Text(
              recipe.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              ['${recipe.category} • ${recipe.area}', ?preparedText].join('\n'),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: entry.isFavorite
                ? IconButton(
                    tooltip: 'Remove from favorites',
                    icon: Icon(Icons.favorite, color: scheme.error),
                    onPressed: () => _toggleFavorite(context, ref, entry),
                  )
                : null,
            onTap: () => context.push('/recipe-detail/${recipe.id}'),
          ),
        );
      },
    );
  }
}
