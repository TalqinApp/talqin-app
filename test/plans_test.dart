// The memorization plans' rules (lib/data/plans.dart) on the real Mushaf text: how ayahs make lessons, a challenge's
// pace, the reviews after a lesson, the levels, the badges, and the plans kept for each account.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/data/account.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/plans.dart';
import 'package:talqin/data/stats.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

void main() {
  final index = QuranIndex(QuranData.fromJson(
      jsonDecode(File('assets/riwayat/warsh/quran.json').readAsStringSync()) as Map<String, dynamic>));
  List<(int, int, int)> cut(List<Part> parts, int perDay) => [for (final l in lessonsOf(parts, perDay)) (l.sura, l.from, l.to)];

  test('lessons: so many ayahs each, never over two surahs; a surah\'s few last ayahs join the lesson before', () {
    expect(cut([const Part(114, 1, 6), const Part(113, 1, 5)], 5), [(114, 1, 6), (113, 1, 5)]);
    expect(cut([const Part(2, 1, 13)], 5), [(2, 1, 5), (2, 6, 10), (2, 11, 13)]); // 3 of 5: half a lesson or more
    expect(cut([const Part(2, 1, 12)], 5), [(2, 1, 5), (2, 6, 12)]); // 2 of 5: joined
    expect(cut([const Part(108, 1, 3)], 5), [(108, 1, 3)]); // a short surah alone
    expect(cut([const Part(2, 1, 3)], 1), [(2, 1, 1), (2, 2, 2), (2, 3, 3)]);
    final lessons = lessonsOf([const Part(114, 1, 6), const Part(113, 1, 5)], 5);
    expect([for (final l in lessons) l.index], [0, 1]);
  });

  test('a juz, surahs or juzs from one to another: their parts, and what they were chosen as', () {
    List<List<int>> json(List<Part> parts) => [for (final p in parts) p.toJson()];
    // the riwayah's own juzs: juz 1 is al-Fatihah and al-Baqarah to 140 (juz 2 starts at its 141 in Warsh)
    expect(json(juzParts(index, 1, 1)), [
      [1, 1, 7],
      [2, 1, 140],
    ]);
    expect(juzFirstSurahs(index), hasLength(30));
    expect(juzFirstSurahs(index).last, 78);
    final juz30 = juzParts(index, 30, 30);
    expect((juz30.first.sura, juz30.last.sura), (78, 114));
    expect([for (final p in juzParts(index, 30, 30, back: true)) p.sura], [for (var s = 114; s >= 78; s--) s]);
    // back from a later juz: its last surah first, each surah's ayahs in order; juz 1 last
    final back = juzParts(index, 3, 1);
    expect(json(back).last, [1, 1, 7]);
    expect(back.every((p) => p.from <= p.to), isTrue);
    expect(back.fold(0, (n, p) => n + p.ayahs), juzParts(index, 1, 3).fold(0, (n, p) => n + p.ayahs));
    expect([for (final p in surahParts(index, 112, 114)) p.sura], [112, 113, 114]);
    expect([for (final p in surahParts(index, 114, 112)) p.sura], [114, 113, 112]);
    // as chosen, kept with the plan; the same ayahs chosen another way keep the way they were chosen
    for (final (scope, a, b, back) in [
      (Scope.juz, 30, 30, false),
      (Scope.juz, 30, 30, true),
      (Scope.juzs, 1, 3, false),
      (Scope.juzs, 3, 1, false),
      (Scope.surahs, 67, 114, false), // juzs 29 to 30 too
      (Scope.surahs, 114, 100, false),
    ]) {
      final parts = switch (scope) {
        Scope.juz => juzParts(index, a, a, back: back),
        Scope.juzs => juzParts(index, a, b),
        _ => surahParts(index, a, b),
      };
      final got = scopeOf(index, parts, chosen: scopeText(scope, a, b, back: back))!;
      expect((got.scope, got.a, got.b, got.back), (scope, a, b, back));
    }
    // a plan from before (nothing kept): found from its parts
    final old = scopeOf(index, surahParts(index, 67, 114))!;
    expect((old.scope, old.a, old.b), (Scope.juzs, 29, 30));
    expect(scopeOf(index, [const Part(2, 1, 10)])!.scope, Scope.surah);
    expect(scopeOf(index, [const Part(1, 1, 7), const Part(3, 1, 5)]), isNull);
    // kept, but its ayahs changed since (an older app): found from them
    expect(scopeOf(index, [const Part(2, 1, 10)], chosen: 'juz:1:1')!.scope, Scope.surah);
  });

  test('pages: the ayahs that start on them, each surah a part; lessons of so many pages, each in its surah', () {
    final pageOf = pagesOf(index, index.fontPages);
    List<List<int>> json(List<Part> parts) => [for (final p in parts) p.toJson()];
    expect(json(pageParts(index, pageOf, 1, 3)), [
      [1, 1, 7],
      [2, 1, 15], // page 3 ends with Al-Baqarah 15
    ]);
    // back from a later page: its surahs, the last first (each one's ayahs in order)
    expect([for (final p in pageParts(index, pageOf, 604, 603)) p.sura], [114, 113, 112, 111, 110, 109]);
    expect(pageCountOf(pageParts(index, pageOf, 2, 5), pageOf), 4);
    // two pages a lesson: Al-Baqarah 1-15 (pages 2 and 3), then from 16 (page 4)
    expect(json(pageLessons([const Part(2, 1, 25)], 2, pageOf)).first, [2, 1, 15]);
    expect(pageOf(2, pageLessons([const Part(2, 1, 25)], 2, pageOf)[1].from), 4);
    // a page of three surahs: three lessons (a lesson is one surah's ayahs)
    expect(json(pageLessons(pageParts(index, pageOf, 604, 604), 1, pageOf)), [
      for (final su in [112, 113, 114]) [su, 1, index.ayahCount(su)],
    ]);
    // what it was chosen as
    final scope = scopeOf(index, pageParts(index, pageOf, 2, 5), chosen: scopeText(Scope.pages, 2, 5));
    expect((scope?.scope, scope?.a, scope?.b), (Scope.pages, 2, 5));
  });

  test('a plan by pages: its lessons as the pages fall, kept; an older app reads the same; changed', () async {
    final dir = Directory.systemTemp.createTempSync('talqin_plans');
    addTearDown(() => dir.deleteSync(recursive: true));
    final account = Account.off()..debugProfile = ('Reader', 'reader@example.com');
    final plans = Plans(account, dir: dir);
    await plans.ready;
    final day = DateTime(2026, 11, 6, 9);
    final pageOf = pagesOf(index, index.fontPages);
    List<(int, int, int)> cut(Plan p) => [for (final l in p.lessons) (l.sura, l.from, l.to)];

    var p = (await plans.add(
        preset: 'own',
        parts: pageParts(index, pageOf, 2, 5),
        perDay: 5,
        pages: 2,
        pageOf: pageOf,
        reciter: 'r',
        now: day))!;
    expect(p.pages, 2);
    expect(cut(p).first, (2, 1, 15));
    expect(cut(p), [for (final k in pageLessons(p.parts, 2, pageOf)) (k.sura, k.from, k.to)]);
    // an older app (it knows no pages): the same lessons, from those kept
    expect(cut(Plan.fromJson(p.toJson()..remove('pages'))), cut(p));
    final again = Plans(account, dir: dir);
    await again.ready;
    expect(again.byId(p.id)!.pages, 2);
    expect(cut(again.byId(p.id)!), cut(p));

    // the first lesson learned, then a page a lesson: it stays, the rest one page each
    await plans.learned(p, p.lessons[0], 3, index: index, now: day);
    p = (await plans.edit(p, perDay: 5, pages: 1, pageOf: pageOf, listens: 3, repeats: 10, now: day))!;
    expect(cut(p).first, (2, 1, 15));
    expect([for (final l in p.lessons.skip(1)) pageOf(l.sura, l.from)], [4, 5]);
    // back to ayahs: the rest 5 ayahs a lesson
    p = (await plans.edit(p, perDay: 5, listens: 3, repeats: 10, now: day))!;
    expect(p.pages, 0);
    expect(cut(p)[1], (2, 16, 20));
  });

  test('the ready plans and a challenge\'s pace', () {
    final juzAmma = presets(index).first;
    expect(juzAmma.$2.first.sura, 114); // the short surahs first
    expect(juzAmma.$2.last.sura, 78);
    expect(juzAmma.$2.every((p) => p.from == 1 && p.to == index.ayahCount(p.sura)), isTrue);
    expect(perDayFor(index.ayahCount(67), 7), (index.ayahCount(67) / 7).ceil());
    expect(perDayFor(3, 7), 1);
  });

  test('levels: 0, 100, 300, 600, 1000 points', () {
    expect([for (final p in [0, 99, 100, 299, 300, 600, 999, 1000]) levelOf(p)], [1, 1, 2, 2, 3, 4, 4, 5]);
    expect(pointsFor(3), 300);
  });

  test('a plan: its lessons learned, reviewed after 1, 3, 7, 14 and 30 days, its badges; kept for its account', () async {
    final dir = Directory.systemTemp.createTempSync('talqin_plans');
    addTearDown(() => dir.deleteSync(recursive: true));
    final account = Account.off();
    final plans = Plans(account, dir: dir);
    expect(await plans.add(preset: 'own', parts: const [Part(112, 1, 4)], perDay: 5, reciter: 'r'), isNull); // a guest

    account.debugProfile = ('Reader', 'reader@example.com');
    await plans.ready;
    final day1 = DateTime(2026, 11, 6, 9);
    final p = (await plans.add(
        preset: 'own', parts: const [Part(112, 1, 4), Part(113, 1, 5)], perDay: 5, reciter: 'r', days: 7, now: day1))!;
    expect(p.perDay, 2); // 9 ayahs in 7 days
    expect(p.deadline, '2026-11-12');
    expect([for (final l in p.lessons) (l.sura, l.from, l.to)],
        [(112, 1, 2), (112, 3, 4), (113, 1, 2), (113, 3, 4), (113, 5, 5)]);

    await plans.listened(p);
    await plans.repeated(p);
    expect(plans.points(null), 3);
    var badges = await plans.learned(p, p.lessons[0], 3, index: index, now: day1);
    expect(badges, ['first_lesson']);
    expect(p.current!.index, 1);
    expect((p.listened, p.repeated), (0, 0)); // the next lesson starts afresh
    expect(p.due('2026-11-06'), isEmpty);
    expect(p.due('2026-11-07').map((l) => l.index), [0]); // a day after

    badges = await plans.learned(p, p.lessons[1], 2, index: index, now: day1);
    expect(badges, ['first_surah']); // Al-Ikhlas whole
    await plans.reviewed(p, p.lessons[0], 3, index: index, now: DateTime(2026, 11, 7));
    expect(p.reviews[0], (1, '2026-11-10')); // then 3 days after
    for (final (stage, days) in [(2, 7), (3, 14), (4, 30)]) {
      await plans.reviewed(p, p.lessons[0], 3, index: index, now: DateTime(2026, 11, 7));
      expect(p.reviews[0], (stage, addDays('2026-11-07', days)));
    }
    await plans.reviewed(p, p.lessons[0], 3, index: index, now: DateTime(2026, 11, 7));
    expect(p.reviews.containsKey(0), isFalse); // learned for good

    for (final l in p.lessons.skip(2)) {
      badges = await plans.learned(p, l, 1, index: index, now: DateTime(2026, 11, 8));
    }
    expect(p.finished, isTrue);
    expect(badges, ['challenge']); // done before its day (Al-Falaq whole too: no new badge for a second surah)

    // read again (as after restarting the app): all kept
    final again = Plans(account, dir: dir);
    await again.ready;
    final q = again.byId(p.id)!;
    expect(q.done.length, 5);
    expect(q.reviews, p.reviews);
    expect(again.badges.keys, containsAll(['first_lesson', 'first_surah', 'challenge']));
    expect(again.points(null), plans.points(null));

    account.debugProfile = null; // signed out: nothing shown, the file stays
    expect(again.plans, isEmpty);
    await again.forget('debug'); // the account was deleted
    expect(dir.listSync(), isEmpty);
  });

  test('a plan changed: the lessons done stay as they were, the new pace from the next lesson', () async {
    final dir = Directory.systemTemp.createTempSync('talqin_plans');
    addTearDown(() => dir.deleteSync(recursive: true));
    final account = Account.off()..debugProfile = ('Reader', 'reader@example.com');
    final plans = Plans(account, dir: dir);
    await plans.ready;
    final day = DateTime(2026, 11, 6, 9);
    List<(int, int, int, int)> cut(Plan p) => [for (final l in p.lessons) (l.index, l.sura, l.from, l.to)];

    // nothing learned yet: its ayahs change too
    var p = (await plans.add(preset: 'own', parts: const [Part(2, 1, 20)], perDay: 5, reciter: 'r', now: day))!;
    p = (await plans.edit(p, parts: const [Part(2, 1, 12)], perDay: 4, listens: 2, repeats: 7, now: day))!;
    expect(cut(p), [(0, 2, 1, 4), (1, 2, 5, 8), (2, 2, 9, 12)]);
    expect((p.listens, p.repeats, p.kept.length), (2, 7, 0));

    // a lesson learned: it stays, its ayahs too (the parts asked for are not taken), the steps of the next stay
    await plans.learned(p, p.lessons[0], 3, index: index, now: day);
    await plans.listened(p);
    p = (await plans.edit(p, parts: const [Part(3, 1, 9)], perDay: 4, days: 3, listens: 2, repeats: 7, now: day))!;
    expect(cut(p), [(0, 2, 1, 4), (1, 2, 5, 7), (2, 2, 8, 10), (3, 2, 11, 12)]); // 8 ayahs left in 3 days: 3 a day
    expect(p.deadline, '2026-11-08');
    expect(p.done.keys, [0]);
    expect(p.reviews.keys, [0]);
    expect(p.listened, 0); // the lesson being learned is another now: from its first step

    await plans.listened(p);
    p = (await plans.edit(p, perDay: 3, listens: 2, repeats: 7, now: day))!; // the same lessons
    expect(p.listened, 1);
    expect(p.deadline, isNull);

    // read again: as it was changed
    final again = Plans(account, dir: dir);
    await again.ready;
    expect(cut(again.byId(p.id)!), cut(p));
  });

  test('a lesson\'s steps: on to the next one, back to the one before', () async {
    final dir = Directory.systemTemp.createTempSync('talqin_plans');
    addTearDown(() => dir.deleteSync(recursive: true));
    final account = Account.off()..debugProfile = ('Reader', 'reader@example.com');
    final plans = Plans(account, dir: dir);
    await plans.ready;
    final p = (await plans.add(preset: 'own', parts: const [Part(2, 1, 20)], perDay: 5, reciter: 'r'))!;
    await plans.repeated(p);
    await plans.nextStep(p);
    expect((p.listened, p.repeated), (3, 1)); // listening skipped: repeating, the pass counted kept
    await plans.nextStep(p);
    expect((p.listened, p.repeated), (3, 10)); // from memory (10 repeats: the default)
    await plans.previousStep(p);
    expect((p.listened, p.repeated), (3, 0)); // repeating again
    await plans.previousStep(p);
    expect((p.listened, p.repeated), (0, 0)); // listening again
    await plans.previousStep(p);
    expect((p.listened, p.repeated), (0, 0)); // the first step
  });

  test('changes made together are all kept (one write after another)', () async {
    final dir = Directory.systemTemp.createTempSync('talqin_plans');
    addTearDown(() => dir.deleteSync(recursive: true));
    final account = Account.off()..debugProfile = ('Reader', 'reader@example.com');
    final plans = Plans(account, dir: dir);
    await plans.ready;
    final p = (await plans.add(preset: 'own', parts: const [Part(2, 1, 20)], perDay: 5, reciter: 'r'))!;
    await Future.wait([for (var i = 0; i < 5; i++) plans.repeated(p)]);
    final again = Plans(account, dir: dir);
    await again.ready;
    expect(again.byId(p.id)!.repeated, 5);
  });

  test('a plan\'s Mushaf and each ayah\'s repeats: kept, read back (as before for an older plan), changed', () async {
    final dir = Directory.systemTemp.createTempSync('talqin_plans');
    addTearDown(() => dir.deleteSync(recursive: true));
    final account = Account.off()..debugProfile = ('Reader', 'reader@example.com');
    final plans = Plans(account, dir: dir);
    await plans.ready;
    final p = (await plans.add(preset: 'own', parts: const [Part(67, 1, 30)], perDay: 5, reciter: 'r', mushaf: 'maarifah'))!;
    final again = Plans(account, dir: dir);
    await again.ready;
    expect(again.byId(p.id)!.mushaf, 'maarifah');
    expect(Plan.fromJson(p.toJson()..remove('mushaf')).mushaf, 'font');
    expect((p.ayahRepeats, Plan.fromJson(p.toJson()..remove('ayahRepeats')).ayahRepeats), (1, 1)); // each ayah once
    expect((await plans.edit(p, perDay: 5, listens: 3, repeats: 5, ayahRepeats: 3))!.ayahRepeats, 3);
    final q = (await plans.edit(p, perDay: 5, listens: 3, repeats: 5, mushaf: 'font'))!;
    expect(q.mushaf, 'font');
    expect((await plans.edit(q, perDay: 4, listens: 3, repeats: 5))!.mushaf, 'font'); // kept when not changed
    // what it learns, as chosen: kept (and synced) with it, changed with its ayahs, kept when they are not
    final j = (await plans.edit(q,
        parts: juzParts(index, 30, 30), chosen: 'juz:30:30', perDay: 4, listens: 3, repeats: 5))!;
    expect(j.chosen, 'juz:30:30');
    expect(Plan.fromJson(jsonDecode(jsonEncode(j.toJson())) as Map<String, dynamic>).chosen, 'juz:30:30');
    expect((await plans.edit(j, perDay: 3, listens: 3, repeats: 5))!.chosen, 'juz:30:30');
  });
}
