// The page-image Mushaf (mushafs.dart, image_page.dart): every word's box from assets/mushafs/maarifah/boxes.bin
// fits the app's own text (tool/make_maarifah_boxes.py), its pages are the ones used everywhere once it is chosen, and
// a tap on its page image finds the word under the finger.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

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
import 'package:talqin/ui/mushaf/image_page.dart';
import 'package:talqin/ui/mushaf/paper.dart' show PaperLook, pageShown;
import 'package:talqin/ui/mushaf/mushaf_page.dart';
import 'package:talqin/ui/screens/mutashabihat_screen.dart' show ayahsOf;
import 'package:talqin/ui/theme.dart';
import 'package:talqin/ui/widgets/lesson_text.dart' show WordLook;
import 'package:talqin_tracker/talqin_tracker.dart';

void main() {
  // its files wait for the publisher's permission (assets/mushafs/maarifah/README.md)
  if (!File(imageMushafs[maarifah]!.boxes).existsSync()) {
    test('the Dar Al-Maarifah Mushaf', () {}, skip: 'its files are not here');
    return;
  }
  final index = QuranIndex(QuranData.fromJson(
      jsonDecode(File('assets/riwayat/warsh/quran.json').readAsStringSync()) as Map<String, dynamic>));
  final boxes = WordBoxes.parse(ByteData.sublistView(File(imageMushafs[maarifah]!.boxes).readAsBytesSync()), index)!;
  final shathili = imageMushafs[MushafKind.shathili]!;
  final sh = WordBoxes.parse(ByteData.sublistView(File(shathili.boxes).readAsBytesSync()), index, shathili)!;
  final q = index.q;

  group('the boxes', () {
    test('every ayah word has its box; the basmala words none, on their surah\'s page', () {
      var missing = 0;
      for (var w = 0; w < index.length; w++) {
        if (q.ayah[w] != 0 && !boxes.has(w)) missing++;
        if (q.ayah[w] == 0) {
          expect(boxes.has(w), isFalse);
          expect(boxes.pages.wordPage[w], boxes.pages.wordPage[index.firstWord(q.sura[w], 1)!]);
        }
      }
      expect(missing, 0);
      expect(boxes.pages.pageCount, 604);
    });

    test('1:1 word 1 is on page 1, its box 850-1007 x 647-756', () {
      final w = index.firstWord(1, 1)!;
      expect(boxes.pages.wordPage[w], 1);
      expect(boxes.tap(w), const Rect.fromLTRB(850, 647, 1007, 756));
      expect(boxes.ink(w), const Rect.fromLTRB(862, 667, 1003, 734));
    });

    test('72:16: «وَأَن لَّوِ», one word in the app, has both words\' boxes joined; the next word is the third', () {
      final w = index.firstWord(72, 16)!;
      expect((q.text[w].startsWith('وَأَن '), q.text[w].split(' ').length), (true, 2)); // its marks in the text's order
      expect((boxes.pages.wordPage[w], boxes.line[w]), (573, 3));
      expect(boxes.tap(w), const Rect.fromLTRB(1086, 312, 1212, 412));
      expect(boxes.tap(w + 1), const Rect.fromLTRB(887, 312, 1086, 412)); // اِ۪سْتَقَٰمُواْ
    });

    test('its pages, once chosen, are the pages everywhere; they differ from the font Mushaf\'s on 58 ayat', () {
      var differ = 0;
      for (var s = 1; s <= index.surahCount; s++) {
        for (var a = 1; a <= index.ayahCount(s); a++) {
          final w = index.firstWord(s, a)!;
          if (boxes.pages.wordPage[w] != index.fontPages.wordPage[w]) differ++;
        }
      }
      expect(differ, 58);
      final w = index.firstWord(2, 6)!;
      index.usePages(boxes.pages);
      expect(index.pageOf(w), boxes.pages.wordPage[w]);
      expect(index.pageFirst[0], 0); // page 1 starts with Al-Fatihah's basmala
      index.usePages(null);
      expect(index.pageOf(w), index.fontPages.wordPage[w]);
    });

    test('boxes made for another text are not used', () {
      final other = QuranIndex(QuranData.fromJson({
        'surahs': [[1, 'الفاتحة', 1]],
        'markers': <String, String>{},
        'pages': {'1:1': [1, 1]},
        'words': [['بِسْمِ', 1, 1]],
        'istiadha': <String>[],
      }));
      expect(WordBoxes.parse(ByteData.sublistView(File(imageMushafs[maarifah]!.boxes).readAsBytesSync()), other), isNull);
    });
  });

  group('the Shathili Mushaf (Kufan count on its pages, the app\'s words underneath)', () {
    test('every ayah word has its box, on 606 pages; the basmala words none, but the Fatiha\'s (its ayah 1 here)', () {
      var missing = 0;
      for (var w = 0; w < index.length; w++) {
        if (q.ayah[w] != 0 && !sh.has(w)) missing++;
        if (q.ayah[w] == 0) expect(sh.has(w), q.sura[w] == 1, reason: 'word $w');
      }
      expect((sh.fatihaBasmala, boxes.fatihaBasmala), (true, false));
      expect(missing, 0);
      expect((sh.pages.pageCount, sh.width, sh.height, sh.mushaf.kind), (606, 1488, 2207, MushafKind.shathili));
    });

    test('the Fatiha (its basmala Kufan 1:1, no box) on page 1, Al-Baqara from page 2, An-Nas on the last', () {
      expect(sh.pages.wordPage[index.firstWord(1, 1)!], 1); // الحمد: Kufan 1:2, Madani 1:1
      expect(sh.pages.wordPage[index.firstWord(2, 1)!], 2);
      expect(sh.pages.wordPage[index.firstWord(114, 1)!], 606);
      // a Madani ayah that the Kufan count splits (Al-Baqara 1, «الم» alone in Kufan): its words in order on its page
      final w = index.firstWord(2, 1)!;
      expect(sh.line[w], isNonZero);
    });

    test('an ayah boxed as printed (Kufan): the Fatiha\'s 6 and 7 (Madani) one ayah, «الم» one alone', () {
      final f6 = index.firstWord(1, 6)!, f7 = index.firstWord(1, 7)!;
      expect(sh.sameAyah(f6, f7, index), isTrue, reason: '«صراط الذين... الضالين»: Kufan 1:7');
      expect(boxes.sameAyah(f6, f7, index), isFalse, reason: 'Dar Al-Maarifah: the Madani count');
      expect(sh.sameAyah(0, 3, index), isTrue); // the basmala, Kufan 1:1
      expect(sh.sameAyah(3, index.firstWord(1, 1)!, index), isFalse);
      final b1 = index.firstWord(2, 1)!;
      expect(sh.sameAyah(b1, b1 + 1, index), isFalse, reason: '«الم» is Kufan 2:1 alone');
    });

    test('pages 1 and 2: each word\'s tap box holds its ink (the lines measured from the words)', () {
      for (final p in [1, 2]) {
        for (final w in sh.pageWords[p - 1]) {
          final t = sh.tap(w), i = sh.ink(w);
          expect(t.top <= i.top && t.bottom >= i.bottom, isTrue, reason: 'page $p word $w: tap $t ink $i');
        }
      }
    });

    // the text as this Mushaf counts it (as the library makes it: Library.kufan)
    QuranIndex kufan() {
      final j = jsonDecode(File('assets/mushafs/shathili/ayat.json').readAsStringSync()) as Map<String, dynamic>;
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
      expect((k.pageOf(alm), k.pageCount, k.juzOf(index.firstWord(67, 1)!)), (2, 606, 29));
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
      final kp = recountPlan(plan, 'shathili', index, k);
      expect(kp.mushaf, 'shathili');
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
      expect(shathili.colors, isFalse);
      for (var p = 3; p <= 606; p++) {
        for (final w in sh.pageWords[p - 1]) {
          expect(shathili.textArea.contains(sh.ink(w).topLeft) && shathili.textArea.contains(sh.ink(w).bottomRight - const Offset(1, 1)),
              isTrue, reason: 'page $p word $w');
        }
      }
    });
  });

  group('a page image', () {
    final marker = ValueNotifier(const Marker(null, null));
    const look = PageLook(mode: Mode.follow, verdicts: {}, said: {}, extras: [], hidden: false, basmalaHeard: false);

    Future<List<String>> pagePumped(WidgetTester tester, {PageLook look = look, bool waiting = false}) async {
      final calls = <String>[];
      await tester.pumpWidget(MaterialApp(
        theme: talqinTheme(Brightness.light),
        home: Scaffold(
          body: SingleChildScrollView(
            child: ImageMushafPage(
              index: index,
              boxes: boxes,
              page: 1,
              look: look,
              marker: marker,
              waiting: waiting,
              follows: false,
              onWord: (w) => calls.add('word $w'),
              onExtra: (x) => calls.add('extra ${x.after}'),
              onHold: (w, number) => calls.add('hold $w${number ? ' number' : ''}'),
              onTap: () => calls.add('tap'),
              image: (context, page) => const ColoredBox(color: Colors.white), // a fake page image
            ),
          ),
        ),
      ));
      return calls;
    }

    // a point of the page image (in its pixels) on the screen
    Offset at(WidgetTester tester, double x, double y) {
      final page = tester.getRect(find.byType(AspectRatio));
      final scale = page.width / boxes.width;
      return page.topLeft + Offset(x, y) * scale;
    }

    testWidgets('filling the screen (stretched, not the image\'s shape), a tap still finds its word', (tester) async {
      final calls = <String>[];
      await tester.pumpWidget(MaterialApp(
        theme: talqinTheme(Brightness.light),
        home: Center(
          child: SizedBox(
            width: 400,
            height: 900, // taller than the image's shape (1260 x 1929); the test's screen makes it 600
            child: ImageMushafPage(
              fill: true,
              index: index,
              boxes: boxes,
              page: 1,
              look: look,
              marker: marker,
              follows: false,
              onWord: (w) => calls.add('word $w'),
              onExtra: (x) => calls.add('extra'),
              onTap: () => calls.add('tap'),
              image: (context, page) => const ColoredBox(color: Colors.white),
            ),
          ),
        ),
      ));
      final page = tester.getRect(find.byType(ImageMushafPage));
      expect(page.width / page.height, isNot(closeTo(boxes.width / boxes.height, 0.01))); // stretched indeed
      Offset there(double x, double y) =>
          page.topLeft + Offset(x * page.width / boxes.width, y * page.height / boxes.height);
      await tester.tapAt(there(930, 700));
      await tester.tapAt(there(600, 700));
      final w = index.firstWord(1, 1)!;
      expect(calls, ['word $w', 'word ${w + 3}']);
    });

    testWidgets('filling a wider space (a computer\'s window): the page as it is, in the middle, taps still found',
        (tester) async {
      final calls = <String>[];
      await tester.pumpWidget(MaterialApp(
        theme: talqinTheme(Brightness.light),
        home: ImageMushafPage(
          fill: true,
          index: index,
          boxes: boxes,
          page: 1,
          look: look,
          marker: marker,
          follows: false,
          onWord: (w) => calls.add('word $w'),
          onExtra: (x) => calls.add('extra'),
          onTap: () => calls.add('tap'),
          image: (context, page) => const ColoredBox(color: Colors.white),
        ),
      ));
      // the test's screen (800 x 600) is wider than the image's shape (1260 x 1929)
      final page = tester.getRect(find.byType(AspectRatio));
      expect(page.width / page.height, closeTo(boxes.width / boxes.height, 0.01)); // not stretched
      expect(page.height, 600);
      expect(page.center.dx, closeTo(400, 0.5));
      await tester.tapAt(at(tester, 930, 700));
      await tester.tapAt(at(tester, 600, 700));
      await tester.tapAt(Offset(page.left / 2, 300)); // beside the page
      final w = index.firstWord(1, 1)!;
      expect(calls, ['word $w', 'word ${w + 3}', 'tap']);
    });

    testWidgets('a tap on a word is that word, beside the words the bars, held on an ayah\'s number its last word',
        (tester) async {
      final calls = await pagePumped(tester);
      await tester.tapAt(at(tester, 930, 700));
      await tester.tapAt(at(tester, 600, 700));
      await tester.tapAt(at(tester, 640, 300)); // the surah's title: no word there
      await tester.longPressAt(at(tester, 450, 700)); // between 1:1's last word and 1:2's first: 1:1's number
      await tester.longPressAt(at(tester, 930, 700)); // a word held (its own: shown if hidden)
      final w = index.firstWord(1, 1)!;
      expect(calls, ['word $w', 'word ${w + 3}', 'tap', 'hold ${w + 3} number', 'hold $w']);
    });

    testWidgets('the marker on the basmala, the text hidden and a mistake: drawn, nothing breaks', (tester) async {
      marker.value = const Marker(0, null); // Al-Fatihah's basmala: no box
      await pagePumped(tester, waiting: true);
      expect(tester.takeException(), isNull);
      final w = index.firstWord(1, 1)!;
      marker.value = Marker(w + 2, null);
      await pagePumped(tester,
          look: PageLook(
              mode: Mode.memorize,
              verdicts: {w: WordVerdict(w: w, v: Verdict.tashkeel, t0: 0, t1: 1)},
              said: const {},
              extras: [Extra(after: w + 1, got: 'x', t0: 0, t1: 1)],
              hidden: true,
              basmalaHeard: false));
      expect(tester.takeException(), isNull);
      final calls = await pagePumped(tester,
          look: PageLook(
              mode: Mode.memorize,
              verdicts: const {},
              said: const {},
              extras: [Extra(after: w + 1, got: 'x', t0: 0, t1: 1)],
              hidden: false,
              basmalaHeard: false));
      final second = boxes.tap(w + 1);
      await tester.tapAt(at(tester, second.left, second.center.dy)); // its "+"
      expect(calls, ['extra ${w + 1}']);
    });
  });

  testWidgets('a lesson on the page images: its whole page (the others greyed), each word as the step wants it, taps',
      (tester) async {
    final w1 = index.firstWord(112, 1)!, last = index.startWord(113, 1)! - 1; // Al-Ikhlas, on page 604
    final bytes = File(maarifahSample).readAsBytesSync();
    final calls = <String>[];
    final shot = GlobalKey();
    await tester.runAsync(() => precacheImage(MemoryImage(bytes), tester.binding.rootElement!));
    await tester.pumpWidget(MaterialApp(
      theme: talqinTheme(Brightness.light),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('ar'),
      home: Scaffold(
        body: RepaintBoundary(
          key: shot,
          child: SingleChildScrollView(
            child: LessonImages(
              index: index,
              boxes: boxes,
              first: w1,
              last: last,
              // the step's look: the second ayah hidden, a word of the third peeked at, one of the fourth judged
              look: (w) => q.ayah[w] == 2
                  ? WordLook.hidden
                  : w == index.firstWord(112, 3)!
                      ? WordLook.peeked
                      : w == last
                          ? WordLook.tashkeel
                          : WordLook.plain,
              marker: w1 + 1,
              onPeek: (w) => calls.add('peek $w'),
              onWord: (w) => calls.add('word $w'),
              onTapPage: () => calls.add('page'),
              image: (context, page) => Image.memory(bytes, fit: BoxFit.fill),
            ),
          ),
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    // the whole page, its frame too (its own number on it: nothing under it)
    final page = tester.getRect(find.byType(LessonImages));
    final scale = page.width / boxes.width;
    expect(page.height, closeTo(boxes.height * scale, 1), reason: 'the whole page');
    expect(find.byType(PageEnd), findsNothing);
    Offset at(int w) => page.topLeft + boxes.tap(w).center * scale;
    await tester.tapAt(at(w1)); // shown: its verdict
    await tester.tapAt(at(index.firstWord(112, 2)!)); // hidden, tapped: as a tap on the page (never seen by a tap)
    await tester.longPressAt(at(index.firstWord(112, 2)!)); // hidden, held: a peek
    await tester.tapAt(at(index.firstWord(113, 1)!)); // another surah's word: as a tap on the page
    expect(calls, ['word $w1', 'page', 'peek ${index.firstWord(112, 2)!}', 'page']);
    final dir = Platform.environment['TALQIN_SHOTS'];
    if (dir != null) {
      await tester.runAsync(() async {
        final ro = shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await ro.toImage(pixelRatio: 1.5);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$dir/lesson_images.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
    }
  });

  testWidgets('a lesson on two pages, the phone on its side: side by side, the first on the right in both languages',
      (tester) async {
    final w1 = index.firstWord(2, 5)!, last = index.firstWord(2, 17)! - 1; // pages 2 and 3
    final pages = {for (var w = w1; w <= last; w++) boxes.pages.wordPage[w]};
    expect(pages.length, 2);
    for (final (lang, frame) in [('ar', true), ('en', true), ('ar', false)]) {
      await tester.pumpWidget(MaterialApp(
        theme: talqinTheme(Brightness.light),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale(lang),
        home: Scaffold(
          body: SingleChildScrollView(
            child: LessonImages(
              index: index,
              boxes: boxes,
              first: w1,
              last: last,
              look: (w) => WordLook.plain,
              paper: PaperLook(frame: frame),
              two: true,
              image: (context, page) => const ColoredBox(color: Colors.white),
            ),
          ),
        ),
      ));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      final whole = tester.getRect(find.byType(LessonImages));
      // the text alone: a line between the two
      expect(tester.widget<PagePair>(find.byType(PagePair)).line, !frame);
      if (!frame) continue;
      final strips = find.descendant(of: find.byType(LessonImages), matching: find.byType(GestureDetector));
      expect(strips, findsNWidgets(2));
      final first = tester.getRect(strips.at(0)), second = tester.getRect(strips.at(1));
      expect(first.top, second.top, reason: 'side by side');
      expect(first.left, greaterThan(second.right), reason: 'the first on the right ($lang)');
      expect(first.width, lessThan(whole.width / 2), reason: 'each half as wide');
    }
  });

  testWidgets('a lesson\'s pages one at a time (a swipe): turned to a step\'s first word as it begins, to the marker, '
      'not while the reader looks elsewhere; two at a time on its side', (tester) async {
    final w1 = index.firstWord(2, 5)!, last = index.firstWord(2, 25)! - 1; // three pages
    final pageOf = boxes.pages.wordPage;
    final pages = ({for (var w = w1; w <= last; w++) pageOf[w]}.toList()..sort());
    expect(pages.length, 3);
    // a word on the second page (its first), one on the third
    final onPage3 = [for (var w = w1; w <= last; w++) if (pageOf[w] == pages[1]) w].first;
    final onPage4 = [for (var w = w1; w <= last; w++) if (pageOf[w] == pages[2]) w][5];
    Future<void> show({(int, Object)? focus, int? marker, bool two = false}) => tester.pumpWidget(MaterialApp(
          theme: talqinTheme(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('ar'),
          home: Scaffold(
            body: LessonPages(
              bottom: 40,
              lesson: LessonImages(
                index: index,
                boxes: boxes,
                first: w1,
                last: last,
                look: (w) => WordLook.plain,
                marker: marker,
                focus: focus,
                two: two,
                image: (context, page) => const ColoredBox(color: Colors.white),
              ),
            ),
          ),
        ));
    PageController turn() => tester.widget<PageView>(find.byType(PageView)).controller!;
    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await show(focus: (w1, 0));
    await settle();
    expect(tester.takeException(), isNull);
    expect(turn().page!.round(), 0);
    expect(find.descendant(of: find.byType(PageView), matching: find.byType(LessonImages)), findsOneWidget,
        reason: 'one page at a time');
    // a step begun on page 4: turned there; the next step on page 3: back
    await show(focus: (onPage4, 1));
    await settle();
    expect(turn().page!.round(), 2);
    await show(focus: (onPage3, 2));
    await settle();
    expect(turn().page!.round(), 1);
    // the reciter's word on page 4: turned with it
    await show(focus: (onPage3, 2), marker: onPage4);
    await settle();
    expect(turn().page!.round(), 2);
    // the reader turns back by hand: the marker moving on page 4 leaves them there a while
    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1500); // to the right in a Mushaf: back
    await settle();
    await settle();
    expect(turn().page!.round(), 1);
    await show(focus: (onPage3, 2), marker: onPage4 + 1);
    await settle();
    expect(turn().page!.round(), 1, reason: 'turned by hand a moment ago: not taken away');
    // a new step still turns to its page
    await show(focus: (onPage4, 3), marker: onPage4 + 1);
    await settle();
    expect(turn().page!.round(), 2);
    // on its side: two pages a swipe
    await show(focus: (onPage4, 3), two: true);
    await settle();
    expect(tester.takeException(), isNull);
    expect(turn().page!.round(), 1, reason: 'pages 2-3, then 4');
    expect(find.descendant(of: find.byType(PageView), matching: find.byType(LessonImages)), findsOneWidget);
  });

  testWidgets('two pages side by side, and a page with none beside it as wide as the screen', (tester) async {
    final w1 = index.firstWord(2, 5)!, last = index.firstWord(2, 25)! - 1; // pages 2, 3 and 4
    final pages = {for (var w = w1; w <= last; w++) boxes.pages.wordPage[w]};
    expect(pages.length, 3);
    await tester.pumpWidget(MaterialApp(
      theme: talqinTheme(Brightness.light),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('ar'),
      home: Scaffold(
        body: SingleChildScrollView(
          child: LessonImages(
            index: index,
            boxes: boxes,
            first: w1,
            last: last,
            look: (w) => WordLook.plain,
            two: true,
            image: (context, page) => const ColoredBox(color: Colors.white),
          ),
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    final whole = tester.getRect(find.byType(LessonImages));
    final strips = find.descendant(of: find.byType(LessonImages), matching: find.byType(GestureDetector));
    expect(strips, findsNWidgets(3));
    final a = tester.getRect(strips.at(0)), b = tester.getRect(strips.at(1)), lone = tester.getRect(strips.at(2));
    expect((a.top, a.width < whole.width / 2), (b.top, true), reason: 'the first two side by side');
    expect(lone.top, greaterThan(a.bottom));
    expect(lone.width, greaterThan(whole.width * 0.9), reason: 'no second page: as wide as the screen');
  });

  int? tapped;
  testWidgets('a lesson of one page: as wide as the screen beside two pages chosen; with room, as tall as it',
      (tester) async {
    final w1 = index.firstWord(2, 6)!, last = index.firstWord(2, 8)! - 1; // page 2 alone
    expect({for (var w = w1; w <= last; w++) boxes.pages.wordPage[w]}.length, 1);
    Future<Rect> strip({double? fill}) async {
      await tester.pumpWidget(MaterialApp(
        theme: talqinTheme(Brightness.light),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('ar'),
        home: Scaffold(
          body: SingleChildScrollView(
            child: LessonImages(
              index: index,
              boxes: boxes,
              first: w1,
              last: last,
              look: (w) => WordLook.plain,
              two: fill == null,
              fill: fill,
              image: (context, page) => const ColoredBox(color: Colors.white),
            ),
          ),
        ),
      ));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      return tester.getRect(find.descendant(of: find.byType(LessonImages), matching: find.byType(GestureDetector)));
    }

    final width = tester.view.physicalSize.width / tester.view.devicePixelRatio;
    expect((await strip()).width, greaterThan(width * 0.9), reason: 'one page: the whole width');
    final natural = (await strip(fill: 100)).height;
    final tall = await strip(fill: natural + 300);
    expect(tall.height, closeTo(natural + 300, 1), reason: 'stretched to the room');
    final page = boxes.pages.wordPage[w1];
    final w = last; // low on the page: the stretch shows most there
    await tester.pumpWidget(MaterialApp(
      theme: talqinTheme(Brightness.light),
      home: Scaffold(
        body: SingleChildScrollView(
          child: Builder(builder: (context) {
            return LessonImages(
              index: index,
              boxes: boxes,
              first: w1,
              last: last,
              look: (x) => WordLook.heard,
              fill: natural + 300,
              onWord: (x) => tapped = x,
              image: (context, page) => const ColoredBox(color: Colors.white),
            );
          }),
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    final r = boxes.tap(w), crop = pageShown(boxes, page, frame: false);
    final scale = tall.width / crop.width, sy = tall.height / (crop.height * scale);
    await tester.tapAt(tall.topLeft + Offset((r.center.dx - crop.left) * scale, (r.center.dy - crop.top) * scale * sy));
    expect(tapped, w, reason: 'a tap on the stretched page finds its word');
  });
}
