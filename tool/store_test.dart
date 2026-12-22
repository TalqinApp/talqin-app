// The Play store's pictures: phone screenshots (1080×1920, 9:16 as the store wants) of the real screens in Arabic and
// English, with a signed-in reader's progress (made up for the pictures), and the feature graphic (1024×500).
//
// Run:  TALQIN_TEST_DATA=assets/riwayat/warsh TALQIN_SHATHILI_PAGES=<pages 560-566 of the Shathili Mushaf>
//       flutter test tool/store_test.dart                                           (writes store/screenshots/<lang>/
//       and store/feature_graphic.png; the 512 px icon: magick assets/brand/icon_1024.png -resize 512x512 store/icon_512.png)
// ignore_for_file: invalid_use_of_visible_for_testing_member, invalid_use_of_protected_member (a test, under tool/)
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/app.dart';
import 'package:talqin/data/activity.dart';
import 'package:talqin/data/api.dart';
import 'package:talqin/data/challenges.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/mushafs.dart';
import 'package:talqin/data/plans.dart';
import 'package:talqin/data/settings.dart';
import 'package:talqin/data/wird.dart';
import 'package:talqin/recite/ear.dart';
import 'package:talqin/recite/recitation.dart';
import 'package:talqin/services.dart';
import 'package:talqin/ui/theme.dart';
import 'package:talqin/ui/widgets/common.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

final data = Platform.environment['TALQIN_TEST_DATA'];

Future<void> _font(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    loader.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
  }
  await loader.load();
}

/// A reader's last weeks: Al-Baqarah a few ayahs a day and some short surahs, two days missed.
String _weeks(QuranIndex index) {
  final r = Random(11), q = index.q, now = DateTime.now();
  final lines = <String>[];
  var at = index.firstWord(2, 1)!;
  for (var i = 34; i >= 0; i--) {
    if (i == 12 || i == 25) continue;
    final day = DateTime(now.year, now.month, now.day - i, 7 + r.nextInt(12));
    var end = at, n = 4 + r.nextInt(8);
    while (n > 0 && end < index.length) {
      final (s, a) = (q.sura[end], q.ayah[end]);
      while (end < index.length && q.sura[end] == s && q.ayah[end] == a) {
        end++;
      }
      n--;
    }
    final words = [for (var w = at; w < end; w++) w];
    lines.add(jsonEncode(Session.of(day, 'follow', 'warsh', words.length * 1.3 + 120, words).toJson()));
    at = end;
  }
  return '${lines.join('\n')}\n';
}

