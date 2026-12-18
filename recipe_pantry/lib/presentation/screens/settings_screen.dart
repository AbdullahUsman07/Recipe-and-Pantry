import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:recipe_pantry/data/repositories/pantry_repository.dart';
import '../../data/app_providers.dart';
import '../widgets/app_card.dart';
import '../widgets/primary_button.dart';
import '../widgets/shared_components.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final settings = ref.watch(settingsProvider);
    final user =
        ref.watch(authStateProvider).value ?? ref.read(authRepositoryProvider).currentUser;
    final isSignedIn = user != null && !user.isAnonymous;
    final displayName = user?.displayName?.trim();
    final accountTitle = isSignedIn
        ? ((displayName != null && displayName.isNotEmpty)
            ? displayName
            : (user.email ?? 'Signed in'))
        : 'Guest';
    final syncState = ref.watch(pantrySyncStateProvider).value ?? PantrySyncState.synced;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings & Credits'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionTitle(title: 'ACCOUNT'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: scheme.primaryContainer,
                        child: Icon(Icons.person_outline, color: scheme.onPrimaryContainer),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              accountTitle,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            Text(
                              isSignedIn
                                  ? (user.email != null
                                      ? '${user.email} • Cloud sync active'
                                      : 'Cloud sync active (Firestore)')
                                  : 'Guest session • Sign in to sync across devices',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (!isSignedIn) ...[
                    const SizedBox(height: 12),
                    PrimaryButton(
                      label: 'Sign in / Create account',
                      icon: Icons.link,
                      onPressed: () => context.push('/auth'),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const SectionTitle(title: 'EXPIRY ALERTS'),
          AppCard(
            title: '3 days before & 1 day before',
            subtitle: settings.expiryAlertsEnabled
                ? 'Scheduled daily at ${settings.alertTime}'
                : 'Notifications disabled',
            icon: Icons.notifications_active_outlined,
            trailing: Switch(
              value: settings.expiryAlertsEnabled,
              onChanged: (val) =>
                  ref.read(settingsProvider.notifier).toggleExpiryAlerts(val),
            ),
          ),
          const SizedBox(height: 12),
          const SectionTitle(title: 'SYNC'),
          AppCard(
            title: switch (syncState) {
              PantrySyncState.synced => 'Last synced ${settings.lastSynced}',
              PantrySyncState.pending => 'Offline changes queued',
              PantrySyncState.offline => 'Offline mode (cached data)',
            },
            subtitle: syncState == PantrySyncState.pending
                ? 'Changes waiting to upload to Firestore'
                : '0 changes waiting to upload',
            icon: syncState == PantrySyncState.synced
                ? Icons.cloud_done_outlined
                : Icons.cloud_off_outlined,
            trailing: TextButton(
              onPressed: () async {
                try {
                  await ref.read(pantryRepositoryProvider).syncNow();
                  ref.read(settingsProvider.notifier).syncNow();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('All changes synced to Firestore')),
                  );
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('$e')),
                  );
                }
              },
              child: const Text('Sync now'),
            ),
          ),
          const SizedBox(height: 12),
          const SectionTitle(title: 'CREDITS'),
          const AppCard(
            title: 'TheMealDB',
            subtitle: 'Recipe data provided by TheMealDB (www.themealdb.com)',
            icon: Icons.restaurant_menu,
            trailing: SizedBox.shrink(),
          ),
          const AppCard(
            title: 'Open Food Facts',
            subtitle: 'Barcode product names from Open Food Facts',
            icon: Icons.qr_code,
            trailing: SizedBox.shrink(),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Sign out',
            icon: Icons.logout,
            isOutlined: true,
            onPressed: () async {
              await ref.read(authRepositoryProvider).signOut();
              if (!context.mounted) return;
              context.go('/welcome');
            },
          ),
        ],
      ),
    );
  }
}