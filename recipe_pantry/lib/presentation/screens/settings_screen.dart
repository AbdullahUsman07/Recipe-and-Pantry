import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:recipe_pantry/data/repositories/pantry_repository.dart';
import '../../data/app_providers.dart';
import '../../data/sample_data.dart';
import '../widgets/app_card.dart';
import '../widgets/primary_button.dart';
import '../widgets/shared_components.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String _leadDayLabel(int days) => days == 0
      ? 'On expiry day'
      : '$days ${days == 1 ? 'day' : 'days'} before';

  Future<void> _saveSetting(Future<void> Function() save) async {
    try {
      await save();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update expiry alerts: $error')),
      );
    }
  }

  Future<void> _pickAlertTime(String currentTime) async {
    final parts = currentTime.split(':');
    final current = TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );
    final picked = await showTimePicker(context: context, initialTime: current);
    if (picked == null) return;

    final time =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    await _saveSetting(
      () => ref.read(settingsProvider.notifier).setAlertTime(time),
    );
  }

  Future<void> _editLeadDays(List<int> currentDays, {int? existingDay}) async {
    final selectedDay = await showDialog<int>(
      context: context,
      builder: (_) => _LeadDayDialog(initialDay: existingDay),
    );

    if (selectedDay == null || !mounted) return;
    if (currentDays.contains(selectedDay) && selectedDay != existingDay) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('A reminder for that day already exists.'),
        ),
      );
      return;
    }
    final updatedDays = currentDays
        .where((day) => day != existingDay)
        .followedBy([selectedDay])
        .toList();
    await _saveSetting(
      () => ref.read(settingsProvider.notifier).setExpiryLeadDays(updatedDays),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final settingsState = ref.watch(settingsProvider);
    final settings =
        settingsState.value ??
        const AppSettings(
          expiryAlertsEnabled: true,
          alertTime: '09:00',
          lastSynced: 'Live (Firestore)',
        );
    final user =
        ref.watch(authStateProvider).value ??
        ref.read(authRepositoryProvider).currentUser;
    final isSignedIn = user != null && !user.isAnonymous;
    final displayName = user?.displayName?.trim();
    final accountTitle = isSignedIn
        ? ((displayName != null && displayName.isNotEmpty)
              ? displayName
              : (user.email ?? 'Signed in'))
        : 'Guest';
    final syncState =
        ref.watch(pantrySyncStateProvider).value ?? PantrySyncState.synced;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings & Credits')),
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
                        child: Icon(
                          Icons.person_outline,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              accountTitle,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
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
            title: settings.expiryLeadDays.isEmpty
                ? 'No reminder times selected'
                : settings.expiryLeadDays.map(_leadDayLabel).join(' & '),
            subtitle: settings.expiryAlertsEnabled
                ? 'Reminders scheduled at ${settings.alertTime}'
                : 'Notifications disabled',
            icon: Icons.notifications_active_outlined,
            trailing: Switch(
              value: settings.expiryAlertsEnabled,
              onChanged: settingsState.hasValue
                  ? (val) => _saveSetting(
                      () => ref
                          .read(settingsProvider.notifier)
                          .toggleExpiryAlerts(val),
                    )
                  : null,
            ),
          ),
          if (settingsState.hasError)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Expiry alert settings could not be loaded: ${settingsState.error}',
                style: TextStyle(color: scheme.error),
              ),
            ),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.access_time),
                  title: const Text('Reminder time'),
                  subtitle: const Text('Local device time'),
                  trailing: TextButton(
                    onPressed: settingsState.hasValue
                        ? () => _pickAlertTime(settings.alertTime)
                        : null,
                    child: Text(settings.alertTime),
                  ),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Days before expiry',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          for (final days in settings.expiryLeadDays)
                            InputChip(
                              label: Text(_leadDayLabel(days)),
                              onPressed: settingsState.hasValue
                                  ? () => _editLeadDays(
                                      settings.expiryLeadDays,
                                      existingDay: days,
                                    )
                                  : null,
                              onDeleted: settingsState.hasValue
                                  ? () => _saveSetting(
                                      () => ref
                                          .read(settingsProvider.notifier)
                                          .setExpiryLeadDays(
                                            settings.expiryLeadDays
                                                .where((day) => day != days)
                                                .toList(),
                                          ),
                                    )
                                  : null,
                            ),
                          ActionChip(
                            avatar: const Icon(Icons.add, size: 18),
                            label: const Text('Add'),
                            onPressed: settingsState.hasValue
                                ? () => _editLeadDays(settings.expiryLeadDays)
                                : null,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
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
                    const SnackBar(
                      content: Text('All changes synced to Firestore'),
                    ),
                  );
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('$e')));
                }
              },
              child: const Text('Sync now'),
            ),
          ),
          const SizedBox(height: 12),
          const SectionTitle(title: 'CREDITS'),
          AppCard(
            title: 'TheMealDB',
            subtitle: 'Recipe data provided by TheMealDB (www.themealdb.com)',
            icon: Icons.restaurant_menu,
            trailing: const Icon(Icons.open_in_new),
            onTap: () => openExternalWebsite(
              context,
              Uri.https('www.themealdb.com'),
            ),
          ),
          AppCard(
            title: 'Open Food Facts',
            subtitle: 'Barcode product names from Open Food Facts',
            icon: Icons.qr_code,
            trailing: const Icon(Icons.open_in_new),
            onTap: () => openExternalWebsite(
              context,
              Uri.https('world.openfoodfacts.org'),
            ),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Sign out',
            icon: Icons.logout,
            isOutlined: true,
            onPressed: () async {
              await ref.read(authRepositoryProvider).signOut();
              if (ref.read(offlineGuestModeProvider)) {
                await ref.read(offlineGuestModeProvider.notifier).disable();
              }
              if (!context.mounted) return;
              context.go('/welcome');
            },
          ),
        ],
      ),
    );
  }
}

class _LeadDayDialog extends StatefulWidget {
  final int? initialDay;

  const _LeadDayDialog({this.initialDay});

  @override
  State<_LeadDayDialog> createState() => _LeadDayDialogState();
}

class _LeadDayDialogState extends State<_LeadDayDialog> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.initialDay?.toString() ?? '0',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final value = int.tryParse(_controller.text.trim());
    if (value == null || value < 0 || value > 365) {
      setState(() => _errorText = 'Enter a value from 0 to 365.');
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialDay != null;
    return AlertDialog(
      title: Text(isEditing ? 'Edit reminder' : 'Add reminder'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: 'Days before expiry',
          helperText: 'Enter 0 for an alert on the expiry date.',
          errorText: _errorText,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
