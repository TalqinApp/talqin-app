// The Warsh 6236 Mushaf's 604 pages inside the app (assets/mushafs/warsh6236/pages): every page shown whole, nothing of
// its ink cut, with the page's margins (هوامش الصفحة) and without; and every page with its page, juz and hizb: under
// it, or in the frame's cartouches (pages 3 on, with the margins), on the Quran page and in a lesson.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/mushafs.dart';
import 'package:talqin/data/settings.dart' show Mode;
import 'package:talqin/l10n/app_localizations.dart';
import 'package:talqin/ui/mushaf/image_page.dart';
import 'package:talqin/ui/mushaf/mushaf_page.dart';
import 'package:talqin/ui/mushaf/paper.dart' show PaperLook, pageShown;
import 'package:talqin/ui/mushaf/strip.dart' show mashriqiDrawnWrong;
import 'package:talqin/ui/theme.dart';
import 'package:talqin/ui/widgets/lesson_text.dart' show WordLook;
import 'package:talqin_tracker/talqin_tracker.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final index = QuranIndex(QuranData.fromJson(
      jsonDecode(File('assets/riwayat/warsh/quran.json').readAsStringSync()) as Map<String, dynamic>));
  final m = imageMushafs[MushafKind.warsh6236]!;
  final boxes = WordBoxes.parse(ByteData.sublistView(File(m.boxes).readAsBytesSync()), index, m)!;

  test('all of every page shown: its ink inside what is drawn, margins or not (pages 1 and 2: inside their frame)',
      () async {
    final cut = <String>[];
    for (var p = 1; p <= m.pages; p++) {
      final bytes = File(m.asset(p)).readAsBytesSync();
      final codec = await ui.instantiateImageCodec(bytes);
      final image = (await codec.getNextFrame()).image;
      final px = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
      final w = image.width, h = image.height;
      expect((w, h), (boxes.width, boxes.height), reason: 'page $p');
      // the ink: any pixel darker than the paper
      var l = w, r = -1, t = h, b = -1;
      for (var y = 0; y < h; y++) {
        for (var x = 0; x < w; x++) {
          if (px.getUint8((y * w + x) * 4) < 200) {
            if (x < l) l = x;
            if (x > r) r = x;
            if (y < t) t = y;
            if (y > b) b = y;
          }
        }
      }
      final ink = Rect.fromLTRB(l.toDouble(), t.toDouble(), r + 1.0, b + 1.0);
      for (final frame in [true, false]) {
        final shown = pageShown(boxes, p, frame: frame);
        // pages 1 and 2 without margins: from their surah's title in (their ornament round it left out), so their words
        final must = p <= 2 && !frame
            ? boxes.pageWords[p - 1].map(boxes.ink).reduce((a, x) => a.expandToInclude(x))
            : ink;
        if (shown.intersect(must) != must) cut.add('page $p, margins $frame: $shown, ink $must');
      }
      image.dispose();
    }
    expect(cut, isEmpty);
  }, timeout: const Timeout(Duration(minutes: 20)));

  test('the words the Mashriqi font draws wrong: 68:1\'s first, 55:38\'s last (the same as 55:55\'s and 55:73\'s)', () {
    final wrong = mashriqiDrawnWrong(index);
    final q = index.q;
    expect(wrong, [q.text[index.firstWord(68, 1)!], q.text[index.firstWord(55, 39)! - 1]]);
    expect(q.text[index.firstWord(55, 56)! - 1], wrong[1]);
    expect(q.text[index.firstWord(55, 74)! - 1], wrong[1]);
  });

  const look = PageLook(mode: Mode.follow, verdicts: {}, said: {}, extras: [], hidden: false, basmalaHeard: false);
  final marker = ValueNotifier(const Marker(null, null));
  Widget app(Widget child) => MaterialApp(
        theme: talqinTheme(Brightness.light),
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      );

  // the frame's cartouches: the hizb, the juz, the page
  final t = lookupAppLocalizations(const Locale('ar'));
  List<String> cartouches(int p) {
    final first = boxes.pages.pageFirst[p - 1];
    return [t.hizbN(index.hizbOf(first)), t.juzN(index.juzOf(first)), '$p'];
  }

  String? missingIn(int p) {
    for (final text in cartouches(p)) {
      if (find.text(text).evaluate().length != 1) return text;
    }
    return null;
  }

  testWidgets('every page with its page and juz on the Quran page, margins or not', (tester) async {
    tester.view.physicalSize = const Size(1080, 2200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final missing = <String>[];
    for (var p = 1; p <= m.pages; p++) {
      for (final frame in [true, false]) {
        await tester.pumpWidget(app(ImageMushafPage(
          index: index,
          boxes: boxes,
          page: p,
          look: look,
          marker: marker,
          follows: false,
          onWord: (_) {},
          onExtra: (_) {},
          fill: true,
          paper: PaperLook(frame: frame),
          pageLabel: 'label $p',
          image: (context, page) => const ColoredBox(color: Colors.white),
        )));
        final label = find.text('label $p');
        if (frame && m.labelled(p)) {
          // in the frame's cartouches, none under it
          final gone = missingIn(p);
          if (gone != null || label.evaluate().isNotEmpty) missing.add('page $p: cartouche $gone');
        } else if (label.evaluate().isEmpty) {
          missing.add('page $p, margins $frame');
        } else {
          // on the screen, under the page's text, nothing over it
          final at = tester.getRect(label);
          final screen = Offset.zero & tester.view.physicalSize / tester.view.devicePixelRatio;
          if (screen.intersect(at) != at) missing.add('page $p, margins $frame: off the screen ($at)');
        }
      }
    }
    expect(missing, isEmpty);
  });

  testWidgets('every page with its page and juz in a lesson, margins or not', (tester) async {
    tester.view.physicalSize = const Size(1080, 2200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final missing = <String>[];
    for (var p = 1; p <= m.pages; p++) {
      final words = boxes.pageWords[p - 1];
      for (final frame in [true, false]) {
        for (final fill in [null, 600.0]) {
          await tester.pumpWidget(app(SingleChildScrollView(
            child: LessonImages(
              index: index,
              boxes: boxes,
              first: words.first,
              last: words.last,
              look: (_) => WordLook.plain,
              paper: PaperLook(frame: frame),
              fill: fill,
              image: (context, page) => const ColoredBox(color: Colors.white),
            ),
          )));
          if (frame && m.labelled(p)) {
            final gone = missingIn(p);
            if (gone != null || find.byType(PagePill).evaluate().isNotEmpty) missing.add('page $p, fill $fill: $gone');
          } else if (find.byType(PagePill).evaluate().length != 1) {
            missing.add('page $p, margins $frame, fill $fill');
          }
        }
      }
    }
    expect(missing, isEmpty);
  });
}
