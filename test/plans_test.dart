// The memorization plans' rules (lib/data/plans.dart) on the real Mushaf text: how ayahs make lessons, a challenge's
// pace, the reviews after a lesson, the levels, the badges, and the plans kept for each account.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/data/account.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/methods.dart';
import 'package:talqin/data/plans.dart';
import 'package:talqin/data/stats.dart';
import 'package:talqin/ui/widgets/lesson_text.dart' show lessonWords;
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

  test('hizbs: two to a juz, in both counts; a hizb or hizbs from one to another, and what they were chosen as', () {
    List<List<int>> json(List<Part> parts) => [for (final p in parts) p.toJson()];
    final starts = (jsonDecode(File('assets/mushafs/warsh6236/ayat.json').readAsStringSync()) as Map)['starts'] as List;
    final kufan = QuranIndex.countedBy(index, [for (final w in starts) w as int]);
    for (final x in [index, kufan]) {
      expect(x.hizbFirsts, hasLength(60));
      expect(x.hizbOf(0), 1);
      expect(x.hizbOf(x.length - 1), 60);
      for (var w = 0; w < x.length; w++) {
        expect(x.juzOf(w), (x.hizbOf(w) + 1) ~/ 2, reason: 'word $w: its hizb in its juz');
      }
    }
    // hizb 2 from al-Baqarah 75 (as the ۞ there), hizb 60 the surahs from al-A'la (87) on
    expect(json(hizbParts(index, 1, 1)), [
      [1, 1, 7],
      [2, 1, 74],
    ]);
    expect(json(hizbParts(index, 2, 2)), [
      [2, 75, 140],
    ]);
    expect([for (final p in hizbParts(index, 60, 60, back: true)) p.sura], [for (var s = 114; s >= 87; s--) s]);
    // the Kufan count numbers the Fatiha's basmala as its first ayah: hizb 1 from it
    expect(json(hizbParts(kufan, 1, 1)).first, [1, 1, 7]);
    expect(hizbParts(index, 1, 2).fold(0, (n, p) => n + p.ayahs), juzParts(index, 1, 1).fold(0, (n, p) => n + p.ayahs));
    for (final (scope, a, b, back) in [
      (Scope.hizb, 60, 60, false),
      (Scope.hizb, 60, 60, true),
      (Scope.hizbs, 1, 4, false), // juzs 1 to 2 too
      (Scope.hizbs, 59, 57, false),
    ]) {
      final parts = scope == Scope.hizb ? hizbParts(index, a, a, back: back) : hizbParts(index, a, b);
      final got = scopeOf(index, parts, chosen: scopeText(scope, a, b, back: back))!;
      expect((got.scope, got.a, got.b, got.back), (scope, a, b, back));
    }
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

  test('a challenge: its days count from its first lesson begun, not from when it was made', () async {
    final dir = Directory.systemTemp.createTempSync('talqin_plans');
    addTearDown(() => dir.deleteSync(recursive: true));
    final account = Account.off()..debugProfile = ('Reader', 'reader@example.com');
    final plans = Plans(account, dir: dir);
    await plans.ready;
    final day1 = DateTime(2026, 11, 6, 9);
    final p = (await plans.add(preset: 'own', parts: const [Part(67, 1, 30)], perDay: 5, reciter: 'r', days: 1, now: day1))!;
    expect((p.days, p.deadline), (1, null)); // made, not begun: no last day yet (never late)
    expect(Plan.fromJson(p.toJson()).deadline, isNull);
    await plans.learned(p, p.lessons[0], 3, index: index, now: day1.add(const Duration(days: 9)));
    expect(p.deadline, '2026-11-15'); // begun 9 days later: its one day is that day

    // one made before (its last day counted from when it was made): not begun, it waits; begun, it stays
    final old = {...p.toJson(), 'done': {}, 'reviews': {}, 'deadline': '2026-11-06'}
      ..remove('days')
      ..remove('method') // an older app's: no way, its steps as counted then
      ..remove('at');
    expect((Plan.fromJson(old).days, Plan.fromJson(old).deadline), (1, null));
    final begun = {...old, 'listened': 1};
    expect((Plan.fromJson(begun).days, Plan.fromJson(begun).deadline), (1, '2026-11-06'));

    // a listen begins it too
    final q = (await plans.add(preset: 'own', parts: const [Part(112, 1, 4)], perDay: 5, reciter: 'r', days: 3, now: day1))!;
    await plans.listened(q);
    expect(q.deadline, isNotNull);
  });

  test('a page a day: the short surahs on a page one lesson (Juz Amma, the short ones first); kept, read by an older '
      'app one by one, changed, counted again', () async {
    final dir = Directory.systemTemp.createTempSync('talqin_plans');
    addTearDown(() => dir.deleteSync(recursive: true));
    final account = Account.off()..debugProfile = ('Reader', 'reader@example.com');
    final plans = Plans(account, dir: dir)..countOf = (_) => index;
    await plans.ready;
    final pageOf = pagesOf(index, index.fontPages);
    final juzAmma = presets(index).first.$2;
    final p = (await plans.add(preset: 'juz_amma', parts: juzAmma, perDay: 5, pages: 1, pageOf: pageOf, reciter: 'r'))!;
    final pages = {for (final x in juzAmma) for (var a = x.from; a <= x.to; a++) pageOf(x.sura, a)};
    // going back from An-Nas, each surah from its start: fewer than a lesson for each surah's page (52), not one a
    // page (a surah over two pages is its own); forward from An-Naba: one a page
    expect(p.lessons.length, lessThan(pageLessons(juzAmma, 1, pageOf).length));
    expect(p.lessons.length, lessThan(juzAmma.length + 10));
    final forward = (await plans.add(
        preset: 'own', parts: juzAmma.reversed.toList(), perDay: 5, pages: 1, pageOf: pageOf, reciter: 'r'))!;
    expect(forward.lessons.length, pages.length);
    for (final l in p.lessons) {
      final on = {for (final x in l.pieces) for (var a = x.from; a <= x.to; a++) pageOf(x.sura, a)};
      expect(on.length, 1, reason: '${[for (final x in l.pieces) x.toJson()]}: one page');
      for (var i = 1; i < l.pieces.length; i++) {
        expect(l.pieces[i].sura, l.pieces[i - 1].sura + 1, reason: 'one after another in the Mushaf');
        expect((l.pieces[i - 1].to, l.pieces[i].from), (index.ayahCount(l.pieces[i - 1].sura), 1));
      }
    }
    // the last page: Al-Ikhlas, Al-Falaq, An-Nas, one lesson, the first (going back from An-Nas)
    final first = p.lessons.first;
    expect([for (final x in first.pieces) x.sura], [112, 113, 114]);
    expect(first.ayahs, 4 + 5 + 6);
    // every ayah in one lesson, once
    expect(p.lessons.fold(0, (n, l) => n + l.ayahs), juzAmma.fold(0, (n, x) => n + x.ayahs));
    // kept, read back; an older app (no joins) shows each surah's ayahs as a lesson
    final again = Plans(account, dir: dir);
    await again.ready;
    expect(again.byId(p.id)!.lessons.length, p.lessons.length);
    final older = Plan.fromJson(p.toJson()..remove('joins'));
    expect(older.lessons.length, greaterThan(p.lessons.length));
    expect(older.lessons.first.pieces.length, 1);
    // its first lesson learned, then changed to two pages a day: the one learned stays as it was
    await plans.learned(p, first, 3, index: index);
    final q = (await plans.edit(p, perDay: 5, pages: 2, pageOf: pageOf))!;
    expect(q.lessons.first.sameAyahs(first), isTrue);
    expect(q.lessons[1].pieces.length, greaterThan(1));
    expect(q.lessons.fold(0, (n, l) => n + l.ayahs), juzAmma.fold(0, (n, x) => n + x.ayahs));
    // counted again as the Warsh 6236 Mushaf counts them (Kufan): the same lessons, joined still
    final starts = (jsonDecode(File('assets/mushafs/warsh6236/ayat.json').readAsStringSync()) as Map)['starts'] as List;
    final kufan = QuranIndex.countedBy(index, [for (final w in starts) w as int]);
    final k = recountPlan(q, 'warsh6236', index, kufan);
    expect(k.lessons.length, q.lessons.length);
    expect([for (final x in k.lessons.first.pieces) x.sura], [112, 113, 114]);
    // an ayah plan never joins
    final byAyahs = (await plans.add(preset: 'own', parts: juzAmma, perDay: 5, reciter: 'r'))!;
    expect(byAyahs.joins, isEmpty);
  });

  test('review days: nothing new then; what was learned reviewed in turn, a share at most a day, all of it in time',
      () async {
    final dir = Directory.systemTemp.createTempSync('talqin_plans');
    addTearDown(() => dir.deleteSync(recursive: true));
    final account = Account.off()..debugProfile = ('Reader', 'reader@example.com');
    final plans = Plans(account, dir: dir)..countOf = (_) => index;
    await plans.ready;
    final pageOf = pagesOf(index, index.fontPages);
    final day1 = DateTime(2026, 11, 2, 9); // a Monday
    // Al-Baqarah a page a day, Fridays for review, at most a page
    final p = (await plans.add(
        preset: 'own', parts: [Part(2, 1, index.ayahCount(2))], perDay: 5, pages: 1, pageOf: pageOf, reciter: 'r',
        reviewWeekdays: {DateTime.friday}, reviewCap: const ReviewCap(1, 'page'), now: day1))!;
    const friday = '2026-11-06', friday2 = '2026-11-13', friday3 = '2026-11-20', monday = '2026-11-09';
    expect(p.reviewsOn(friday), isFalse, reason: 'nothing learned yet');
    expect(p.reviewShare(friday, pageOf), isEmpty);
    for (var i = 0; i < 3; i++) {
      await plans.learned(p, p.current!, 3, index: index, now: day1.add(Duration(days: i)));
    }
    expect((p.reviewsOn(friday), p.reviewsOn(monday)), (true, false));
    // three pages learned, one a review day: each Friday the next one, then the first again
    final shares = [for (final d in [friday, friday2, friday3, '2026-11-27']) [for (final l in p.reviewShare(d, pageOf)) l.index]];
    expect(shares, [[0], [1], [2], [0]]);
    // a juz at most: all of it each time
    final q = (await plans.edit(p, perDay: 5, pages: 1, pageOf: pageOf, reviewCap: const ReviewCap(1, 'juz')))!;
    expect([for (final l in q.reviewShare(friday2, pageOf)) l.index], [0, 1, 2]);
    expect(q.reviewWeekdays, {DateTime.friday}, reason: 'its days kept when not changed');
    expect(q.reviewCap.pages, 20);
    // a lesson reviewed: the day kept with it; kept and read back
    await plans.reviewed(q, q.lessons[1], 3, index: index, now: DateTime(2026, 11, 13, 10));
    expect(q.reviewedOn[1], friday2);
    final again = Plans(account, dir: dir);
    await again.ready;
    final r = again.byId(q.id)!;
    expect(r.reviewWeekdays, {DateTime.friday});
    expect((r.reviewCap, r.reviewedOn[1]), (const ReviewCap(1, 'juz'), friday2));
    // an older plan (none of it kept): no review days; nonsense kept: within bounds
    expect(Plan.fromJson(q.toJson()..remove('reviewWeekdays')).reviewWeekdays, isEmpty);
    final odd = Plan.fromJson({...q.toJson(), 'reviewWeekdays': [0, 5, 9, 'x'], 'reviewCap': [500, 'juz']});
    expect(odd.reviewWeekdays, {5});
    expect(odd.reviewCap, const ReviewCap(60, 'juz'));
    expect(ReviewCap.fromJson('nonsense'), const ReviewCap());
    // review days taken away: none
    final none = (await plans.edit(q, perDay: 5, pages: 1, pageOf: pageOf, reviewWeekdays: {}))!;
    expect(none.reviewsOn(friday), isFalse);
  });

  test('levels: 0, 100, 300, 600, 1000 points', () {
    expect([for (final p in [0, 99, 100, 299, 300, 600, 999, 1000]) levelOf(p)], [1, 1, 2, 2, 3, 4, 4, 5]);
    expect(pointsFor(3), 300);
  });

  test('a plan: its lessons learned, reviewed after 1, 3, 7, 14, 30, 60 and 90 days (then every 90 for good), its badges; kept for its account', () async {
    final dir = Directory.systemTemp.createTempSync('talqin_plans');
    addTearDown(() => dir.deleteSync(recursive: true));
    final account = Account.off();
    final plans = Plans(account, dir: dir);
    // a guest: kept on the device, and joined to the account when they sign in
    await plans.ready;
    final theirs = (await plans.add(preset: 'own', parts: const [Part(112, 1, 4)], perDay: 5, reciter: 'r'))!;
    expect(File('${dir.path}/guest.json').existsSync(), isTrue);

    account.debugProfile = ('Reader', 'reader@example.com');
    await plans.ready;
    expect([for (final x in plans.plans) x.id], [theirs.id]);
    expect(File('${dir.path}/guest.json').existsSync(), isFalse);
    await plans.remove(theirs.id);
    final day1 = DateTime(2026, 11, 6, 9);
    final p = (await plans.add(
        preset: 'own', parts: const [Part(112, 1, 4), Part(113, 1, 5)], perDay: 5, reciter: 'r', days: 7, now: day1))!;
    expect(p.perDay, 2); // 9 ayahs in 7 days
    expect((p.days, p.deadline), (7, null)); // its days count from its first lesson begun (below)
    expect([for (final l in p.lessons) (l.sura, l.from, l.to)],
        [(112, 1, 2), (112, 3, 4), (113, 1, 2), (113, 3, 4), (113, 5, 5)]);

    await plans.listened(p);
    await plans.repeated(p); // still listening: not a pass
    expect(plans.points(null), 1);
    await plans.nextStep(p);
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
    expect(p.reviews[0], (1, '2026-11-10', 3)); // then 3 days after
    for (final (stage, days) in [(2, 7), (3, 14), (4, 30), (5, 60), (6, 90), (6, 90)]) {
      await plans.reviewed(p, p.lessons[0], 3, index: index, now: DateTime(2026, 11, 7));
      expect(p.reviews[0], (stage, addDays('2026-11-07', days), 3)); // never done with: every 90 days for good
    }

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

    account.debugProfile = null; // signed out: a guest again, with nothing yet; the account's file stays
    await again.ready;
    expect(again.plans, isEmpty);
    await again.forget('debug'); // the account was deleted
    expect(dir.listSync(), isEmpty);
  });

  test('a guest\'s points and reviews are added to the account\'s when they sign in', () async {
    final dir = Directory.systemTemp.createTempSync('talqin_plans');
    addTearDown(() => dir.deleteSync(recursive: true));
    final account = Account.off()..debugProfile = ('Reader', 'reader@example.com');
    final plans = Plans(account, dir: dir);
    await plans.ready;
    await plans.listened((await plans.add(preset: 'own', parts: const [Part(112, 1, 4)], perDay: 5, reciter: 'r'))!);
    account.debugProfile = null;
    await plans.ready;
    final p = (await plans.add(preset: 'own', parts: const [Part(113, 1, 5)], perDay: 5, reciter: 'r'))!;
    await plans.listened(p);
    await plans.nextStep(p);
    await plans.repeated(p);
    expect(plans.points(null), 3);
    account.debugProfile = ('Reader', 'reader@example.com');
    await plans.ready;
    expect((plans.plans.length, plans.points(null)), (2, 4));
  });

  test('a review as it went: no peek, a longer while; a peek or two, the same while again; forgotten, tomorrow', () async {
    final dir = Directory.systemTemp.createTempSync('talqin_plans');
    addTearDown(() => dir.deleteSync(recursive: true));
    final account = Account.off()..debugProfile = ('Reader', 'reader@example.com');
    final plans = Plans(account, dir: dir);
    await plans.ready;
    final p = (await plans.add(preset: 'own', parts: const [Part(2, 1, 20)], perDay: 5, reciter: 'r', now: DateTime(2026, 11, 6)))!;
    await plans.learned(p, p.lessons[0], 1, index: index, now: DateTime(2026, 11, 6));
    expect(p.reviews[0], (0, '2026-11-07', 1));
    await plans.reviewed(p, p.lessons[0], 3, index: index, now: DateTime(2026, 11, 7));
    expect(p.reviews[0], (1, '2026-11-10', 3)); // no peek: on to 3 days
    await plans.reviewed(p, p.lessons[0], 2, index: index, now: DateTime(2026, 11, 10));
    expect(p.reviews[0], (1, '2026-11-13', 2)); // a peek: 3 days again
    await plans.reviewed(p, p.lessons[0], 0, index: index, now: DateTime(2026, 11, 13));
    expect(p.reviews[0], (0, '2026-11-14', 0)); // forgotten: tomorrow, from the start
  });

  test('a hundred ayahs learned in the lessons: its badge (whatever the reader knew before)', () async {
    final dir = Directory.systemTemp.createTempSync('talqin_plans');
    addTearDown(() => dir.deleteSync(recursive: true));
    final account = Account.off()..debugProfile = ('Reader', 'reader@example.com');
    final plans = Plans(account, dir: dir);
    await plans.ready;
    final day = DateTime(2026, 11, 6);
    final p = (await plans.add(preset: 'own', parts: const [Part(2, 1, 110)], perDay: 10, reciter: 'r', now: day))!;
    final earned = <String>[];
    for (final l in p.lessons.take(9)) {
      earned.addAll(await plans.learned(p, l, 3, index: index, now: day)); // 90 ayahs
    }
    expect(earned, isNot(contains('ayahs_100')));
    expect(await plans.learned(p, p.lessons[9], 3, index: index, now: day), contains('ayahs_100')); // 100
  });

  test('at most so many reviews a day: the weakest first; the rest the next days', () async {
    final dir = Directory.systemTemp.createTempSync('talqin_plans');
    addTearDown(() => dir.deleteSync(recursive: true));
    final account = Account.off()..debugProfile = ('Reader', 'reader@example.com');
    final plans = Plans(account, dir: dir);
    await plans.ready;
    final day = DateTime(2026, 11, 6);
    final p = (await plans.add(preset: 'own', parts: const [Part(2, 1, 75)], perDay: 5, reciter: 'r', now: day))!;
    for (final l in p.lessons) {
      await plans.learned(p, l, l.index % 4, index: index, now: day); // 15 lessons, their stars 0, 1, 2, 3, 0, ...
    }
    final due = p.due('2026-11-20'); // all 15 missed for days
    expect(due.length, reviewsADay);
    expect([for (final l in due.take(4)) p.reviews[l.index]!.$3], everyElement(0)); // the weakest first
    for (final l in due.take(4)) {
      await plans.reviewed(p, l, 3, index: index, now: DateTime(2026, 11, 20));
    }
    expect(p.due('2026-11-20').length, reviewsADay - 4); // those done today count
    expect(p.due('2026-11-21').length, reviewsADay); // the rest the next day
  });

  test('a lesson reviewed for good by an older version: reviewed still, 60 days after its last review', () async {
    final dir = Directory.systemTemp.createTempSync('talqin_plans');
    addTearDown(() => dir.deleteSync(recursive: true));
    final account = Account.off()..debugProfile = ('Reader', 'reader@example.com');
    final plans = Plans(account, dir: dir);
    await plans.ready;
    final p = (await plans.add(preset: 'own', parts: const [Part(2, 1, 10)], perDay: 5, reciter: 'r'))!;
    await plans.learned(p, p.lessons[0], 3, index: index, now: DateTime(2026, 9, 1));
    final doc = plans.toDoc();
    ((doc['plans'] as List).first as Map<String, dynamic>)['reviews'] = <String, dynamic>{}; // as the older one left it
    await plans.applyDoc(jsonDecode(jsonEncode(doc)) as Map<String, dynamic>);
    expect(plans.byId(p.id)!.reviews[0], (5, addDays('2026-09-01', 115), fullStars));
  });

  test('two phones: each review as it was last done (a lesson forgotten on one is not taken back by the other)', () {
    Map<String, dynamic> doc(List review) => {
          'plans': [
            {'id': 'p', 'updated': 1, 'done': {'0': ['2026-11-01', 3]}, 'reviews': {'0': review}},
          ],
        };
    final forgotten = [0, '2026-12-02', 0]; // reviewed on 12-01, forgotten: tomorrow
    final stale = [3, '2026-12-10', 3]; // the other phone's: set on 11-26
    for (final (a, b) in [(forgotten, stale), (stale, forgotten)]) {
      final merged = mergePlanDocs(doc(a), doc(b));
      expect(((merged['plans'] as List).first as Map)['reviews'], {'0': forgotten});
    }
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
    await plans.repeated(p); // listening: not a pass
    await plans.nextStep(p);
    expect((p.listened, p.repeated), (3, 0)); // listening skipped: repeating
    await plans.repeated(p);
    expect((p.listened, p.repeated, p.stage, p.count), (3, 1, 1, 1));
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
    await plans.nextStep(p); // repeating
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

  group('ways of memorizing', () {
    late Directory dir;
    late Account account;
    late Plans plans;
    setUp(() async {
      dir = Directory.systemTemp.createTempSync('talqin_plans');
      account = Account.off()..debugProfile = ('Reader', 'reader@example.com');
      plans = Plans(account, dir: dir);
      await plans.ready;
    });
    tearDown(() => dir.deleteSync(recursive: true));
    const linked = Method(id: 'linked', split: CutBy.parts, size: 3, link: Link.all, linkRepeat: 5, whole: 10);

    test('a plan made with a way: its steps by it, done one after another; the wrong step or reciting counts nothing',
        () async {
      final p = (await plans.add(preset: 'own', parts: const [Part(67, 1, 30)], perDay: 12, reciter: 'r', method: linked))!;
      final steps = stepsOf(p.method, index, lessonWords(index, p.current!));
      expect(steps.length, 9);
      for (var i = 0; i < 3; i++) {
        await plans.stepDone(p, steps, 0); // listened to part 1 three times: on to repeating it
      }
      expect((p.stage, p.count, plans.points(null)), (1, 0, 3));
      await plans.stepDone(p, steps, 0); // a round of the step before, ending late: nothing
      expect((p.stage, p.count), (1, 0));
      await plans.stepDone(p, steps, 1);
      expect((p.stage, p.count, plans.points(null)), (1, 1, 5));
      await plans.goStep(p, steps, 7); // on to the whole lesson repeated (parts known already)
      expect((p.stage, p.count), (7, 0));
      await plans.goStep(p, steps, 99);
      expect(p.stage, 8, reason: 'no further than reciting it all');
      await plans.stepDone(p, steps, 8);
      expect((p.stage, p.count), (8, 0), reason: 'reciting it all is done by its stars, not counted');
      await plans.goStep(p, steps, -3);
      expect(p.stage, 0);
      // kept, read back as it was
      final again = Plans(account, dir: dir);
      await again.ready;
      final q = again.byId(p.id)!;
      expect((jsonEncode(q.method.toJson()), q.stage, q.count), (jsonEncode(p.method.toJson()), 0, 0));
      // an older app sees the whole lesson's numbers of it
      expect((p.toJson()['listens'], p.toJson()['repeats'], p.toJson()['ayahRepeats']), (3, 10, 1));
    });

    test('a plan of before there were ways (or kept by an older app): the whole lesson, its counts as its steps', () {
      Map<String, dynamic> old(int listened, int repeated) => {
            'id': 'x', 'preset': 'own', 'parts': [[67, 1, 30]], 'perDay': 5, 'reciter': 'r', 'listens': 2,
            'repeats': 4, 'ayahRepeats': 3, 'started': '2026-11-01', 'done': {}, 'reviews': {},
            'listened': listened, 'repeated': repeated,
          };
      final a = Plan.fromJson(old(1, 0));
      expect((a.method.split, a.method.listen, a.method.repeat, a.method.ayahRepeats), (CutBy.whole, 2, 4, 3));
      expect((a.stage, a.count), (0, 1)); // listened once of two
      expect((Plan.fromJson(old(2, 3)).stage, Plan.fromJson(old(2, 3)).count), (1, 3)); // repeating, three passes
      expect(Plan.fromJson(old(2, 4)).stage, 2); // reciting from memory
      expect(Plan.fromJson(old(9, 99)).stage, 2);
      // written for the older app as it counts: back the same
      final b = Plan.fromJson(old(2, 3));
      expect((b.toJson()['listened'], b.toJson()['repeated']), (2, 3));
      expect(Plan.fromJson(b.toJson()..remove('at')..remove('method')).stage, 1);
      // its way of nothing but reciting: from memory at once
      final c = Plan.fromJson({...old(0, 0), 'listens': 0, 'repeats': 0});
      expect((c.shape.length, c.stage), (1, 0));
    });

    test('a plan changed: another way starts the lesson\'s steps again; the same steps (another name) keep them', () async {
      final p = (await plans.add(preset: 'own', parts: const [Part(67, 1, 30)], perDay: 12, reciter: 'r', method: linked))!;
      final steps = stepsOf(p.method, index, lessonWords(index, p.current!));
      await plans.goStep(p, steps, 4);
      await plans.stepDone(p, steps, 4);
      var q = (await plans.edit(p, perDay: 12, method: linked.copyWith(id: 'mine', name: 'طريقتي')))!;
      expect((q.stage, q.count, q.method.name), (4, 1, 'طريقتي'));
      q = (await plans.edit(q, perDay: 12, method: linked.copyWith(linkRepeat: 6)))!;
      expect((q.stage, q.count), (0, 0));
      // changed with the older numbers (no way given): its way keeps its parts, with those numbers
      q = (await plans.edit(q, perDay: 12, listens: 2, repeats: 7))!;
      expect((q.method.split, q.method.listen, q.method.repeat, q.method.linkRepeat), (CutBy.parts, 2, 7, 6));
    });

    test('the reader\'s own ways: kept (a ready one as a new one of theirs), read back, deleted; on two devices',
        () async {
      final mine = await plans.saveMethod(linked.copyWith(name: '  أجزاء  '));
      expect((mine.ready, mine.id == 'linked', mine.name, mine.updated > 0), (false, false, 'أجزاء', true));
      final other = await plans.saveMethod(const Method(id: '', name: 'آية آية', split: CutBy.ayahs, size: 1));
      expect(other.id, isNotEmpty);
      final renamed = await plans.saveMethod(mine.copyWith(name: 'ثلاثة أجزاء'));
      expect(renamed.id, mine.id);
      expect([for (final m in plans.methods) m.name], ['ثلاثة أجزاء', 'آية آية']); // the last changed first
      final again = Plans(account, dir: dir);
      await again.ready;
      expect([for (final m in again.methods) m.name], ['ثلاثة أجزاء', 'آية آية']);
      // two devices: each way as last changed; one deleted on one stays deleted; an older app's copy (no ways) keeps
      // them
      final phone = plans.toDoc();
      await plans.removeMethod(other.id);
      final tablet = {...phone, 'methods': [
        {...renamed.toJson(), 'name': 'older name', 'updated': renamed.updated - 10},
        other.toJson(),
      ]};
      final merged = mergePlanDocs(plans.toDoc(), tablet);
      expect([for (final m in merged['methods'] as List) (m as Map)['name']], ['ثلاثة أجزاء']);
      final older = {...plans.toDoc()}..remove('methods');
      expect((mergePlanDocs(older, plans.toDoc())['methods'] as List).length, 1);
      // a ready one or nonsense among them: not taken as the reader's own
      await plans.applyDoc({...plans.toDoc(), 'methods': [readyMethods.first.toJson(), 'x', {'id': 5}, renamed.toJson()]});
      expect([for (final m in plans.methods) m.id], [renamed.id]);
      // signed out: none
      account.debugProfile = null;
      expect(plans.methods, isEmpty);
    });

    test('a ready way changed: kept as the reader\'s version of it (not among their own), read back, on two devices; '
        'changed back to the original: kept no more', () async {
      final linkedReady = readyMethods.firstWhere((m) => m.id == 'linked');
      final mine = await plans.saveMethod(linkedReady.copyWith(linkRepeat: 7, name: 'x'), ready: true);
      expect((mine.id, mine.name, mine.linkRepeat, mine.ready), ('linked', '', 7, true));
      expect([for (final m in plans.readyWays) m.id], [for (final m in readyMethods) m.id], reason: 'in their place');
      expect(plans.readyWays.firstWhere((m) => m.id == 'linked').linkRepeat, 7);
      expect(plans.methods, isEmpty, reason: 'not one of their own');
      final again = Plans(account, dir: dir);
      await again.ready;
      expect(again.readyWays.firstWhere((m) => m.id == 'linked').linkRepeat, 7);
      // another device changed it later: that one kept; changed back on this one later still: the original
      final other = {...plans.toDoc(), 'methods': [mine.copyWith(linkRepeat: 9, updated: mine.updated + 5).toJson()]};
      final merged = mergePlanDocs(plans.toDoc(), other);
      expect(((merged['methods'] as List).single as Map)['linkRepeat'], 9);
      await plans.applyDoc(merged);
      expect(plans.readyWays.firstWhere((m) => m.id == 'linked').linkRepeat, 9);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      final back = await plans.saveMethod(linkedReady.copyWith(updated: 1), ready: true);
      expect((back.linkRepeat, plans.readyWays.firstWhere((m) => m.id == 'linked').sameSteps(linkedReady)), (5, true));
      expect((mergePlanDocs(plans.toDoc(), other)['methods'] as List), isEmpty, reason: 'the other device\'s older change gone');
      // a ready way saved as the reader's own (not "ready"): a new one of theirs
      final copy = await plans.saveMethod(linkedReady.copyWith(name: 'نسختي'));
      expect((copy.ready, plans.methods.single.name), (false, 'نسختي'));
    });
  });
}
