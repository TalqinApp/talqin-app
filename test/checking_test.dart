// The reader's time for mistake checking as the server says it (checking.dart), and a checking recitation with the production server's
// own messages (recitation.dart): its place in the waiting line, and checking stopping while following goes on.
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/data/account.dart';
import 'package:talqin/data/api.dart';
import 'package:talqin/data/checking.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/settings.dart';
import 'package:talqin/l10n/app_localizations.dart';
import 'package:talqin/services.dart';
import 'package:talqin/recite/ear.dart';
import 'package:talqin/recite/recitation.dart';
import 'package:talqin/ui/checking_ui.dart';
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

  Map<String, dynamic> day(double? minutes, double? left) => {
        'limits': {'minutes_day': minutes},
        'left': {'minutes': left},
        'resets': DateTime.now().add(const Duration(hours: 5)).toIso8601String(),
      };

  test("the day's minutes as the server says them, then used up; no limit; another day", () {
    final time = Checking(Account.off(), () => api, enabled: false);
    expect((time.known, time.usedUp), (false, false));
    time.apply(day(60, 12.5));
    expect((time.known, time.minutesDay, time.minutesLeft, time.usedUp), (true, 60, 12.5, false));
    time.spent(600);
    expect((time.minutesLeft, time.usedUp), (2.5, false));
    time.spent(600);
    expect((time.minutesLeft, time.usedUp), (0, true));
    time.apply({...day(60, 0), 'resets': DateTime.now().subtract(const Duration(minutes: 1)).toIso8601String()});
    expect(time.usedUp, isFalse, reason: 'used up yesterday');
    time.apply(day(null, null)); // the staff's: no limit
    time.spent(9000);
    expect((time.minutesDay, time.minutesLeft, time.usedUp), (null, null, false));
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

    test('the server lost while the last verdicts are awaited: the recitation ends', () {
      r.status = Status.finishing;
      r.debugServerGone(onDevice: false);
      expect(r.status, Status.idle);
      expect(r.error, isNull);
      r.clear();
    });

    test('what is left, live', () {
      final t = lookupAppLocalizations(const Locale('en'));
      final time = Checking(Account.off(), () => api, enabled: false)..apply(day(60, 35));
      expect((leftText(t, time, r), timeLow(t, time, r)), ('35 min left', null));
      r.sentS = 31 * 60;
      expect((leftText(t, time, r), timeLow(t, time, r)), ('4 min left', 'Mistake detection: 4 minutes left today'));
      time.apply(day(null, null));
      expect((leftText(t, time, r), timeLow(t, time, r)), (null, null));
      r.sentS = 0;
    });
  });

  test('checking: on while minutes are left; turned off by the reader, it stays off (a search, another day)',
      () async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    final settings = await Settings.load();
    final dir = Directory.systemTemp.createTempSync('talqin_check');
    addTearDown(() => dir.existsSync() ? dir.deleteSync(recursive: true) : null); // no leftovers
    final library = Library(api, 'warsh', dir: dir), ear = Ear();
    final s = Services(settings, library, ear, Recitation(settings, library, ear),
        dataDir: Directory('${dir.path}/data'), sync: false);
    s.account.debugProfile = ('Reader', 'r@example.com');
    s.checking.apply(day(60, 40));
    expect(settings.checkMistakes, isTrue); // some minutes left
    s.chooseChecking(false);
    s.checkAsTimeAllows(); // a place opened from a search
    expect(settings.checkMistakes, isFalse);
    s.checking.apply(day(60, 0)); // the day's minutes used up...
    s.checking.apply(day(60, 60)); // ...and back the next day
    expect(settings.checkMistakes, isFalse); // still as the reader left it
    s.chooseChecking(true);
    s.checking.apply(day(60, 0));
    expect(settings.checkMistakes, isFalse); // nothing left
    s.checking.apply(day(60, 60));
    s.checkAsTimeAllows();
    expect(settings.checkMistakes, isTrue); // back the next day
  });
}
