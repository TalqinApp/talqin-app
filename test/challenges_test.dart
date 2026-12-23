// تحدّيات الحفظ (challenges.dart), on the app's own Warsh text: what the reader memorized as words, the questions of
// each game (from that range only, the right words to hear, the look-alikes told apart), the answer judged from what
// the tracker heard, a passage recited from memory (cues, peeks, words left out, the score, where it goes on), and the
// records kept: stars, weak spots, badges, and two phones' copies merged.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/data/account.dart';
import 'package:talqin/data/challenges.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/mutashabihat.dart';
import 'package:talqin/data/settings.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

void main() {
  final index = QuranIndex(QuranData.fromJson(
      jsonDecode(File('assets/riwayat/warsh/quran.json').readAsStringSync()) as Map<String, dynamic>));
  final q = index.q;
  final muts = Mutashabihat(read: () async => File('assets/mutashabihat.json').readAsString());
  int w(int sura, int ayah) => index.firstWord(sura, ayah)!;
  Heard heard(Iterable<int> said, {int? at, (int, int)? elsewhere, Iterable<int>? placed}) =>
      (said: said.toSet(), placed: (placed ?? said).toSet(), at: at, elsewhere: elsewhere);

  group('what the reader memorized', () {
    test('a surah from its basmala to its last word; a juz; pages; ayahs; merged and in order', () {
      final naba = const Span.surah(78).words(index)!;
      expect((q.sura[naba.$1], q.ayah[naba.$1]), (78, 0)); // its basmala first
      expect((q.sura[naba.$2], q.ayah[naba.$2], q.sura[naba.$2 + 1]), (78, index.ayahCount(78), 79));
      final juz = const Span.juz(30).words(index)!;
      expect((q.sura[juz.$1], q.sura[juz.$2], juz.$2), (78, 114, index.length - 1));
      final page = const Span.pages(2, 2).words(index)!;
      expect((index.pageOf(page.$1), index.pageOf(page.$2)), (2, 2));
      final ayahs = const Span.ayahs(2, 1, 2, 5).words(index)!;
      expect((q.ayah[ayahs.$1], q.ayah[ayahs.$2], q.ayah[ayahs.$2 + 1]), (1, 5, 6));
      expect(const Span.surah(115).words(index), isNull);
      expect(const Span.ayahs(2, 5, 2, 1).words(index), isNull); // backwards
      // An-Naba inside juz 30, Al-Ikhlas too, Al-Fatiha apart: two ranges, in the Mushaf's order
      final r = const MemoRange([Span.surah(112), Span.juz(30), Span.surah(78), Span.surah(1)]).words(index);
      expect(r, [const Span.surah(1).words(index)!, juz]);
      expect(Span.fromJson(const Span.ayahs(2, 1, 3, 4).toJson()), const Span.ayahs(2, 1, 3, 4));
      expect(Span.fromJson([9, 1, 2, 3, 4]), isNull);
    });

    test('a hizb: from its first ayah to the word before the next hizb; two make a juz; kept as before', () {
      final h2 = const Span.hizb(2).words(index)!;
      expect((q.sura[h2.$1], q.ayah[h2.$1]), (2, 75));
      expect((q.sura[h2.$2], q.ayah[h2.$2], q.ayah[h2.$2 + 1]), (2, 140, 141));
      final h60 = const Span.hizb(60).words(index)!;
      expect((q.sura[h60.$1], q.ayah[h60.$1], h60.$2), (87, 0, index.length - 1)); // from al-A'la's basmala
      expect(const MemoRange([Span.hizb(59), Span.hizb(60)]).words(index), [const Span.juz(30).words(index)!]);
      expect(const Span.hizb(61).words(index), isNull);
      expect(Span.fromJson(const Span.hizb(7).toJson()), const Span.hizb(7));
      expect(const Span.juz(3).toJson().first, 1); // the kinds kept before keep their numbers
    });

    test('what is inside something bigger chosen: held, and dropped from what is kept', () {
      const r = MemoRange([Span.hizb(1), Span.juz(1), Span.hizb(3), Span.surah(1), Span.pages(1, 1)]);
      expect(r.holds(index, const Span.hizb(2)), isTrue);
      expect(r.holds(index, const Span.surah(2)), isFalse, reason: 'al-Baqara goes on past juz 2');
      expect(r.pruned(index).spans, const [Span.juz(1), Span.hizb(3)], reason: 'hizb 1, al-Fatiha, page 1: in juz 1');
      expect(const MemoRange([Span.surah(1), Span.pages(1, 1)]).pruned(index).spans.length, 1, reason: 'the same words');
      expect(const MemoRange([Span.juz(29), Span.juz(30)]).pruned(index).spans.length, 2);
    });

    test('from the plans: a surah learned whole is the surah, else each run of ayahs', () {
      final r = rangeFromLearned(index, {
        114: {for (var a = 1; a <= index.ayahCount(114); a++) a},
        2: {1, 2, 3, 7, 8},
      });
      expect(r.spans, const [Span.ayahs(2, 1, 2, 3), Span.ayahs(2, 7, 2, 8), Span.surah(114)]);
    });
  });

  group('questions', () {
    final juz30 = const MemoRange([Span.juz(30)]).words(index);

    test('how many a round can ask: what is drawn, no more; quick for the whole Quran', () async {
      final fatiha = const MemoRange([Span.surah(1)]).words(index);
      for (final g in [Game.pageStarts, Game.nextAyah, Game.similar, Game.whereIs, Game.finishAyah]) {
        final most = await questionCount(index, muts, juz30, g);
        expect(most, greaterThan(0), reason: '$g in juz 30');
        final drawn = switch (g) {
          Game.whereIs => whereQuestions(index, juz30, Level.easy, most + 50, 3).length,
          Game.finishAyah => finishQuestions(index, juz30, Level.medium, most + 50, 3).length,
          _ => (await questions(index, muts, juz30, g, most + 50, 3)).length,
        };
        expect(drawn, most, reason: '$g: never more than counted');
      }
      expect(await questionCount(index, muts, fatiha, Game.nextAyah), 6); // 7 ayahs, 6 that have a next one
      expect(await questionCount(index, muts, fatiha, Game.pageStarts), 1);
      final all = const MemoRange([Span.juz(1), Span.juz(30)]).words(index);
      final whole = [for (var j = 1; j <= 30; j++) ...MemoRange([Span.juz(j)]).words(index)];
      final watch = Stopwatch()..start();
      for (final g in [Game.pageStarts, Game.nextAyah, Game.similar, Game.whereIs, Game.finishAyah]) {
        await questionCount(index, muts, whole, g);
      }
      // ignore: avoid_print
      print('the whole Quran, the five counted: ${watch.elapsedMilliseconds} ms');
      expect(watch.elapsedMilliseconds, lessThan(1500));
      expect(await questionCount(index, muts, all, Game.pageStarts), greaterThan(20));
    });

    test('a page\'s start: pages of the range only, its first ayah (after a surah\'s basmala) to recite', () async {
      final qs = await questions(index, muts, juz30, Game.pageStarts, 8, 1);
      expect(qs, hasLength(8));
      expect({for (final x in qs) x.page}.length, 8); // all different
      for (final x in qs) {
        expect(index.pageOf(x.target.$1), x.page);
        expect(inRanges(juz30, x.target.$1), isTrue);
        expect(q.ayah[x.target.$1], isNot(0)); // never the basmala
        expect(x.need.first, x.target.$1);
        expect(x.need.length, lessThanOrEqualTo(4));
        expect(x.prompt, isNull);
      }
    });

    test('the next ayah: an ayah shown, the one after it in the same surah to recite', () async {
      final qs = await questions(index, muts, juz30, Game.nextAyah, 10, 2);
      expect(qs, hasLength(10));
      for (final x in qs) {
        final p = x.prompt!;
        expect(p.$2 + 1, x.target.$1);
        expect(q.sura[p.$1], q.sura[x.target.$1]);
        expect(q.ayah[x.target.$1], q.ayah[p.$1] + 1);
        expect(ayahEnd(index, x.target.$1), x.target.$2);
      }
    });

    test('look-alikes: the target has some, the words to hear go past those it shares with them', () async {
      final whole = const MemoRange([Span.surah(2), Span.surah(3), Span.surah(7)]).words(index);
      final qs = await questions(index, muts, whole, Game.similar, 15, 3);
      expect(qs, isNotEmpty);
      for (final x in qs) {
        expect(x.alike, isNotEmpty);
        expect(x.prompt!.$2 + 1, x.target.$1);
        // the words needed: a look-alike starting the same differs within them
        for (final (m0, m1) in x.alike) {
          final n = x.need.length;
          final same = [
            for (var i = 0; i < n && m0 + i <= m1; i++) index.lettersOf(x.need[i]) == index.lettersOf(m0 + i)
          ];
          expect(same.every((s) => s) && m1 - m0 + 1 > n, isFalse,
              reason: '${q.sura[x.target.$1]}:${q.ayah[x.target.$1]} not told apart from ${q.sura[m0]}:${q.ayah[m0]}');
        }
      }
    });

    test('a range too small has fewer; none has none', () async {
      final one = const MemoRange([Span.surah(108)]).words(index); // Al-Kawthar: three ayahs
      expect(await questions(index, muts, one, Game.nextAyah, 5, 1), hasLength(2));
      expect(await questions(index, muts, const [], Game.nextAyah, 5, 1), isEmpty);
    });

    test('drawn in turn from each answer: one surah never takes every question', () {
      final mulkAndJuz30 = MemoRange([Span.surah(67), Span.juz(30)]).words(index);
      final qs = whereQuestions(index, mulkAndJuz30, Level.easy, 10, 3);
      expect({for (final x in qs) x.answer}.length, 10, reason: 'ten surahs, one question each');
      expect(whereAnswers(index, MemoRange([Span.surah(67)]).words(index), Level.easy), 1);
      expect(whereAnswers(index, MemoRange([Span.surah(67)]).words(index), Level.hard), 3);
    });

    test('where is this ayah: four different choices in bounds, the answer among them', () {
      for (final level in Level.values) {
        final qs = whereQuestions(index, juz30, level, 10, 7);
        expect(qs, hasLength(10));
        for (final x in qs) {
          expect(x.choices.toSet().length, 4);
          expect(x.choices, contains(x.answer));
          final hi = switch (level) { Level.easy => index.surahCount, Level.medium => 30, Level.hard => index.pageCount };
          expect(x.choices.every((c) => c >= 1 && c <= hi), isTrue);
          final right = switch (level) {
            Level.easy => q.sura[x.ayah.$1],
            Level.medium => index.juzOf(x.ayah.$1),
            Level.hard => index.pageOf(x.ayah.$1),
          };
          expect(x.answer, right);
          expect(x.ayah.$2 - x.ayah.$1 + 1, greaterThanOrEqualTo(4));
        }
      }
      // by its hizb: juz 30 is hizbs 59 and 60, the others near them (at most 60)
      final qs = whereQuestions(index, juz30, Level.medium, 10, 7, hizb: true);
      expect(qs, hasLength(10));
      for (final x in qs) {
        expect(x.answer, index.hizbOf(x.ayah.$1));
        expect({59, 60}, contains(x.answer));
        expect(x.choices.toSet().length, 4);
        expect(x.choices.every((c) => c >= 1 && c <= 60), isTrue);
      }
    });
  });

  group('finishing an ayah', () {
    final juz30 = const MemoRange([Span.juz(30)]).words(index);
    final baqara = const MemoRange([Span.surah(2)]).words(index);
    String text((int, int) r) => [for (var w = r.$1; w <= r.$2; w++) q.text[w]].join(' ');
    String letters((int, int) r) => [for (var w = r.$1; w <= r.$2; w++) index.lettersOf(w)].join(' ');

    test('four different endings, its own among them; another ayah\'s reading never offered', () {
      for (final level in Level.values) {
        for (final range in [juz30, baqara]) {
          final watch = Stopwatch()..start();
          final qs = finishQuestions(index, range, level, 20, 5);
          final ms = watch.elapsedMilliseconds;
          expect(qs, hasLength(20));
          expect(ms, lessThan(1500), reason: 'a round of 20 drawn quickly');
          for (final x in qs) {
            expect(x.choices, hasLength(4));
            expect({for (final c in x.choices) letters(c)}.length, 4, reason: 'no two endings alike');
            expect(x.choices[x.answer], x.ending);
            expect(x.ending.$2, ayahEnd(index, x.ayah.$1));
            expect(x.hidden, level == Level.hard && x.ayah.$2 - x.ayah.$1 + 1 >= 5 ? 2 : 1);
            for (final c in x.choices) {
              expect(c.$2 - c.$1 + 1, x.hidden);
              expect(c.$2, ayahEnd(index, c.$1), reason: 'an ayah\'s ending');
            }
          }
          // ignore: avoid_print
          print('${level.name} ${range == juz30 ? 'juz 30' : 'al-Baqara'} ($ms ms):\n${[
            for (final x in qs.take(3))
              '  ${text((x.ayah.$1, x.ending.$1 - 1))} … [${text(x.ending)}] | ${[
                for (final c in x.choices) if (c != x.ending) text(c)
              ].join(' / ')}'
          ].join('\n')}');
        }
      }
    });

    test('rhyming on medium, unlike on easy', () {
      String last((int, int) r) {
        final l = letters(r);
        return l.substring(l.length - 1);
      }

      var rhymes = 0, unlike = 0, all = 0;
      for (final x in finishQuestions(index, juz30, Level.medium, 30, 9)) {
        for (final c in x.choices) {
          if (c != x.ending && last(c) == last(x.ending)) rhymes++;
        }
        all += 3;
      }
      expect(rhymes / all, greaterThan(0.9));
      for (final x in finishQuestions(index, juz30, Level.easy, 30, 9)) {
        for (final c in x.choices) {
          if (c != x.ending && last(c) != last(x.ending)) unlike++;
        }
      }
      expect(unlike / all, greaterThan(0.9));
    });

    test('an ending another ayah has after the same words is never offered', () {
      // «فَبِأَيِّ ءَالَآءِ رَبِّكُمَا تُكَذِّبَانِ» (al-Rahman): every one alike, the answer the same; and
      // «إِنَّ اللَّهَ غَفُورٌ رَّحِيمٌ»-like endings: whatever is shown, no choice makes another real ayah
      final rahman = const MemoRange([Span.surah(55)]).words(index);
      for (final level in Level.values) {
        for (final x in finishQuestions(index, [...rahman, ...baqara], level, 40, 11)) {
          final shown = letters((x.ayah.$1, x.ending.$1 - 1));
          for (final c in x.choices) {
            if (c == x.ending) continue;
            final reads = '$shown ${letters(c)}';
            for (var a = 0; a < index.length; a = ayahEnd(index, a) + 1) {
              if (q.ayah[a] == 0 || a == x.ayah.$1) continue;
              final l = letters((a, ayahEnd(index, a)));
              expect(l == reads || l.endsWith(' $reads'), isFalse, reason: reads);
            }
          }
        }
      }
    });
  });

  group('judging an answer from what was heard', () {
    final next = Question(Game.nextAyah,
        prompt: (w(2, 2), ayahEnd(index, w(2, 2))),
        target: (w(2, 3), ayahEnd(index, w(2, 3))),
        need: needOf(index, (w(2, 3), ayahEnd(index, w(2, 3)))));

    final all = [for (var x = next.target.$1; x <= next.target.$2; x++) x];

    test('right: the target recited to its end, most of its words heard, wherever in it', () {
      expect(judge(index, next, heard({})).outcome, Outcome.pending);
      expect(judge(index, next, heard(next.need.take(2))).outcome, Outcome.pending);
      // its first words only (the reader stopped there): not the answer yet
      expect(judge(index, next, heard(next.need)).outcome, Outcome.pending);
      expect(judge(index, next, heard(all.sublist(0, all.length - 1))).outcome, Outcome.pending, reason: 'its last word');
      expect(judge(index, next, heard(all)).outcome, Outcome.right);
      // its first word missed (said while the place was looked for), the rest heard: right
      expect(judge(index, next, heard(all.skip(1))).outcome, Outcome.right);
      // a word or two the model missed on the way: right; half of it skipped: not yet
      expect(judge(index, next, heard([...all]..removeAt(3)..removeAt(5))).outcome, Outcome.right);
      expect(judge(index, next, heard([all.first, ...all.skip(all.length ~/ 2)])).outcome, Outcome.pending);
      // Al-Baqara 4 after 3 (أولئك على هدى من ربهم...): «أولئك على هدى من» alone is not it
      final b4 = (w(2, 4), ayahEnd(index, w(2, 4)));
      final q4 = Question(Game.nextAyah, prompt: (w(2, 3), b4.$1 - 1), target: b4, need: needOf(index, b4));
      expect(judge(index, q4, heard([for (var x = b4.$1; x < b4.$1 + 4; x++) x])).outcome, Outcome.pending);
      expect(judge(index, q4, heard([for (var x = b4.$1; x <= b4.$2; x++) x])).outcome, Outcome.right);
      // the prompt said again first: not wrong
      final prompt = [for (var x = next.prompt!.$1; x <= next.prompt!.$2; x++) x];
      expect(judge(index, next, heard(prompt)).outcome, Outcome.pending);
    });

    test('wrong: another surah offered, or words heard elsewhere', () {
      final elsewhere = judge(index, next, heard({}, elsewhere: (w(67, 1), w(67, 1) + 4)));
      expect((elsewhere.outcome, elsewhere.place), (Outcome.wrong, w(67, 1)));
      final far = w(2, 40);
      final wrong = judge(index, next, heard([far, far + 1, far + 2, far + 3]));
      expect((wrong.outcome, wrong.place), (Outcome.wrong, far));
      expect(judge(index, next, heard([far, far + 1, far + 2])).outcome, Outcome.pending); // three words: not yet
      // the ayah after the target is no mistake (going on reciting)
      final after = w(2, 4);
      final on = judge(index, next, heard([after, after + 1, after + 2, after + 3]));
      expect((on.outcome, on.past), (Outcome.pending, false));
    });

    test('gone past the target without it heard (a noisy voice, or skipped): asked again, never wrong', () {
      // heard only in the ayahs just after it (past the one after it: 2:5, 2:6), none of the target's words
      final ahead = [for (var x = w(2, 5); x < w(2, 5) + 6; x++) x];
      final j = judge(index, next, heard(ahead));
      expect((j.outcome, j.past, j.place), (Outcome.pending, true, w(2, 5)));
      // further on (four ayahs after it): wrong
      final far = [for (var x = w(2, 9); x < w(2, 9) + 5; x++) x];
      expect(judge(index, next, heard(far)).outcome, Outcome.wrong);
      // its start heard, then on past it: gone past it too (asked again); right once recited to its end
      final started = judge(index, next, heard([...next.need, ...ahead]));
      expect((started.outcome, started.past), (Outcome.pending, true));
      expect(judge(index, next, heard([...all, ...ahead])).outcome, Outcome.right);
    });

    test('a look-alike: its own words count once placed in a phrase (the live marker may run ahead on them)', () {
      // Al-Ma'idah 55 asked; Al-An'am 110 shares «أقسموا بالله جهد أيمانهم» with it
      final t = (w(5, 55), ayahEnd(index, w(5, 55))), m = (w(6, 110), ayahEnd(index, w(6, 110)));
      final own = ownWords(index, t, [m]);
      expect(own.length, greaterThanOrEqualTo(2));
      expect(own.every((x) => x >= t.$1 && x <= t.$2), isTrue);
      final x = Question(Game.similar,
          prompt: (w(5, 54), t.$1 - 1), target: t, need: needOf(index, t, [m]), alike: [m], own: own);
      final words = [for (var i = t.$1; i <= t.$2; i++) i];
      // heard live only (the marker led on along them): not yet right
      expect(judge(index, x, heard(words, placed: const [])).outcome, Outcome.pending);
      // placed in a phrase: right
      expect(judge(index, x, heard(words)).outcome, Outcome.right);
    });

    test('a look-alike recited is wrong, told where; the right one past the shared words is right', () {
      // Al-Baqarah 2 and Al-Anfal 3 start alike (الذين ... يقيمون الصلاة)
      final t = (w(8, 3), ayahEnd(index, w(8, 3))), m = (w(2, 2), ayahEnd(index, w(2, 2)));
      final x = Question(Game.similar,
          prompt: (w(8, 2), ayahEnd(index, w(8, 2))), target: t, need: needOf(index, t, [m]), alike: [m]);
      final own = [for (var i = m.$1 + 1; i <= m.$1 + 3; i++) i]; // يومنون بالغيب ويقيمون: Al-Baqarah's own
      final r = judge(index, x, heard([m.$1, ...own]));
      expect((r.outcome, r.place), (Outcome.wrong, m.$1));
      expect(judge(index, x, heard(x.need)).outcome, Outcome.pending, reason: 'its start only');
      expect(judge(index, x, heard([for (var i = t.$1; i <= t.$2; i++) i])).outcome, Outcome.right);
    });

    test('scores and stars', () {
      expect(roundScore([Answered.right, Answered.right, Answered.hinted, Answered.wrong]), 63);
      expect(roundScore([]), 0);
      expect([starsOf(100), starsOf(95), starsOf(80), starsOf(50), starsOf(10)], [3, 3, 2, 1, 0]);
    });
  });

  group('a passage from memory', () {
    final words = (w(1, 1), ayahEnd(index, w(1, 7)));

    test('the cues by level: easy each ayah\'s first and last word, medium its first, hard none', () {
      final hard = cuesOf(index, words, Level.hard), med = cuesOf(index, words, Level.medium);
      final easy = cuesOf(index, words, Level.easy);
      expect(hard, isEmpty);
      expect(med, {for (var a = 1; a <= 7; a++) w(1, a)});
      expect(easy, {...med, for (var a = 1; a <= 7; a++) ayahEnd(index, w(1, a))});
      // a surah's basmala is always shown
      final naba = const Span.surah(78).words(index)!;
      expect(cuesOf(index, (naba.$1, naba.$1 + 6), Level.hard), {for (var x = naba.$1; x < w(78, 1); x++) x});
    });

    test('heard, peeked, left out: the score, the weak ayahs, where it goes on, done', () {
      final p = Passage(index, words, Level.hard);
      final all = [for (var x = words.$1; x <= words.$2; x++) x];
      expect((p.toRecite, p.done, p.score), (all.length, false, 0));
      // ayahs 1-3 heard, a word of ayah 2 peeked at first
      final upTo3 = [for (final x in all) if (x <= ayahEnd(index, w(1, 3))) x];
      expect(p.peek(w(1, 2)), isTrue);
      expect(p.peek(w(1, 2)), isFalse); // shown already
      p.take(upTo3, const [], upTo3.last);
      expect(p.resumeAt, upTo3.last + 1);
      // then ayah 5 on: ayah 4 skipped, and a word of ayah 6 left out
      final from5 = [for (final x in all) if (x >= w(1, 5)) x];
      p.take(from5, [w(1, 6) + 1], words.$2);
      expect(p.done, isFalse);
      expect(p.gaps(), [(w(1, 4), ayahEnd(index, w(1, 4)))]);
      expect(p.resumeAt, w(1, 4)); // the ayah left out first
      expect(p.weakAyahs(), [w(1, 2), w(1, 4), w(1, 6)]);
      // ayah 4 and the word recited: done
      p.take([for (var x = w(1, 4); x <= ayahEnd(index, w(1, 4)); x++) x, w(1, 6) + 1], const [], words.$2);
      expect(p.done, isTrue);
      expect(p.score, (100 * (all.length - 1) / all.length).round()); // the peeked word only
      expect(p.weakAyahs(), [w(1, 2)]);
    });
  });

  group('the records', () {
    late Settings settings;
    late Account account;
    late Challenges c;

    setUp(() async {
      SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
      settings = await Settings.load();
      account = Account.off();
      c = Challenges(settings, account);
    });

    test('a guest\'s: kept, joined to the account when they sign in (the totals added); kept, and read again', () async {
      expect(c.on, isTrue);
      c.played(Game.nextAyah, 50, answers: [Answered.right]);
      account.debugProfile = ('Reader', 'r@example.com');
      expect(c.on, isTrue);
      expect((c.record(Game.nextAyah).plays, c.rightAnswers), (1, 1));
      expect(settings.challengesOf('guest'), isNull);
      c.range = const MemoRange([Span.juz(30)]);
      c.played(Game.nextAyah, 80, answers: [Answered.right, Answered.wrong], weak: [(2, 3)]);
      final again = Challenges(settings, account);
      expect(again.range.spans, const [Span.juz(30)]);
      expect((again.record(Game.nextAyah).plays, again.record(Game.nextAyah).best), (2, 80));
      expect([for (final w in again.weakSpots) w.key], ['2:3']);
      expect((again.rightAnswers, again.questionsAnswered), (2, 3));
    });

    test('today\'s challenge is gone (1.4): its streak, kept by an older version, is copied on untouched', () {
      account.debugProfile = ('Reader', 'r@example.com');
      c.applyDoc({
        'daily': {'day': '2026-11-29', 'streak': 3, 'best': 5},
        'badges': {'daily7': 10},
      });
      c.played(Game.nextAyah, 100, answers: [Answered.right]);
      expect(c.toDoc()['daily'], {'day': '2026-11-29', 'streak': 3, 'best': 5});
      expect(c.badges.keys, containsAll(['daily7', 'first']), reason: 'an earned one kept');
      expect(challengeBadges, isNot(contains('daily7')));
    });

    test('badges once each; weak spots fixed by a later unaided recitation', () {
      account.debugProfile = ('Reader', 'r@example.com');
      expect(c.played(Game.hidden, 100, hardWords: 120), ['first', 'hardPage']);
      expect(c.played(Game.hidden, 100, hardWords: 120), isEmpty);
      for (final g in [Game.flash, Game.pageStarts, Game.nextAyah, Game.finishAyah, Game.similar]) {
        expect(c.played(g, 50), isEmpty);
      }
      expect(c.played(Game.whereIs, 50), ['allGames']);
      // a whole hizb on hard: its badge; a whole juz then: the juz's (two hizbs, the hizb's had already)
      expect(c.played(Game.hidden, 85, hardWords: 900, hizb: true), isEmpty);
      expect(c.played(Game.hidden, 95, hardWords: 900, hizb: true), ['hardHizb']);
      expect(c.played(Game.hidden, 95, hardWords: 1800, juz: true), ['hardJuz']);
      c.played(Game.nextAyah, 50, weak: [(2, 3), (2, 4)]);
      expect(c.weakSpots.length, 2);
      c.played(Game.nextAyah, 100, fixed: [(2, 3)]);
      expect([for (final w in c.weakSpots) w.key], ['2:4']);
      c.dismiss(c.weakSpots.single);
      expect(c.weakSpots, isEmpty);
    });

    test('two phones: nothing played on either is lost', () {
      final a = {
        'range': [const Span.juz(30).toJson()],
        'rangeAt': 10,
        'records': {'nextAyah': {'plays': 3, 'best': 70, 'stars': 1, 'at': 5}},
        'weak': [const WeakSpot(2, 3, 1, 100).toJson()],
        'badges': {'first': 50},
        'daily': {'day': '2026-12-02', 'streak': 2, 'best': 2},
        'totals': {'right': 5, 'asked': 8, 'similar': 0},
        'updated': 100,
      };
      final b = {
        'range': [const Span.surah(2).toJson()],
        'rangeAt': 20,
        'records': {'nextAyah': {'plays': 1, 'best': 90, 'stars': 2, 'at': 9}, 'similar': {'plays': 1, 'best': 40, 'stars': 1, 'at': 9}},
        'weak': [const WeakSpot(2, 3, 1, 100, 200).toJson(), const WeakSpot(3, 1, 2, 150).toJson()],
        'badges': {'first': 40, 'daily7': 60},
        'daily': {'day': '2026-12-01', 'streak': 7, 'best': 7},
        'totals': {'right': 3, 'asked': 9, 'similar': 1, 'points': 33},
        'updated': 90,
      };
      final m = mergeChallengeDocs(a, b);
      expect(m['range'], [const Span.surah(2).toJson()]); // the later range
      expect((m['records'] as Map)['nextAyah'], {'plays': 3, 'best': 90, 'stars': 2, 'at': 9});
      expect((m['records'] as Map).containsKey('similar'), isTrue);
      final weak = {for (final j in m['weak'] as List) WeakSpot.of(j)!.key: WeakSpot.of(j)!};
      expect((weak['2:3']!.open, weak['3:1']!.open), (false, true)); // fixed on the other phone
      expect(m['badges'], {'first': 40, 'daily7': 60});
      expect(m['daily'], {'day': '2026-12-02', 'streak': 2, 'best': 7});
      expect(m['totals'], {'right': 5, 'asked': 9, 'similar': 1, 'points': 33}); // a copy from before points: 0
      expect(mergeChallengeDocs(a, null), a);
      // applied on a phone: merged, and kept
      account.debugProfile = ('Reader', 'r@example.com');
      c.applyDoc(m);
      expect((c.toDoc()['daily'] as Map)['best'], 7);
      expect((c.record(Game.similar).plays, c.weakSpots.length), (1, 1));
      expect((Challenges(settings, account).toDoc()['daily'] as Map)['best'], 7);
    });

    test('the account deleted: its challenges go', () {
      account.debugProfile = ('Reader', 'r@example.com');
      c.played(Game.hidden, 90);
      c.forget(account.uid!);
      expect(c.record(Game.hidden).plays, 0);
      expect(settings.challengesOf(account.uid!), isNull);
    });
  });
}
