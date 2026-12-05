import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:recipe_pantry/data/app_providers.dart';
import '../../data/sample_data.dart';
import '../widgets/primary_button.dart';
import '../widgets/shared_components.dart';

class PantryScreen extends ConsumerStatefulWidget {
  const PantryScreen({super.key});

  @override
  ConsumerState<PantryScreen> createState() => _PantryScreenState();
}

class _PantryScreenState extends ConsumerState<PantryScreen> {
  String _selectedZone = 'All';
  static const _zones = ['All', 'Fridge', 'Freezer', 'Pantry', 'Spices'];

  Color _statusColor(FreshnessStatus status, ColorScheme scheme) {
    switch (status) {
      case FreshnessStatus.expired:
        return scheme.error;
      case FreshnessStatus.expiringSoon:
        return scheme.tertiary;
      case FreshnessStatus.fresh:
        return scheme.primary;
      case FreshnessStatus.noExpiry:
        return scheme.outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final allItems = ref.watch(pantryProvider);
    final filteredItems = _selectedZone == 'All'
        ? allItems
        : allItems.where((i) => i.zone == _selectedZone).toList();

    final zonesToRender = _selectedZone == 'All'
        ? ['Fridge', 'Freezer', 'Pantry', 'Spices']
            .where((z) => filteredItems.any((i) => i.zone == z))
            .toList()
        : [_selectedZone];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pantry'),
        actions: [
          Chip(
            label: const Text('SYNCED', style: TextStyle(fontSize: 11)),
            backgroundColor: scheme.primaryContainer,
            visualDensity: VisualDensity.compact,
          ),
          IconButton(
            tooltip: 'Scan barcode',
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () => context.push('/scan'),
          ),
        ],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: _zones.map((zone) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(zone),
                    selected: _selectedZone == zone,
                    onSelected: (_) => setState(() => _selectedZone = zone),
                  ),
                );
              }).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Text(
                  '${filteredItems.length} items',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const Spacer(),
                Text(
                  'Sort: expiry (soonest first)',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: filteredItems.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            size: 56,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Nothing in $_selectedZone yet',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Scan a barcode off a packet, or type the first item in by hand.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(height: 20),
                          PrimaryButton(
                            label: 'Scan a barcode',
                            icon: Icons.qr_code_scanner,
                            onPressed: () => context.push('/scan'),
                          ),
                          const SizedBox(height: 8),
                          PrimaryButton(
                            label: 'Add an item by hand',
                            icon: Icons.add,
                            isOutlined: true,
                            onPressed: () => context.push('/add-item'),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                    children: [
                      for (final zone in zonesToRender) ...[
                        SectionTitle(
                          title:
                              '${zone.toUpperCase()} • ${filteredItems.where((i) => i.zone == zone).length}',
                        ),
                        ...filteredItems
                            .where((i) => i.zone == zone)
                            .map(
                              (item) => Dismissible(
                                key: ValueKey(item.id),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.only(right: 20),
                                  alignment: Alignment.centerRight,
                                  decoration: BoxDecoration(
                                    color: scheme.error,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(Icons.delete_outline,
                                      color: scheme.onError),
                                ),
                                onDismissed: (_){
                                  final originalIndex = allItems
                                      .indexWhere((i) => i.id == item.id);
                                  ref
                                      .read(pantryProvider.notifier)
                                      .remove(item.id);
                                  ScaffoldMessenger.of(context)
                                    ..clearSnackBars()
                                    ..showSnackBar(
                                      SnackBar(
                                        content:
                                            Text('Removed ${item.name}'),
                                        action: SnackBarAction(
                                          label: 'Undo',
                                          onPressed: () => ref
                                              .read(pantryProvider.notifier)
                                              .restoreAt(originalIndex, item),
                                        ),
                                      ),
                                    );
                                },
                                child: Card(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  child: ListTile(
                                    leading: Icon(
                                      Icons.circle,
                                      size: 14,
                                      color: _statusColor(item.status, scheme),
                                    ),
                                    title: Text(
                                      item.isFavorite
                                          ? '★ ${item.name}'
                                          : item.name,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600),
                                    ),
                                    subtitle: Text(item.expiryLabel),
                                    trailing: Chip(
                                      label: Text(item.quantity),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    onTap: () => context.push('/item-detail/${item.id}'),
                                  ),
                                ),
                              ),
                            ),
                      ],
                      const SizedBox(height: 8),
                      Text(
                        'Swipe a row to the left → Delete / Consume',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 16,
                        children: [
                          _LegendDot(color: scheme.primary, label: 'Fresh'),
                          _LegendDot(color: scheme.tertiary, label: '≤ 3 days'),
                          _LegendDot(color: scheme.error, label: 'Expired'),
                        ],
                      ),
                    ],
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/add-item'),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 10, color: color),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}