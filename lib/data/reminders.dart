// The reminders, the wird's and the lessons': notifications the phone shows by itself at the times planned
// (flutter_local_notifications; no server), each kind on its own (its own numbers, channel, and what a tap opens: the
// Quran page where the reader stopped, or their plans). The times are kept as instants (UTC), each worked out from the
// reader's own clock (wird.dart, lesson_reminders.dart), so no time zone database is needed. Every notification of the
// app is shown whole on the lock screen (nothing in it is private) and pops up at the top ([details]); the phone's own
// settings still decide whether it shows there at all. On Windows the same; on Linux nothing can wait for its time while
// the app is closed: no reminders there (services.dart).
import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../platform/desk.dart';
import '../platform/desk_window.dart';

class Reminders {
  final FlutterLocalNotificationsPlugin? _plugin; // null: the tests (no phone)
  bool _ready = false;
  void Function(String? kind)? onOpen; // a reminder was tapped while the app was running ('wird', 'lessons')
  bool openedByReminder = false; // the app was started by a tap on a reminder...
  String? openedBy; // ...of this kind

  Reminders() : _plugin = FlutterLocalNotificationsPlugin();

  /// No reminders at all (the tests).
  Reminders.off() : _plugin = null;

  /// How every notification of the app looks: on the lock screen whole (its text is not private), popping up at the top
  /// with its sound ([channel]: its id, [name]: its name in the phone's settings).
  static NotificationDetails details(String channel, String name, {AndroidNotificationCategory? category}) =>
      NotificationDetails(
        android: AndroidNotificationDetails(channel, name,
            icon: 'ic_notification',
            color: const Color(0xFF047857),
            category: category,
            importance: Importance.high,
            priority: Priority.high,
            visibility: NotificationVisibility.public),
        iOS: const DarwinNotificationDetails(),
        windows: const WindowsNotificationDetails(),
      );

  /// A kind's channel. The first ones ('wird', 'lessons') were made quieter (no pop-up); a phone keeps a channel as it
  /// was first made, so these are new, and the old ones are taken away ([start]).
  static String _channel(String kind) => '$kind-2';

  Future<void> start() async {
    final p = _plugin;
    if (p == null) return;
    try {
      final android = p.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      for (final old in const ['wird', 'lessons']) {
        await android?.deleteNotificationChannel(channelId: old); // planned again on the new ones as the app starts
      }
      await p.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_notification'),
          // asked only when the reader turns reminders on
          iOS: DarwinInitializationSettings(
              requestAlertPermission: false, requestBadgePermission: false, requestSoundPermission: false),
          // how Windows knows the app (the installer's shortcut has the same id)
          windows: WindowsInitializationSettings(
              appName: 'Talqin - تلقين',
              appUserModelId: 'TalqinApp.Talqin',
              guid: '7c1f5a3e-52d4-4c0e-9d0b-3a6e8f21b7c4'),
        ),
        onDidReceiveNotificationResponse: (r) {
          deskToFront();
          if (onOpen != null) return onOpen!(r.payload);
          openedByReminder = true; // Windows started the app for it: not ready yet, read when it is
          openedBy = r.payload;
        },
      );
      await deskNoticesKnown();
      final launch = await p.getNotificationAppLaunchDetails();
      openedByReminder = launch?.didNotificationLaunchApp ?? false;
      openedBy = launch?.notificationResponse?.payload;
      _ready = true;
      if (openedByReminder) onOpen?.call(openedBy);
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
      if (onDesk) return true; // Windows asks nothing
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

  /// Each kind's numbers: the wird's from 1, the lessons' from 101 (a kind is planned again without the other), at
  /// most [_most] each.
  static int _base(String kind) => kind == 'lessons' ? 101 : 1;
  static const _most = 100;

  /// From now on, a reminder of [kind] at each of [times] and no other of it ([channel]: their name in the phone's
  /// settings).
  Future<void> plan(List<DateTime> times,
      {required String title, required String body, required String channel, String kind = 'wird'}) async {
    final p = _plugin;
    if (p == null || !_ready) return;
    try {
      final n = times.length < _most ? times.length : _most;
      // the first n: planned again just below (the same number replaces it; on Windows it would be a second one)
      await _cancel(p, kind, keep: onDesk ? 0 : n);
      final details = Reminders.details(_channel(kind), channel, category: AndroidNotificationCategory.reminder);
      for (var i = 0; i < n; i++) {
        await p.zonedSchedule(
          id: _base(kind) + i,
          scheduledDate: tz.TZDateTime.from(times[i], tz.UTC),
          notificationDetails: details,
          // a few minutes late at most, and no special permission for exact alarms
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: title,
          body: body,
          payload: kind,
        );
      }
    } on Object catch (e) {
      debugPrint('reminders: $e');
    }
  }

  /// No more reminders of [kind] (and the one showing, if any, goes).
  Future<void> clear({String kind = 'wird'}) async {
    if (_plugin == null || !_ready) return;
    try {
      await _cancel(_plugin, kind);
    } on Object catch (e) {
      debugPrint('reminders: $e');
    }
  }

  /// [kind]'s reminders taken away, but for its first [keep] planned (planned again at once): those planned past them,
  /// and any showing now. Only the ones there are: each is a call to the phone, one at a time on its main thread (all
  /// hundred numbers each time froze the screen for seconds).
  static Future<void> _cancel(FlutterLocalNotificationsPlugin p, String kind, {int keep = 0}) async {
    final base = _base(kind);
    bool mine(int? id) => id != null && id >= base && id < base + _most;
    final ids = <int>{
      for (final r in await p.pendingNotificationRequests())
        if (mine(r.id) && r.id >= base + keep) r.id,
    };
    try {
      ids.addAll([for (final a in await p.getActiveNotifications()) if (mine(a.id)) a.id!]);
    } on Object catch (e) {
      debugPrint('reminders: showing: $e'); // a phone that cannot say (Android before 6)
    }
    for (final id in ids) {
      await p.cancel(id: id);
    }
  }
}
