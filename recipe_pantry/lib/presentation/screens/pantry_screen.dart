import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:recipe_pantry/app/providers.dart';
import '../../app/spacing.dart';
import '../../domain/entities.dart';
import '../../domain/usecases/pantry_batch_utils.dart';
import '../widgets/primary_button.dart';
import '../widgets/screen_body.dart';
import '../widgets/shared_components.dart';

class PantryScreen extends ConsumerStatefulWidget {
  final String? initialFilter;

  const PantryScreen({super.key, this.initialFilter});

  @override
  ConsumerState<PantryScreen> createState() => _PantryScreenState();
}

class _PantryScreenState extends ConsumerState<PantryScreen> {
  String _selectedZone = 'All';
  bool _filterExpiringSoon = false;
  static const _zones = ['All', 'Fridge', 'Freezer', 'Pantry', 'Spices'];

  @override
  void initState() {
    super.initState();
    _filterExpiringSoon = widget.initialFilter == 'expiring-soon';
  }

  @override
  void didUpdateWidget(covariant PantryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialFilter != widget.initialFilter) {
      _filterExpiringSoon = widget.initialFilter == 'expiring-soon';
    }
  }

  Color _statusColor(FreshnessStatus status, ColorScheme scheme) {
    switch (status) {
      case FreshnessStatus.expired:
        return scheme.error;
      case FreshnessStatus.expiringSoon:
        return Colors.amber.shade700;
      case FreshnessStatus.fresh:
        return Colors.green.shade700;
      case FreshnessStatus.noExpiry:
        return scheme.outline;
    }
  }

  Widget _buildDismissibleTile(
    PantryItem item,
    List<PantryItem> allItems,
    ColorScheme scheme, {
    bool isGrid = false,
  }) {
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: isGrid ? EdgeInsets.zero : const EdgeInsets.only(bottom: Gap.s),
        padding: const EdgeInsets.only(right: Gap.m),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: scheme.error,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Icons.delete_outline, color: scheme.onError),
      ),
      onDismissed: (_) {
        // final originalIndex = allItems.indexWhere((i) => i.id == item.id);
        ref.read(pantryRepositoryProvider).remove(item.id);
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            SnackBar(
              content: Text('Removed ${item.name}'),
              action: SnackBarAction(
                label: 'Undo',
                onPressed: () =>
                    ref.read(pantryRepositoryProvider).restore(item),
              ),
            ),
          );
      },
      child: Card(
        margin: isGrid ? EdgeInsets.zero : const EdgeInsets.only(bottom: Gap.s),
        child: ListTile(
          leading: Icon(
            Icons.circle,
            size: Gap.m,
            color: _statusColor(item.status, scheme),
          ),
          title: Text(
            item.isFavorite ? '★ ${item.name}' : item.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            item.batches.length > 1
                ? formatBatchSummary(item)
                : item.expiryLabel,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Chip(
            label: Text(item.quantity),
            visualDensity: VisualDensity.compact,
          ),
          onTap: () => context.push('/item-detail/${item.id}'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final allItems = ref.watch(pantryProvider).value ?? [];
    final filteredItems = allItems.where((item) {
      final matchesZone = _selectedZone == 'All' || item.zone == _selectedZone;
      final matchesFreshness =
          !_filterExpiringSoon || item.status == FreshnessStatus.expiringSoon;
      return matchesZone && matchesFreshness;
    }).toList();

    final zonesToRender = _selectedZone == 'All'
        ? [
            'Fridge',
            'Freezer',
            'Pantry',
            'Spices',
          ].where((z) => filteredItems.any((i) => i.zone == z)).toList()
        : [_selectedZone];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pantry'),
        actions: [
          Chip(
            label: Text(
              'SYNCED',
              style: Theme.of(context).textTheme.labelSmall,
            ),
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
      body: ScreenBody(
        maxWidth: 1000,
        child: Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: Gap.m,
                vertical: Gap.s,
              ),
              child: Row(
                children:
                    _zones.map((zone) {
                      return Padding(
                        padding: const EdgeInsets.only(right: Gap.s),
                        child: ChoiceChip(
                          label: Text(zone),
                          selected: _selectedZone == zone,
                          onSelected: (_) =>
                              setState(() => _selectedZone = zone),
                        ),
                      );
                    }).toList()..add(
                      Padding(
                        padding: const EdgeInsets.only(right: Gap.s),
                        child: FilterChip(
                          label: const Text('Expiring Soon'),
                          selected: _filterExpiringSoon,
                          onSelected: (selected) {
                            setState(() => _filterExpiringSoon = selected);
                            if (!selected &&
                                widget.initialFilter == 'expiring-soon') {
                              context.go('/pantry');
                            }
                          },
                        ),
                      ),
                    ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Gap.m,
                vertical: Gap.s,
              ),
              child: Row(
                children: [
                  Text(
                    '${filteredItems.length} items',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const Spacer(),
                  Flexible(
                    child: Text(
                      'Sort: expiry (soonest first)',
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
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
                        padding: const EdgeInsets.all(Gap.l),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.inventory_2_outlined,
                              size: 56,
                              color: scheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: Gap.m),
                            Text(
                              _filterExpiringSoon
                                  ? 'No Expiring Soon items'
                                  : 'Nothing in $_selectedZone yet',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: Gap.s),
                            Text(
                              'Scan a barcode off a packet, or type the first item in by hand.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                            const SizedBox(height: Gap.l),
                            PrimaryButton(
                              label: 'Scan a barcode',
                              icon: Icons.qr_code_scanner,
                              onPressed: () => context.push('/scan'),
                            ),
                            const SizedBox(height: Gap.s),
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
                      padding: const EdgeInsets.fromLTRB(
                        Gap.m,
                        Gap.s,
                        Gap.m,
                        80,
                      ),
                      children: [
                        for (final zone in zonesToRender) ...[
                          SectionTitle(
                            title:
                                '${zone.toUpperCase()} • ${filteredItems.where((i) => i.zone == zone).length}',
                          ),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final zoneItems = filteredItems
                                  .where((i) => i.zone == zone)
                                  .toList();
                              final cols = constraints.maxWidth > 900
                                  ? 3
                                  : constraints.maxWidth > 600
                                  ? 2
                                  : 1;
                              if (cols == 1) {
                                return Column(
                                  children: zoneItems
                                      .map(
                                        (item) => _buildDismissibleTile(
                                          item,
                                          allItems,
                                          scheme,
                                        ),
                                      )
                                      .toList(),
                                );
                              }
                              return GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: cols,
                                      crossAxisSpacing: Gap.s,
                                      mainAxisSpacing: Gap.s,
                                      mainAxisExtent: 84,
                                    ),
                                itemCount: zoneItems.length,
                                itemBuilder: (context, i) =>
                                    _buildDismissibleTile(
                                      zoneItems[i],
                                      allItems,
                                      scheme,
                                      isGrid: true,
                                    ),
                              );
                            },
                          ),
                        ],
                        const SizedBox(height: Gap.s),
                        Text(
                          'Swipe a row to the left → Delete / Consume',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: Gap.m),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: Gap.m,
                          children: [
                            _LegendDot(color: scheme.primary, label: 'Fresh'),
                            _LegendDot(
                              color: scheme.tertiary,
                              label: '≤ 3 days',
                            ),
                            _LegendDot(color: scheme.error, label: 'Expired'),
                          ],
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add pantry item',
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
        const SizedBox(width: Gap.s),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
