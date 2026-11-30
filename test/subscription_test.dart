// The reader's plan as the server says it (subscription.dart), and a checking recitation with the production server's
// own messages (recitation.dart): its place in the waiting line, and checking stopping while following goes on.
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/data/account.dart';
import 'package:talqin/data/api.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/settings.dart';
import 'package:talqin/data/subscription.dart';
import 'package:talqin/l10n/app_localizations.dart';
import 'package:talqin/services.dart';
import 'package:talqin/recite/ear.dart';
import 'package:talqin/recite/recitation.dart';
import 'package:talqin/ui/plan_ui.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

Map<String, dynamic> piece(int w0, int w1) => {
      'type': 'piece',
      't0': 0.0,
      't1': 1.0,
      'w0': w0,
      'w1': w1,
      'words': [
        for (var w = w0; w <= w1; w++) {'w': w, 'v': w == w1 ? 'letter' : 'ok', 't0': 0.1, 't1': 0.5},
      ],
    };

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Api api;
  setUpAll(() => api = Api('http://localhost:9'));

  test('the plan as the server says it', () {
    final sub = Subscription(Account.off(), () => api, enabled: false);
    expect(sub.plan, 'free');
    expect(sub.checks, isFalse);
    sub.apply({
      'plan': 'basic',
      'ends': '2026-12-14T00:00:00+01:00',
      'trial': {'available': false, 'ends': null, 'days_left': 0},
      'features': ['wird', 'memorization', 'streaks', 'statistics', 'checking'],
      'limits': {'words_day': 100, 'hours_week': null},
      'used': {'words_today': 40, 'hours_week': 0.1},
      'left': {'words': 60, 'hours': null},
      'resets': '2026-11-15T00:00:00+01:00',
      'checking_now': true,
    });
    expect(sub.known && sub.checks && sub.has(Feature.memorization), isTrue);
    expect(sub.has(Feature.voiceSession), isFalse);
    expect((sub.wordsDay, sub.wordsLeft, sub.hoursLeft), (100, 60, null));
    expect(sub.ends!.toUtc(), DateTime.utc(2026, 12, 13, 23));
    sub.spent(55, 300);
    expect((sub.wordsLeft, sub.wordsToday, sub.usedUp), (5, 95, false));
    sub.spent(10, 60);
    expect((sub.wordsLeft, sub.usedUp), (0, true));
    sub.apply({
      'plan': 'pro',
      'features': ['checking', 'voice_session', 'voice_history', 'mistake_stats'],
      'limits': {'words_day': null, 'hours_week': 12.0},
      'used': {'words_today': 0, 'hours_week': 11.5},
      'left': {'words': null, 'hours': 0.5},
    });
    expect((sub.wordsLeft, sub.hoursLeft, sub.usedUp), (null, 0.5, false));
    sub.spent(0, 1800);
    expect(sub.usedUp, isTrue);
  });

  test('the launch: Pro free for those who ask, until it ends; no payment before', () {
    final sub = Subscription(Account.off(), () => api, enabled: false);
    expect(sub.payOpen, isFalse);
    expect(sub.launchOn, DateTime.now().isBefore(DateTime(2027))); // until the server says otherwise
    sub.apply({
      'plan': 'pro',
      'source': 'launch',
      'ends': '2099-01-01T00:00:00+01:00',
      'features': ['checking', 'voice_history'],
      'launch': {'plan': 'pro', 'until': '2099-01-01T00:00:00+01:00', 'open': true, 'given': true},
    });
    expect((sub.onLaunch, sub.launchGiven, sub.launchOn), (true, true, true));
    sub.apply({
      'plan': 'pro',
      'source': 'staff',
      'features': ['checking'],
      'launch': {'plan': 'pro', 'until': '2020-01-01T00:00:00+01:00', 'open': true, 'given': false},
    });
    expect((sub.onLaunch, sub.launchGiven, sub.launchOn), (false, false, false)); // given by the staff; the launch over
  });

  test('what a plan costs this reader now', () {
    final q = Quote.fromJson({'plan': 'pro', 'kind': 'upgrade', 'price': 350, 'credit': 500,
      'starts': '2026-11-14T10:00:00+01:00', 'ends': '2026-12-14T10:00:00+01:00'});
    expect((q.kind, q.price, q.credit), ('upgrade', 350, 500));
    expect(q.ends!.difference(q.starts!), const Duration(days: 30));
  });

  group('a checking recitation', () {
    late Recitation r;
    setUpAll(() async {
      SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
      final settings = await Settings.load();
      final dir = Directory.systemTemp.createTempSync('talqin_sub');
      addTearDown(() => dir.existsSync() ? dir.deleteSync(recursive: true) : null); // no leftovers
      r = Recitation(settings, Library(api, 'warsh', dir: dir), Ear());
    });

    setUp(() {
      r.clear();
      r.mode = Mode.memorize;
      r.debugToServer = true; // the audio goes to the server: its messages are taken
    });

    test('its place in line, until the judge starts', () {
      r.debugLine({'type': 'queue', 'position': 3, 'wait_s': 40});
      expect(r.queue, (3, 40));
      r.debugTake(const Started());
      expect(r.queue, isNull);
    });

    test('judged words are counted; after checking stops, words are only said', () {
      r.debugTake(Message.fromJson(piece(10, 12))!);
      expect(r.judgedWords, 3);
      expect(r.verdicts.keys, containsAll([10, 11, 12]));
      r.debugLine({'type': 'following', 'why': 'limit', 'resets': '2026-11-15T00:00:00+01:00'});
      expect(r.checkOff?.why, 'limit');
      expect(r.checkOff?.resets?.toUtc(), DateTime.utc(2026, 11, 14, 23));
      expect(r.queue, isNull);
      r.debugTake(Message.fromJson(piece(13, 15))!);
      expect(r.judgedWords, 3); // not judged
      expect(r.verdicts.containsKey(14), isFalse);
      expect(r.said, containsAll([13, 14, 15]));
    });

    test('the server lost while the phone follows itself: checking stops, the recitation goes on', () {
      r.status = Status.mic;
      r.debugServerGone(onDevice: true);
      expect(r.checkOff?.why, 'down');
      expect(r.status, Status.mic); // still reciting
      expect(r.error, isNull);
      r.debugTake(Message.fromJson(piece(13, 15))!, fromServer: false);
      expect(r.said, containsAll([13, 14, 15])); // followed on the phone
      r.status = Status.idle;
      r.clear();
    });

    test('the server lost while it followed the recitation: the recitation ends', () {
      r.status = Status.mic;
      r.debugServerGone(onDevice: false);
      expect(r.status, Status.idle);
      expect(r.error, isA<ConnectError>());
      r.clear();
    });

    test('what is left, live', () {
      final t = lookupAppLocalizations(const Locale('en'));
      final sub = Subscription(Account.off(), () => api, enabled: false)
        ..apply({
          'plan': 'trial',
          'features': ['checking'],
          'limits': {'words_day': 100},
          'left': {'words': 100}
        });
      r.debugTake(Message.fromJson(piece(20, 24))!);
      expect(leftText(t, sub, r), '95 left');
      sub.apply({
        'plan': 'medium',
        'features': ['checking'],
        'limits': {'hours_week': 5.0},
        'left': {'hours': 4.5}
      });
      expect(leftText(t, sub, r), '4.5 h left');
    });
  });

  test('checking: on when the plan brings it; turned off by the reader, it stays off (a search, the plan again)',
      () async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    final settings = await Settings.load();
    final dir = Directory.systemTemp.createTempSync('talqin_check');
    addTearDown(() => dir.existsSync() ? dir.deleteSync(recursive: true) : null); // no leftovers
    final library = Library(api, 'warsh', dir: dir), ear = Ear();
    final s = Services(settings, library, ear, Recitation(settings, library, ear),
        dataDir: Directory('${dir.path}/data'), sync: false);
    Map<String, dynamic> plan(int left) => {
          'plan': 'basic',
          'features': ['checking'],
          'limits': {'words_day': 100, 'hours_week': null},
          'used': {'words_today': 100 - left, 'hours_week': 0},
          'left': {'words': left, 'hours': null},
        };
    s.subscription.apply(plan(60));
    expect(settings.checkMistakes, isTrue); // the plan brought it
    s.chooseChecking(false);
    s.checkAsPlanAllows(); // a place opened from a search
    expect(settings.checkMistakes, isFalse);
    s.subscription.apply(plan(0)); // the day's words used up...
    s.subscription.apply(plan(100)); // ...and back the next day
    expect(settings.checkMistakes, isFalse); // still as the reader left it
    s.chooseChecking(true);
    s.subscription.apply(plan(0));
    expect(settings.checkMistakes, isFalse); // nothing left
    s.subscription.apply(plan(100));
    s.checkAsPlanAllows();
    expect(settings.checkMistakes, isTrue); // back with the plan
  });
}
