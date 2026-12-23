// The review of what the reader memorized (lib/data/hifz.dart, Plans' review part): the distant past's share ends where
// a hizb begins (a hizb, a juz), or where the amount is reached (a quarter, pages), skips what is not memorized, goes
// round; the recent past holds the plans' lessons up to their 30 days' review and the parts added as memorized lately;
// a share done moves the round on, a part with peeks comes back tomorrow to be made firm; review-only days reach every
// plan; kept, merged from two phones, and older documents still read.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/data/account.dart';
import 'package:talqin/data/hifz.dart';
import 'package:talqin/data/hizbs.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/plans.dart';
import 'package:talqin/data/stats.dart' show dayOf;
import 'package:talqin_tracker/talqin_tracker.dart';

void main() {
  final index = QuranIndex(QuranData.fromJson(
      jsonDecode(File('assets/riwayat/warsh/quran.json').readAsStringSync()) as Map<String, dynamic>));
  final all = <int, Set<int>>{};
  addAyahs(all, [for (var s = 1; s <= index.surahCount; s++) Part(s, 1, index.ayahCount(s))]);
  (int, int) first(List<List<Part>> share) => (share.first.first.sura, share.first.first.from);
  (int, int) last(List<List<Part>> share) => (share.last.last.sura, share.last.last.to);
  (int, int) before((int, int) hizbStart) {
    final (s, a) = hizbStart;
    return a > 1 ? (s, a - 1) : (s - 1, index.ayahCount(s - 1));
  }

  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('talqin_hifz'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('the share: whole hizbs and juzs end where the next begins; a quarter and pages where the amount is reached',
      () {
    final hizb = shareOf(index, all, (1, 1), const ReviewAmount(1, 'hizb'));
    expect(first(hizb), (1, 1));
    expect(last(hizb), before(hizbStarts[1])); // hizb 2 begins at al-Baqarah 75
    final juz = shareOf(index, all, hizbStarts[2], const ReviewAmount(1, 'juz'));
    expect((first(juz), last(juz)), (hizbStarts[2], before(hizbStarts[4])));
    final three = shareOf(index, all, hizbStarts[10], const ReviewAmount(3, 'juz'));
    expect(last(three), before(hizbStarts[16]));
    // a quarter: about a quarter of hizb 1's words, at an ayah's end
    final quarter = shareOf(index, all, (2, 1), const ReviewAmount(1, 'quarter'));
    final words = wordsOf(index, {2: {for (var a = quarter.first.first.from; a <= quarter.last.last.to; a++) a}});
    final total = ayahsOf(index).fold(0, (n, x) => n + x.$3);
    expect(words, inInclusiveRange(total / 240, total / 240 * 1.4));
    // pages: ten pages about a hizb
    final pages = shareOf(index, all, (2, 1), const ReviewAmount(10, 'page'));
    expect(wordsOf(index, {2: {for (var a = 1; a <= pages.last.last.to; a++) a}}), inInclusiveRange(total / 60, total / 60 * 1.3));
  });

  test('the share skips what is not memorized, goes round after the last ayah, and is all of it when less', () {
    final some = <int, Set<int>>{};
    addAyahs(some, [const Part(1, 1, 7), const Part(67, 1, 30), const Part(114, 1, 6)]);
    final share = shareOf(index, some, (67, 1), const ReviewAmount(3, 'juz'));
    // al-Mulk, al-Nas, then al-Fatihah again (round): three runs, all of it
    expect([for (final r in share) [for (final p in r) p.toJson()]], [
      [[67, 1, 30]],
      [[114, 1, 6]],
      [[1, 1, 7]],
    ]);
    expect(roundDays(index, some, const ReviewAmount(1, 'hizb')), 1);
    expect(roundDays(index, all, const ReviewAmount(1, 'juz')), 30);
    expect(roundDays(index, all, const ReviewAmount(1, 'hizb')), 60);
    expect(roundDays(index, all, const ReviewAmount(1, 'quarter')), 240);
    // each juz's share memorized
    final shares = juzShares(index, some);
    expect(shares, hasLength(30));
    expect(shares[29], greaterThan(0));
    expect(shares[10], 0);
  });

  test('the whole Quran added: a juz a day, each part a hizb; done, the round goes on; peeks come back tomorrow',
      () async {
    final plans = Plans(Account.off(), dir: dir);
    await plans.ready;
    await plans.addMemorized([for (var s = 1; s <= index.surahCount; s++) Part(s, 1, index.ayahCount(s))], recent: false);
    await plans.setReviewAmount(const ReviewAmount(1, 'juz'));
    final day1 = DateTime(2026, 12, 20);
    var r = plans.reviewDay(index, dayOf(day1));
    expect(r.near, isEmpty);
    expect(r.far, hasLength(2)); // a juz: its two hizbs
    expect(r.roundDays, 30);
    expect(r.left, 2);
    await plans.reviewedPart('far', r.far[0].key, fullStars, index: index, now: day1);
    r = plans.reviewDay(index, dayOf(day1));
    expect(r.left, 1);
    expect(r.farDone, isFalse);
    await plans.reviewedPart('far', r.far[1].key, 1, index: index, now: day1); // with peeks
    r = plans.reviewDay(index, dayOf(day1));
    expect(r.farDone, isTrue);
    expect(r.left, 0);
    expect(r.far.every((i) => i.done), isTrue);
    expect(r.more, hasLength(2)); // more today, if they wish: the next juz
    expect(plans.hifz.at, hizbStarts[2]);
    // the map: the hizb recited with peeks is to review, but not on today's review (the map's button waits for it)
    final peeked = r.far[1].parts.first;
    var f = plans.firmness(index, dayOf(day1));
    expect(f.weak[peeked.sura], contains(peeked.from));
    expect(f.today, isEmpty);
    // tomorrow: the next juz, and the hizb recited with peeks to make firm
    final day2 = dayOf(DateTime(2026, 12, 21));
    f = plans.firmness(index, day2);
    expect(f.today[peeked.sura], contains(peeked.from));
    r = plans.reviewDay(index, day2);
    expect(first([for (final i in r.far) i.parts]), hizbStarts[2]);
    expect(r.near.single.kind, 'weak');
    await plans.reviewedPart('weak', r.near.single.key, 2, index: index, now: DateTime(2026, 12, 21));
    expect(plans.reviewDay(index, day2).near, isEmpty); // again the day after
    expect(plans.reviewDay(index, dayOf(DateTime(2026, 12, 22))).near, hasLength(1));
    await plans.reviewedPart('weak', r.near.single.key, fullStars, index: index, now: DateTime(2026, 12, 22));
    expect(plans.hifz.weak, isEmpty); // no peek: firm
  });

  test('reviewed today, taken back (a tap by mistake): the last share done first, then the one before; a part marked; '
      'with peeks, not back tomorrow', () async {
    final plans = Plans(Account.off(), dir: dir);
    await plans.ready;
    await plans.addMemorized([for (var s = 1; s <= index.surahCount; s++) Part(s, 1, index.ayahCount(s))], recent: false);
    await plans.setReviewAmount(const ReviewAmount(1, 'hizb'));
    final now = DateTime(2026, 12, 20), day = dayOf(now);
    var r = plans.reviewDay(index, day);
    final hizb1 = r.far.single.key;
    await plans.reviewedPart('far', hizb1, fullStars, index: index, now: now);
    r = plans.reviewDay(index, day);
    final hizb2 = r.more.first.key;
    await plans.reviewedPart('far', hizb2, 1, index: index, now: now); // the next share too, with peeks
    expect(plans.hifz.weak, hasLength(1));
    expect(plans.undoableFar(index, day), {hizb2}, reason: 'hizb 1 waits: the round goes back in order');
    expect(await plans.unreviewFar(hizb1, index: index, now: now), isFalse);
    expect(await plans.unreviewFar(hizb2, index: index, now: now), isTrue);
    r = plans.reviewDay(index, day);
    expect(r.farDone, true);
    expect([for (final i in r.far) (i.key, i.done)], [(hizb1, true)]);
    expect((r.more.first.key, r.more.first.done), (hizb2, false));
    expect(plans.hifz.at, hizbStarts[1]);
    expect(plans.hifz.weak, isEmpty, reason: 'not back tomorrow');
    expect(plans.undoableFar(index, day), {hizb1});
    expect(await plans.unreviewFar(hizb1, index: index, now: now), isTrue);
    r = plans.reviewDay(index, day);
    expect(r.farDone, false);
    expect([for (final i in r.far) (i.key, i.done)], [(hizb1, false)]);
    expect(plans.hifz.at, (1, 1));
    expect(plans.undoableFar(index, day), isEmpty);
    // a juz a day: one hizb of it marked, taken back; the other one still marked when the first is taken back after
    await plans.setReviewAmount(const ReviewAmount(1, 'juz'));
    r = plans.reviewDay(index, day);
    final (a, b) = (r.far[0].key, r.far[1].key);
    await plans.reviewedPart('far', a, fullStars, index: index, now: now);
    expect(plans.undoableFar(index, day), {a});
    await plans.unreviewFar(a, index: index, now: now);
    expect(plans.reviewDay(index, day).far.any((i) => i.done), isFalse);
    await plans.reviewedPart('far', a, fullStars, index: index, now: now);
    await plans.reviewedPart('far', b, fullStars, index: index, now: now);
    expect(plans.undoableFar(index, day), {a, b});
    await plans.unreviewFar(a, index: index, now: now);
    r = plans.reviewDay(index, day);
    expect(r.farDone, false);
    expect([for (final i in r.far) (i.key, i.done)], [(a, false), (b, true)]);
    // another day: nothing to take back
    expect(plans.undoableFar(index, dayOf(DateTime(2026, 12, 21))), {b}, reason: 'marked, its share not done yet');
  });

  test('little memorized, all of it in one day\'s share: done, nothing more offered (not the same surahs again)', () async {
    final plans = Plans(Account.off(), dir: dir);
    await plans.ready;
    await plans.addMemorized(const [Part(112, 1, 4), Part(114, 1, 6)], recent: false);
    final day = DateTime(2026, 12, 20);
    var r = plans.reviewDay(index, dayOf(day));
    expect(r.far, hasLength(2));
    for (final i in [...r.far]) {
      await plans.reviewedPart('far', i.key, fullStars, index: index, now: day);
    }
    r = plans.reviewDay(index, dayOf(day));
    expect(r.farDone, isTrue);
    expect(r.far, hasLength(2));
    expect(r.more, isEmpty);
  });

  test('the recent past: a lesson until its 30 days\' review, a part added as memorized lately; not in the round',
      () async {
    final plans = Plans(Account.off(), dir: dir);
    await plans.ready;
    final p = (await plans.add(preset: 'own', parts: const [Part(67, 1, 30)], perDay: 30, reciter: 'r'))!;
    final start = DateTime(2026, 12, 1);
    await plans.learned(p, p.lessons[0], fullStars, index: index, now: start);
    await plans.addMemorized(const [Part(36, 1, 83)], recent: true, now: start);
    await plans.addMemorized(const [Part(18, 1, 110)], recent: false, now: start);
    // Ya-Sin, memorized lately: a hizb begins in it, so two parts reviewed apart (one in the list of what was added)
    expect([for (final p in plans.hifz.portions.where((p) => p.recent)) p.parts.single.sura], [36, 36]);
    expect({for (final p in plans.hifz.portions.where((p) => p.recent)) p.together}, hasLength(1));
    var r = plans.reviewDay(index, dayOf(start.add(const Duration(days: 1))));
    expect([for (final i in r.near) i.kind], ['lesson', 'portion', 'portion']);
    // the round: al-Kahf only (al-Mulk and Ya-Sin are in the recent past)
    expect({for (final i in r.far) for (final x in i.parts) x.sura}, {18});
    // five reviews with no peek (1, 3, 7, 14, 30 days): then the round's
    var day = start;
    for (final gap in [1, 3, 7, 14, 30]) {
      day = day.add(Duration(days: gap));
      r = plans.reviewDay(index, dayOf(day));
      final l = r.near.firstWhere((i) => i.kind == 'lesson');
      await plans.reviewed(l.plan!, l.lesson!, fullStars, index: index, now: day);
      for (final x in r.near.where((i) => i.kind == 'portion')) {
        await plans.reviewedPart('portion', x.key, fullStars, index: index, now: day);
      }
    }
    expect(p.reviews[0]!.$1, nearStages); // past its last near stage
    r = plans.reviewDay(index, dayOf(day.add(const Duration(days: 90))));
    expect(r.near, isEmpty);
    expect({for (final i in [...r.far, ...r.more]) for (final x in i.parts) x.sura}, containsAll([18]));
    expect(withoutAyahs(r.memorized, r.farAyahs), isEmpty); // all in the round now
  });

  test('review-only days reach every plan; kept, read again, two phones merged, removed parts stay removed', () async {
    final plans = Plans(Account.off(), dir: dir);
    await plans.ready;
    final p = (await plans.add(preset: 'own', parts: const [Part(67, 1, 30)], perDay: 10, reciter: 'r'))!;
    await plans.setReviewWeekdays({5});
    expect(p.reviewWeekdays, {5});
    expect(p.reviewsOn(dayOf(DateTime(2026, 12, 18))), isFalse); // a Friday, but nothing learned yet
    await plans.addMemorized(const [Part(18, 1, 110)], recent: false);
    await plans.setReviewAmount(const ReviewAmount(5, 'page'));
    final doc = plans.toDoc();
    final again = Plans(Account.off(), dir: dir);
    await again.ready;
    expect(again.hifz.amount, const ReviewAmount(5, 'page'));
    expect(again.hifz.portions.single.parts.single.toJson(), [18, 1, 110]);
    expect(again.hifz.weekdays, {5});
    expect(again.hifz.reviewOn, {1, 2, 3, 4, 5, 6, 7}, reason: 'every day at first');
    // memorizing days: the others are the plans' days with no new lesson
    await plans.setMemorizeOn({1, 2, 3, 4});
    expect(p.reviewWeekdays, {5, 6, 7});
    expect(p.restsOn(dayOf(DateTime(2026, 12, 18))), isTrue); // a Friday
    // review days: on the others nothing due, the round where it was
    final friday = dayOf(DateTime(2026, 12, 18));
    expect(plans.reviewDay(index, friday).far, isNotEmpty);
    await plans.setReviewOn({1, 2, 3, 4, 6, 7});
    final r = plans.reviewDay(index, friday);
    expect((r.rest, r.far.length, r.near.length, r.empty), (true, 0, 0, false));
    expect(Hifz.fromJson(plans.toDoc()['hifz']).reviewOn, {1, 2, 3, 4, 6, 7});

    // another phone added al-Mulk meanwhile; this one removes al-Kahf after
    final other = jsonDecode(jsonEncode(doc)) as Map<String, dynamic>;
    (other['hifz'] as Map)['portions'] = [
      ...(other['hifz'] as Map)['portions'] as List,
      {'id': 'h1', 'parts': [[67, 1, 30]], 'added': '2026-12-01'},
    ];
    await plans.removeMemorized(plans.hifz.portions.single.id);
    final merged = mergePlanDocs(plans.toDoc(), other);
    final h = Hifz.fromJson(merged['hifz']);
    expect([for (final x in h.portions) x.parts.single.sura], [67]);
    expect(h.amount, const ReviewAmount(5, 'page'));

    // an older document (no review in it): read as empty, the plans' review days kept
    final old = Hifz.fromJson(null);
    expect(old.portions, isEmpty);
    expect(old.amount, const ReviewAmount());
    expect(ReviewAmount.fromJson([999, 'juz']), const ReviewAmount(30, 'juz'));
    expect(ReviewAmount.fromJson(['x']), const ReviewAmount());
  });
}
