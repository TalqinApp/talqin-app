// The ways of memorizing (lib/data/methods.dart) on the real Mushaf text: a lesson cut in parts (at ayahs' ends; at the
// pauses of a long ayah when no ayah ends near; never more parts than there can be), the steps each way makes, odd ways
// (nothing but reciting, a part per ayah, linking with the part before), kept and read back (bounds kept whatever was
// kept), and every lesson of the Quran cut by every way: the parts whole, in order, none empty.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/methods.dart';
import 'package:talqin/data/plans.dart';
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
    expect(shape(stepsOf(readyMethods.last, index, words(67, 1, 3))), [
      'listen 1 ×3', 'repeat 1 ×5', //
      'listen 2 ×3', 'repeat 2 ×5', 'repeat 1-2 ×3', //
      'listen 3 ×3', 'repeat 3 ×5', 'repeat 1-3 ×3', //
      'recite 1-3 ×1',
    ]);
  });

  test('the Kufan count (the Shathili Mushaf): cut at its own ayahs\' ends', () {
    final starts = (jsonDecode(File('assets/mushafs/shathili/ayat.json').readAsStringSync()) as Map)['starts'] as List;
    final kufan = QuranIndex.countedBy(index, [for (final w in starts) w as int]);
    final w = lessonWords(kufan, const Lesson(0, 2, 1, 10));
    final parts = cutLesson(kufan, w, const Method(id: 'x', split: CutBy.ayahs, size: 1));
    whole(parts, w);
    expect(parts.length, 10);
    for (final (a, b) in parts) {
      expect(kufan.q.ayah[a], kufan.q.ayah[b]);
    }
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
}
