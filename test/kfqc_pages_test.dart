// The King Fahd Complex's Warsh Mushaf (downloaded pages, assets/mushafs/kfqc/boxes.bin): every ayah word has its box
// on its page, in the page's order; what is shown of each page holds every word's ink; every page has its page and juz
// under it. With KFQC_PAGES (the pages' folder, tool/make_kfqc_mushaf.py) and KFQC_SHOTS (a folder): a page drawn
// light and dark, a word marked and one a mistake, to look at.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/mushafs.dart';
import 'package:talqin/data/settings.dart' show Mode;
import 'package:talqin/l10n/app_localizations.dart';
import 'package:talqin/ui/mushaf/image_page.dart';
import 'package:talqin/ui/mushaf/mushaf_page.dart';
import 'package:talqin/ui/mushaf/paper.dart' show PaperLook, pageShown;
import 'package:talqin/ui/theme.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final index = QuranIndex(QuranData.fromJson(
      jsonDecode(File('assets/riwayat/warsh/quran.json').readAsStringSync()) as Map<String, dynamic>));
  final m = imageMushafs[MushafKind.kfqc]!;
  final boxes = WordBoxes.parse(ByteData.sublistView(File(m.boxes).readAsBytesSync()), index, m)!;

  test('every ayah word has its box, in order, on its page', () {
    final q = index.q;
    final missing = <int>[];
    for (var w = 0; w < index.length; w++) {
      if (q.ayah[w] > 0 && !boxes.has(w)) missing.add(w);
    }
    expect(missing, isEmpty);
    for (var p = 1; p <= m.pages; p++) {
      final words = boxes.pageWords[p - 1];
      expect(words, isNotEmpty, reason: 'page $p');
      // one after the other, but a surah's basmala (no boxes)
      final all = [for (var w = words.first; w <= words.last; w++) if (q.ayah[w] > 0) w];
      expect(words, all, reason: 'page $p');
    }
  });

  test('what is shown of each page holds its words\' ink, margins or not', () {
    final cut = <String>[];
    for (var p = 1; p <= m.pages; p++) {
      for (final frame in [true, false]) {
        final shown = pageShown(boxes, p, frame: frame);
        for (final w in boxes.pageWords[p - 1]) {
          final ink = boxes.ink(w);
          if (shown.intersect(ink) != ink) cut.add('page $p word $w: $ink outside $shown');
        }
      }
    }
    expect(cut, isEmpty);
  });

  const look = PageLook(mode: Mode.follow, verdicts: {}, said: {}, extras: [], hidden: false, basmalaHeard: false);
  final marker = ValueNotifier(const Marker(null, null));
  Widget app(Widget child, {Brightness theme = Brightness.light}) => MaterialApp(
        theme: talqinTheme(theme),
        themeAnimationDuration: Duration.zero,
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      );

  testWidgets('every page with its page and juz under it', (tester) async {
    tester.view.physicalSize = const Size(1080, 2200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final missing = <String>[];
    for (var p = 1; p <= m.pages; p++) {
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
        paper: const PaperLook(),
        pageLabel: 'label $p',
        image: (context, page) => const ColoredBox(color: Colors.white),
      )));
      if (find.text('label $p').evaluate().isEmpty) missing.add('page $p');
    }
    expect(missing, isEmpty);
  });

  final pages = Platform.environment['KFQC_PAGES'], shots = Platform.environment['KFQC_SHOTS'];
  testWidgets('a page light and dark, to look at', (tester) async {
    tester.view.physicalSize = const Size(720, 1400);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    const p = 50;
    final words = boxes.pageWords[p - 1];
    final file = File('$pages/page${p.toString().padLeft(3, '0')}.webp');
    final mark = ValueNotifier(Marker(words[12], null));
    final wrong = PageLook(
        mode: Mode.follow,
        verdicts: {words[30]: WordVerdict(w: words[30], v: Verdict.letter, t0: 0, t1: 0)},
        said: const {}, extras: const [], hidden: false, basmalaHeard: false);
    for (final theme in [Brightness.light, Brightness.dark]) {
      final key = GlobalKey();
      await tester.runAsync(() async {
        await tester.pumpWidget(app(
            RepaintBoundary(
              key: key,
              child: ImageMushafPage(
                index: index,
                boxes: boxes,
                page: p,
                look: wrong,
                marker: mark,
                follows: false,
                onWord: (_) {},
                onExtra: (_) {},
                fill: true,
                paper: const PaperLook(),
                pageLabel: 'label $p',
                image: (context, page) => Image.file(file, fit: BoxFit.fill),
              ),
            ),
            theme: theme));
        await precacheImage(FileImage(file), tester.element(find.byKey(key)));
      });
      await tester.pump();
      await tester.runAsync(() async {
        final shot = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 1);
        final png = (await shot.toByteData(format: ui.ImageByteFormat.png))!;
        File('$shots/kfqc_${theme.name}.png').writeAsBytesSync(png.buffer.asUint8List());
      });
    }
  }, skip: pages == null || shots == null);
}
