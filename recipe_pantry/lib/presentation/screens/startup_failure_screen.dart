import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class StartupFailureScreen extends StatelessWidget {
  const StartupFailureScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Recipe & Pantry could not start',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              const Text(
                'Firebase could not be initialized. Check the local Firebase '
                'configuration for this platform, then restart the app.',
              ),
              if (kIsWeb) ...[
                const SizedBox(height: 16),
                const Text(
                  'Run from the recipe_pantry folder with your local web '
                  'configuration:',
                ),
                const SizedBox(height: 8),
                const SelectableText(
                  'flutter run -d chrome '
                  '--dart-define-from-file=web/firebase-config.json',
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
