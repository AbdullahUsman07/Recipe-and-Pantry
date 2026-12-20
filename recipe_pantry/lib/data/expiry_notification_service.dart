import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../domain/entities.dart';
import '../domain/usecases/pantry_batch_utils.dart';

class ExpiryNotificationService {
  static const _payload = 'expiry-expiring-soon';
  static const _channelId = 'pantry_expiry_alerts';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  Future<void>? _initialization;
  Future<void> _reconciliation = Future<void>.value();

  bool get _isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> initialize({required VoidCallback onOpenExpiringSoon}) {
    return _initialization ??= _initialize(onOpenExpiringSoon);
  }

  Future<void> _initialize(VoidCallback onOpenExpiringSoon) async {
    if (!_isSupported) return;

    tz_data.initializeTimeZones();
    final timeZone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timeZone.identifier));

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) {
        if (response.payload == _payload) onOpenExpiringSoon();
      },
    );

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.requestNotificationsPermission();
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    await ios?.requestPermissions(alert: true, badge: true, sound: true);

    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp == true &&
        launchDetails?.notificationResponse?.payload == _payload) {
      onOpenExpiringSoon();
    }
  }

  Future<void> reconcile(List<PantryItem> items, AppSettings settings) {
    final operation = _reconciliation.then((_) => _reconcile(items, settings));
    _reconciliation = operation.catchError((Object _, StackTrace _) {});
    return operation;
  }

  Future<void> _reconcile(List<PantryItem> items, AppSettings settings) async {
    await _initialization;
    if (!_isSupported) return;

    final desired =
        <
          int,
          ({
            PantryItem item,
            DateTime expiry,
            int days,
            tz.TZDateTime scheduled,
          })
        >{};
    if (settings.expiryAlertsEnabled) {
      final timeParts = settings.alertTime.split(':');
      final hour = int.parse(timeParts[0]);
      final minute = int.parse(timeParts[1]);
      for (final item in items) {
        for (final expiry in expiryDatesForItem(item)) {
          for (final days in settings.expiryLeadDays) {
            final notificationId = _notificationId(item.id, expiry, days);
            if (desired.containsKey(notificationId)) {
              throw StateError('Expiry notification ID collision detected.');
            }
            final reminderDate = DateTime(
              expiry.year,
              expiry.month,
              expiry.day,
            ).subtract(Duration(days: days));
            final scheduled = tz.TZDateTime(
              tz.local,
              reminderDate.year,
              reminderDate.month,
              reminderDate.day,
              hour,
              minute,
            );
            if (scheduled.isAfter(tz.TZDateTime.now(tz.local))) {
              desired[notificationId] = (
                item: item,
                expiry: expiry,
                days: days,
                scheduled: scheduled,
              );
            }
          }
        }
      }
    }

    final pending = await _plugin.pendingNotificationRequests();
    for (final request in pending) {
      if (request.payload == _payload && !desired.containsKey(request.id)) {
        await _plugin.cancel(id: request.id);
      }
    }

    for (final entry in desired.entries) {
      final item = entry.value.item;
      final expiry = entry.value.expiry;
      final days = entry.value.days;
      final expiryLabel =
          '${expiry.day.toString().padLeft(2, '0')}/'
          '${expiry.month.toString().padLeft(2, '0')}/${expiry.year}';
      await _plugin.zonedSchedule(
        id: entry.key,
        title: '${item.name} is expiring soon',
        body: days == 0
            ? 'Expires today ($expiryLabel).'
            : 'Expires in $days ${days == 1 ? 'day' : 'days'} '
                  'on $expiryLabel.',
        scheduledDate: entry.value.scheduled,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            'Pantry expiry alerts',
            channelDescription: 'Reminders for food nearing its expiry date.',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        payload: _payload,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  int _notificationId(String itemId, DateTime expiry, int days) {
    final input = '$itemId|${expiry.year}-${expiry.month}-${expiry.day}|$days';
    var hash = 0x811c9dc5;
    for (final unit in input.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }
}
