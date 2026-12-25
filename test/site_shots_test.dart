// The website's pictures and films (talqin-site, public/screens): the app on the Shathili Mushaf's real pages, in
// Arabic and English, light and dark, on a phone and in a computer's window. A film is kept as its frames (15 a
// second, <name>/0001.png ...), made into a video by talqin-site's tool/site_media.sh. Not a check: it fails only
// when a screen cannot be drawn. The recitation is played by the test (the marker set word by word, the verdicts as
// a server would send them), as in screens_test.dart.
//
//   TALQIN_TEST_DATA=assets/riwayat/warsh TALQIN_PAGES=<folder of the Shathili page images, page001.webp ...>
//   TALQIN_SHOTS=<folder> flutter test test/site_shots_test.dart
//   (TALQIN_SITE_ONLY=<a name>: that picture or film only, in every language and theme)
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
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
import 'package:talqin/recite/ear.dart';
import 'package:talqin/recite/recitation.dart';
import 'package:talqin/services.dart';
import 'package:talqin/ui/word_sheet.dart';
import 'package:talqin/ui/screens/licenses_screen.dart' show addAppLicenses;
import 'package:talqin_tracker/talqin_tracker.dart';

final data = Platform.environment['TALQIN_TEST_DATA'];
final pages = Platform.environment['TALQIN_PAGES'];
final shots = Platform.environment['TALQIN_SHOTS'] ?? 'build/site_shots';
final only = Platform.environment['TALQIN_SITE_ONLY'];

const phone = (Size(540, 1170), 1.5, FakeViewPadding(top: 36, bottom: 24)); // 360 x 780, a common Android phone
const desk = (Size(1440, 900), 1.0, FakeViewPadding.zero); // a computer's window
const frame = Duration(microseconds: 1000000 ~/ 15);

