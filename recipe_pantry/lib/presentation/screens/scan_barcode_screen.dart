import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../data/app_providers.dart';
import '../../data/repositories/barcode_repository.dart';

class ScanBarcodeScreen extends ConsumerStatefulWidget {
  const ScanBarcodeScreen({super.key});

  @override
  ConsumerState<ScanBarcodeScreen> createState() => _ScanBarcodeScreenState();
}

class _ScanBarcodeScreenState extends ConsumerState<ScanBarcodeScreen>
    with WidgetsBindingObserver {
  late final MobileScannerController _controller;
  bool _torchOn = false;
  bool _lookingUp = false;
  BarcodeProduct? _product;
  String? _barcode;
  String? _lookupError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = MobileScannerController(
      facing: CameraFacing.back,
      detectionSpeed: DetectionSpeed.noDuplicates,
      formats: const [
        BarcodeFormat.ean13,
        BarcodeFormat.ean8,
        BarcodeFormat.upcA,
        BarcodeFormat.upcE,
      ],
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_barcode == null) unawaited(_startScanner());
    } else {
      unawaited(_stopScanner());
    }
  }

  Future<void> _startScanner() async {
    try {
      await _controller.start();
    } on MobileScannerException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not start the camera: $error')),
      );
    }
  }

  Future<void> _stopScanner() async {
    try {
      await _controller.stop();
    } on MobileScannerException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not stop the camera: $error')),
      );
    }
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_lookingUp || _barcode != null) return;

    String? value;
    for (final barcode in capture.barcodes) {
      final rawValue = barcode.rawValue?.trim();
      if (rawValue != null && rawValue.isNotEmpty) {
        value = rawValue;
        break;
      }
    }
    if (value == null) return;

    setState(() {
      _barcode = value;
      _lookingUp = true;
      _lookupError = null;
    });
    await HapticFeedback.mediumImpact();
    await _controller.stop();

    try {
      final product = await ref.read(barcodeRepositoryProvider).lookup(value);
      if (!mounted) return;
      setState(() {
        _product = product;
        _lookingUp = false;
      });
    } on BarcodeLookupException catch (error) {
      if (!mounted) return;
      setState(() {
        _lookupError = error.message;
        _lookingUp = false;
      });
    } on FormatException catch (error) {
      if (!mounted) return;
      setState(() {
        _lookupError = 'Could not read the product lookup response: $error';
        _lookingUp = false;
      });
    }
  }

  Future<void> _toggleTorch() async {
    try {
      await _controller.toggleTorch();
      if (mounted) setState(() => _torchOn = !_torchOn);
    } on MobileScannerException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not toggle the flashlight: $error')),
      );
    }
  }

  Future<void> _scanAgain() async {
    setState(() {
      _barcode = null;
      _product = null;
      _lookupError = null;
      _lookingUp = false;
    });
    await _controller.start();
  }

  void _openItemForm() {
    final barcode = _barcode;
    if (barcode == null) return;

    final queryParameters = <String, String>{'barcode': barcode};
    final productName = _product?.name;
    if (productName != null) queryParameters['name'] = productName;
    context.push(
      Uri(path: '/add-item', queryParameters: queryParameters).toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Close scanner',
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
        title: const Text('Scan barcode'),
        actions: [
          IconButton(
            tooltip: _torchOn ? 'Turn flashlight off' : 'Turn flashlight on',
            icon: Icon(_torchOn ? Icons.flash_on : Icons.flash_off),
            onPressed: _toggleTorch,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = (constraints.maxWidth - 40)
                    .clamp(0.0, 320.0)
                    .toDouble();
                final height = (constraints.maxHeight - 40)
                    .clamp(0.0, 150.0)
                    .toDouble();
                final scanWindow = Rect.fromCenter(
                  center: constraints.biggest.center(Offset.zero),
                  width: width,
                  height: height,
                );

                return Stack(
                  fit: StackFit.expand,
                  children: [
                    MobileScanner(
                      controller: _controller,
                      scanWindow: scanWindow,
                      onDetect: _onDetect,
                      errorBuilder: (context, error) => ColoredBox(
                        color: Colors.black,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              'Camera unavailable: ${error.errorDetails?.message ?? error.errorCode.name}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                      overlayBuilder: (context, constraints) => Stack(
                        fit: StackFit.expand,
                        children: [
                          ScanWindowOverlay(
                            controller: _controller,
                            scanWindow: scanWindow,
                            borderColor: scheme.primary,
                            borderWidth: 3,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          Positioned(
                            left: 16,
                            right: 16,
                            bottom: 24,
                            child: Text(
                              'Align an EAN-13, EAN-8, UPC-A, or UPC-E barcode inside the frame',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Colors.white,
                                    shadows: const [
                                      Shadow(
                                        blurRadius: 8,
                                        color: Colors.black,
                                      ),
                                    ],
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_lookingUp)
                      const ColoredBox(
                        color: Color(0x99000000),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                  ],
                );
              },
            ),
          ),
          _buildResultPanel(context, scheme),
        ],
      ),
    );
  }

  Widget _buildResultPanel(BuildContext context, ColorScheme scheme) {
    final product = _product;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_lookingUp) ...[
            const Text(
              'Checking your barcode cache and Open Food Facts...',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(_barcode ?? ''),
          ] else if (product != null) ...[
            Text(
              product.source == BarcodeLookupSource.cache
                  ? 'FOUND IN LOCAL CACHE'
                  : 'FOUND ON OPEN FOOD FACTS · CACHED OFFLINE',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              product.name,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(
              product.barcode,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _openItemForm,
              icon: const Icon(Icons.add),
              label: const Text('Continue to item details'),
            ),
          ] else if (_barcode != null) ...[
            Text(
              _lookupError == null ? 'PRODUCT NOT RECOGNIZED' : 'LOOKUP FAILED',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: scheme.error,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _barcode!,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              _lookupError ??
                  'No cached or online product name was found. Name this item to save it for future offline scans.',
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: _openItemForm,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Enter manually'),
                ),
                OutlinedButton.icon(
                  onPressed: _scanAgain,
                  icon: const Icon(Icons.center_focus_weak),
                  label: const Text('Scan again'),
                ),
              ],
            ),
          ] else ...[
            const Text(
              'Point the rear camera at a retail barcode.',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              'The product is checked locally first, then online when available.',
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}
