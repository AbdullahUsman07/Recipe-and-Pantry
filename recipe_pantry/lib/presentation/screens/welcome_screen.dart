import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:recipe_pantry/data/app_providers.dart';
import '../widgets/primary_button.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  Future<void> _continueAsGuest(BuildContext context, WidgetRef ref) async {
    final offlineGuest = ref.read(offlineGuestModeProvider);
    try {
      final localItems = await ref
          .read(localGuestPantryRepositoryProvider)
          .getAllOnce();
      if (offlineGuest || localItems.isNotEmpty) {
        if (!offlineGuest) {
          await ref.read(offlineGuestModeProvider.notifier).enable();
        }
        if (context.mounted) context.go('/home');
        return;
      }
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load local guest data: $error')),
      );
      return;
    }

    try {
      await ref.read(authRepositoryProvider).ensureGuestSession();
    } catch (_) {
      try {
        await ref.read(offlineGuestModeProvider.notifier).enable();
      } catch (storageError) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not start guest mode: $storageError')),
        );
        return;
      }

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'You are using a local guest pantry. Sign in when online to sync it.',
          ),
        ),
      );
    }

    if (context.mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.kitchen,
                  size: 64,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Recipe & Pantry',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Track what is in your kitchen, cook from what you already have, '
                'and never lose food to an expiry date again.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const Spacer(),
              PrimaryButton(
                label: 'Continue as guest',
                icon: Icons.arrow_forward,
                onPressed: () => _continueAsGuest(context, ref),
              ),
              const SizedBox(height: 12),
              PrimaryButton(
                label: 'Sign in / Register',
                icon: Icons.person_outline,
                isOutlined: true,
                onPressed: () => context.push('/auth'),
              ),
              const SizedBox(height: 16),
              Text(
                'Works offline. Create an account later without losing your pantry.',
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
