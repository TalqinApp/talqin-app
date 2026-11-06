// The statistics' rules (lib/data/stats.dart) on the real Mushaf text: an ayah counts when all its words were
// recited that day, a day of the streak needs one whole ayah, the streak and the longest one, how much of the Quran
// was recited. And the recitations kept for each account (lib/data/activity.dart).
import 'dart:convert';
import 'dart:io';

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

  test('how much of the Quran was recited, and of each juz', () {
    final fatiha = (first(1, 1), last(1, 7));
    final s = stats([on('2026-11-01', [fatiha]), on('2026-11-06', [fatiha])]);
    final words = [for (var w = fatiha.$1; w <= fatiha.$2; w++) if (q.ayah[w] > 0) w].length;
    expect(s.covered, words);
    expect(s.coverable, greaterThan(70000));
    final juz1 = [for (var w = 0; w < index.length; w++) if (q.ayah[w] > 0 && index.juzOf(w) == 1) w].length;
    expect(s.juz[0], words / juz1);
    expect(s.juz.sublist(1).every((x) => x == 0), isTrue);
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

  test('recitations are kept for the signed-in account only, and go with it', () async {
    final dir = Directory.systemTemp.createTempSync('talqin_activity');
    addTearDown(() => dir.deleteSync(recursive: true));
    final account = Account.off();
    final activity = Activity(account, dir: dir);
    final s = Session.of(DateTime(2026, 11, 6, 9, 30), 'follow', 'warsh', 42.25, [5, 3, 4, 9, 10]);
    expect(s.words, [(3, 5), (9, 10)]);
    expect(s.day, '2026-11-06');

    await activity.add(s); // a guest: not kept
    expect(activity.sessions, isEmpty);
    expect(dir.listSync(), isEmpty);

    account.debugProfile = ('Reader', 'reader@example.com');
    await activity.ready;
    await activity.add(s);
    final file = File('${dir.path}/debug.jsonl');
    expect(file.readAsLinesSync(), hasLength(1));
    file.writeAsStringSync('{"id": "cut sho', mode: FileMode.append); // the phone died while writing

    final again = Activity(account, dir: dir);
    await again.ready;
    expect(again.sessions, hasLength(1));
    expect((again.sessions[0].id, again.sessions[0].seconds), (s.id, 42.3));
    expect(again.sessions[0].words, s.words);

    account.debugProfile = null; // signed out: nothing shown, the file stays
    expect(again.sessions, isEmpty);
    expect(file.existsSync(), isTrue);

    await again.forget('debug'); // the account was deleted
    expect(file.existsSync(), isFalse);
  });
}
