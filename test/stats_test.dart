// The statistics' rules (lib/data/stats.dart) on the real Mushaf text: an ayah counts when all its words were
// recited that day, a day of the streak needs one whole ayah, the streak and the longest one, how much of the Quran
// was recited. The statistics added up as recitations come (a new one counts its day again) are the same as all
// added up at once, and a long history is added up in the background. And the recitations kept for each account
// (lib/data/activity.dart).
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/data/account.dart';
import 'package:talqin/data/activity.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/stats.dart';
import 'package:talqin/recite/recitation.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

void main() {
  final index = QuranIndex(QuranData.fromJson(
      jsonDecode(File('assets/riwayat/warsh/quran.json').readAsStringSync()) as Map<String, dynamic>));
  final q = index.q;
  int first(int s, int a) => index.firstWord(s, a)!;
  int last(int s, int a) {
    var w = first(s, a);
    while (w + 1 < index.length && q.sura[w + 1] == s && q.ayah[w + 1] == a) {
      w++;
    }
    return w;
  }

  (int, int) ayah(int s, int a) => (first(s, a), last(s, a));
  var n = 0;
  Session on(String day, List<(int, int)> words, {double seconds = 60, String riwayah = 'warsh'}) => Session(
      id: '${n++}', day: day, at: 0, riwayah: riwayah, mode: 'follow', seconds: seconds, words: words);
  Stats stats(List<Session> s, [String today = '2026-11-06']) =>
      Stats.of(s, index, 'warsh', dateOf(today).add(const Duration(hours: 20)));

  test('an ayah counts when all its words were recited that day', () {
    final (a0, a1) = ayah(2, 2);
    final (b0, b1) = ayah(2, 3);
    final s = stats([
      on('2026-11-06', [(a0, a1), (b0, b1 - 1)]) // Al-Baqarah 2 whole, 3 without its last word
    ]);
    expect(s.day('2026-11-06').ayahs, 1);
    expect(s.day('2026-11-06').words, (a1 - a0 + 1) + (b1 - b0));
    expect(s.todayCounts, isTrue);
  });

  test('an ayah recited in two parts on one day counts once, and again on another day', () {
    final (a0, a1) = ayah(2, 255);
    final s = stats([
      on('2026-11-05', [(a0, a0 + 10)]),
      on('2026-11-05', [(a0 + 11, a1)]),
      on('2026-11-05', [(a0, a1)]), // recited again the same day: once
      on('2026-11-06', [(a0, a1)]),
    ]);
    expect(s.day('2026-11-05').ayahs, 1);
    expect(s.day('2026-11-05').words, a1 - a0 + 1);
    expect(s.ayahs, 2);
    expect(s.seconds, 240);
  });

  test('a basmala is not an ayah, nor its words the Quran\'s', () {
    final b = index.startWord(2, 1)!; // Al-Baqarah's basmala
    expect(q.ayah[b], 0);
    final s = stats([on('2026-11-06', [(b, first(2, 1) - 1)])]);
    expect(s.day('2026-11-06').ayahs, 0);
    expect(s.day('2026-11-06').words, 0);
    expect(s.covered, 0);
  });

  test('the streak runs to today, or to yesterday while today has nothing yet', () {
    final a = ayah(112, 1);
    final days = ['2026-10-30', '2026-10-31', '2026-11-01', '2026-11-03', '2026-11-04', '2026-11-05'];
    final s = stats([for (final d in days) on(d, [a])]);
    expect(s.streak, 3); // 3, 4, 5 November; today (the 6th) can still keep it
    expect(s.best, 3); // 30 October to 1 November, through the end of a month
    expect(s.activeDays, 6);
    expect(s.todayCounts, isFalse);
    expect(stats([for (final d in [...days, '2026-11-06']) on(d, [a])]).streak, 4);
    expect(stats([for (final d in days) on(d, [a])], '2026-11-07').streak, 0); // a day missed
  });

  test('part of an ayah is reciting time, not a day of the streak', () {
    final (a0, _) = ayah(2, 282);
    final s = stats([on('2026-11-06', [(a0, a0 + 5)], seconds: 30)]);
    expect(s.todayCounts, isFalse);
    expect(s.streak, 0);
    expect(s.day('2026-11-06').seconds, 30);
  });

  test('how much of the Quran was recited, and of each juz and hizb', () {
    final fatiha = (first(1, 1), last(1, 7));
    final s = stats([on('2026-11-01', [fatiha]), on('2026-11-06', [fatiha])]);
    final words = [for (var w = fatiha.$1; w <= fatiha.$2; w++) if (q.ayah[w] > 0) w].length;
    expect(s.covered, words);
    expect(s.coverable, greaterThan(70000));
    final juz1 = [for (var w = 0; w < index.length; w++) if (q.ayah[w] > 0 && index.juzOf(w) == 1) w].length;
    expect(s.juz[0], words / juz1);
    expect(s.juz.sublist(1).every((x) => x == 0), isTrue);
    final hizb1 = [for (var w = 0; w < index.length; w++) if (q.ayah[w] > 0 && index.hizbOf(w) == 1) w].length;
    expect(hizb1, lessThan(juz1));
    expect(s.hizb[0], words / hizb1);
    expect(s.hizb.sublist(1).every((x) => x == 0), isTrue);
    // the day's hizbs and juz: each one's share of its words, added up
    expect(s.day('2026-11-06').hizbs, closeTo(words / hizb1, 1e-9));
    expect(s.day('2026-11-06').juzs, closeTo(words / juz1, 1e-9));
  });

  test('a page recited whole is one page, half of it about a half', () {
    final page = [for (var w = 0; w < index.length; w++) if (index.wordPage[w] == 3 && q.ayah[w] > 0) w];
    final whole = stats([on('2026-11-06', [(page.first, page.last)])]);
    expect(whole.day('2026-11-06').pages, closeTo(1, 1e-9));
    final half = stats([on('2026-11-06', [(page.first, page[page.length ~/ 2 - 1])])]);
    expect(half.day('2026-11-06').pages, closeTo(0.5, 0.01));
    expect(half.pages, half.day('2026-11-06').pages);
  });

  test('another riwayah\'s recitations count their time only', () {
    final s = stats([on('2026-11-06', [ayah(1, 2)], riwayah: 'hafs', seconds: 90)]);
    expect(s.day('2026-11-06').seconds, 90);
    expect(s.day('2026-11-06').words, 0);
  });

  test('reciting time: the phrases, and the pauses between them up to 10 s', () {
    Piece p(double t0, double t1) => Piece(t0: t0, t1: t1, heard: '', w0: 0, w1: 1);
    expect(Recitation.recitingSeconds([p(0, 5), p(6.5, 10), p(40, 45)]), 5 + 1.5 + 3.5 + 5); // a 30 s rest left out
    expect(Recitation.recitingSeconds([]), 0);
  });

  // a history over [days] days, recitations of a page or so here and there (and one of another riwayah), as readers do
  List<Session> history(int days, {int seed = 1}) {
    final r = Random(seed);
    final list = <Session>[];
    for (var d = days; d > 0; d--) {
      if (r.nextDouble() < 0.2) continue; // a day without reciting
      final day = dayOf(DateTime(2026, 11, 6).subtract(Duration(days: d)));
      for (var k = r.nextInt(4); k >= 0; k--) {
        final w0 = r.nextInt(index.length - 400), n = 20 + r.nextInt(300);
        list.add(on(day, [(w0, w0 + n), if (r.nextBool()) (w0 + n + 5, w0 + n + 40)], seconds: n * 0.7,
            riwayah: r.nextDouble() < 0.03 ? 'hafs' : 'warsh'));
      }
    }
    return list;
  }

  // everything the statistics say, to compare two ways of adding them up
  List<Object> all(Stats s, List<Session> sessions) => [
        s.streak, s.best, s.seconds, s.ayahs, s.words, s.pages, s.activeDays, s.covered, s.coverable, s.juz, s.hizb,
        s.todayCounts,
        for (final d in {for (final x in sessions) x.day})
          [s.day(d).seconds, s.day(d).words, s.day(d).ayahs, s.day(d).pages],
      ];

  test('added up as they come, or in the background: the same statistics as all at once', () async {
    final list = history(400);
    final now = dateOf('2026-11-06').add(const Duration(hours: 20));
    final once = all(Stats.of(list, index, 'warsh', now), list);
    // one by one, as the reader recites (each a new list, grown by one, as activity.dart keeps it)
    final one = Tally.of(const [], index, 'warsh');
    for (var i = 1; i <= list.length; i++) {
      one.catchUp(list.sublist(0, i));
    }
    expect(all(one.stats(now), list), once);
    // in batches (recitations from the server), a day already counted getting more
    final batches = Tally.of(list.sublist(0, 100), index, 'warsh')..catchUp(list.sublist(0, 250))..catchUp(list);
    expect(all(batches.stats(now), list), once);
    // in a background isolate
    expect(all((await Tally.inBackground(list, index, 'warsh')).stats(now), list), once);
    // statistics already given stay as they were when the tally grows
    final before = Tally.of(list.sublist(0, 10), index, 'warsh');
    final st = before.stats(now);
    final kept = all(st, list);
    before.catchUp(list);
    expect(all(st, list), kept);
  });

  test('a long history is added up in the background, then each recitation at once', () async {
    final dir = Directory.systemTemp.createTempSync('talqin_activity');
    addTearDown(() => dir.deleteSync(recursive: true));
    final list = history(500, seed: 2);
    var words = 0;
    for (final s in list) {
      for (final (w0, w1) in s.words) {
        words += w1 - w0 + 1;
      }
    }
    expect(words, greaterThan(Activity.atOnce)); // long enough for the background
    File('${dir.path}/debug.jsonl').writeAsStringSync([for (final s in list) '${jsonEncode(s.toJson())}\n'].join());
    final account = Account.off()..debugProfile = ('Reader', 'reader@example.com');
    final activity = Activity(account, dir: dir);
    await activity.ready;
    final now = dateOf('2026-11-06').add(const Duration(hours: 20));
    final told = Completer<void>();
    activity.addListener(() {
      if (activity.statsReady && !told.isCompleted) told.complete();
    });
    expect(activity.stats(index, 'warsh', now: now).words, 0); // not there yet: the screen goes on meanwhile
    expect(activity.statsReady, isFalse);
    await told.future.timeout(const Duration(seconds: 30));
    final kept = activity.sessions;
    expect(all(activity.stats(index, 'warsh', now: now), kept), all(Stats.of(kept, index, 'warsh', now), kept));
    // a recitation more: counted at once, its day only
    final (a0, a1) = ayah(2, 255);
    await activity.add(on('2026-11-06', [(a0, a1)], seconds: 50));
    final grown = activity.sessions;
    expect(grown, hasLength(kept.length + 1));
    expect(activity.statsReady, isTrue);
    expect(all(activity.stats(index, 'warsh', now: now), grown), all(Stats.of(grown, index, 'warsh', now), grown));
  });

  test('a guest\'s recitations are kept, joined to the account when they sign in; an account\'s go with it', () async {
    final dir = Directory.systemTemp.createTempSync('talqin_activity');
    addTearDown(() => dir.deleteSync(recursive: true));
    final account = Account.off();
    final activity = Activity(account, dir: dir);
    final s = Session.of(DateTime(2026, 11, 6, 9, 30), 'follow', 'warsh', 42.25, [5, 3, 4, 9, 10]);
    expect(s.words, [(3, 5), (9, 10)]);
    expect(s.day, '2026-11-06');

    await activity.ready;
    await activity.add(s); // a guest: kept on the device
    expect(activity.sessions, hasLength(1));
    final guest = File('${dir.path}/guest.jsonl');
    expect(guest.readAsLinesSync(), hasLength(1));

    account.debugProfile = ('Reader', 'reader@example.com');
    await activity.ready;
    expect([for (final x in activity.sessions) x.id], [s.id]); // the guest's joined the account's
    expect(guest.existsSync(), isFalse);
    final s2 = Session.of(DateTime(2026, 11, 7, 9), 'follow', 'warsh', 10, [20, 21]);
    await activity.add(s2);
    final file = File('${dir.path}/debug.jsonl');
    expect(file.readAsLinesSync(), hasLength(2));
    file.writeAsStringSync('{"id": "cut sho', mode: FileMode.append); // the phone died while writing

    final again = Activity(account, dir: dir);
    await again.ready;
    expect(again.sessions, hasLength(2));
    expect((again.sessions[0].id, again.sessions[0].seconds), (s.id, 42.3));
    expect(again.sessions[0].words, s.words);

    account.debugProfile = null; // signed out: a guest again, with nothing yet; the account's file stays
    await again.ready;
    expect(again.sessions, isEmpty);
    expect(file.existsSync(), isTrue);

    await again.forget('debug'); // the account was deleted
    expect(file.existsSync(), isFalse);
  });

  test('a guest\'s long history packed: each old day one recitation, the same statistics', () async {
    final list = history(400);
    final now = dateOf('2026-11-06').add(const Duration(hours: 20));
    final packed = packSessions(list, '2026-10-01');
    expect(packed.length, lessThan(list.length));
    final old = packed.where((x) => x.day.compareTo('2026-10-01') < 0);
    expect(old.map((x) => '${x.day} ${x.riwayah}').toSet().length, old.length); // one a day (of each riwayah)
    // the same, but for the last digits of the fractions of pages (added in another order)
    Object round(Object x) => x is double ? x.toStringAsFixed(6) : x is List ? [for (final y in x) round(y as Object)] : x;
    expect(round(all(Stats.of(packed, index, 'warsh', now), list)), round(all(Stats.of(list, index, 'warsh', now), list)));

    // packed when the guest's file is past the size
    final dir = Directory.systemTemp.createTempSync('talqin_activity');
    addTearDown(() => dir.deleteSync(recursive: true));
    final lines = [for (final x in list) '${jsonEncode(x.toJson())}\n'].join();
    final times = Activity.packOver ~/ lines.length + 1; // the same recitations again and again: past the size
    final file = File('${dir.path}/guest.jsonl')..writeAsStringSync(lines * times);
    final activity = Activity(Account.off(), dir: dir);
    await activity.ready;
    expect(file.lengthSync(), lessThan(Activity.packOver));
    expect(activity.sessions.length, lessThan(list.length * times));
    expect(file.readAsLinesSync().length, activity.sessions.length);
  });
}
