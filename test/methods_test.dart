// The ways of memorizing (lib/data/methods.dart) on the real Mushaf text: a lesson cut in parts (at ayahs' ends; at the
// pauses of a long ayah when no ayah ends near; never more parts than there can be), the steps each way makes, odd ways
// (nothing but reciting, a part per ayah, linking with the part before), kept and read back (bounds kept whatever was
// kept), and every lesson of the Quran cut by every way: the parts whole, in order, none empty.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/data/challenges.dart' show ayahEnd, wholeAyah;
import 'package:talqin/data/library.dart';
import 'package:talqin/data/methods.dart';
import 'package:talqin/data/plans.dart';
import 'package:talqin/data/hifz.dart' show hifzMap;
import 'package:talqin/ui/way_ui.dart' show stepGroups;
import 'package:talqin/ui/widgets/lesson_text.dart' show lessonWords;
import 'package:talqin_tracker/talqin_tracker.dart';

void main() {
  final index = QuranIndex(QuranData.fromJson(
      jsonDecode(File('assets/riwayat/warsh/quran.json').readAsStringSync()) as Map<String, dynamic>));
  (int, int) words(int sura, int from, int to) => lessonWords(index, Lesson(0, sura, from, to));
  List<String> shape(List<LessonStep> steps) =>
      [for (final s in steps) '${s.kind.name} ${s.from}${s.to > s.from ? '-${s.to}' : ''} ×${s.times}'];

  /// The parts' ayahs: (first word's ayah, last word's ayah).
  List<(int, int)> ayahs(List<(int, int)> parts) => [for (final (a, b) in parts) (index.q.ayah[a], index.q.ayah[b])];

  void whole(List<(int, int)> parts, (int, int) w) {
    expect(parts.first.$1, w.$1);
    expect(parts.last.$2, w.$2);
    for (var i = 0; i < parts.length; i++) {
      expect(parts[i].$1, lessThanOrEqualTo(parts[i].$2), reason: 'part $i not empty');
      if (i > 0) expect(parts[i].$1, parts[i - 1].$2 + 1, reason: 'part $i right after the one before');
    }
  }

  test('the whole lesson: listen, repeat, recite (as plans always were); nothing asked but reciting', () {
    final w = words(67, 1, 5);
    expect(shape(stepsOf(readyMethods.first, index, w)), ['listen 1 ×3', 'repeat 1 ×10', 'recite 1 ×1']);
    expect(shape(stepsOf(Method.classic(2, 3, 7), index, w)), ['listen 1 ×2', 'repeat 1 ×7', 'recite 1 ×1']);
    const none = Method(id: 'x', listen: 0, repeat: 0);
    expect(shape(stepsOf(none, index, w)), ['recite 1 ×1']);
    const practice = Method(id: 'x', listen: 1, repeat: 2, test: 1);
    expect(shape(stepsOf(practice, index, w)), ['listen 1 ×1', 'repeat 1 ×2', 'test 1 ×1', 'recite 1 ×1']);
    // whole: the parts' own numbers mean nothing
    const odd = Method(id: 'x', first: 4, link: Link.all, whole: 9);
    expect(shape(stepsOf(odd, index, w)), ['listen 1 ×3', 'repeat 1 ×10', 'recite 1 ×1']);
  });

  test('three parts at ayahs\' ends, about the same length; the parts linked to all before, then the whole', () {
    final w = words(67, 1, 12); // Al-Mulk 1-12
    const linked = Method(id: 'x', split: CutBy.parts, size: 3, link: Link.all, linkRepeat: 5, whole: 10);
    final parts = cutLesson(index, w, linked);
    whole(parts, w);
    expect(parts.length, 3);
    for (final (_, b) in parts) {
      expect(b == w.$2 || index.q.ayah[b + 1] != index.q.ayah[b], isTrue, reason: 'cut at an ayah\'s end');
    }
    final n = w.$2 - w.$1 + 1;
    for (final (a, b) in parts) {
      expect(b - a + 1, inInclusiveRange(n / 3 * 0.5, n / 3 * 1.6), reason: 'about a third of the words');
    }
    // the reader's own way: each part listened to and repeated; the second linked to the first; the third, the whole
    // lesson, repeated whole at the end (not twice)
    expect(shape(stepsOf(linked, index, w)), [
      'listen 1 ×3', 'repeat 1 ×10', //
      'listen 2 ×3', 'repeat 2 ×10', 'repeat 1-2 ×5', //
      'listen 3 ×3', 'repeat 3 ×10', //
      'repeat 1-3 ×10', 'recite 1-3 ×1',
    ]);
    // linked with the part before only; listened to whole first; no repeat at the end: the last link is kept
    const chain = Method(id: 'x', split: CutBy.parts, size: 3, first: 2, link: Link.previous, linkRepeat: 4, repeat: 6);
    expect(shape(stepsOf(chain, index, w)), [
      'listen 1-3 ×2', //
      'listen 1 ×3', 'repeat 1 ×6', //
      'listen 2 ×3', 'repeat 2 ×6', 'repeat 1-2 ×4', //
      'listen 3 ×3', 'repeat 3 ×6', 'repeat 2-3 ×4', //
      'recite 1-3 ×1',
    ]);
    const allNoEnd = Method(id: 'x', split: CutBy.parts, size: 3, link: Link.all, linkRepeat: 2, listen: 0);
    expect(shape(stepsOf(allNoEnd, index, w)).sublist(4), ['repeat 1-3 ×2', 'recite 1-3 ×1']);
    // each step's words: its parts'
    final steps = stepsOf(linked, index, w);
    expect((steps[4].first, steps[4].last), (parts[0].$1, parts[1].$2));
    expect((steps.last.first, steps.last.last, steps.last.whole), (w.$1, w.$2, true));
  });

  test('a page of one long ayah (Al-Baqarah 282): cut at its pauses; one short ayah alone: one part, nothing linked',
      () {
    final w = words(2, 282, 282);
    const three = Method(id: 'x', split: CutBy.parts, size: 3, link: Link.all, linkRepeat: 5, whole: 10);
    final parts = cutLesson(index, w, three);
    whole(parts, w);
    expect(parts.length, 3);
    for (final (_, b) in parts.take(2)) {
      expect(index.q.text[b], contains('ۖ'), reason: 'cut at a pause');
    }
    // one word (Ar-Rahman 63 in Warsh: «مدهامتان»): one part, so the steps of a whole lesson
    final one = words(55, 63, 63);
    expect(one.$1, one.$2);
    expect(cutLesson(index, one, three), [one]);
    expect(shape(stepsOf(three, index, one)), ['listen 1 ×3', 'repeat 1 ×10', 'recite 1 ×1']);
    // two short ayahs, ten parts asked: two
    final two = words(108, 1, 2);
    expect(cutLesson(index, two, const Method(id: 'x', split: CutBy.parts, size: 10)).length, lessThanOrEqualTo(2));
  });

  test('so many ayahs a part: a last part of under half that joins the one before; ayah by ayah, linked', () {
    final w = words(67, 1, 5);
    List<(int, int)> by(int k) => ayahs(cutLesson(index, w, Method(id: 'x', split: CutBy.ayahs, size: k)));
    expect(by(1), [(1, 1), (2, 2), (3, 3), (4, 4), (5, 5)]);
    expect(by(2), [(1, 2), (3, 4), (5, 5)]); // one of two: half, its own part
    expect(by(3), [(1, 3), (4, 5)]);
    expect(by(4), [(1, 5)]); // one of four: joined
    expect(by(20), [(1, 5)]);
    expect(shape(stepsOf(readyMethods.firstWhere((r) => r.id == 'ayahs'), index, words(67, 1, 3))), [
      'listen 1 ×3', 'repeat 1 ×5', //
      'listen 2 ×3', 'repeat 2 ×5', 'repeat 1-2 ×3', //
      'listen 3 ×3', 'repeat 3 ×5', 'repeat 1-3 ×3', //
      'recite 1-3 ×1',
    ]);
  });

  test('the Kufan count (the Warsh 6236 Mushaf): cut at its own ayahs\' ends', () {
    final starts = (jsonDecode(File('assets/mushafs/warsh6236/ayat.json').readAsStringSync()) as Map)['starts'] as List;
    final kufan = QuranIndex.countedBy(index, [for (final w in starts) w as int]);
    final w = lessonWords(kufan, const Lesson(0, 2, 1, 10));
    final parts = cutLesson(kufan, w, const Method(id: 'x', split: CutBy.ayahs, size: 1));
    whole(parts, w);
    expect(parts.length, 10);
    for (final (a, b) in parts) {
      expect(kufan.q.ayah[a], kufan.q.ayah[b]);
    }
  });

  test('a whole ayah left out, as the text counts them: «يس» alone (Kufan) is not one; «والضحى» is', () {
    final starts = (jsonDecode(File('assets/mushafs/warsh6236/ayat.json').readAsStringSync()) as Map)['starts'] as List;
    final kufan = QuranIndex.countedBy(index, [for (final w in starts) w as int]);
    final yasin = kufan.firstWord(36, 1)!;
    expect(ayahEnd(kufan, yasin), yasin, reason: 'one word: an ayah of its own in the Kufan count');
    expect(wholeAyah(kufan, yasin, yasin), isFalse);
    final duha = index.firstWord(93, 1)!;
    expect(wholeAyah(kufan, duha, duha), isTrue);
    expect(wholeAyah(index, duha, duha), isTrue);
  });

  test('kept and read back: every number within bounds, anything unknown as by default, no id no way', () {
    const m = Method(id: 'abc', name: 'طريقتي', split: CutBy.parts, size: 4, first: 1, listen: 2, ayahRepeats: 3,
        repeat: 12, test: 1, link: Link.previous, linkRepeat: 6, whole: 8, updated: 99);
    final back = Method.fromJson(jsonDecode(jsonEncode(m.toJson())))!;
    expect(back.toJson(), m.toJson());
    expect(back.sameSteps(m.copyWith(name: 'other', id: 'z', updated: 5)), isTrue);
    expect(back.sameSteps(m.copyWith(repeat: 11)), isFalse);
    final wild = Method.fromJson({'id': 'w', 'split': 'thirds', 'size': 999, 'listen': -4, 'repeat': 10000,
      'ayahRepeats': 0, 'test': 'x', 'link': 'all', 'linkRepeat': 0, 'whole': 3.7, 'first': 50})!;
    expect((wild.split, wild.size, wild.listen, wild.repeat, wild.ayahRepeats, wild.test, wild.link),
        (CutBy.whole, 1, 0, maxRepeats, 1, 0, Link.all));
    expect((wild.linkRepeat, wild.whole, wild.first), (1, 3, maxListens));
    expect(Method.fromJson({'id': 'p', 'split': 'parts', 'size': 1})!.size, 2, reason: 'parts: two at least');
    expect(Method.fromJson({'split': 'parts'}), isNull);
    expect(Method.fromJson('nonsense'), isNull);
    expect(Method.fromJson({'id': ''}), isNull);
    expect(readyMethods.map((m) => m.ready), everyElement(isTrue));
    expect(m.ready, isFalse);
  });

  test('the text fading pass by pass: the end of each ayah hidden more each time, its first word always shown', () {
    const m = Method(id: 'x', repeat: 4, fade: true, test: 3, hints: true);
    final w = words(67, 1, 3);
    final steps = stepsOf(m, index, w);
    expect([for (final s in steps) (s.kind, s.fade)],
        [(StepKind.listen, false), (StepKind.repeat, true), (StepKind.test, true), (StepKind.recite, false)]);
    final repeat = steps[1], test = steps[2];
    // each ayah's words (al-Mulk 1-3: its basmala before ayah 1 is not in the lesson's words)
    final starts = [for (var a = 1; a <= 3; a++) index.firstWord(67, a)!];
    int lengthOf(int a) => (a < 3 ? starts[a] : w.$2 + 1) - starts[a - 1];
    final hidden = [for (var k = 0; k < 4; k++) hiddenIn(index, repeat, k)];
    expect(hidden.first, isEmpty, reason: 'the first pass: all shown');
    for (var k = 1; k < 4; k++) {
      expect(hidden[k].containsAll(hidden[k - 1]), isTrue, reason: 'more hidden each pass');
      expect(hidden[k].length, greaterThan(hidden[k - 1].length));
      for (var a = 1; a <= 3; a++) {
        final n = lengthOf(a), first = starts[a - 1];
        expect(hidden[k].contains(first), isFalse, reason: 'ayah $a keeps its first word');
        // hidden from its end: a word hidden, all after it too
        final mine = [for (var x = first; x < first + n; x++) hidden[k].contains(x)];
        expect(mine.skipWhile((h) => !h).every((h) => h), isTrue, reason: 'ayah $a hidden from its end');
        expect(mine.where((h) => h).length, min(n - 1, (n * k / 4).round()));
      }
    }
    expect(hiddenIn(index, repeat, 9), hidden.last, reason: 'past its times: as the last');
    // from memory with hints: half of each ayah shown, then its first word, then nothing
    final hints = [for (var k = 0; k < 3; k++) hiddenIn(index, test, k)];
    for (var a = 1; a <= 3; a++) {
      final n = lengthOf(a), first = starts[a - 1];
      bool shown(int k, int x) => !hints[k].contains(x);
      expect([for (var x = first; x < first + n; x++) shown(0, x)].where((v) => v).length, (n / 2).ceil());
      expect([for (var x = first; x < first + n; x++) shown(1, x)], [true, for (var i = 1; i < n; i++) false]);
      expect([for (var x = first; x < first + n; x++) shown(2, x)].any((v) => v), isFalse);
    }
    // once only: its first word; without fading: nothing hidden this way
    final once = stepsOf(m.copyWith(test: 1), index, w)[2];
    expect(hiddenIn(index, once, 0).length, w.$2 - w.$1 + 1 - 3);
    expect(hiddenIn(index, stepsOf(m.copyWith(fade: false, hints: false), index, w)[1], 3), isEmpty);
  });

  test('fading and hints kept and read back (off when not kept); the same steps either way, not the same way', () {
    const m = Method(id: 'x', repeat: 4, fade: true, test: 2, hints: true);
    final back = Method.fromJson(jsonDecode(jsonEncode(m.toJson())))!;
    expect((back.fade, back.hints), (true, true));
    final plain = Method.fromJson(jsonDecode(jsonEncode(m.copyWith(fade: false, hints: false).toJson())))!;
    expect(plain.toJson().containsKey('fade'), isFalse, reason: 'an older app reads it as before');
    expect((plain.fade, plain.hints), (false, false));
    expect(m.sameSteps(plain), isTrue, reason: 'the steps done still mean the same');
    expect(m.sameWay(plain), isFalse);
    expect(m.sameWay(back), isTrue);
    // the two ready ways that fade
    final fade = readyMethods.firstWhere((r) => r.id == 'fade');
    expect(shape(stepsOf(fade, index, words(67, 1, 5))), ['listen 1 ×3', 'repeat 1 ×8', 'test 1 ×3', 'recite 1 ×1']);
    final parts = readyMethods.firstWhere((r) => r.id == 'fadeParts');
    expect(stepsOf(parts, index, words(67, 1, 12)).where((s) => s.fade).length, 3 * 2 + 1 + 1,
        reason: 'each part repeated and tested, parts 1-2 linked, the whole repeated: all fading');
  });

  test('the steps by part: before the first, each part (its linking too), after the last; not cut: none', () {
    String g(Method m, (int, int) w) =>
        [for (final (a, b, part) in stepGroups(stepsOf(m, index, w))!) '$part:$a-$b'].join(' ');
    final linked = readyMethods.firstWhere((r) => r.id == 'linked');
    // listen 1, repeat 1 | listen 2, repeat 2, link 1-2 | listen 3, repeat 3 | whole, recite
    expect(g(linked, words(67, 1, 12)), '1:0-2 2:2-5 3:5-7 4:7-9');
    // no whole at the end: all the parts linked at the last is the whole lesson, with the end
    expect(g(linked.copyWith(first: 2, whole: 0), words(67, 1, 12)), '0:0-1 1:1-3 2:3-6 3:6-8 4:8-10');
    expect(stepGroups(stepsOf(readyMethods.first, index, words(67, 1, 5))), isNull);
    expect(stepGroups(const []), isNull);
  });

  test('the memorization map: each juz\'s words memorized, firm, lately or to review; its surahs in it', () {
    final n = index.ayahCount(67);
    final all = {67: {for (var a = 1; a <= n; a++) a}, 2: {255}};
    final map = hifzMap(index, all, fresh: {67: {1, 2, 3}}, weak: {67: {3, 4}});
    final juz29 = map.juzs[28];
    expect(juz29.memorized, greaterThan(0));
    expect(juz29.ayahsMemorized, n);
    expect((juz29.weak > 0, juz29.fresh > 0, juz29.firm > juz29.fresh), (true, true, true));
    expect(map.juzs[2].ayahsMemorized, 1, reason: 'Ayat al-Kursi: juz 3');
    expect([for (var j = 0; j < 30; j++) if (map.juzs[j].memorized > 0) j + 1], [3, 29]);
    expect(map.surahs[29]!.first.$1, 67, reason: 'juz 29 starts with al-Mulk');
    final mulk = map.surahs[29]!.first.$2;
    expect((mulk.ayahs, mulk.ayahsMemorized, mulk.memorized), (n, n, mulk.all));
    expect(map.surahs.length, 30);
  });

  test('the memorization map read on the Warsh 6236 Mushaf: its ayahs counted as it numbers them (Kufan)', () {
    final starts = (jsonDecode(File('assets/mushafs/warsh6236/ayat.json').readAsStringSync()) as Map)['starts'] as List;
    final kufan = QuranIndex.countedBy(index, [for (final w in starts) w as int]);
    final all = {36: {for (var a = 1; a <= 11; a++) a}}; // Madani 1-11: «يس» alone, Kufan 1-12
    final plain = hifzMap(index, all).surahs.values.expand((l) => l).firstWhere((x) => x.$1 == 36).$2;
    final counted = hifzMap(index, all, count: kufan).surahs.values.expand((l) => l).firstWhere((x) => x.$1 == 36).$2;
    expect(plain.ayahsMemorized, 11);
    expect(counted.ayahsMemorized, 12);
    expect(counted.ayahs, plain.ayahs + 1, reason: 'one more ayah in the same juz');
    expect(counted.memorized, plain.memorized, reason: 'the same words');
  });

  test('every lesson of the Quran, by every way: its parts whole and in order, its steps within it, reciting last', () {
    final r = Random(7);
    final ways = [
      ...readyMethods,
      for (var k = 2; k <= maxParts; k++) Method(id: 'p$k', split: CutBy.parts, size: k, link: Link.all, whole: 2),
      for (final k in [1, 2, 3, 7]) Method(id: 'a$k', split: CutBy.ayahs, size: k, link: Link.previous, test: 1),
    ];
    var lessons = 0;
    for (var sura = 1; sura <= index.surahCount; sura++) {
      final n = index.ayahCount(sura);
      for (var from = 1; from <= n;) {
        final to = min(n, from + r.nextInt(15)); // 1 to 15 ayahs: a few ayahs to a page or two
        final w = words(sura, from, to);
        lessons++;
        for (final m in ways) {
          final parts = cutLesson(index, w, m);
          whole(parts, w);
          if (m.split == CutBy.parts) expect(parts.length, lessThanOrEqualTo(m.size));
          if (m.split == CutBy.ayahs) {
            for (final (_, b) in parts) {
              expect(b == w.$2 || index.q.ayah[b + 1] != index.q.ayah[b], isTrue, reason: '$sura:$from-$to by ${m.id}');
            }
          }
          final steps = stepsOf(m, index, w);
          expect(steps.last.kind, StepKind.recite);
          expect(steps.last.whole, isTrue);
          for (final s in steps) {
            expect(s.first >= w.$1 && s.last <= w.$2 && s.first <= s.last, isTrue, reason: '$s in $sura:$from-$to');
            expect(s.times, greaterThan(0));
          }
          expect(steps.where((s) => s.kind == StepKind.recite).length, 1);
        }
        from = to + 1;
      }
    }
    expect(lessons, greaterThan(500));
  });

  test('a lesson cut by the reader: only at ayah ends and pause signs, in order; kept in the plan, for that lesson', () {
    final words = lessonWords(index, Lesson(0, 2, 282, 283)); // the debt ayah, long, and the next
    final points = cutPoints(index, words);
    final q = index.q;
    final end282 = points.firstWhere((x) => q.ayah[x + 1] == 283);
    expect(points.where((x) => q.ayah[x] == 282).length, greaterThan(5), reason: 'its pauses');
    expect(points.contains(words.$2), isFalse, reason: 'never the last word');
    expect(partsAt(index, words, [end282]), [(words.$1, end282), (end282 + 1, words.$2)]);
    expect(partsAt(index, words, [words.$1]), isNull, reason: 'no pause there');
    expect(partsAt(index, words, [end282, points.first]), isNull, reason: 'out of order');
    final m = const Method(id: 'parts', split: CutBy.parts, size: 3, whole: 10);
    final plan = Plan(id: 'x', preset: 'own', parts: [const Part(2, 282, 283)], perDay: 2, reciter: 'r', method: m, started: '2026-12-26');
    expect(plan.partsOf(index, words).length, 3, reason: 'as the way cuts it');
    plan.cuts[words.$1] = [end282];
    expect(plan.partsOf(index, words).length, 2);
    expect(plan.stepsIn(index, words).first.parts, 2);
    final back = Plan.fromJson(jsonDecode(jsonEncode(plan.toJson())) as Map<String, dynamic>);
    expect(back.cuts, {words.$1: [end282]});
    expect(back.partsOf(index, lessonWords(index, Lesson(0, 2, 283, 284))).length, 3, reason: 'another lesson: the way');
    back.cuts[words.$1] = [words.$1];
    expect(back.partsOf(index, words).length, 3, reason: 'cuts that are no more right: the way');
  });
}
