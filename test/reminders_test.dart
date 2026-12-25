// The reminders on a phone (reminders.dart, through the notifications plugin's Android side, its channel answered by a
// fake phone): only what changed is planned or cancelled, each a call to the phone's main thread. And the lessons'
// reminder turned off (lesson_reminders.dart): its reminders go (the switch once stayed on, and they kept coming).
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/data/account.dart';
import 'package:talqin/data/lesson_reminders.dart';
import 'package:talqin/data/plans.dart';
import 'package:talqin/data/reminders.dart';
import 'package:talqin/data/settings.dart';

/// The reminders planned and cleared, instead of the phone's notifications.
class _Kept extends Reminders {
  final planned = <String>[], cleared = <String>[];
  _Kept() : super.off();

  @override
  Future<void> plan(List<DateTime> times,
          {required String title, required String body, required String channel, String kind = 'wird'}) async =>
      planned.add(kind);

  @override
  Future<void> clear({String kind = 'wird'}) async => cleared.add(kind);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('dexterous.com/flutter/local_notifications');
  final pending = <int, Map>{}, showing = <int>{}; // the phone's: planned (by number: its words), and shown now
  final cancelled = <int>[];
  var planned = 0;
  late Reminders reminders;

  setUp(() async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    pending.clear();
    showing.clear();
    cancelled.clear();
    planned = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      final args = call.arguments;
      switch (call.method) {
        case 'initialize':
          return true;
        case 'zonedSchedule':
          planned++;
          pending[(args as Map)['id'] as int] = {'title': args['title'], 'body': args['body'], 'payload': args['payload']};
        case 'cancel':
          final id = (args as Map)['id'] as int;
          cancelled.add(id);
          pending.remove(id);
          showing.remove(id);
        case 'pendingNotificationRequests':
          return [
            for (final MapEntry(key: id, value: r) in pending.entries) {'id': id, ...r}
          ];
        case 'getActiveNotifications':
          return [
            for (final id in showing) {'id': id}
          ];
      }
      return null;
    });
    reminders = Reminders();
    await reminders.start();
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
  });

  final now = DateTime.now();
  List<DateTime> days(int n, {int from = 1}) => [for (var i = from; i < from + n; i++) now.add(Duration(days: i))];
  Future<void> plan(int n, {String kind = 'lessons', int from = 1}) =>
      reminders.plan(days(n, from: from), title: 't', body: 'b', channel: 'c', kind: kind);

  test('planned on a phone with none: nothing cancelled', () async {
    await plan(14);
    expect(planned, 14);
    expect(cancelled, isEmpty);
    expect(pending.keys.toSet(), {for (var i = 0; i < 14; i++) 101 + i});
  });

  test('the same planned again (the app opened again): nothing planned, nothing cancelled', () async {
    await plan(14);
    planned = 0;
    await plan(14);
    expect([planned, cancelled.length], [0, 0]);
    expect(pending.keys.toSet(), {for (var i = 0; i < 14; i++) 101 + i});
  });

  test('a day later: the one gone is cancelled, only the new day planned (in its number)', () async {
    await plan(14);
    planned = 0;
    await plan(14, from: 2);
    expect(cancelled, [101]);
    expect(planned, 1);
    expect(pending.keys.toSet(), {for (var i = 0; i < 14; i++) 101 + i});
    expect(pending[101]!['payload'], startsWith('lessons@'));
  });

  test('planned again, one fewer (today done): only the one left over is cancelled', () async {
    await plan(14);
    planned = 0;
    await plan(13, from: 2);
    expect([cancelled, planned], [[101], 0]);
    expect(pending.keys.toSet(), {for (var i = 1; i < 14; i++) 101 + i});
  });

  test('other words (another language): all planned again', () async {
    await plan(3);
    planned = 0;
    await reminders.plan(days(3), title: 'T', body: 'B', channel: 'c', kind: 'lessons');
    expect([planned, cancelled.length], [3, 3]);
    expect(pending.values.map((r) => r['title']).toSet(), {'T'});
  });

  test('left by an older app (its payload the kind alone): replaced once', () async {
    for (var i = 0; i < 3; i++) {
      pending[101 + i] = {'title': 't', 'body': 'b', 'payload': 'lessons'};
    }
    await plan(3);
    expect([planned, cancelled.length], [3, 3]);
    planned = 0;
    await plan(3);
    expect(planned, 0);
  });

  test('a reminder showing goes when they are planned again', () async {
    await plan(14);
    pending.remove(101);
    showing.add(101); // today's, shown
    cancelled.clear();
    await plan(13, from: 2);
    expect(cancelled.toSet(), {101});
    expect(showing, isEmpty);
  });

  test('turned off: only its own reminders there are cancelled, not the other kind\'s', () async {
    await plan(14, kind: 'wird');
    await plan(14);
    cancelled.clear();
    await reminders.clear(kind: 'lessons');
    expect(cancelled, hasLength(14));
    expect(cancelled.every((id) => id >= 101 && id < 201), isTrue);
    expect(pending.keys.toSet(), {for (var i = 0; i < 14; i++) 1 + i}); // the wird's stay
  });

  test('the lessons\' reminder turned off: the switch is told, and its reminders go', () async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    final settings = await Settings.load();
    final dir = Directory.systemTemp.createTempSync('talqin_reminders');
    addTearDown(() => dir.deleteSync(recursive: true));
    final account = Account.off()..debugProfile = ('Reader', 'reader@example.com');
    final plans = Plans(account, dir: dir);
    await plans.ready;
    await plans.add(preset: 'own', parts: const [Part(67, 1, 30)], perDay: 5, reciter: 'r');
    final kept = _Kept();
    LessonReminders(settings, plans, kept);
    var told = 0;
    settings.addListener(() => told++);

    settings.lessonRemindAt = 8 * 60;
    expect(kept.planned, ['lessons']);
    told = 0;
    settings.lessonRemindAt = null; // the switch off
    expect(told, 1); // the card drawn again: off
    expect(settings.lessonRemindAt, isNull);
    expect(kept.cleared, ['lessons']);
    // the app opened with it off: any the phone still has go (an older app's switch left them)
    LessonReminders(settings, plans, kept).replan();
    expect(kept.cleared, ['lessons', 'lessons']);
  });
}
