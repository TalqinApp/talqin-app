// A computer's window (ui/frame.dart, ui/desk_keys.dart): the Quran's page images two side by side, whole, turned by the
// arrows, the wheel and the side arrows; the other screens at their reading width; Esc goes back; made smaller, one
// page. TALQIN_SHOTS=<folder> keeps the pictures.
//   TALQIN_TEST_DATA=assets/riwayat/warsh flutter test test/big_window_test.dart
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/app.dart';
import 'package:talqin/data/api.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/mushafs.dart';
import 'package:talqin/data/settings.dart';
import 'package:talqin/l10n/app_localizations.dart';
import 'package:talqin/recite/ear.dart';
import 'package:talqin/recite/recitation.dart';
import 'package:talqin/services.dart';
import 'package:talqin/ui/frame.dart';
import 'package:talqin/ui/mushaf/image_page.dart';
import 'package:talqin/ui/screens/home_screen.dart';
import 'package:talqin/ui/screens/quran_screen.dart';

final data = Platform.environment['TALQIN_TEST_DATA'];
final shots = Platform.environment['TALQIN_SHOTS'];

void main() {
  testWidgets('the Quran in a big window', skip: data == null, (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    final flutter = Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter';
    await tester.runAsync(() async {
      for (final (family, file) in [
        ('Almarai', 'assets/fonts/Almarai-Regular.ttf'),
        ('UthmanicWarsh', 'assets/fonts/uthmanic_warsh.ttf'),
        ('UthmanicWarshMaghribi', 'assets/fonts/uthmanic_warsh_maghribi.ttf'),
        ('UthmanicHafs', 'assets/fonts/uthmanic_hafs.ttf'),
        ('MaterialIcons', '$flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf'),
      ]) {
        await (FontLoader(family)..addFont(File(file).readAsBytes().then((b) => ByteData.sublistView(b)))).load();
      }
    });
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    tester.view.physicalSize = const Size(1536, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final dir = Directory.systemTemp.createTempSync('talqin_big');
    addTearDown(() => dir.deleteSync(recursive: true));
    // the app's folder; the Mushaf's pages there already (the one inside the app, under every number)
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path);
    final mushaf = imageMushafs[MushafKind.warsh6236]!;
    final folder = Directory('${dir.path}/mushafs/${mushaf.dir}')..createSync(recursive: true);
    for (var p = 1; p <= 12; p++) {
      File(mushaf.sample).copySync('${folder.path}/page${'$p'.padLeft(3, '0')}.webp');
    }
    late Services s;
    await tester.runAsync(() async {
      for (final f in ['info.json', 'quran.json', 'sounds.json']) {
        if (File('$data/$f').existsSync()) File('$data/$f').copySync('${dir.path}/$f');
      }
      final settings = await Settings.load();
      settings.setupDone = settings.guestOk = true;
      settings.mushaf = MushafKind.warsh6236.name;
      final library = Library(Api('http://localhost:9'), 'warsh', dir: dir);
      final ear = Ear();
      s = Services(settings, library, ear, Recitation(settings, library, ear),
          dataDir: Directory('${dir.path}/data'), sync: false);
      await library.open();
    });
    final shot = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key: shot, child: TalqinApp(services: s, loader: false)));
    Future<void> settle([String? name]) async {
      for (var i = 0; i < 12; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump(const Duration(milliseconds: 100));
      }
      if (shots == null || name == null) return;
      await tester.runAsync(() async {
        final image = await (shot.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        (File('$shots/$name.png')..createSync(recursive: true)).writeAsBytesSync(png!.buffer.asUint8List());
      });
    }

    await settle('big_home');
    expect(tester.getSize(find.byType(HomeScreen)).width, maxAppWidth);
    final index = s.library.index!;
    await tester.runAsync(() => s.mushafs.loadBoxes(MushafKind.warsh6236)); // where the words are on the images
    await settle();
    expect(s.mushafs.boxes, isNotNull);
    router.go(quranAddress(word: index.startWord(2, 6)));
    await settle('big_quran');
    expect(tester.getSize(find.byType(QuranScreen)).width, 1536);
    // the pages on the screen, from the right, each whole
    List<int> pages() {
      final all = [
        for (final e in find.byType(ImageMushafPage).evaluate())
          ((e.widget as ImageMushafPage).page, tester.getRect(find.byWidget(e.widget))),
      ].where((p) => p.$2.left >= 0 && p.$2.right <= tester.view.physicalSize.width).toList()
        ..sort((a, b) => b.$2.left.compareTo(a.$2.left));
      for (final (_, r) in all) {
        expect(r.top, greaterThanOrEqualTo(0));
        expect(r.bottom, lessThanOrEqualTo(tester.view.physicalSize.height));
      }
      return [for (final p in all) p.$1];
    }

    final at = pages();
    expect(at, hasLength(2));
    expect((at[0].isOdd, at[1] - at[0]), (true, 1)); // the odd page on the right
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await settle();
    expect(pages(), [at[0] + 2, at[1] + 2]);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await settle();
    expect(pages(), at);
    // the wheel: one notch, one turn
    await tester.sendEventToBinding(
        const PointerScrollEvent(position: Offset(768, 400), scrollDelta: Offset(0, 100)));
    await settle();
    expect(pages(), [at[0] + 2, at[1] + 2]);
    await tester.tap(find.byTooltip(lookupAppLocalizations(const Locale('ar')).pageBefore));
    await settle();
    expect(pages(), at);
    // space: a reciter playing is paused and goes on (no microphone); none playing, the reader's own recitation
    s.player.playing = true;
    for (final paused in [true, false]) {
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await settle();
      expect((s.player.paused, s.player.playing, s.recitation.started), (paused, true, false));
    }
    s.player.playing = false;
    // H hides the text
    await tester.sendKeyEvent(LogicalKeyboardKey.keyH);
    await settle('big_hidden');
    expect(s.settings.hideText, isTrue);
    s.settings.hideText = false;
    await settle();

    // the text alone (no border): its words larger than with the border, the pages still whole
    final boxes = s.mushafs.boxes!;
    double words() => [
          for (final e in find.byType(CustomPaint).evaluate())
            if ((e.widget as CustomPaint).foregroundPainter != null && e.size!.height > 400) e.size!.width,
        ].reduce(max) / boxes.width; // how large a pixel of the page image is drawn
    final framed = words();
    bool line() => tester.widgetList<PagePair>(find.byType(PagePair)).first.line;
    expect(line(), isFalse);
    s.settings.pageFrame = false;
    await settle('big_text_alone');
    expect(line(), isTrue); // a line between the two
    expect(pages(), at);
    expect(words(), greaterThan(framed * 1.05));
    router.go(quranAddress(word: 0));
    await settle('big_text_alone_opening');
    expect(words(), greaterThan(framed)); // pages 1 and 2 whole, their ornament too (no frame's room round them)
    s.settings.pageFrame = true;
    router.go(quranAddress(word: index.startWord(2, 6)));
    await settle();
    expect(pages(), at);

    // full screen (F11): the page alone, the two pages as wide as the screen, scrolled down; the wheel going on at the
    // end turns them, and back to the end of the ones before
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('talqin/window'), (_) async => null);
    List<(int, Rect)> shown() => [
          for (final e in find.byType(ImageMushafPage).evaluate())
            ((e.widget as ImageMushafPage).page, tester.getRect(find.byWidget(e.widget))),
        ].where((p) => p.$2.center.dx > 0 && p.$2.center.dx < tester.view.physicalSize.width).toList()
          ..sort((a, b) => b.$2.left.compareTo(a.$2.left));
    Future<void> wheel(double by) async {
      await tester.sendEventToBinding(PointerScrollEvent(position: const Offset(768, 400), scrollDelta: Offset(0, by)));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 550)));
      await settle();
    }

    final dock = find.byKey(const ValueKey('dock'));
    expect(dock, findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.f11);
    await settle('full_two');
    expect(dock, findsNothing);
    var now = shown();
    expect([for (final p in now) p.$1], at);
    expect((now[0].$2.right, now[1].$2.left), (1536.0, 0.0)); // from side to side
    expect(now[0].$2.top, 0);
    expect(now[0].$2.bottom, greaterThan(1000)); // longer than the screen
    await wheel(300);
    expect(shown()[0].$2.top, -300);
    await wheel(3000); // to the end: not turned yet
    expect([for (final p in shown()) p.$1], at);
    expect(shown()[0].$2.bottom, lessThanOrEqualTo(800));
    await wheel(100);
    now = shown();
    expect([for (final p in now) p.$1], [at[0] + 2, at[1] + 2]);
    expect(now[0].$2.top, 0);
    await wheel(-100);
    now = shown();
    expect([for (final p in now) p.$1], at);
    expect(now[0].$2.bottom, lessThanOrEqualTo(800)); // at its end
    // the keys: the arrows up and down scroll, left and right turn
    await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
    await settle();
    expect(shown()[0].$2.bottom, greaterThan(800));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await settle();
    expect([for (final p in shown()) p.$1], [at[0] + 2, at[1] + 2]);
    expect(shown()[0].$2.top, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await settle();
    // the mouse near a side: its arrow
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(30, 400));
    await settle('full_arrow');
    await tester.tapAt(const Offset(36, 400), kind: PointerDeviceKind.mouse);
    await settle();
    expect(shown()[0].$1, at[0] + 2);
    expect(dock, findsNothing); // the tap was the arrow's alone
    await mouse.moveTo(const Offset(768, 300));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await settle();
    // one page: larger than whole, scrolled down; scrolled in one list: the same widths
    s.settings.landscapeTwo = false;
    await settle('full_one');
    expect(shown(), hasLength(1));
    expect(shown()[0].$2.width, closeTo(fullPageWidth(const Size(1536, 800)), 3));
    s.settings.swipePages = false;
    await settle('full_one_list');
    expect(shown()[0].$2.width, closeTo(fullPageWidth(const Size(1536, 800)), 3));
    s.settings.landscapeTwo = true;
    await settle('full_two_list');
    expect(shown()[0].$2.right, 1536);
    s.settings.swipePages = true;
    s.settings.mushaf = MushafKind.font.name;
    await settle('full_text');
    s.settings.mushaf = MushafKind.warsh6236.name;
    await settle();
    // a tap shows the bars, the pages still as wide; Esc: the window as it was, the pages whole
    await tester.tapAt(Offset(768, shown()[0].$2.top + 4));
    await settle('full_bars');
    expect(dock, findsOneWidget);
    expect(shown()[0].$2.right, 1536);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle();
    expect(pages(), at);
    await mouse.removePointer();

    // the reading mode: one page
    await tester.tap(find.byIcon(Icons.menu_book_rounded).first);
    await settle('big_reading_mode');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape); // the sheet alone closes
    await settle();
    expect(find.byType(QuranScreen), findsOneWidget);
    s.settings.landscapeTwo = false;
    await settle('big_one');
    expect(pages(), hasLength(1));
    s.settings.landscapeTwo = true;
    // the text, at its reading width
    s.settings.mushaf = MushafKind.font.name;
    await settle('big_text');
    expect(tester.getSize(find.byType(QuranScreen)).width, maxAppWidth);
    s.settings.mushaf = MushafKind.warsh6236.name;
    // choosing the Mushaf: the page image's sight as tall as its width asks, ayahs in it, and scrolled to the rest
    router.push('/settings/mushaf');
    await settle('big_mushaf');
    final sight = find.ancestor(
        of: find.byWidgetPredicate((w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName == mushaf.sample),
        matching: find.byType(SingleChildScrollView));
    final size = tester.getSize(sight);
    expect(size.height, greaterThan(size.width * 0.6)); // its first surah ends at 0.59 of the width
    final inside = tester.state<ScrollableState>(find.descendant(of: sight, matching: find.byType(Scrollable)));
    expect(inside.position.maxScrollExtent, greaterThan(200));
    router.pop();
    await settle();
    // a small window: one page, the whole width
    tester.view.physicalSize = const Size(600, 800);
    await settle('small_window');
    expect(pages(), hasLength(1));
    tester.view.physicalSize = const Size(1536, 800);
    await settle();
    expect(pages(), hasLength(2));
    // Esc: back to the dashboard, and no further
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle();
    expect(find.byType(QuranScreen), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle();
    expect(find.byType(HomeScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    debugDefaultTargetPlatformOverride = null;
  });
}
