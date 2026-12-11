import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/app_providers.dart';
import '../../data/sample_data.dart';
import '../widgets/primary_button.dart';

enum _ScanDemoState { cached, lookingUp, unknown }

class ScanBarcodeScreen extends ConsumerStatefulWidget {
  const ScanBarcodeScreen({super.key});

  @override
  ConsumerState<ScanBarcodeScreen> createState() => _ScanBarcodeScreenState();
}

class _ScanBarcodeScreenState extends ConsumerState<ScanBarcodeScreen> {
  bool _torchOn = false;
  _ScanDemoState _demoState = _ScanDemoState.cached;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
        title: const Text('Scan barcode'),
        actions: [
          IconButton(
            tooltip: 'Toggle torch',
            icon: Icon(_torchOn ? Icons.flash_on : Icons.flash_off),
            onPressed: () => setState(() => _torchOn = !_torchOn),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: scheme.inverseSurface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.qr_code_scanner,
                    size: 72,
                    color: scheme.onInverseSurface,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'LIVE CAMERA PREVIEW',
                    style: TextStyle(
                      color: scheme.onInverseSurface,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Hold the barcode inside the frame. The phone vibrates once on a successful read.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: scheme.onInverseSurface.withValues(alpha: 0.8),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    alignment: WrapAlignment.center,
                    children: const ['EAN-13', 'EAN-8', 'UPC-A', 'UPC-E']
                        .map(
                          (fmt) => Chip(
                            label: Text(fmt, style: TextStyle(fontSize: 11)),
                            visualDensity: VisualDensity.compact,
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              border: Border(top: BorderSide(color: scheme.outlineVariant)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SegmentedButton<_ScanDemoState>(
                  segments: const [
                    ButtonSegment(
                      value: _ScanDemoState.cached,
                      label: Text('1. Cached'),
                    ),
                    ButtonSegment(
                      value: _ScanDemoState.lookingUp,
                      label: Text('2. Online'),
                    ),
                    ButtonSegment(
                      value: _ScanDemoState.unknown,
                      label: Text('3. Unknown'),
                    ),
                  ],
                  selected: {_demoState},
                  onSelectionChanged: (val) =>
                      setState(() => _demoState = val.first),
                ),
                const SizedBox(height: 16),
                if (_demoState == _ScanDemoState.cached) ...[
                  Text(
                    'FOUND IN LOCAL CACHE',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Nestlé Milkpak 1 L',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '8964000201055 • no network needed',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: 'Add to Pantry',
                    icon: Icons.check,
                    onPressed: () {
                        ref.read(pantryRepositoryProvider).add(
                            name: 'Nestlé Milkpak',
                            quantity: '1 L',
                            zone: 'Fridge',
                            expiryLabel: 'Expires in 14 days',
                            status: FreshnessStatus.fresh,
                          );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Added Nestlé Milkpak 1 L to Pantry')),
                      );
                      context.pop();
                    },
                  ),
                ] else if (_demoState == _ScanDemoState.lookingUp) ...[
                  const Row(
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Looking up Open Food Facts...',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text('8964000201055 • caching once returned'),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16,),
                ] else ...[
                  Text(
                    'UNKNOWN OR OFFLINE',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: scheme.error,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '8964000201055',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Not recognised. Name it yourself and the mapping is saved for next time.',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: 'Enter this one manually',
                    icon: Icons.edit_outlined,
                    onPressed: () => context.push('/add-item'),
                  ),
                ]
              ],
            ),
          ),
        ],
      ),
    );
  }
}
