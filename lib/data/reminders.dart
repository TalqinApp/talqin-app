// The wird reminders: notifications the phone shows by itself at the times planned (flutter_local_notifications; no
// server). A tap opens the app on the Quran page where the reader stopped. The times are kept as instants (UTC), each
// worked out from the reader's own clock (wird.dart), so no time zone database is needed.
import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

class Reminders {
  final FlutterLocalNotificationsPlugin? _plugin; // null: the tests (no phone)
  bool _ready = false;
  VoidCallback? onOpen; // a reminder was tapped while the app was running
  bool openedByReminder = false; // the app was started by a tap on a reminder

  Reminders() : _plugin = FlutterLocalNotificationsPlugin();

  /// No reminders at all (the tests).
  Reminders.off() : _plugin = null;

  Future<void> start() async {
    final p = _plugin;
    if (p == null) return;
    try {
      await p.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_notification'),
          // asked only when the reader turns reminders on
          iOS: DarwinInitializationSettings(
              requestAlertPermission: false, requestBadgePermission: false, requestSoundPermission: false),
        ),
        onDidReceiveNotificationResponse: (_) => onOpen?.call(),
      );
      openedByReminder = (await p.getNotificationAppLaunchDetails())?.didNotificationLaunchApp ?? false;
      _ready = true;
      if (openedByReminder) onOpen?.call();
    } on Object catch (e) {
      debugPrint('reminders: $e');
    }
  }

  /// Asks the reader to allow notifications (Android 13 and later, iPhones): true when they are allowed.
  Future<bool> allow() async {
    final p = _plugin;
    if (p == null) return true;
    try {
      final android = p.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) return await android.requestNotificationsPermission() ?? false;
      final ios = p.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
      if (ios != null) return await ios.requestPermissions(alert: true, sound: true) ?? false;
    } on Object catch (e) {
      debugPrint('reminders: $e');
    }
    return false;
  }

  /// Notifications are allowed (or this phone cannot say).
  Future<bool> allowed() async {
    try {
      return await _plugin?.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.areNotificationsEnabled() ??
          true;
    } on Object {
      return true;
    }
  }

  /// From now on, a reminder at each of [times] and no other ([channel]: their name in the phone's settings).
  Future<void> plan(List<DateTime> times, {required String title, required String body, required String channel}) async {
    final p = _plugin;
    if (p == null || !_ready) return;
    try {
      await p.cancelAll();
      final details = NotificationDetails(
        android: AndroidNotificationDetails('wird', channel,
            icon: 'ic_notification', color: const Color(0xFF047857), category: AndroidNotificationCategory.reminder),
        iOS: const DarwinNotificationDetails(),
      );
      for (var i = 0; i < times.length; i++) {
        await p.zonedSchedule(
          id: i + 1,
          scheduledDate: tz.TZDateTime.from(times[i], tz.UTC),
          notificationDetails: details,
          // a few minutes late at most, and no special permission for exact alarms
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: title,
          body: body,
          payload: 'wird',
        );
      }
    } on Object catch (e) {
      debugPrint('reminders: $e');
    }
  }

  /// No more reminders (and the one showing, if any, goes).
  Future<void> clear() async {
    if (_plugin == null || !_ready) return;
    try {
      await _plugin.cancelAll();
    } on Object catch (e) {
      debugPrint('reminders: $e');
    }
  }
}
