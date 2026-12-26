// The Quran page with the Warsh 6236 pages, two at a time, the real tracker fed sounds (no model): the Fatiha's
// basmala guessed at its spread is not kept when Al-Baqarah follows (even after a pause), and a guess at the next
// word as the voice comes back turns the page only when the text is shown (reciting from memory: a word heard).
// The window and pages as in big_window_test.dart.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/app.dart';
import 'package:talqin/data/activity.dart';
import 'package:talqin/data/api.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/mushafs.dart';
import 'package:talqin/data/settings.dart';
import 'package:talqin/data/stats.dart';
import 'package:talqin/recite/audio.dart';
import 'package:talqin/recite/ear.dart';
import 'package:talqin/recite/recitation.dart';
import 'package:talqin/services.dart';
import 'package:talqin/ui/mushaf/image_page.dart';
import 'package:talqin/ui/mushaf/mushaf_page.dart' show litWord;
import 'package:talqin_tracker/talqin_tracker.dart';

const data = 'assets/riwayat/warsh';

void main() {
  testWidgets('Warsh 6236 opening spread, phrase boundaries and a predicted turn', (tester) async {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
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
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => dir.path,
    );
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
      settings.landscapeTwo = true;
      settings.swipePages = true;
      settings.haptics = false;
      settings.sounds = false;
      final library = Library(Api('http://localhost:9'), 'warsh', dir: dir);
      final ear = _Ear();
      s = Services(
        settings,
        library,
        ear,
        _Recitation(settings, library, ear),
        dataDir: Directory('${dir.path}/data'),
        sync: false,
      );
      await library.open();
    });
    await tester.pumpWidget(TalqinApp(services: s, loader: false));
    Future<void> settle() async {
      for (var i = 0; i < 12; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await settle();
    final index = s.library.index!;
    await tester.runAsync(() => s.mushafs.loadBoxes(MushafKind.warsh6236)); // where the words are on the images
    await settle();
    expect(s.mushafs.boxes, isNotNull);
    router.go(quranAddress(word: index.startWord(2, 1)));
    await settle();
    // the pages on the screen, from the right, each whole
    List<int> pages() {
      final all =
          [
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

    final k = s.mushafs.reading!;
    final sound = Sounds(jsonDecode(File('$data/sounds.json').readAsStringSync()) as Map<String, dynamic>);
    final ear = s.recitation.ear as _Ear;
    final r = s.recitation;
    expect(k.fatihaBasmala, isTrue);
    int? lit() {
      final image = tester.widget<ImageMushafPage>(find.byType(ImageMushafPage).first);
      return litWord(image.marker.value, image.look, image.index, waiting: image.waiting);
    }

    final tr = Tracker(sound, Locator(sound), Uint8List.fromList(index.q.sura), Uint16List.fromList(index.q.ayah));
    var n = 0;
    void block(double level, [int? code]) {
      final ts = n / 10;
      n++;
      ear.send(
        tr.update(Float32List(1600)..fillRange(0, 1600, level), [if (code != null) (code: code, t: ts)], n / 10),
      );
    }

    void pause() {
      for (var i = 0; i < 24; i++) {
        block(0);
      }
    }

    void feed(int a, int b) {
      for (final code in sound.stream.sublist(sound.wordStart[a], sound.after(b))) {
        block(0.08, code);
      }
    }

    r.onRecorded = null;
    for (final (direct, split) in [(true, true), (false, true), (false, false)]) {
      if (!direct) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await settle();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await settle();
      }
      expect(pages(), [1, 2]);
      ear.debugSet(const EarStatus(EarKind.ready, speed: 3));
      final sessions = <Session>[];
      r.onSession = sessions.add;
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await settle();
      expect(r.status, Status.mic);
      expect(ear.seed, direct ? isNull : equals(0));
      n = 0;
      tr.start(ear.seed, ear.opts, near: ear.hint);
      pause();
      feed(29, 32); // the sounds of Al-Baqarah's basmala
      if (split) pause();
      await settle();
      expect(lit(), 3); // the end of Al-Fatiha's basmala
      feed(33, 43); // Al-Baqarah, beginning with Alif Lam Mim
      pause();
      ear.send(tr.stop());
      await settle();
      expect(lit(), 43);
      ear.completeTestRecitation();
      await settle();
      final saved = sessions.single.words;
      final stats = Stats.of(sessions, index, 'warsh', DateTime.now());
      expect(saved, split ? [(33, 43)] : [(29, 43)]); // never the Fatiha's basmala
      expect((stats.words, stats.ayahs, s.settings.lastWord), (11, 1, 41));
      r.clear();
      await settle();
    }

    // A separate recitation at the end of page 2. The simulated voice comes
    // back for 600 ms with no sound tokens from the model.
    final end = k.pageLast[1], start = end - 9;
    r.onSession = null;
    r.mode = Mode.follow;
    r.debugState(Status.mic, Tracking.device);
    r.marker.value = Marker(start - 1, null, before: true);
    ear.send = (batch) {
      for (final msg in batch) {
        r.debugTake(msg, fromServer: false);
      }
    };
    n = 0;
    tr.start(start, TrackOptions.alone);
    pause();
    feed(start, end);
    pause();
    await settle();
    expect(pages(), [1, 2]);
    expect(r.marker.value.current, end);
    for (var i = 0; i < 6; i++) {
      block(0.08);
    }
    await settle();
    expect(r.marker.value.current, end);
    expect(r.marker.value.next, end + 1);
    expect(pages(), [3, 4]);
    r.debugTake(const Done(), fromServer: false);
    await settle();
    expect(pages(), [1, 2]);

    // the text hidden (from memory): the guess does not turn the page; a word heard on the next one does
    s.settings.hideText = true;
    await settle();
    r.mode = Mode.follow;
    r.debugState(Status.mic, Tracking.device);
    r.marker.value = Marker(start - 1, null, before: true);
    n = 0;
    tr.start(start, TrackOptions.alone);
    pause();
    feed(start, end);
    pause();
    await settle();
    for (var i = 0; i < 6; i++) {
      block(0.08);
    }
    await settle();
    expect(r.marker.value.next, end + 1);
    expect(pages(), [1, 2]);
    feed(end + 1, end + 3);
    await settle();
    expect(r.marker.value.current, greaterThan(end));
    expect(pages(), [3, 4]);
    r.debugTake(const Done(), fromServer: false);
    s.settings.hideText = false;
    await settle();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    debugDefaultTargetPlatformOverride = null;
  });
}

class _Mic extends Mic {
  @override
  Future<void> start(void Function(Float32List) onBlock) async {}
  @override
  Future<void> stop() async {}
}

class _Recitation extends Recitation {
  @override
  _Mic get mic => _mic;
  final _mic = _Mic();
  _Recitation(super.settings, super.library, super.ear);
}

class _Ear extends Ear {
  int? seed;
  (int, int)? hint;
  late TrackOptions opts;
  late void Function(List<Message>) send;
  late void Function() completeTestRecitation;
  @override
  void begin(
    int? word,
    TrackOptions options, {
    (int, int)? within,
    (int, int)? near,
    required void Function(List<Message>) onOut,
    required void Function() onDone,
    required void Function() onLag,
  }) {
    seed = word;
    hint = near;
    opts = options;
    send = onOut;
    completeTestRecitation = onDone;
  }
}
