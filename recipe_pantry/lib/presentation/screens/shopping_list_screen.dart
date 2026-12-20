import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/spacing.dart';
import '../../app/providers.dart';
import '../../domain/entities.dart';
import '../../domain/usecases/pantry_batch_utils.dart';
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
  bool _movingItems = false;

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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not save: $e')));
    }
  }

  Future<void> _editItem(ShoppingItem item) async {
    final update = await showDialog<({String name, String quantity})>(
      context: context,
      builder: (context) => _EditShoppingItemDialog(item: item),
    );
    if (update == null || !mounted) return;
    try {
      await ref
          .read(shoppingRepositoryProvider)
          .update(item.copyWith(name: update.name, quantity: update.quantity));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not update item: $e')));
    }
  }

  Future<bool> _removeItem(ShoppingItem item) async {
    try {
      await ref.read(shoppingRepositoryProvider).remove(item.id);
      return true;
    } catch (e) {
      if (!mounted) return false;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not remove item: $e')));
      return false;
    }
  }

  Future<void> _restoreItem(ShoppingItem item) async {
    try {
      await ref.read(shoppingRepositoryProvider).restore(item);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not restore item: $e')));
    }
  }

  void _showUndo(ShoppingItem item) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed ${item.name}'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => _restoreItem(item),
          ),
        ),
      );
  }

  Future<void> _moveCheckedItems(List<ShoppingItem> checkedItems) async {
    final restocks = await showDialog<List<PantryRestock>>(
      context: context,
      builder: (context) => _RestockReviewDialog(items: checkedItems),
    );
    if (restocks == null || !mounted) return;

    setState(() => _movingItems = true);
    try {
      await ref.read(pantryRepositoryProvider).addFromShopping(restocks);
      await ref.read(shoppingRepositoryProvider).removeChecked();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Moved ${checkedItems.length} items to Pantry')),
      );
      context.go('/pantry');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not move items to Pantry: $e')),
      );
    } finally {
      if (mounted) setState(() => _movingItems = false);
    }
  }

  Widget _itemCard(ShoppingItem item) {
    final isChecked = item.checked;
    final scheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: Gap.s),
        padding: const EdgeInsets.only(right: Gap.m),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: scheme.error,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Icons.delete_outline, color: scheme.onError),
      ),
      confirmDismiss: (_) => _removeItem(item),
      onDismissed: (_) => _showUndo(item),
      child: Card(
        margin: const EdgeInsets.only(bottom: Gap.s),
        child: ListTile(
          leading: Checkbox(
            value: isChecked,
            onChanged: (_) => ref.read(shoppingRepositoryProvider).toggle(item),
          ),
          title: Text(
            item.name,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              decoration: isChecked ? TextDecoration.lineThrough : null,
              color: isChecked ? scheme.onSurfaceVariant : null,
            ),
          ),
          subtitle: Text(
            item.fromRecipe ? '${item.quantity} • RECIPE' : item.quantity,
            style: isChecked
                ? TextStyle(color: scheme.onSurfaceVariant)
                : null,
          ),
          trailing: IconButton(
            tooltip: 'Edit item',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _editItem(item),
          ),
          onTap: () => ref.read(shoppingRepositoryProvider).toggle(item),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shoppingAsync = ref.watch(shoppingListProvider);
    final items = shoppingAsync.value ?? [];
    final toBuy = items.where((item) => !item.checked).toList();
    final inTrolley = items.where((item) => item.checked).toList();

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
                    tooltip: 'Add shopping item',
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
                      ...toBuy.map(_itemCard),
                      const SizedBox(height: Gap.s),
                      SectionTitle(
                        title: 'IN THE TROLLEY (${inTrolley.length})',
                      ),
                      ...inTrolley.map(_itemCard),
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
                    label: _movingItems
                        ? 'Moving items...'
                        : 'Move ${inTrolley.length} checked items to pantry',
                    icon: Icons.kitchen,
                    onPressed: _movingItems
                        ? null
                        : () => _moveCheckedItems(inTrolley),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EditShoppingItemDialog extends StatefulWidget {
  final ShoppingItem item;

  const _EditShoppingItemDialog({required this.item});

  @override
  State<_EditShoppingItemDialog> createState() =>
      _EditShoppingItemDialogState();
}

class _EditShoppingItemDialogState extends State<_EditShoppingItemDialog> {
  static const _units = ['pcs', 'g', 'kg', 'L', 'ml', 'cup', 'tbsp', 'tsp'];
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _quantityController;
  late final List<String> _availableUnits;
  late String _unit;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.item.name);
    final parsed = parseQuantity(widget.item.quantity);
    _quantityController = TextEditingController(
      text: parsed == null ? '' : _formatQuantity(parsed.amount),
    );
    final savedUnit = parsed?.unit ?? 'pcs';
    _availableUnits = _units.contains(savedUnit)
        ? _units
        : [..._units, savedUnit];
    _unit = savedUnit;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  static String _formatQuantity(double value) =>
      value == value.truncateToDouble()
      ? value.toInt().toString()
      : value.toString();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Edit ${widget.item.name}'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              autofocus: true,
              controller: _nameController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Item name'),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Enter an item name'
                  : null,
            ),
            const SizedBox(height: Gap.m),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _quantityController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d{0,7}(\.\d{0,3})?$'),
                      ),
                    ],
                    decoration: const InputDecoration(labelText: 'Quantity'),
                    validator: (value) {
                      final amount = double.tryParse((value ?? '').trim());
                      return amount == null || amount <= 0
                          ? 'Enter a quantity above 0'
                          : null;
                    },
                  ),
                ),
                const SizedBox(width: Gap.s),
                DropdownButton<String>(
                  value: _unit,
                  items: _availableUnits
                      .map(
                        (unit) =>
                            DropdownMenuItem(value: unit, child: Text(unit)),
                      )
                      .toList(),
                  onChanged: (unit) {
                    if (unit != null) setState(() => _unit = unit);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            final amount = double.parse(_quantityController.text.trim());
            Navigator.of(context).pop((
              name: _nameController.text.trim(),
              quantity: '${_formatQuantity(amount)} $_unit',
            ));
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _RestockReviewDialog extends StatefulWidget {
  final List<ShoppingItem> items;

  const _RestockReviewDialog({required this.items});

  @override
  State<_RestockReviewDialog> createState() => _RestockReviewDialogState();
}

class _RestockReviewDialogState extends State<_RestockReviewDialog> {
  static const _zones = ['Fridge', 'Freezer', 'Pantry', 'Spices'];
  late final List<_RestockDraft> _drafts;

  DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year}';

  @override
  void initState() {
    super.initState();
    final defaultExpiry = _dateOnly(
      DateTime.now(),
    ).add(const Duration(days: 7));
    _drafts = widget.items
        .map((item) => _RestockDraft(item: item, expiresAt: defaultExpiry))
        .toList();
  }

  Future<void> _pickExpiry(_RestockDraft draft) async {
    final today = _dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: draft.expiresAt ?? draft.selectedDate,
      firstDate: today,
      lastDate: DateTime(today.year + 20),
    );
    if (picked == null || !mounted) return;
    setState(() {
      draft.selectedDate = picked;
      draft.expiresAt = picked;
    });
  }

  void _confirm() {
    Navigator.of(context).pop(
      _drafts
          .map(
            (draft) => PantryRestock(
              item: draft.item,
              zone: draft.zone,
              expiresAt: draft.expiresAt,
            ),
          )
          .toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Review pantry items'),
      content: SizedBox(
        width: 520,
        height: MediaQuery.sizeOf(context).height * 0.55,
        child: ListView.separated(
          itemCount: _drafts.length,
          separatorBuilder: (_, _) => const Divider(),
          itemBuilder: (context, index) {
            final draft = _drafts[index];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${draft.item.name} • ${draft.item.quantity}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                DropdownButtonFormField<String>(
                  initialValue: draft.zone,
                  decoration: const InputDecoration(labelText: 'Storage zone'),
                  items: _zones
                      .map(
                        (zone) =>
                            DropdownMenuItem(value: zone, child: Text(zone)),
                      )
                      .toList(),
                  onChanged: (zone) {
                    if (zone != null) setState(() => draft.zone = zone);
                  },
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        draft.expiresAt == null
                            ? 'No expiry date'
                            : 'Expires ${_formatDate(draft.expiresAt!)}',
                      ),
                    ),
                    TextButton.icon(
                      onPressed: draft.noExpiry
                          ? null
                          : () => _pickExpiry(draft),
                      icon: const Icon(Icons.calendar_today, size: 18),
                      label: const Text('Date'),
                    ),
                  ],
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: const Text('This item does not expire'),
                  value: draft.noExpiry,
                  onChanged: (noExpiry) {
                    setState(() {
                      draft.noExpiry = noExpiry ?? false;
                      draft.expiresAt = draft.noExpiry
                          ? null
                          : draft.selectedDate;
                    });
                  },
                ),
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          onPressed: _confirm,
          icon: const Icon(Icons.kitchen),
          label: const Text('Move to Pantry'),
        ),
      ],
    );
  }
}

class _RestockDraft {
  final ShoppingItem item;
  String zone = 'Pantry';
  DateTime? expiresAt;
  late DateTime selectedDate;

  bool get noExpiry => expiresAt == null;
  set noExpiry(bool value) {
    if (value) {
      expiresAt = null;
    } else {
      expiresAt = selectedDate;
    }
  }

  _RestockDraft({required this.item, required DateTime expiresAt})
    : expiresAt = expiresAt,
      selectedDate = expiresAt;
}
