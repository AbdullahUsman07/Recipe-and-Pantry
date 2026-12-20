import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_pantry/app/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('loads default settings and updates alert preferences', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final settings = await container.read(settingsProvider.future);
    expect(settings.expiryAlertsEnabled, isTrue);
    expect(settings.alertTime, '09:00');
    expect(settings.expiryLeadDays, [3, 1]);

    final notifier = container.read(settingsProvider.notifier);
    await notifier.toggleExpiryAlerts(false);
    await notifier.setAlertTime('18:30');
    await notifier.setExpiryLeadDays([7, 1, 3]);
    notifier.syncNow();

    final updated = container.read(settingsProvider).requireValue;
    expect(updated.expiryAlertsEnabled, isFalse);
    expect(updated.alertTime, '18:30');
    expect(updated.expiryLeadDays, [7, 3, 1]);
    expect(updated.lastSynced, 'Just now');

    final reloaded = await container.read(settingsProvider.future);
    expect(reloaded.alertTime, '18:30');
  });

  test('normalizes invalid saved lead days and alert time', () async {
    SharedPreferences.setMockInitialValues({
      'expiryAlertTime': '25:99',
      'expiryAlertLeadDays': ['-1', '3', 'bad', '400'],
      'expiryAlertsEnabled': false,
    });
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final settings = await container.read(settingsProvider.future);
    expect(settings.alertTime, '09:00');
    expect(settings.expiryLeadDays, [3]);
    expect(settings.expiryAlertsEnabled, isFalse);
  });

  test('offline guest mode can be enabled and disabled', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final notifier = container.read(offlineGuestModeProvider.notifier);
    await notifier.enable();
    expect(container.read(offlineGuestModeProvider), isTrue);

    await notifier.disable();
    expect(container.read(offlineGuestModeProvider), isFalse);

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getBool(offlineGuestModePreferenceKey), isFalse);
  });
}
