// The daily wird's rules (lib/data/wird.dart): how much of a goal a day holds, when the reminders are planned, and the
// wird kept for each account (its reminders planned, cleared on signing out, gone with the account).
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/data/account.dart';
import 'package:talqin/data/activity.dart';
import 'package:talqin/data/api.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/reminders.dart';
import 'package:talqin/data/settings.dart';
import 'package:talqin/data/stats.dart';
import 'package:talqin/data/wird.dart';

/// The reminders planned, instead of the phone's notifications.
class _Planned extends Reminders {
  List<DateTime>? times;
  String? body;
  int clears = 0;
  _Planned() : super.off();

  @override
  Future<void> plan(List<DateTime> times,
      {required String title, required String body, required String channel, String kind = 'wird'}) async {
    this.times = times;
    this.body = body;
  }

  @override
  Future<void> clear({String kind = 'wird'}) async {
    times = null;
    clears++;
  }
}

void main() {
  DayTotal day({double seconds = 0, double pages = 0, int ayahs = 0}) => DayTotal('2026-11-06')
    ..seconds = seconds
    ..pages = pages
    ..ayahs = ayahs;

  test('how much of a goal a day holds', () {
    const minutes = WirdGoal(WirdKind.minutes, 10), pages = WirdGoal(WirdKind.pages, 2), ayahs = WirdGoal(WirdKind.ayahs, 20);
    expect(minutes.share(day(seconds: 300)), 0.5);
    expect(minutes.met(day(seconds: 599)), isFalse);
    expect(minutes.met(day(seconds: 600)), isTrue);
    expect(pages.met(day(pages: 1.995)), isTrue); // two pages' shares added up, a hair short
    expect(pages.met(day(pages: 1.9)), isFalse);
    expect(ayahs.share(day(ayahs: 40)), 1);
    expect(doneNumber(pages, day(pages: 1.96)), '1.9'); // never more than was recited
    expect(doneNumber(minutes, day(seconds: 359)), '5');
    // by hizbs or juz: their shares of the words recited, as pages; how often that makes a khatma
    const hizb = WirdGoal(WirdKind.hizbs, 1), juz = WirdGoal(WirdKind.juzs, 2);
    expect(hizb.met(DayTotal('2026-11-06')..hizbs = 0.996), isTrue);
    expect(juz.share(DayTotal('2026-11-06')..juzs = 1), 0.5);
    expect(doneNumber(hizb, DayTotal('2026-11-06')..hizbs = 0.47), '0.4');
    expect((hizb.khatmaDays(604), juz.khatmaDays(604), pages.khatmaDays(604), minutes.khatmaDays(604)), (60, 15, 302, null));
  });

  test('reminders: each day at the time, not today when its wird is done or the time has passed', () {
    final evening = DateTime(2026, 11, 6, 18);
    final times = reminderTimes(evening, 20 * 60 + 30, todayDone: false);
    expect(times, hasLength(14));
    expect(times.first, DateTime(2026, 11, 6, 20, 30));
    expect(times[1], DateTime(2026, 11, 7, 20, 30));
    expect(reminderTimes(evening, 20 * 60, todayDone: true).first, DateTime(2026, 11, 7, 20));
    expect(reminderTimes(DateTime(2026, 11, 6, 21), 20 * 60, todayDone: false).first, DateTime(2026, 11, 7, 20));
    final endOfMonth = reminderTimes(DateTime(2026, 11, 30, 23, 59), 6 * 60, todayDone: false);
    expect(endOfMonth.first, DateTime(2026, 12, 1, 6)); // over the month's end
    expect(endOfMonth, hasLength(13));
  });

  test('the wird is kept for each account, with its reminders', () async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    final settings = await Settings.load();
    settings.locale = const Locale('ar');
    final dir = Directory.systemTemp.createTempSync('talqin_wird');
    addTearDown(() => dir.deleteSync(recursive: true));
    final account = Account.off();
    final activity = Activity(account, dir: dir);
    final reminders = _Planned();
    final wird = Wird(settings, account, activity, Library(Api('http://localhost:9'), 'warsh', dir: dir), reminders);
    // a guest's wird: kept, and the account's when they sign in
    expect(wird.on, isTrue);
    wird.goal = const WirdGoal(WirdKind.pages, 2);
    wird.mark('2026-11-01', true);

    account.debugProfile = ('Reader', 'reader@example.com');
    expect(wird.on, isTrue);
    expect(wird.goal, const WirdGoal(WirdKind.pages, 2));
    expect(wird.markedOn('2026-11-01'), isTrue);
    expect(settings.wirdOf('guest'), isNull);
    wird.goal = null;
    expect(wird.goal, isNull);
    wird.goal = const WirdGoal(WirdKind.minutes, 10);
    expect(reminders.times, isNull); // no reminder asked for
    wird.remindAt = 20 * 60;
    expect(reminders.times, isNotEmpty);
    expect(reminders.body, 'تذكير بوردك: 10 دقائق. أكمل تلاوتك.'); // the text as worded on 2026-11-28

    account.debugProfile = null; // signed out: a guest again, with no wird yet, no reminders
    expect(wird.goal, isNull);
    expect(reminders.times, isNull);

    account.debugProfile = ('Reader', 'reader@example.com'); // back: as it was
    expect(wird.goal, const WirdGoal(WirdKind.minutes, 10));
    expect(wird.remindAt, 20 * 60);
    expect(reminders.times, isNotEmpty);

    wird.goal = null; // stopped: its reminder too
    expect(wird.remindAt, isNull);
    expect(reminders.times, isNull);
    wird.goal = const WirdGoal(WirdKind.pages, 4);
    wird.forget('debug'); // the account was deleted
    expect(settings.wirdOf('debug'), isNull);
  });

  test('a day marked done by the reader (read without the app listening): done, kept, taken back', () async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    final settings = await Settings.load();
    final dir = Directory.systemTemp.createTempSync('talqin_wird');
    addTearDown(() => dir.deleteSync(recursive: true));
    final account = Account.off()..debugProfile = ('Reader', 'reader@example.com');
    final reminders = _Planned();
    final wird = Wird(settings, account, Activity(account, dir: dir),
        Library(Api('http://localhost:9'), 'warsh', dir: dir), reminders);
    wird.goal = const WirdGoal(WirdKind.pages, 7); // the reader's own number
    wird.remindAt = 23 * 60 + 59;
    final today = dayOf(DateTime.now()), nothing = DayTotal(today);
    expect(wird.met(today, nothing), isFalse);

    wird.mark(today, true);
    expect(wird.met(today, nothing), isTrue);
    expect(wird.share(today, nothing), 1);
    expect(wird.doneToday, isTrue);
    expect(reminders.times!.any((t) => dayOf(t) == today), isFalse); // today's reminder goes
    // kept with the wird (its document, as the server keeps it for another phone)
    final doc = wird.toDoc();
    expect(doc['marked'], [today]);
    expect(doc['amount'], 7);
    // a mark older than 60 days goes as another is made
    final old = addDays(today, -90);
    wird.applyDoc({...doc, 'marked': [old, today], 'updated': (doc['updated'] as int) + 1});
    expect(wird.markedOn(old), isTrue);
    wird.mark(addDays(today, -1), true);
    expect(wird.markedOn(old), isFalse);
    // taken back
    wird.mark(today, false);
    expect(wird.met(today, nothing), isFalse);
    expect(wird.doneToday, isFalse);
  });
}