void main() {
  testWidgets('store pictures', (tester) async {
    final flutter = Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter';
    await tester.runAsync(() async {
      await _font('Almarai', ['assets/fonts/Almarai-Regular.ttf', 'assets/fonts/Almarai-Bold.ttf']);
      await _font('UthmanicWarsh', ['assets/fonts/uthmanic_warsh.ttf']);
      await _font('UthmanicWarshMaghribi', ['assets/fonts/uthmanic_warsh_maghribi.ttf']);
      await _font('UthmanicHafs', ['assets/fonts/uthmanic_hafs.ttf']);
      await _font('MaterialIcons', ['$flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
    });
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    addTearDown(tester.view.reset);
    final shot = GlobalKey();
    Future<void> save(String path) async {
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.runAsync(() async {
        final ro = shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await ro.toImage(pixelRatio: tester.view.devicePixelRatio);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File(path)
          ..parent.createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
      });
    }

    // images read and drawn (the Mushaf's pages)
    Future<void> settle() async {
      for (var i = 0; i < 12; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    // the feature graphic: 1024×500
    tester.view.physicalSize = const Size(1024, 500);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(RepaintBoundary(key: shot, child: const Directionality(textDirection: TextDirection.rtl, child: _Feature())));
    await save('store/feature_graphic.png');

    // the screens: 360×640 at 3x
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3;
    MoreBelow.debugOff = true; // no "more below" arrow over the pictures
    tester.view.padding = const FakeViewPadding(top: 72, bottom: 48);
    final dir = Directory.systemTemp.createTempSync('talqin_store');
    // the Shathili Mushaf's pages of Al-Mulk, where the app keeps them (from its files' copy on Hugging Face:
    // TALQIN_SHATHILI_PAGES, a folder of pageNNN.webp)
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path);
    final shathiliPages = Platform.environment['TALQIN_SHATHILI_PAGES'];
    if (shathiliPages != null) {
      final to = Directory('${dir.path}/mushafs/${imageMushafs[MushafKind.shathili]!.dir}')..createSync(recursive: true);
      for (final f in Directory(shathiliPages).listSync().whereType<File>().where((f) => f.path.endsWith('.webp'))) {
        f.copySync('${to.path}/${f.uri.pathSegments.last}');
      }
    }
    for (final f in ['info.json', 'quran.json', 'sounds.json']) {
      File('$data/$f').copySync('${dir.path}/$f');
    }
    late Services s;
    await tester.runAsync(() async {
      final settings = await Settings.load();
      final library = Library(Api('http://localhost:9'), 'warsh', dir: dir);
      final ear = Ear();
      s = Services(settings, library, ear, Recitation(settings, library, ear), dataDir: Directory('${dir.path}/data'), sync: false);
      await library.open();
    });
    s.ear.debugSet(const EarStatus(EarKind.ready, speed: 3.1));
    final index = s.library.index!;
    s.settings.setupDone = true;
    s.settings
      ..setShareOf('guest', true) // the question is asked as the app opens, signed out: answered already
      ..setShareAskedOf('guest', true);
    s.settings.themeMode = ThemeMode.light;
    s.settings.setLastWord(index.firstWord(67, 1)!);
    Directory('${dir.path}/data/activity').createSync(recursive: true);
    File('${dir.path}/data/activity/debug.jsonl').writeAsStringSync(_weeks(index));
    await tester.pumpWidget(RepaintBoundary(key: shot, child: TalqinApp(services: s, loader: false)));

    for (final lang in ['ar', 'en']) {
      s.settings.locale = Locale(lang);
      await tester.runAsync(() async {
        s.settings
          ..setShareOf('debug', true) // asked already: no question over the pictures
          ..setShareAskedOf('debug', true);
        s.account.debugProfile = (lang == 'ar' ? 'عبد الله' : 'Abdullah', 'reader@example.com');
        await s.activity.ready;
        await s.plans.ready;
        if (s.plans.plans.isEmpty) {
          final p = (await s.plans.add(preset: 'juz_amma', parts: presets(index).first.$2, perDay: 5, reciter: 'mahmoud_khalil_hussary'))!;
          for (final i in [0, 1, 2]) {
            await s.plans.learned(p, p.lessons[i], 3, index: index, now: DateTime.now().subtract(Duration(days: 3 - i)));
          }
          await s.plans.listened(p);
        }
      });
      s.wird.goal = const WirdGoal(WirdKind.pages, 2);
      final out = 'store/screenshots/$lang';

      // 1. following a recitation word by word on the Shathili Mushaf's page: Al-Mulk, its first ayahs heard, the
      // marker on the next word
      final mulk = index.firstWord(67, 1)!;
      if (shathiliPages != null) {
        s.settings.mushaf = MushafKind.shathili.name;
        await tester.runAsync(() => s.mushafs.loadBoxes(MushafKind.shathili));
      }
      router.go(quranAddress(word: mulk));
      await settle();
      s.recitation.debugState(Status.mic, Tracking.device);
      s.recitation.said.addAll([for (var w = mulk; w < mulk + 17; w++) w]);
      s.recitation.marker.value = Marker(mulk + 17, null);
      await settle();
      await save('$out/01_follow.png');
      s.recitation.debugState(Status.idle);
      s.recitation.clear();
      s.settings.mushaf = MushafKind.font.name;
      router.go('/');
      await settle();

      // 2. the dashboard, and the rest of it below
      await tester.pump(const Duration(seconds: 1));
      await save('$out/02_home.png');
      final home = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
      home.jumpTo(min(home.viewportDimension * 0.8, home.maxScrollExtent)); // the next screenful
      await save('$out/03_home_more.png');
      home.jumpTo(0);

      // 4. the memorization challenges: Juz Amma memorized
      s.challenges.range = const MemoRange([Span.juz(30)]);
      router.go('/challenges');
      await tester.pump(const Duration(seconds: 1));
      await save('$out/04_challenges.png');

      // 5. listening on the Quran page: the reciter's marker
      router.go(quranAddress(word: mulk));
      await tester.pump(const Duration(seconds: 1));
      s.player
        ..playing = true
        ..reciter = 'abdulbasit_abdulsamad'
        ..now = (67, 2);
      s.player.word.value = index.firstWord(67, 2)! + 3;
      s.player.notifyListeners();
      await tester.pump(const Duration(seconds: 1));
      await save('$out/05_listen.png');
      s.player
        ..playing = false
        ..now = null;
      s.player.word.value = null;
      s.player.notifyListeners();

      // 6. the plans
      router.go('/plans');
      await tester.pump(const Duration(seconds: 1));
      await save('$out/06_plans.png');

      // 7. the statistics
      router.go('/stats');
      await tester.pump(const Duration(seconds: 1));
      await save('$out/07_stats.png');

      // 8. the daily wird
      router.go('/wird');
      await tester.pump(const Duration(seconds: 1));
      await save('$out/08_wird.png');

      router.go('/');
      await tester.pump(const Duration(seconds: 1));
    }
  }, skip: data == null);
}

/// The feature graphic: the mark and the name on the emerald, and what the app does.
class _Feature extends StatelessWidget {
  const _Feature();

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Palette.emerald600, Palette.emerald800, Palette.emerald950],
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 70),
        child: Row(children: [
          Container(
            width: 190,
            height: 190,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(56),
              border: Border.all(color: Colors.white.withValues(alpha: 0.25), width: 2),
            ),
            child: const Center(child: TalqinMark(size: 130, color: Colors.white)),
          ),
          const SizedBox(width: 56),
          const Expanded(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('تلقين',
                  style: TextStyle(fontFamily: uiFont, fontSize: 92, fontWeight: FontWeight.w700, color: Colors.white, height: 1.15)),
              SizedBox(height: 6),
              Text('اتلُ، وتلقين يتابعك كلمة كلمة',
                  style: TextStyle(fontFamily: uiFont, fontSize: 34, color: Colors.white, height: 1.4)),
              SizedBox(height: 14),
              Text('رواية ورش عن نافع · احفظ واستمع وراجع',
                  style: TextStyle(fontFamily: uiFont, fontSize: 24, color: Color(0xCCFFFFFF), height: 1.4)),
            ]),
          ),
        ]),
      );
}
