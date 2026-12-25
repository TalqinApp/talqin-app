// The Warsh 6236 Mushaf's word boxes and the Kufan count it is read in (mushafs.dart, Library.kufan): every word of the
// app on its pages, its own ayat as printed, the player, plans and kept ayahs in its count.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/data/challenges.dart' show Span;
import 'package:talqin/data/library.dart';
import 'package:talqin/data/mushafs.dart';
import 'package:talqin/data/plans.dart';
import 'package:talqin/data/settings.dart';
import 'package:talqin/l10n/app_localizations.dart';
import 'package:talqin/recite/listen.dart' show ReciterPlayer;
import 'package:talqin/ui/mushaf/mushaf_page.dart';
import 'package:talqin/ui/screens/mutashabihat_screen.dart' show ayahsOf;
import 'package:talqin_tracker/talqin_tracker.dart';

void main() {
  final index = QuranIndex(QuranData.fromJson(
      jsonDecode(File('assets/riwayat/warsh/quran.json').readAsStringSync()) as Map<String, dynamic>));
  final hub = imageMushafs[MushafKind.warsh6236]!;
  final sh = WordBoxes.parse(ByteData.sublistView(File(hub.boxes).readAsBytesSync()), index, hub)!;
  final q = index.q;

  group('the Warsh 6236 Mushaf (Kufan count on its pages, the app\'s words underneath)', () {
    test('every ayah word has its box, on 604 pages; the basmala words none, but the Fatiha\'s (its ayah 1 here)', () {
      var missing = 0;
      for (var w = 0; w < index.length; w++) {
        if (q.ayah[w] != 0 && !sh.has(w)) missing++;
        if (q.ayah[w] == 0) expect(sh.has(w), q.sura[w] == 1, reason: 'word $w');
      }
      expect(sh.fatihaBasmala, isTrue);
      expect(missing, 0);
      expect((sh.pages.pageCount, sh.width, sh.height, sh.mushaf.kind), (604, 552, 934, MushafKind.warsh6236));
    });

    test('the Fatiha (its basmala Kufan 1:1, no box) on page 1, Al-Baqara from page 2, An-Nas on the last', () {
      expect(sh.pages.wordPage[index.firstWord(1, 1)!], 1); // الحمد: Kufan 1:2, Madani 1:1
      expect(sh.pages.wordPage[index.firstWord(2, 1)!], 2);
      expect(sh.pages.wordPage[index.firstWord(114, 1)!], 604);
      // a Madani ayah that the Kufan count splits (Al-Baqara 1, «الم» alone in Kufan): its words in order on its page
      final w = index.firstWord(2, 1)!;
      expect(sh.line[w], isNonZero);
    });

    test('an ayah boxed as printed (Kufan): the Fatiha\'s 6 and 7 (Madani) one ayah, «الم» one alone', () {
      final f6 = index.firstWord(1, 6)!, f7 = index.firstWord(1, 7)!;
      expect(sh.sameAyah(f6, f7, index), isTrue, reason: '«صراط الذين... الضالين»: Kufan 1:7');
      expect(sh.sameAyah(0, 3, index), isTrue); // the basmala, Kufan 1:1
      expect(sh.sameAyah(3, index.firstWord(1, 1)!, index), isFalse);
      final b1 = index.firstWord(2, 1)!;
      expect(sh.sameAyah(b1, b1 + 1, index), isFalse, reason: '«الم» is Kufan 2:1 alone');
    });

    test('pages 1 and 2 (made larger): each word\'s tap box holds its ink, two pixels either way', () {
      for (final p in [1, 2]) {
        for (final w in sh.pageWords[p - 1]) {
          final t = sh.tap(w), i = sh.ink(w);
          expect(t.top <= i.top + 2 && t.bottom >= i.bottom - 2, isTrue, reason: 'page $p word $w: tap $t ink $i');
        }
      }
    });

    // the text as this Mushaf counts it (as the library makes it: Library.kufan)
    QuranIndex kufan() {
      final j = jsonDecode(File('assets/mushafs/warsh6236/ayat.json').readAsStringSync()) as Map<String, dynamic>;
      expect(j['words'], index.length);
      return QuranIndex.countedBy(index, [for (final w in j['starts'] as List) w as int])..usePages(sh.pages);
    }

    test('its basmala lit as the words are recited (in its count only: other Mushafs and surahs never light one)', () {
      const look = PageLook(
          mode: Mode.follow, verdicts: {}, said: {}, extras: [], hidden: false, basmalaHeard: false);
      final k = kufan();
      const on = Marker(1, null); // on the Fatiha basmala's second word
      expect(litWord(on, look, k, waiting: false), 1);
      expect(litWord(on, look, index, waiting: false), isNull);
      final other = index.startWord(2, 1)!; // Al-Baqara's basmala
      expect(k.q.ayah[other], 0);
      expect(litWord(Marker(other, null), look, k, waiting: false), isNull);
      expect((k.fatihaBasmala, index.fatihaBasmala), (true, false));
      expect((k.recitedFrom(0), k.recitedFrom(4)), (0, 4), reason: 'from 1:1 here: the tracker follows its basmala');
      expect(k.recitedFrom(other), index.firstWord(2, 1), reason: 'another surah\'s basmala: from its first ayah');
    });

    test('the text counted its way (Kufan): 6236 ayat; the Fatiha\'s basmala its 1, «الم» Al-Baqara\'s 1 alone', () {
      final k = kufan();
      var all = 0;
      for (var s = 1; s <= k.surahCount; s++) {
        all += k.ayahCount(s);
      }
      expect(all, 6236);
      expect((k.ayahCount(1), k.ayahCount(2), k.ayahCount(67)), (7, 286, 30));
      expect(k.firstWord(1, 1), 0, reason: 'the basmala');
      expect(k.firstWord(1, 2), index.firstWord(1, 1), reason: 'الحمد: Madani 1:1');
      expect(k.firstWord(1, 7), index.firstWord(1, 6), reason: 'صراط الذين: Kufan 1:7 is Madani 6 and 7');
      final alm = index.firstWord(2, 1)!;
      expect((k.firstWord(2, 1), k.firstWord(2, 2)), (alm, alm + 1), reason: '«الم» alone, then «ذلك الكتاب»');
      expect(k.q.ayah[index.startWord(2, 1)!], 0, reason: 'Al-Baqara\'s basmala: still ayah 0');
      expect((k.pageOf(alm), k.pageCount, k.juzOf(index.firstWord(67, 1)!)), (2, 604, 29));
      expect((k.length, k.q.text.first, k.q.text.last), (index.length, index.q.text.first, index.q.text.last), reason: 'the same words');
      expect((k.text, k.counted, index.text, index.counted), (index, true, index, false));
      expect((k.q.markers['2:286'], k.q.markers['1:7']), ('\uFD1D', '\uFC06'), reason: 'its numbers\' glyphs');
    });

    test('an ayah of its count read from the reciter\'s files: the parts of the text\'s ayahs it is', () {
      final k = kufan();
      expect(ReciterPlayer.piecesOf(k, 1, 7), [(1, 6, 0, 3), (1, 7, 0, 4)], reason: 'Madani 6 whole, 7 whole');
      final n2 = ReciterPlayer.wordsOf(index, 2, 1).length;
      expect(ReciterPlayer.piecesOf(k, 2, 1), [(2, 1, 0, 0)], reason: '«الم»: the first word of Madani 2:1');
      expect(ReciterPlayer.piecesOf(k, 2, 2), [(2, 1, 1, n2 - 1)], reason: 'the rest of it');
      expect(ReciterPlayer.piecesOf(k, 1, 1), [(1, 0, 0, 3)], reason: 'the basmala\'s file');
      expect(ReciterPlayer.piecesOf(index, 2, 1), [(2, 1, 0, n2 - 1)], reason: 'the text\'s count: whole files');
    });

    test('a plan learned in it counted again (Kufan): each lesson the same words, what is done kept', () {
      final k = kufan();
      final plan = Plan(
          id: 'p', preset: 'own', parts: const [Part(1, 1, 7)], perDay: 3, reciter: 'r', listens: 1, repeats: 1,
          started: '2026-12-01', done: {0: ('2026-12-01', 3)}, mushaf: 'maarifah');
      expect([for (final l in plan.lessons) (l.from, l.to)], [(1, 3), (4, 7)]);
      final kp = recountPlan(plan, 'warsh6236', index, k);
      expect(kp.mushaf, 'warsh6236');
      expect([for (final l in kp.lessons) (l.from, l.to)], [(1, 4), (5, 7)], reason: 'Kufan 1 the basmala');
      expect((kp.parts.single.from, kp.parts.single.to, kp.done.keys.single), (1, 7, 0));
      final back = recountPlan(kp, 'maarifah', k, index);
      expect([for (final l in back.lessons) (l.from, l.to)], [(1, 3), (4, 7)]);
      final b = recount(const [Part(2, 1, 5)], index, k).single;
      expect((b.sura, b.from, b.to), (2, 1, 6), reason: '«الم» an ayah of its own');
      final m7 = recount(const [Part(1, 7, 7)], index, k).single;
      expect((m7.from, m7.to), (7, 7), reason: 'Madani 7 alone: the Kufan ayah it is in');
    });

    test('ayahs kept as the text counts them, shown and typed in its count', () {
      final k = kufan();
      // Madani 2:5 kept (a weak spot): Kufan 2:6 here, and the same words either way
      const kept = Span.ayahs(2, 5, 2, 5);
      final shown = kept.shownIn(k);
      expect((shown.a, shown.b, shown.c, shown.d), (2, 6, 2, 6));
      expect(kept.shownIn(index), kept);
      expect(kept.words(k), kept.words(index));
      // typed here as Kufan 2:6: kept as Madani 2:5; Kufan 2:1-2 («الم», «ذلك…»): Madani 2:1
      final typed = const Span.ayahs(2, 6, 2, 6).typedIn(k);
      expect((typed.b, typed.d), (5, 5));
      final alm = const Span.ayahs(2, 1, 2, 2).typedIn(k);
      expect((alm.b, alm.d), (1, 1));
      expect(const Span.ayahs(1, 1, 1, 7).typedIn(k).b, 0, reason: 'the Fatiha from its basmala');
    });

    test('similar ayahs (the text\'s count) numbered as each Mushaf counts its ayat: whole, part, or more than one', () {
      final k = kufan();
      final t = lookupAppLocalizations(const Locale('ar'));
      String at(QuranIndex i, int sura, int ayah) {
        final w = ReciterPlayer.wordsOf(index, sura, ayah);
        return ayahsOf(t, i, w.first, w.last);
      }

      // the same ayah: its own number in each count (Al-Baqara one on here, «الم» its own ayah)
      expect((at(index, 2, 5), at(k, 2, 5)), (t.ayahN(5), t.ayahN(6)));
      // part of an ayah here: Madani 5:16 and 5:17 are Kufan 5:15
      expect((at(index, 5, 16), at(k, 5, 16), at(k, 5, 17)), (t.ayahN(16), t.mutAyahPart(15), t.mutAyahPart(15)));
      // two ayahs here: Madani 3:48 is Kufan 3:48-49; Madani 11:82 the end of Kufan 82 and all of 83
      expect((at(index, 3, 48), at(k, 3, 48)), (t.ayahN(48), t.mutAyahRange(48, 49)));
      expect(at(k, 11, 82), t.mutAyahRangePart(82, 83));
      // the Fatiha: Madani 1:1 (after the basmala) is Kufan 1:2
      expect(at(k, 1, 1), t.ayahN(2));
    });

    test('72:16: «وَأَن لَّوِ», one word in the app, two on the page: their boxes joined', () {
      final w = index.firstWord(72, 16)!;
      expect(sh.tap(w).right, greaterThan(sh.tap(w + 1).right)); // right to left: the joined word first
      expect(sh.line[w], sh.line[w + 1]);
    });

    test('in black already: no ink made black; its text alone is every word (pages 3 on)', () {
      expect(hub.colors, isFalse);
      for (var p = 3; p <= 604; p++) {
        for (final w in sh.pageWords[p - 1]) {
          expect(hub.textArea.contains(sh.ink(w).topLeft) && hub.textArea.contains(sh.ink(w).bottomRight - const Offset(1, 1)),
              isTrue, reason: 'page $p word $w');
        }
      }
    });
  });
}
