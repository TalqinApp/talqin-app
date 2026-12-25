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
          if (onOpen != null) return onOpen!(_kindOf(r.payload));
          openedByReminder = true; // Windows started the app for it: not ready yet, read when it is
          openedBy = _kindOf(r.payload);
        },
      );
      await deskNoticesKnown();
      final launch = await p.getNotificationAppLaunchDetails();
      openedByReminder = launch?.didNotificationLaunchApp ?? false;
      openedBy = _kindOf(launch?.notificationResponse?.payload);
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

  /// A reminder's payload: its kind, and its time (what the phone has planned is read back from it).
  static String _payload(String kind, DateTime t) => '$kind@${t.toUtc().toIso8601String()}';
  static String? _kindOf(String? payload) => payload?.split('@').first;

  /// From now on, a reminder of [kind] at each of [times] and no other of it ([channel]: their name in the phone's
  /// settings). Only what changed: those already planned (the same time and words, read from the phone) stay, those
  /// no longer wanted go, the new ones are added; opened again, usually none (each is a call to the phone's main thread,
  /// where the screen is drawn too: all of them at every opening made the opening drawing jerk for 3 s).
  Future<void> plan(List<DateTime> times,
      {required String title, required String body, required String channel, String kind = 'wird'}) async {
    final p = _plugin;
    if (p == null || !_ready) return;
    try {
      final base = _base(kind);
      final want = {for (final t in times.take(_most)) _payload(kind, t): t};
      final keep = <int>{}, have = <String>{};
      final drop = <int>{};
      for (final r in await p.pendingNotificationRequests()) {
        if (r.id < base || r.id >= base + _most) continue;
        final same = r.title == title && r.body == body && want.containsKey(r.payload) && have.add(r.payload!);
        (same ? keep : drop).add(r.id);
      }
      // one showing goes too (as the app opens, it has been seen)
      try {
        drop.addAll([
          for (final a in await p.getActiveNotifications())
            if (a.id != null && a.id! >= base && a.id! < base + _most && !keep.contains(a.id)) a.id!
        ]);
      } on Object catch (e) {
        debugPrint('reminders: showing: $e'); // a phone that cannot say (Android before 6)
      }
      for (final id in drop) {
        await p.cancel(id: id);
      }
      final details = Reminders.details(_channel(kind), channel, category: AndroidNotificationCategory.reminder);
      var id = base;
      for (final MapEntry(key: payload, value: t) in want.entries) {
        if (have.contains(payload)) continue;
        while (keep.contains(id)) {
          id++;
        }
        await p.zonedSchedule(
          id: id++,
          scheduledDate: tz.TZDateTime.from(t, tz.UTC),
          notificationDetails: details,
          // a few minutes late at most, and no special permission for exact alarms
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: title,
          body: body,
          payload: payload,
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

  /// [kind]'s reminders taken away: those planned, and any showing now. Only the ones there are: each is a call to the
  /// phone, one at a time on its main thread (all hundred numbers each time froze the screen for seconds).
  static Future<void> _cancel(FlutterLocalNotificationsPlugin p, String kind) async {
    final base = _base(kind);
    bool mine(int? id) => id != null && id >= base && id < base + _most;
    final ids = <int>{
      for (final r in await p.pendingNotificationRequests())
        if (mine(r.id)) r.id,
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