void main() {
  testWidgets('the website\'s pictures', skip: data == null || pages == null, (tester) async {
    final flutter = Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter';
    await tester.runAsync(() async {
      for (final (family, files) in [
        ('Almarai', ['assets/fonts/Almarai-Regular.ttf', 'assets/fonts/Almarai-Bold.ttf']),
        ('UthmanicWarsh', ['assets/fonts/uthmanic_warsh.ttf']),
        ('UthmanicWarshMaghribi', ['assets/fonts/uthmanic_warsh_maghribi.ttf']),
        ('UthmanicHafs', ['assets/fonts/uthmanic_hafs.ttf']),
        ('MaterialIcons', ['$flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']),
      ]) {
        final loader = FontLoader(family);
        for (final f in files) {
          loader.addFont(File(f).readAsBytes().then((b) => ByteData.sublistView(b)));
        }
        await loader.load();
      }
    });
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    addAppLicenses();
    addTearDown(tester.view.reset);
    final dir = Directory.systemTemp.createTempSync('talqin_site');
    addTearDown(() => dir.existsSync() ? dir.deleteSync(recursive: true) : null);
    // the app's folder, with the Shathili Mushaf's first pages in it (as downloaded)
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path);
    final shathili = imageMushafs[MushafKind.shathili]!;
    final folder = Directory('${dir.path}/mushafs/${shathili.dir}')..createSync(recursive: true);
    for (var p = 1; p <= 8; p++) {
      final name = 'page${'$p'.padLeft(3, '0')}.webp';
      File('$pages/$name').copySync('${folder.path}/$name');
    }
    late Services s;
    await tester.runAsync(() async {
      for (final f in ['info.json', 'quran.json', 'sounds.json']) {
        if (File('$data/$f').existsSync()) File('$data/$f').copySync('${dir.path}/$f');
      }
      final settings = await Settings.load();
      settings.setupDone = settings.guestOk = true;
      settings.aiNoteHidden = true;
      settings.mushaf = MushafKind.shathili.name;
      settings.swipePages = true; // turned as a book's pages
      final library = Library(Api('http://localhost:9'), 'warsh', dir: dir);
      final ear = Ear();
      s = Services(settings, library, ear, Recitation(settings, library, ear),
          dataDir: Directory('${dir.path}/data'), sync: false);
      await library.open();
    });
    // a server that checks mistakes (the production one cannot yet), the model on the device ready
    s.library.info = RiwayahInfo.fromJson({...s.library.info!.toJson(), 'mistakes': true});
    s.ear.debugSet(const EarStatus(EarKind.ready, speed: 2.3));
    final shot = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key: shot, child: TalqinApp(services: s, loader: false)));
    await tester.runAsync(() => s.mushafs.loadBoxes(MushafKind.shathili)); // where the words are on the pages
    final index = s.library.index!;

    void size((Size, double, FakeViewPadding) v) {
      debugDefaultTargetPlatformOverride = v == desk ? TargetPlatform.windows : TargetPlatform.android;
      tester.view.physicalSize = v.$1;
      tester.view.devicePixelRatio = v.$2;
      tester.view.padding = v.$3;
    }

    Future<void> settle([int n = 12]) async {
      for (var i = 0; i < n; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30))); // the pages' images
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> save(String path) => tester.runAsync(() async {
          final ro = shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await ro.toImage(pixelRatio: tester.view.devicePixelRatio);
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          (File(path)..createSync(recursive: true)).writeAsBytesSync(png!.buffer.asUint8List());
        });

    // a film: [frames] of 1/15 s each, from now on
    var at = 0;
    String film = '';
    Future<void> frames(int n) async {
      for (var i = 0; i < n; i++) {
        await tester.pump(frame);
        await save('$shots/$film/${'${++at}'.padLeft(4, '0')}.png');
      }
    }

    // the reader saying [words], [each] frames a word: the marker on each in turn (as the tracker puts it)
    Future<void> recite(Iterable<int> words, {int each = 6}) async {
      for (final w in words) {
        s.recitation.said.add(w);
        s.recitation.marker.value = Marker(w, null);
        await frames(each);
      }
    }

    List<int> range(int sura, int a0, int a1) =>
        [for (var w = index.firstWord(sura, a0)!; w < (index.firstWord(sura, a1 + 1) ?? index.length); w++) w];

    Future<void> start(String name, int word) async {
      film = '$name/frames';
      at = 0;
      s.recitation.clear();
      router.go(quranAddress(word: word));
      await settle();
    }

    bool wanted(String name) => only == null || only == name;

    for (final (lang, theme) in [
      ('ar', ThemeMode.light), ('en', ThemeMode.light), ('ar', ThemeMode.dark), ('en', ThemeMode.dark)
    ]) {
      s.settings.locale = Locale(lang);
      s.settings.themeMode = theme;
      final tag = '${lang}_${theme.name}';
      size(phone);
      s.settings.mushaf = MushafKind.shathili.name;
      s.settings.checkMistakes = false;

      // following: Al-Baqara from ayah 4, word by word, the page turning by itself at ayah 6
      if (wanted('follow')) {
        await start('follow_$tag', index.firstWord(2, 4)!);
        await frames(8); // the page, before a word is said
        s.recitation.debugState(Status.mic, Tracking.device);
        s.recitation.marker.value = Marker(index.firstWord(2, 4)! - 1, null, before: true);
        await frames(10); // listening: the marker at the place
        await recite([...range(2, 4, 5), ...range(2, 6, 6).take(6)]);
        await frames(15);
        s.recitation.debugState(Status.idle);
        await settle(4);
      }

      // the text hidden: each word shows once said
      if (wanted('hide')) {
        s.settings.hideText = true;
        await start('hide_$tag', index.firstWord(2, 1)!);
        s.recitation.debugState(Status.mic, Tracking.device);
        s.recitation.marker.value = Marker(index.firstWord(2, 1)! - 1, null, before: true);
        await frames(10);
        await recite(range(2, 1, 4));
        await frames(15);
        s.recitation.debugState(Status.idle);
        s.settings.hideText = false;
        await settle(4);
      }

      // mistake detection: Al-Fatiha recited and checked, ayah by ayah (made up: a letter heard as another, the ض of
      // ٱلضَّآلِّينَ as a د; a fatha heard as a damma, أَنْعَمْتَ; a word it is not sure of); the result, then the word's
      // sheet: what was expected, and what was heard
      if (wanted('check')) {
        s.settings.checkMistakes = true;
        final f0 = index.startWord(1, 1)!;
        await start('check_$tag', f0);
        String bare(String w) => w.replaceAll(RegExp('[\u064B-\u065F\u0670\u06D6-\u06ED]'), '').replaceAll('ٱ', 'ا');
        final fatiha = [for (var w = f0; w < index.length && index.q.sura[w] == 1; w++) w];
        int word(String b) => fatiha.firstWhere((w) => bare(index.q.text[w]).contains(b));
        final dal = word('الضالين'), an = word('نعمت'), nasta = word('نستعين');
        String last(String w, String from, String to) {
          final i = w.lastIndexOf(from);
          return i < 0 ? w : w.replaceRange(i, i + 1, to);
        }

        Map<String, dynamic> verdict(int w, double t) => switch (w) {
              _ when w == dal => {'w': w, 'v': 'letter', 'kind': 'letter', 'exp': index.q.text[w],
                  'got': index.q.text[w].replaceFirst('ض', 'د'), 'conf': 91, 't0': t, 't1': t + 0.7},
              _ when w == an => {'w': w, 'v': 'tashkeel', 'kind': 'tashkeel', 'exp': index.q.text[w],
                  'got': last(index.q.text[w], '\u064E', '\u064F'), 'conf': 84, 't0': t, 't1': t + 0.6},
              _ when w == nasta => {'w': w, 'v': 'unsure', 'kind': 'tashkeel', 'exp': index.q.text[w],
                  'got': last(index.q.text[w], '\u064F', '\u064E'), 'conf': 55, 't0': t, 't1': t + 0.6},
              _ => {'w': w, 'v': 'ok', 't0': t, 't1': t + 0.5},
            };
        s.recitation.mode = Mode.memorize;
        s.recitation.debugToServer = true;
        s.recitation.debugState(Status.mic, Tracking.device);
        await frames(6);
        var t = 0.0;
        for (final ayah in {for (final w in fatiha) index.q.ayah[w]}) {
          final ws = fatiha.where((w) => index.q.ayah[w] == ayah).toList();
          await recite(ws, each: 4); // the marker goes on as it is said; the verdicts come after the ayah
          s.recitation.debugTake(Message.fromJson({
            'type': 'piece', 't0': t, 't1': t + ws.length * 0.6, 'w0': ws.first, 'w1': ws.last,
            'words': [for (final (i, w) in ws.indexed) verdict(w, t + i * 0.6)],
          })!);
          t += ws.length * 0.6 + 0.8;
          await frames(3);
        }
        await frames(12);
        s.recitation.debugState(Status.idle); // it ends: the result comes up
        await frames(30);
        final nav = router.routerDelegate.navigatorKey;
        showWordSheet(nav.currentContext!, s.recitation, WordOf(s.recitation.verdicts[dal]!, index.q.text[dal]));
        await frames(40);
        nav.currentState!.pop();
        await settle(4);
        s.recitation.clear();
        s.recitation.mode = Mode.follow;
        s.recitation.debugToServer = false;
        s.settings.checkMistakes = false;
        await settle(4);
      }

      // the pictures: the Shathili page, and the Complex's font in the Mashriqi dabt (where the site speaks of the
      // Mushafs)
      if (wanted('shathili')) {
        router.go(quranAddress(word: index.firstWord(2, 1)!));
        await settle();
        await save('$shots/shathili_$tag.png');
      }
      if (wanted('kfqc')) {
        s.settings.mushaf = MushafKind.font.name;
        s.settings.quranScript = 'mashriqi';
        router.go(quranAddress(word: index.firstWord(2, 1)!));
        await settle();
        await save('$shots/kfqc_$tag.png');
        s.settings.mushaf = MushafKind.shathili.name;
        await settle(4);
      }

      // a computer's window: the two pages side by side, whole; following on them
      size(desk);
      if (wanted('desk')) {
        router.go(quranAddress(word: index.firstWord(2, 1)!));
        await settle();
        await save('$shots/desk_$tag.png');
      }
      if (wanted('desk_follow')) {
        await start('desk_follow_$tag', index.firstWord(2, 1)!);
        s.recitation.debugState(Status.mic, Tracking.device);
        s.recitation.marker.value = Marker(index.firstWord(2, 1)! - 1, null, before: true);
        await frames(10);
        await recite(range(2, 1, 7), each: 5);
        await frames(15);
        s.recitation.debugState(Status.idle);
      }
      s.recitation.clear();
      router.go('/');
      await settle(4);
    }
    debugDefaultTargetPlatformOverride = null;
  });
}
