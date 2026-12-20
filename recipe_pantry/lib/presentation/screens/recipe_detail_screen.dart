import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/spacing.dart';
import '../../app/providers.dart';
import '../../domain/entities.dart';
import '../../domain/usecases/recipe_deduction.dart';
import '../widgets/primary_button.dart';
import '../widgets/screen_body.dart';
import '../widgets/shared_components.dart';

class RecipeDetailScreen extends ConsumerWidget {
  final String recipeId;

  const RecipeDetailScreen({super.key, required this.recipeId});

  List<(String name, String qty)> _ingredientsFor(RecipeItem recipe) {
    if (recipe.ingredients.isNotEmpty) return recipe.ingredients;
    return [
      ...recipe.inPantryIngredients.map((name) => (name, 'to taste')),
      ...recipe.missingIngredients,
    ];
  }

  Future<void> _toggleFavorite(
    BuildContext context,
    WidgetRef ref,
    RecipeItem recipe,
    bool isFavorite,
  ) async {
    try {
      await ref
          .read(myRecipesRepositoryProvider)
          .setFavorite(recipe, !isFavorite);
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update favorite: $error')),
      );
    }
  }

  Future<void> _prepareRecipe(
    BuildContext context,
    WidgetRef ref,
    RecipeItem recipe,
    List<PantryItem> pantryItems,
  ) async {
    final candidates = buildDeductionCandidates(
      ingredients: _ingredientsFor(recipe),
      pantryItems: pantryItems,
    );
    final deductions = await showDialog<List<PantryDeduction>>(
      context: context,
      builder: (context) => _DeductionPreviewDialog(candidates: candidates),
    );
    if (deductions == null || !context.mounted) return;
    if (deductions.isEmpty) {
      try {
        await ref.read(myRecipesRepositoryProvider).markPrepared(recipe);
      } catch (error) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not save preparation history: $error'),
          ),
        );
        return;
      }
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Recipe added to prepared history; pantry unchanged.'),
        ),
      );
      return;
    }

    final Set<String> depletedIds;
    try {
      depletedIds =
          await ref.read(pantryRepositoryProvider).deductFromPantry(deductions);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not prepare recipe: $e')),
      );
      return;
    }

    Object? historyError;
    try {
      await ref.read(myRecipesRepositoryProvider).markPrepared(recipe);
    } catch (e) {
      historyError = e;
    }

    try {
      for (final itemId in depletedIds) {
        await ref.read(favoritesRepositoryProvider).removeFavorite(itemId);
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text([
            'Pantry updated, but a depleted favorite could not be removed: $e',
            if (historyError != null)
              'Preparation history could not be saved: $historyError',
          ].join(' ')),
        ),
      );
      return;
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          historyError == null
              ? 'Pantry updated. Ready to prepare!'
              : 'Pantry updated, but preparation history could not be saved: $historyError',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipeAsync = ref.watch(recipeDetailProvider(recipeId));
    final savedRecipes =
        ref.watch(myRecipeEntriesProvider).value ?? const <MyRecipeEntry>[];
    final currentRecipe = recipeAsync.value;
    final isFavorite = savedRecipes.any(
      (entry) => entry.recipe.id == recipeId && entry.isFavorite,
    );
    final pantryItems = ref.watch(pantryProvider).value ?? const <PantryItem>[];
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Detail'),
        actions: [
          IconButton(
            tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? scheme.error : null,
            ),
            onPressed: currentRecipe == null
                ? null
                : () =>
                      _toggleFavorite(context, ref, currentRecipe, isFavorite),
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
                  Text(
                    'Could not load recipe: $e', textAlign: TextAlign.center,
                  ),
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
                const SizedBox(height: Gap.s),
                PrimaryButton(
                  label: 'Prepare It',
                  icon: Icons.restaurant,
                  onPressed: () =>
                      _prepareRecipe(context, ref, recipe, pantryItems),
                ),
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

class _DeductionPreviewDialog extends StatefulWidget {
  final List<DeductionCandidate> candidates;

  const _DeductionPreviewDialog({required this.candidates});

  @override
  State<_DeductionPreviewDialog> createState() =>
      _DeductionPreviewDialogState();
}

class _DeductionPreviewDialogState extends State<_DeductionPreviewDialog> {
  final _formKey = GlobalKey<FormState>();
  late final List<_DeductionDraft> _drafts;

  @override
  void initState() {
    super.initState();
    _drafts = widget.candidates.map(_DeductionDraft.new).toList();
  }

  @override
  void dispose() {
    for (final draft in _drafts) {
      draft.amountController.dispose();
    }
    super.dispose();
  }

  void _confirm() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      _drafts
          .where((draft) => draft.selected)
          .map(
            (draft) => PantryDeduction(
              itemId: draft.candidate.pantryItem!.id,
              ingredientName: draft.candidate.ingredientName,
              amount: double.parse(draft.amountController.text.trim()),
              unit: draft.candidate.pantryUnit!,
            ),
          )
          .toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Confirm deductions'),
      content: SizedBox(
        width: 560,
        height: MediaQuery.sizeOf(context).height * 0.6,
        child: Form(
          key: _formKey,
          child: ListView.separated(
            itemCount: _drafts.length,
            separatorBuilder: (_, _) => const SizedBox(height: Gap.s),
            itemBuilder: (context, index) {
              final draft = _drafts[index];
              final candidate = draft.candidate;
              final canDeduct = candidate.pantryItem != null &&
                  candidate.pantryUnit != null &&
                  candidate.availableAmount > 0;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(Gap.s),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: draft.selected,
                        onChanged: canDeduct
                            ? (selected) => setState(
                                  () => draft.selected = selected ?? false,
                                )
                            : null,
                        title: Text(candidate.ingredientName),
                        subtitle: Text(
                          '${candidate.recipeMeasure} • ${candidate.details}',
                        ),
                      ),
                      if (canDeduct)
                        TextFormField(
                          controller: draft.amountController,
                          enabled: draft.selected,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText:
                                'Amount to deduct (${candidate.pantryUnit})',
                            helperText:
                                'Available: ${formatDeductionAmount(candidate.availableAmount, candidate.pantryUnit!)}',
                          ),
                          validator: (value) {
                            if (!draft.selected) return null;
                            final amount = double.tryParse(
                              (value ?? '').trim(),
                            );
                            if (amount == null || amount <= 0) {
                              return 'Enter an amount above 0 or skip this item';
                            }
                            if (amount > candidate.availableAmount) {
                              return 'Only ${formatDeductionAmount(candidate.availableAmount, candidate.pantryUnit!)} is available';
                            }
                            return null;
                          },
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          onPressed: _confirm,
          icon: const Icon(Icons.restaurant),
          label: const Text('Prepare It'),
        ),
      ],
    );
  }
}

class _DeductionDraft {
  final DeductionCandidate candidate;
  final TextEditingController amountController;
  bool selected;

  _DeductionDraft(this.candidate)
      : amountController = TextEditingController(
          text: candidate.suggestedAmount == null
              ? ''
              : formatDeductionAmount(
                  candidate.suggestedAmount!,
                  candidate.pantryUnit!,
                ).split(' ').first,
        ),
        selected = candidate.suggestedAmount != null;
}
