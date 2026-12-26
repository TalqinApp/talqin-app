// Pictures of every screen, in Arabic and English, light and dark, with the real Mushaf text and the messages of
// real recitations (when they are there), to look at the design without a phone. Not a check of
// the pixels: it fails only when a screen cannot be drawn.
//
// Run:  TALQIN_TEST_DATA=<folder> TALQIN_SHOTS=<folder for the pictures> flutter test test/screens_test.dart
//   (the data folder: assets/riwayat/warsh, or a copy of it with memorize_events.json and follow_events.json too, a real
//   recitation's messages: tool/make_test_events.py)
import 'dart:async';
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
import 'package:talqin/data/methods.dart';
import 'package:talqin/data/plans.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/mushafs.dart';
import 'package:talqin/data/settings.dart';
import 'package:talqin/data/updates.dart';
import 'package:talqin/data/reciters.dart';
import 'package:talqin/data/salah.dart';
import 'package:talqin/data/wird.dart';
import 'package:talqin/data/challenges.dart';
import 'package:talqin/ui/update_sheet.dart' show UpdateWall;
import 'package:talqin/ui/challenge_ui.dart';
import 'package:talqin/recite/ear.dart';
import 'package:talqin/recite/recitation.dart';
import 'package:talqin/services.dart';
import 'package:talqin/l10n/app_localizations.dart';
import 'package:talqin/ui/ai_note.dart';
import 'package:talqin/ui/tour.dart';
import 'package:talqin/ui/theme.dart' show mushafFont;
import 'package:talqin/ui/badges.dart';
import 'package:talqin/ui/mistakes_soon.dart';
import 'package:talqin/ui/mushaf/mushaf_page.dart';
import 'package:talqin/ui/salah_remind.dart' show showMethodSheet, showPlaceSheet;
import 'package:talqin/ui/mushaf/strip.dart';
import 'package:talqin/ui/tafsir_sheet.dart';
import 'package:talqin/ui/mushaf/words_block.dart';
import 'package:talqin/ui/screens/review_screen.dart' show ReviewScreen;
import 'package:talqin/ui/screens/account_screen.dart';
import 'package:talqin/ui/screens/email_screen.dart';
import 'package:talqin/ui/screens/licenses_screen.dart' show addAppLicenses;
import 'package:talqin/ui/ayah_sheet.dart';
import 'package:talqin/ui/screens/mistakes_screen.dart';
import 'package:talqin/ui/screens/mutashabihat_screen.dart';
import 'package:talqin/ui/day_ayah.dart';
import 'package:talqin/ui/screens/home_screen.dart' show HomeScreen;
import 'package:talqin/ui/screens/quran_screen.dart';
import 'package:talqin/ui/screens/way_screen.dart' show WayScreen;
import 'package:talqin/ui/way_ui.dart' show WayExample;
import 'package:talqin/ui/widgets/lesson_text.dart' show LessonText, lessonWords;
import 'package:talqin/ui/share_sheet.dart' show ShareAsk;
import 'package:talqin/ui/widgets/common.dart' show LoadingDot, SoftCard;
import 'package:talqin/ui/widgets/mic_button.dart';
import 'package:talqin/ui/word_sheet.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

final data = Platform.environment['TALQIN_TEST_DATA'];
final shots = Platform.environment['TALQIN_SHOTS'] ?? 'build/shots';

Future<void> _font(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    loader.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
  }
  await loader.load();
}

List<(bool, Message)> _events(String name) {
  final f = File('$data/$name');
  if (!f.existsSync()) return const [];
  return [
    for (final e in jsonDecode(f.readAsStringSync()) as List)
      if (Message.fromJson((e as Map)['msg'] as Map<String, dynamic>) case final m?) (e['from'] == 'server', m)
  ];
}

/// The saved mistakes, for the pictures (made up, as the reader's progress): letters and marks mistaken in Al-Baqarah,
/// Al-Kahf and Al-Mulk these last weeks, and their statistics.
(List<Map<String, dynamic>>, Map<String, dynamic>) _mistakes(QuranIndex index) {
  final q = index.q, now = DateTime.now();
  const letters = {'ص': 'س', 'ض': 'د', 'ث': 'س', 'ذ': 'ز', 'ظ': 'ض', 'ق': 'ك', 'ط': 'ت', 'ح': 'ه'};
  const marks = {'\u064E': '\u0650', '\u064F': '\u064E', '\u0650': '\u064F'}; // a fatha heard as a kasra, ...
  int find(int sura, int ayah, bool Function(String) ok) {
    var w = index.firstWord(sura, ayah)!;
    while (!ok(q.text[w]) && q.ayah[w] == ayah && w < q.text.length - 1) {
      w++;
    }
    return w;
  }

  String swap(String word, Map<String, String> by, {bool last = false}) {
    final chars = word.split('');
    final at = last ? chars.lastIndexWhere(by.containsKey) : chars.indexWhere(by.containsKey);
    if (at < 0) return word;
    chars[at] = by[chars[at]]!;
    return chars.join();
  }

  bool hasLetter(String w) => w.split('').any(letters.containsKey);
  bool hasMark(String w) => w.split('').any(marks.containsKey);
  final picks = [
    (2, 7, 'letter'), (2, 10, 'tashkeel'), (18, 1, 'letter'), (67, 2, 'unsure'), (18, 3, 'tashkeel'), (2, 17, 'letter'),
    (67, 3, 'tashkeel'), (2, 20, 'letter'),
  ];
  final items = <Map<String, dynamic>>[];
  for (final (i, (sura, ayah, verdict)) in picks.indexed) {
    final letter = verdict != 'tashkeel';
    final w = find(sura, ayah, letter ? hasLetter : hasMark);
    final heard = letter ? swap(q.text[w], letters) : swap(q.text[w], marks, last: true);
    items.add({
      'id': 100 - i, 'at': now.subtract(Duration(hours: 5 + i * 19)).toIso8601String(), 'riwayah': 'warsh', 'word': w,
      'verdict': verdict, 'expected': q.text[w], 'heard': heard, 'kind': letter ? 'letter' : 'tashkeel',
    });
  }
  final sunday = now.subtract(Duration(days: now.weekday % 7));
  final per100 = [6.4, 5.6, 4.9, 4.1, 3.6, 2.8];
  return (items, {
    'words': [for (final (i, m) in items.take(5).indexed) {'word': m['word'], 'count': 5 - i}],
    'kinds': {'letter': 14, 'tashkeel': 9, 'unsure': 5},
    'letters': [
      {'letter': 'ص', 'count': 6}, {'letter': 'ض', 'count': 4}, {'letter': '\u064E', 'count': 4},
      {'letter': 'ق', 'count': 3}, {'letter': '\u0650', 'count': 2},
    ],
    'weeks': [
      for (final (i, x) in per100.indexed)
        {'week': DateTime(sunday.year, sunday.month, sunday.day - 7 * (per100.length - 1 - i)).toIso8601String().substring(0, 10),
         'mistakes': (x * 3).round(), 'per_100_words': x},
    ],
  });
}

/// A reader's last 8 weeks, for the statistics' pictures: Al-Baqarah a few ayahs a day (with yesterday's again),
/// short surahs of Juz Amma some days, some days missed, and today.
String _weeks(QuranIndex index) {
  final r = Random(7), q = index.q, now = DateTime.now();
  final lines = <String>[];
  var at = index.firstWord(2, 1)!;
  int ayahsFrom(int w, int n) {
    while (n > 0 && w < index.length) {
      final (s, a) = (q.sura[w], q.ayah[w]);
      while (w < index.length && q.sura[w] == s && q.ayah[w] == a) {
        w++;
      }
      n--;
    }
    return w;
  }

  for (var i = 55; i >= 0; i--) {
    if (i > 9 && r.nextDouble() < 0.3) continue;
    final day = DateTime(now.year, now.month, now.day - i, 7 + r.nextInt(14));
    final end = ayahsFrom(at, 3 + r.nextInt(12));
    final words = [for (var w = max(0, at - 60); w < end; w++) w]; // with the end of yesterday's again
    lines.add(jsonEncode(Session.of(day, 'follow', 'warsh', words.length * (0.9 + r.nextDouble() * 0.5), words).toJson()));
    at = end;
    if (r.nextDouble() < 0.35) {
      final sura = 78 + r.nextInt(37);
      final w0 = index.startWord(sura, 1)!;
      final short = [for (var w = w0; w < index.length && q.sura[w] == sura; w++) w];
      lines.add(jsonEncode(Session.of(day.add(const Duration(hours: 2)), 'follow', 'warsh', short.length * 1.1, short).toJson()));
    }
  }
  return '${lines.join('\n')}\n';
}

void main() {
  testWidgets('every screen draws', (tester) async {
    final flutter = Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter';
    await tester.runAsync(() async {
      await _font('Almarai', ['assets/fonts/Almarai-Regular.ttf', 'assets/fonts/Almarai-Bold.ttf']);
      await _font('UthmanicWarsh', ['assets/fonts/uthmanic_warsh.ttf']);
      await _font('UthmanicWarshMaghribi', ['assets/fonts/uthmanic_warsh_maghribi.ttf']);
      await _font('UthmanicHafs', ['assets/fonts/uthmanic_hafs.ttf']);
      await _font('MaterialIcons', ['$flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
    });
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    addAppLicenses(); // as main.dart does
    tester.view.physicalSize = const Size(1080, 2340); // 360 x 780, a common Android phone
    tester.view.devicePixelRatio = 3;
    tester.view.padding = const FakeViewPadding(top: 72, bottom: 48);
    addTearDown(tester.view.reset);

    final dir = Directory.systemTemp.createTempSync('talqin_test');
    addTearDown(() => dir.existsSync() ? dir.deleteSync(recursive: true) : null); // no leftovers
    for (final f in ['info.json', 'quran.json', 'sounds.json']) {
      if (File('$data/$f').existsSync()) File('$data/$f').copySync('${dir.path}/$f');
    }

    late Services s;
    final activityDir = Directory('${dir.path}/data/activity')..createSync(recursive: true);
    await tester.runAsync(() async {
      final settings = await Settings.load();
      settings.swipePages = false; // scrolled down (swiped: at the end)
      final library = Library(Api('http://localhost:9'), 'warsh', dir: dir);
      final ear = Ear();
      s = Services(settings, library, ear, Recitation(settings, library, ear), dataDir: Directory('${dir.path}/data'), sync: false);
      await library.open();
    });
    File('${activityDir.path}/debug.jsonl').writeAsStringSync(_weeks(s.library.index!)); // the signed-in test reader's
    expect(s.library.state, LibraryState.ready);
    // the reciters' audio on the phone: Al-Hussary's files on the server (as the test's own list), four surahs of
    // his downloaded (read by the listening settings)
    await tester.runAsync(() async {
      final audio = Directory('${dir.path}/data/audio'), his = Directory('${audio.path}/warsh/mahmoud_khalil_hussary');
      his.createSync(recursive: true);
      File('${his.path}/index.json').writeAsStringSync(jsonEncode({
        'seconds': {
          for (var su = 1; su <= 114; su++)
            for (var a = 0; a <= s.library.index!.ayahCount(su); a++) '$su:$a': 12.0
        }
      }));
      File('${audio.path}/kept.json').writeAsStringSync(jsonEncode({'warsh/mahmoud_khalil_hussary': [1, 112, 113, 114]}));
      for (final su in [1, 112, 113, 114]) {
        for (var a = 0; a <= s.library.index!.ayahCount(su); a++) {
          File('${his.path}/${AyahAudio.name(su, a)}').writeAsBytesSync(List.filled(60000, 1));
        }
      }
    });
    // a server that checks mistakes, to show every screen (the production server cannot yet: the app says so)
    s.library.info = RiwayahInfo.fromJson({...s.library.info!.toJson(), 'mistakes': true});
    s.ear.debugSet(const EarStatus(EarKind.ready, speed: 2.3));
    final shot = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key: shot, child: TalqinApp(services: s)));
    Directory(shots).createSync(recursive: true);

    // the app's texts in each language, by their keys (never their words: those are rewritten in the .arb files)
    final arT = lookupAppLocalizations(const Locale('ar')), enT = lookupAppLocalizations(const Locale('en'));
    AppLocalizations tOf(String lang) => lang == 'ar' ? arT : enT;

    Future<void> take(String name) async {
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100)); // sheets and pages slide in over a few frames
      }
      await tester.runAsync(() async {
        final ro = shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await ro.toImage(pixelRatio: tester.view.devicePixelRatio);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$shots/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
    }

    await tester.pump(const Duration(milliseconds: 1100));
    await take('00_loader');
    await tester.pump(const Duration(seconds: 3));
    await take('00b_welcome'); // the first time: welcome and the language, then the steps
    await tester.tap(find.text('English')); // the other language, a tap away
    await take('00b_welcome_en');
    await tester.tap(find.text('العربية'));
    await tester.pump(const Duration(milliseconds: 500));
    // the theme, chosen there too (then back as it was, for the pictures below)
    final theme = s.settings.themeMode;
    await tester.tap(find.byIcon(theme == ThemeMode.dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded));
    await tester.pump(const Duration(milliseconds: 500));
    expect(s.settings.themeMode, theme == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
    await take('00b_welcome_theme');
    s.settings.themeMode = theme;
    await tester.pump(const Duration(milliseconds: 500));
    Future<void> tapText(String text) async {
      await tester.tap(find.text(text));
      await tester.pump(const Duration(milliseconds: 700));
    }

    await tapText(arT.setupStart);
    await take('00b1_follow'); // following, tried on Al-Ikhlas (not recited here)
    await tapText(arT.demoCantRecite);
    await tester.pump(const Duration(seconds: 3)); // the text hidden: the words said so far show
    await take('00b1b_hide');
    await tapText(arT.next);
    await tester.pump(const Duration(milliseconds: 500)); // the example: recited (the marker going on), checked,
    await take('00b2a_mistakes_reciting'); // then the mistake and its sheet
    await tester.pump(const Duration(seconds: 3));
    await take('00b2_mistakes');
    await tapText(arT.next);
    await tester.pump(const Duration(seconds: 2));
    await take('00b3_wird');
    await tapText(arT.next);
    await take('00b4_account'); // no sign-in in the tests: on without an account
    await tapText(arT.signUpWithout);
    await take('00b5_mushaf');
    s.settings.aiNoteHidden = true; // the AI warning: once, below
    expect(s.settings.mushaf, MushafKind.warsh6236.name); // the one first offered
    s.settings.mushaf = MushafKind.font.name; // the text from here (the page images, offered in this build or not: at the end)
    s.settings.setTextSizeShown(); // as its card does when tapped: its size seen there
    await tapText(arT.mushafStart);
    await tester.pump(const Duration(seconds: 1));
    expect(s.settings.setupDone, isTrue);
    expect(router.state.matchedLocation, '/'); // the steps done: the dashboard
    // over it, the question about sharing recitations: what is sent and why, nothing kept before the answer; OK, then
    // what they may say about themselves (optional), done
    final askOk = find.text(arT.shareAskOk);
    for (var i = 0; i < 30 && askOk.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect((s.recordings.on, s.recordings.asks), (false, true));
    await take('00c1_share_ask');
    expect(find.text(arT.shareAskNo), findsNothing, reason: 'one button, OK; no thanks is its X');
    await tester.ensureVisible(askOk);
    await tester.tap(askOk);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50))); // the choice kept
    await tester.pump(const Duration(milliseconds: 300));
    expect((s.recordings.on, s.recordings.asks), (true, false));
    await take('00c2_share_about_you');
    final askDone = find.descendant(of: find.byType(BottomSheet), matching: find.text(arT.done));
    await tester.ensureVisible(askDone);
    await tester.tap(askDone);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 200)); // the sheet slides away
    }
    expect(find.byType(BottomSheet), findsNothing);
    await take('00c_home'); // following only
    // had they said no thanks, two days later: reminded (its title says so), the same one button and X
    s.settings.setShareNoOf('guest', 1, DateTime.now().subtract(const Duration(days: 2)).millisecondsSinceEpoch);
    s.settings.setShareOf('guest', false);
    ShareAsk.debugAskAgain();
    router.go('/settings');
    await tester.pump(const Duration(milliseconds: 500));
    router.go('/');
    final again = find.text(arT.shareAskAgainTitle);
    for (var i = 0; i < 30 && again.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200)); // slid in
    }
    expect(s.recordings.reminding, isTrue);
    expect(find.text(arT.shareAskNo), findsNothing, reason: 'no "no" button: its X');
    await take('00c3_share_remind');
    // a tap beside it, a drag down, the phone's back: it stays (closed only by OK or its X)
    await tester.tapAt(const Offset(30, 30));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(BottomSheet), findsOneWidget, reason: 'closed by chance');
    // its X: no thanks (the second one: asked once more, three days later, then never)
    await tester.tap(find.descendant(of: find.byType(BottomSheet), matching: find.byIcon(Icons.close_rounded)));
    for (var i = 0; i < 20 && find.byType(BottomSheet).evaluate().isNotEmpty || i < 8; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect((find.byType(BottomSheet).evaluate().isEmpty, s.recordings.asks, s.settings.shareNoOf('guest'),
        s.settings.shareOffOf('guest'), s.recordings.on), (true, false, 2, false, false));
    await tester.runAsync(() => s.recordings.setSharing(true)); // back as it was: sharing, for the steps below

    final index = s.library.index!;
    // the Mushaf page in the middle of the list (the one being read)
    int inView() {
      final list = tester.getRect(find.byType(CustomScrollView));
      final y = list.top + list.height * 0.5;
      for (final e in find.byType(MushafPage).evaluate()) {
        final r = tester.getRect(find.byWidget(e.widget));
        if (r.top <= y && r.bottom > y) return (e.widget as MushafPage).page;
      }
      return -1;
    }

    // where word [w] is on the screen (a page with it built)
    Offset wordAt(int w) {
      for (final ro in tester.allRenderObjects.whereType<RenderWordsBlock>()) {
        final r = ro.attached ? ro.wordRect(w) : null;
        if (r != null) return ro.localToGlobal(r.center);
      }
      throw StateError('word $w is not on the screen');
    }

    // TALQIN_SHOTS_EN_DARK=1: English dark too (the website's pictures)
    for (final (lang, theme) in [('ar', ThemeMode.light), ('en', ThemeMode.light), ('ar', ThemeMode.dark),
      if (Platform.environment['TALQIN_SHOTS_EN_DARK'] != null) ('en', ThemeMode.dark)]) {
      s.settings.locale = Locale(lang);
      s.settings.themeMode = theme;
      final tag = '${lang}_${theme.name}';
      // the Quran page, where the app opens (its options in the dock), and its menu: the dashboard
      s.settings.checkMistakes = true;
      router.go(quranAddress(word: index.startWord(2, 1)));
      await tester.pump(const Duration(seconds: 1));
      await take('01_quran_$tag');
      // its walk (shown the first time): the microphone, then the page
      PageTour.replay(tester.element(find.byType(QuranScreen)));
      await take('01_tour_quran_mic_$tag');
      await tester.tap(find.byKey(const ValueKey('tourNext')));
      await take('01_tour_quran_page_$tag');
      await tester.tap(find.byKey(const ValueKey('tourSkip')));
      for (var k = 0; k < 5; k++) {
        await tester.pump(const Duration(milliseconds: 100)); // it fades out over a few frames
      }
      expect(find.byKey(const ValueKey('tourNext')), findsNothing);
      // a swipe to the side, as to turn a page: an arrow says the pages go down
      await tester.timedDrag(find.byType(CustomScrollView), const Offset(-300, 0), const Duration(milliseconds: 300));
      await take('01k_swipe_hint_$tag');
      // a word held, not reciting: its ayah, to listen to, bookmark or recite from (a tap beside the sheet closes it);
      // then the reciter reading it, word by word
      final ayah2 = index.firstWord(2, 2)!;
      await tester.longPressAt(wordAt(ayah2 + 1));
      await take('01d_ayah_sheet_$tag');
      expect(find.byType(BottomSheet), findsOneWidget);
      // its tafsir: al-Muyassar (in the app), Warsh 2:2 being Hafs 2:3 (read in real time: the asset, its decoding)
      final tafsirButton = find.widgetWithIcon(OutlinedButton, Icons.menu_book_rounded);
      await tester.ensureVisible(tafsirButton);
      await tester.tap(tafsirButton);
      // while it comes (the first time: read from the app): a spinner and «loading» where its text goes
      final tafsirLoading = find.descendant(of: find.byType(TafsirSheet), matching: find.byType(CircularProgressIndicator));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      if (tag == 'ar_light') {
        expect(tafsirLoading, findsOneWidget);
        expect(find.text(arT.tafsirLoading), findsOneWidget);
        await take('01m0_tafsir_loading');
      }
      for (var i = 0; i < 40 && tafsirLoading.evaluate().isNotEmpty || i < 10; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump(const Duration(milliseconds: 100));
      }
      await take('01m_tafsir_$tag');
      expect(find.textContaining('بالغيب الذي لا تدركه', findRichText: true), findsOneWidget);
      // closed by its own button; then Ayat al-Kursi's first part: both Warsh ayahs shown (one Hafs ayah), each numbered
      await tester.tap(find.byIcon(Icons.close_rounded));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byType(TafsirSheet), findsNothing);
      showTafsir(tester.element(find.byType(MushafPage).first), index: index, sura: 2, ayah: 253);
      for (var i = 0; i < 40 && tafsirLoading.evaluate().isNotEmpty || i < 10; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump(const Duration(milliseconds: 100));
      }
      await take('01n_tafsir_two_ayahs_$tag');
      // both, as the Warsh 6236 Mushaf prints them
      expect(
          find.byWidgetPredicate(
              (w) => w is QuranStrip && w.from == index.firstWord(2, 253) && w.to == index.firstWord(2, 255)! - 1),
          findsOneWidget);
      if (tag == 'ar_light') {
        // another tafsir chosen: the spinner at once, not the tafsir before it
        final before = (await tester.runAsync(() => s.tafsirs.surah('muyassar', 2)))![254].substring(0, 30);
        expect(find.textContaining(before, findRichText: true), findsOneWidget);
        await tester.tap(find.byType(DropdownButtonFormField<String>));
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.tap(find.text('تفسير السعدي').last);
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(tafsirLoading, findsOneWidget);
        expect(find.textContaining(before, findRichText: true), findsNothing);
        await take('01o_tafsir_switching');
        // no server here: not downloaded, so the way back to al-Muyassar (in the app)
        for (var i = 0; i < 40 && tafsirLoading.evaluate().isNotEmpty; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
          await tester.pump(const Duration(milliseconds: 100));
        }
        await take('01p_tafsir_offline');
        await tester.tap(find.text(arT.tafsirUseMuyassar));
        for (var i = 0; i < 40 && tafsirLoading.evaluate().isNotEmpty || i < 4; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(find.textContaining(before, findRichText: true), findsOneWidget);
        expect(s.settings.tafsir, 'muyassar');
      }
      await tester.tap(find.byIcon(Icons.close_rounded));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100)); // the sheet sliding down, then gone
      }
      expect(find.byType(BottomSheet), findsNothing);
      // mistake checking on: the warning that mistakes are found by AI (also from the amber icon in the dock)
      expect(find.byIcon(Icons.priority_high_rounded), findsOneWidget);
      showAiNote(tester.element(find.byType(MushafPage).first));
      await take('01h_ai_note_$tag');
      Navigator.of(tester.element(find.byType(AlertDialog))).pop();
      await tester.pump(const Duration(milliseconds: 500));
      s.player
        ..playing = true
        ..reciter = 'mahmoud_khalil_hussary'
        ..now = (2, 2);
      s.player.word.value = ayah2 + 2;
      s.player.notifyListeners(); // ignore: invalid_use_of_protected_member
      await tester.pump(const Duration(seconds: 1));
      await take('01e_reciter_reading_$tag');
      // the list moved away by hand while the reciter reads: back to their word at their next one, a moment later
      await tester.timedDrag(find.byType(CustomScrollView), const Offset(0, -1400), const Duration(seconds: 1));
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100)); // the list settling, frame by frame
      }
      expect(inView(), isNot(index.pageOf(ayah2)));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2100))); // the moment (real clock)
      s.player.word.value = ayah2 + 3;
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100)); // the list moving back, frame by frame
      }
      expect(inView(), index.pageOf(ayah2));
      s.player
        ..playing = false
        ..now = null;
      s.player.word.value = null;
      s.player.notifyListeners(); // ignore: invalid_use_of_protected_member
      await tester.pump(const Duration(milliseconds: 500));
      router.go(quranAddress(word: index.startWord(106, 1))); // a page of three surahs: every name in the bar
      await tester.pump(const Duration(seconds: 1));
      await take('01c_three_surahs_$tag');
      // bookmarks: an ayah and this page marked (kept on the test's device), then the list from the top bar
      final ikhlas = index.firstWord(112, 1)!, page604 = index.pageFirst[index.pageOf(ikhlas) - 1];
      await tester.runAsync(() async {
        if (s.bookmarks.ofAyah(index.firstWord(2, 255)!) == null) await s.bookmarks.toggle(index.firstWord(2, 255)!, page: false);
        if (s.bookmarks.ofPage(page604) == null) await s.bookmarks.toggle(page604, page: true);
      });
      await tester.tap(find.byIcon(Icons.bookmarks_outlined));
      await take('01f_bookmarks_$tag');
      Navigator.of(tester.element(find.byType(BottomSheet))).pop();
      await tester.pump(const Duration(milliseconds: 500));
      // a tap on the page hides the bars: only the page; a page turned then is still the one shown after another tap
      await tester.tap(find.byType(CustomScrollView));
      await take('01g_fullscreen_$tag');
      expect(find.byType(MicButton), findsNothing);
      await tester.timedDrag(find.byType(CustomScrollView), const Offset(0, 1400), const Duration(seconds: 1)); // up
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final turnedTo = inView();
      expect(turnedTo, isNot(index.pageOf(ikhlas)));
      await tester.tap(find.byType(CustomScrollView));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(MicButton), findsOneWidget);
      expect(inView(), turnedTo);
      router.go('/');
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100)); // the Quran page closes (keeping its place) first
      }
      expect(index.pageOf(s.settings.lastWord!), turnedTo, reason: 'the page scrolled to is where the reader was');
      // ...also scrolling down from where the page opened, to the next page
      router.go(quranAddress(word: index.pageFirst[4] + 3));
      for (var i = 0; i < 15; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.timedDrag(find.byType(CustomScrollView), const Offset(0, -900), const Duration(seconds: 1));
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final downTo = inView();
      router.go('/');
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect((downTo, index.pageOf(s.settings.lastWord!)), (6, 6), reason: 'scrolled down to the next page');
      if (tag == 'ar_light') {
        Future<void> opened(String address) async {
          router.go(address);
          for (var i = 0; i < 15; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
        }

        // a place low on its page ("continue", a surah): the page from its top, nothing boxed nor lit, the place kept
        final low = index.pageLast[99];
        MushafPage pageOf100() => tester.widget<MushafPage>(find.byWidgetPredicate((w) => w is MushafPage && w.page == 100));
        await opened(quranAddress(word: low));
        final list = tester.getRect(find.byType(CustomScrollView));
        expect(wordAt(index.pageFirst[99]).dy, inExclusiveRange(list.top, list.bottom),
            reason: 'the page from its top');
        expect(wordAt(low).dy, greaterThan(list.bottom), reason: 'not moved down to the place');
        expect(pageOf100().look.boxBefore, isFalse, reason: 'nothing boxed');
        expect(pageOf100().waiting, isFalse, reason: 'no word lit');
        expect(s.recitation.marker.value.current, index.ayahStart(low) - 1, reason: 'the place: its ayah, from its start');
        // an ayah asked for (a bookmark, an ayah found by reciting): brought into view, boxed, no word lit
        await opened(quranAddress(word: low, mark: true));
        expect(wordAt(low).dy, inExclusiveRange(list.top, list.bottom), reason: 'the ayah asked for is on the screen');
        expect(pageOf100().look.boxBefore, isTrue, reason: 'its ayah boxed');
        expect(pageOf100().waiting, isFalse, reason: 'no word lit');
        router.go('/');
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(s.settings.lastWord, index.ayahStart(low), reason: 'kept as its ayah');
        // "continue" in a surah that starts low on its page (after the end of the one before): its title in view
        var sura = 2;
        while (sura < 114) {
          final f = index.firstWord(sura, 1)!, p = index.pageOf(f);
          final top = index.pageFirst[p - 1], end = index.pageLast[p - 1];
          if (index.q.sura[top] != sura && f - top > 0.6 * (end - top)) break;
          sura++;
        }
        final surahPage = index.pageOf(index.firstWord(sura, 1)!);
        await opened(quranAddress(word: index.pageLast[surahPage - 1]));
        expect(wordAt(index.firstWord(sura, 1)!).dy, inExclusiveRange(list.top, list.bottom),
            reason: 'surah $sura from its title, on page $surahPage');
        // reciting on a page: no place assumed (not its first ayah, nor where the last recitation stopped), the reader
        // found as they recite wherever they start on it; nothing boxed nor lit before they are heard, then their ayah
        // boxed and their word lit (its last ayah here, though its first begins with the same word)
        final third = index.pageOf(index.startWord(2, 6)!);
        s.settings.checkMistakes = false; // following: the microphone opens at once (checking asks for an account)
        await opened(quranAddress(word: index.startWord(2, 6)));
        MushafPage onPage() =>
            tester.widget<MushafPage>(find.byWidgetPredicate((w) => w is MushafPage && w.page == third));
        int? boxed() {
          final m = s.recitation.marker.value, look = onPage().look;
          return boxedWord(m, look, index, litWord(m, look, index, waiting: false));
        }

        await tester.tap(find.byType(MicButton));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100))); // no microphone here
        await tester.pump(const Duration(milliseconds: 500));
        expect(s.recitation.error, isA<MicError>(), reason: 'started (no microphone in the tests)');
        expect(s.recitation.startedAt, isNull, reason: 'the place found from the recitation');
        expect(s.recitation.near, (index.pageFirst[third - 2], index.pageLast[third]),
            reason: 'looked for first on the page in view and those around it');
        s.recitation.dismissError();
        s.recitation.debugState(Status.mic, Tracking.device);
        await tester.pump(const Duration(milliseconds: 300));
        expect(boxed(), isNull, reason: 'nothing boxed before the reader is heard');
        final lastAyah = index.ayahStart(index.pageLast[third - 1]);
        s.recitation
            .debugTake(Interim(word: lastAyah + 1, hasSaid: true, said: (lastAyah, lastAyah + 1)), fromServer: false);
        await tester.pump(const Duration(milliseconds: 300));
        expect(index.ayahStart(boxed()!), lastAyah, reason: 'heard: its ayah boxed');
        s.recitation.debugState(Status.idle);
        await tester.pump(const Duration(milliseconds: 300));
        expect(boxed(), isNull, reason: 'stopped: nothing boxed');
        s.recitation.clear();
        // "recite from this ayah" (its sheet): followed from there
        final held = lastAyah; // in view
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100))); // the attempt settled
        await tester.pump(const Duration(milliseconds: 300));
        await tester.longPressAt(wordAt(held + 1));
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100)); // its sheet slides up
        }
        final fromHere = find.descendant(of: find.byType(BottomSheet), matching: find.byIcon(Icons.mic_rounded));
        await tester.ensureVisible(fromHere);
        await tester.tap(fromHere);
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100))); // no microphone here
        await tester.pump(const Duration(milliseconds: 500));
        expect(s.recitation.startedAt, held, reason: 'the ayah chosen');
        expect(s.recitation.near, isNull, reason: 'the place given: nothing to look for');
        s.recitation.dismissError();
        s.settings.checkMistakes = true;
        router.go('/');
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }
      s.settings.setLastWord(index.firstWord(2, 255)! + 12); // in the middle of a long ayah: its page and surah
      await tester.pump(const Duration(milliseconds: 300));
      await take('01b_home_$tag');
      // the day's ayah under the wird (the Today tab), and its tafsir at that ayah
      await tester.tap(find.text(tOf(lang).homeToday).first);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.ensureVisible(find.byType(DayAyah));
      await tester.pump(const Duration(milliseconds: 500));
      await take('01b1_day_ayah_$tag');
      await tester.tap(find.descendant(of: find.byType(DayAyah), matching: find.byType(OutlinedButton)));
      await tester.pump(const Duration(seconds: 1));
      await take('01b1b_day_ayah_tafsir_$tag');
      router.go('/');
      await tester.pump(const Duration(seconds: 1));
      // the dashboard's walk (shown the first time): its first step, then its last (the bell, at the top)
      PageTour.replay(tester.element(find.byType(HomeScreen)));
      await take('01b2_tour_home_$tag');
      for (var i = 0; i < 6; i++) {
        await tester.tap(find.byKey(const ValueKey('tourNext')));
        for (var k = 0; k < 6; k++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        // a part's step: its tab opened, the part lit whole
        if (i == 1) await take('01b2b_tour_today_$tag');
        if (i == 3) await take('01b2c_tour_learn_$tag');
      }
      await take('01b3_tour_bell_$tag');
      await tester.tap(find.byKey(const ValueKey('tourNext')));
      for (var k = 0; k < 5; k++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byKey(const ValueKey('tourNext')), findsNothing);
      if (s.update.value == null) {
        // a newer version announced: over the app, until the reader puts it off
        s.update.value = const Release('9.0.0', {'ar': 'أضفنا الإشارات المرجعية وملء الشاشة، وأصلحنا أخطاء.', 'en': 'Bookmarks and full screen, and fixes.'}, {
          'ar': ['الإشارات المرجعية للآيات والصفحات', 'وضع ملء الشاشة', 'تحسينات في المتابعة'],
          'en': ['Bookmarks for ayahs and pages', 'Full screen', 'Better following'],
        }, 'https://play.google.com/store/apps/details?id=app.talqin.mobile');
        await tester.pump(const Duration(milliseconds: 500));
        await take('01i_update_$tag');
        expect(find.byType(UpdateWall), findsOneWidget);
        expect(find.text(tOf(lang).updateBody), findsOneWidget);
        await tester.tap(find.text(tOf(lang).updateLater));
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.byType(UpdateWall), findsNothing);
      }
      // the bookmarks from the dashboard's row: to open one (no page on the screen to mark here)
      await tester.tap(find.text(tOf(lang).bookmarks));
      await take('01l_home_bookmarks_$tag');
      expect(find.byIcon(Icons.bookmark_add_outlined), findsNothing);
      expect(find.byIcon(Icons.bookmark_added_outlined), findsNothing);
      await tester.tap(find.descendant(of: find.byType(BottomSheet), matching: find.byType(ListTile)).first);
      await tester.pump(const Duration(seconds: 1));
      await take('01m_bookmark_opened_$tag');
      expect(find.byType(MushafPage), findsWidgets);
      // the notifications: the newer version told above (the bell counted it)
      router.go('/notifications');
      await take('01n_notifications_$tag');
      expect(find.text(tOf(lang).noticeUpdate('9.0.0')), findsOneWidget);
      router.go('/');
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      router.go('/start/memorize');
      await tester.pump(const Duration(seconds: 1));
      await take('02_start_$tag');
      router.go('/search');
      await tester.pump(const Duration(seconds: 1));
      await take('02b_search_$tag');
      // its hizbs (each opened at its start); the surahs again
      await tester.tap(find.text(tOf(lang).findHizbs));
      await tester.pump(const Duration(milliseconds: 500));
      await take('02c_search_hizbs_$tag');
      // a number typed: that page, juz, hizb and surah
      await tester.enterText(find.byType(TextField), '5');
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text(tOf(lang).juzN(5)), findsWidgets);
      expect(find.text(tOf(lang).hizbN(5)), findsWidgets);
      await take('02d_search_number_$tag');
      await tester.enterText(find.byType(TextField), '');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text(tOf(lang).findSurahs));
      await tester.pump(const Duration(milliseconds: 500));

      // before the place is known: the empty page
      s.settings.checkMistakes = false;
      router.go(quranAddress(auto: true));
      await tester.pump(const Duration(seconds: 1));
      await take('03a_empty_$tag');

      // following Al-Baqara on the phone, as in the browser test: the real messages, then still listening
      router.go(quranAddress(word: index.startWord(2, 1)));
      await tester.pump(const Duration(seconds: 1));
      for (final (fromServer, m) in _events('follow_events.json')) {
        s.recitation.debugTake(m, fromServer: fromServer);
      }
      s.recitation.debugState(Status.mic, Tracking.device);
      await tester.pump(const Duration(seconds: 1));
      await take('03_follow_$tag');
      s.recitation.debugState(Status.idle);
      // no recitation heard for a while: it stopped by itself, and says why
      s.recitation.error = const QuietStop();
      await tester.pump(const Duration(seconds: 1));
      await take('03b_quiet_stop_$tag');
      s.recitation.dismissError();
      // the text hidden: only the words before the marker show; the reader went back to ayah 2, so it is hidden
      // again though recited
      s.settings.hideText = true;
      final b1 = index.firstWord(2, 1)!;
      s.recitation.said = {for (var w = b1; w < index.firstWord(2, 3)!; w++) w};
      s.recitation.marker.value = Marker(index.firstWord(2, 2)! - 1, null, before: true);
      await tester.pump(const Duration(seconds: 1));
      await take('03c_hidden_recited_$tag');
      // a hidden word tapped: the full screen, never the word; held: just that word shows
      final hiddenW = index.firstWord(2, 3)!;
      MushafPage pageWith(int w) =>
          tester.widget<MushafPage>(find.byWidgetPredicate((x) => x is MushafPage && x.page == index.pageOf(w)));
      await tester.tapAt(wordAt(hiddenW));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(AppBar), findsNothing, reason: 'tapped: the full screen');
      expect(pageWith(hiddenW).look.revealed, isEmpty, reason: 'tapped: not shown');
      await tester.tapAt(wordAt(hiddenW));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.longPressAt(wordAt(hiddenW));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.byKey(const ValueKey('peek.word')));
      await tester.pump(const Duration(milliseconds: 500));
      expect(pageWith(hiddenW).look.revealed, {hiddenW}, reason: 'held, the word chosen: just that word shows');
      s.recitation.clear();
      s.settings.hideText = false;
      // the text size, above the phone's own bar
      await tester.tap(find.byIcon(Icons.format_size_rounded));
      await tester.pump(const Duration(seconds: 1));
      await take('03d_text_size_$tag');
      await tester.tapAt(const Offset(180, 200)); // beside it: closed
      await tester.pump(const Duration(seconds: 1));
      // a recitation only followed has no result, even once mistake checking is turned on afterwards
      s.settings.checkMistakes = true;
      await tester.pump(const Duration(seconds: 1));
      expect(find.byIcon(Icons.insights_rounded), findsNothing);
      s.settings.checkMistakes = false;

      // picking the place the page opened at starts there again (its ayah: 2:1, the basmala said before it), even
      // after the marker went to another surah
      final baqara = index.startWord(2, 1)!;
      router.go(quranAddress(word: baqara));
      await tester.pump(const Duration(seconds: 1));
      s.recitation.seek(index.startWord(76, 1)! + 5);
      await tester.pump(const Duration(seconds: 1));
      router.go(quranAddress(word: baqara));
      await tester.pump(const Duration(seconds: 1));
      expect(s.recitation.marker.value.current, index.ayahStart(baqara) - 1);

      // mistake detection, the text hidden: the real verdicts of a recitation of Al-Baqara 1-5
      s.settings.checkMistakes = true;
      router.go(quranAddress(word: index.startWord(2, 1)));
      await tester.pump(const Duration(seconds: 1));
      final ms = _events('memorize_events.json');
      for (final (fromServer, m) in ms.take(ms.isEmpty ? 0 : ms.length - 1)) {
        s.recitation.debugTake(m, fromServer: fromServer);
      }
      s.recitation.debugState(Status.mic, Tracking.device);
      await tester.pump(const Duration(seconds: 1));
      await take('04_memorize_$tag');
      // it ends: the result comes up
      s.recitation.debugState(Status.idle);
      await tester.pump(const Duration(seconds: 1));
      await take('05_summary_$tag');
      // a word's details (over the result)
      final flagged = s.recitation.verdicts.values.where((v) => v.v != Verdict.ok).firstOrNull;
      final nav = router.routerDelegate.navigatorKey;
      if (flagged != null) {
        showWordSheet(nav.currentContext!, s.recitation, WordOf(flagged, index.q.text[flagged.w]));
        await take('06_word_$tag');
        nav.currentState!.pop();
        await tester.pump(const Duration(milliseconds: 500));
      }
      // an unsure word with the checker's why and its correct ways: the Quran's words in the Mushaf's font
      final w = index.startWord(2, 7) ?? 0;
      showWordSheet(
          nav.currentContext!,
          s.recitation,
          WordOf(
              WordVerdict(
                  w: w,
                  v: Verdict.unsure,
                  t0: 0,
                  t1: 0,
                  exp: 'وَلَهُمْ',
                  got: 'وَلَهُمْ',
                  conf: 75,
                  why: 'صحيحة إن وقفتَ على «غِشَٰوَةٌ» ثم ابتدأتَ بها، ولم نسمع وقفًا واضحًا قبلها.',
                  ways: [
                    (got: 'وَلْهُمْ', when: 'بعد الوقف على «غِشَٰوَةٌ»'),
                    (got: 'وَّلَهُمْ', when: 'بعد «غِشَٰوَةٌ» دون وقف'),
                  ]),
              index.q.text[w]));
      await take('06b_word_ways_$tag');
      // at its end: the reciter reading the word's ayah (every word, the correct ones too)
      await tester.drag(find.descendant(of: find.byType(BottomSheet), matching: find.byType(SingleChildScrollView)),
          const Offset(0, -900));
      await tester.pump(const Duration(milliseconds: 500));
      await take('06c_word_reciter_$tag');
      expect(find.byIcon(Icons.headphones_rounded), findsOneWidget);
      nav.currentState!.pop();
      await tester.pump(const Duration(milliseconds: 500));
      if (ms.isNotEmpty) nav.currentState!.pop(); // the result (shown only with a recitation's verdicts)
      await tester.pump(const Duration(milliseconds: 500));

      if (tag == 'ar_light') {
        // the text hidden: what a recitation said stays shown when the reader turns back a page (only the box moves),
        // and back on the page where it stopped, its place is where it stopped
        s.recitation.clear();
        s.settings.checkMistakes = false;
        router.go(quranAddress(word: index.startWord(2, 1)));
        await tester.pump(const Duration(seconds: 1));
        s.settings.hideText = true;
        await tester.pump(const Duration(milliseconds: 300));
        final a1 = index.firstWord(2, 1)!, a3 = index.firstWord(2, 3)!;
        bool hidden(int w) {
          final p = tester.widget<MushafPage>(
              find.byWidgetPredicate((x) => x is MushafPage && x.page == index.pageOf(w), skipOffstage: false));
          return p.look.hides(w, index.q.ayah[w], hiddenStart(p.look, p.marker.value));
        }

        expect((hidden(a1), hidden(a3)), (true, true), reason: 'nothing recited yet: all hidden');
        s.recitation.debugState(Status.mic, Tracking.device);
        s.recitation.debugTake(Interim(word: a3 - 1, hasSaid: true, said: (a1, a3 - 1)), fromServer: false);
        await tester.pump(const Duration(milliseconds: 300));
        s.recitation.debugState(Status.idle);
        await tester.pump(const Duration(milliseconds: 500));
        expect((hidden(a1), hidden(a3)), (false, true), reason: 'recited: shown; the next ayah: hidden');
        await tester.timedDrag(find.byType(CustomScrollView), const Offset(0, 900), const Duration(seconds: 1));
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(index.pageOf(s.recitation.marker.value.current! + 1), 1, reason: 'turned back: the box on its page');
        expect((hidden(a1), hidden(a3)), (false, true), reason: 'turned back: what was recited still shown');
        await tester.timedDrag(find.byType(CustomScrollView), const Offset(0, -450), const Duration(seconds: 1));
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        final place = s.recitation.marker.value.current! + 1, page = index.pageOf(place);
        expect(place, page == index.pageOf(a3) ? a3 : index.pageAyah(page),
            reason: 'back on the page where it stopped: its place there (else the first ayah of the page turned to)');
        expect(page, index.pageOf(a3), reason: 'turned forward to the page where it stopped');
        s.settings.hideText = false;
        s.recitation.clear();
        await tester.pump(const Duration(milliseconds: 300));
      }

      // reciting with no place given: told it is looked for (moving dots, the rings with the voice), until found
      s.recitation
        ..debugState(Status.idle)
        ..clear()
        ..startedAt = null;
      router.go(quranAddress(word: index.startWord(2, 1)));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(milliseconds: 500));
      s.recitation.debugState(Status.mic, Tracking.device);
      s.recitation.marker.value = const Marker(null, null, before: true); // as a recitation starts with no word given
      s.recitation.voice.value = 0.7;
      await tester.pump(const Duration(milliseconds: 300));
      expect(s.recitation.searching, isTrue);
      expect(find.text(tOf(lang).statusSearchStart), findsOneWidget);
      expect(find.byType(SearchingDots), findsOneWidget);
      await take('06z_searching_$tag');
      final b2 = index.firstWord(2, 2)!;
      s.recitation.debugTake(Interim(word: b2 + 2, hasSaid: true, said: (b2, b2 + 2), found: true), fromServer: false);
      await tester.pump(const Duration(milliseconds: 300));
      expect((s.recitation.searching, find.byType(SearchingDots).evaluate().isEmpty), (false, true)); // found: still
      s.recitation.voice.value = 0;
      s.recitation.debugState(Status.idle);
      s.recitation.clear();
      await tester.pump(const Duration(milliseconds: 300));

      router.go('/find');
      await tester.pump(const Duration(seconds: 1));
      s.recitation.mode = Mode.find; // as the microphone pressed sets it (it cannot start here)
      final q = index.q;
      int first(int sura) => index.firstWord(sura, 1)!;
      s.recitation.debugState(Status.mic, Tracking.device);
      // listening, nothing heard yet: the search moving
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(tOf(lang).findListening), findsOneWidget);
      await take('07a_find_searching_$tag');
      s.recitation.debugTake(Interim(candidates: [
        Candidate(w0: first(67), w1: first(67) + 6, sura: 67, ayah: 1, ayahEnd: 1, score: 0.78),
        Candidate(w0: first(25), w1: first(25) + 5, sura: 25, ayah: q.ayah[first(25)], ayahEnd: 1, score: 0.61),
      ]), fromServer: false);
      await tester.pump(const Duration(seconds: 1));
      await take('07_find_$tag'); // the place heard well (the other, heard poorly, is not shown)
      expect(find.byType(SoftCard), findsOneWidget);
      // a few words written the same in many places: every one of them, in the Quran's order
      final ya = index.firstWord(2, 103)!;
      s.recitation.debugTake(Interim(candidates: [
        Candidate(w0: ya, w1: ya + 2, sura: 2, ayah: 103, ayahEnd: 103, score: 1),
        Candidate(w0: ya + 40, w1: ya + 42, sura: 2, ayah: q.ayah[ya + 40], ayahEnd: q.ayah[ya + 42], score: 0.72),
      ]), fromServer: false);
      s.recitation.voice.value = 0.8; // a voice heard: the rings around the microphone
      await tester.pump(const Duration(seconds: 1));
      await take('07b_find_many_$tag');
      s.recitation.voice.value = 0;
      // the reader paused: the places kept; a bit of noise after it (a و heard in the quiet) and the microphone
      // stopping change nothing
      s.recitation.debugTake(Piece(t0: 0, t1: 2, heard: 'يَاءَيُّهَلَّذِينَ', candidates: [
        Candidate(w0: ya, w1: ya + 2, sura: 2, ayah: 103, ayahEnd: 103, score: 0.93),
      ]), fromServer: false);
      await tester.pump(const Duration(milliseconds: 300));
      final kept = tester.widget<Text>(find.textContaining(RegExp(r'^(89|٨٩) ')).first).data;
      s.recitation.debugTake(Piece(t0: 3, t1: 3.3, heard: 'وْ', candidates: [
        Candidate(w0: ya + 40, w1: ya + 40, sura: 2, ayah: q.ayah[ya + 40], ayahEnd: q.ayah[ya + 40], score: 0.6),
      ]), fromServer: false);
      s.recitation.debugState(Status.idle);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(kept!), findsOneWidget);
      s.recitation.debugState(Status.mic, Tracking.device);
      // حم heard unclearly: حَمِيمٍ as good as حمٓ, so only those, the opening letters first, and the reader told
      final hamim = [for (var w = 0; w < q.length; w++) if (q.text[w] == 'حَمِيمٍ') w].first;
      final ham = index.firstWord(40, 1)!;
      s.recitation.debugTake(Interim(candidates: [
        Candidate(w0: hamim, w1: hamim, sura: q.sura[hamim], ayah: q.ayah[hamim], ayahEnd: q.ayah[hamim], score: 0.8),
        Candidate(w0: ham, w1: ham, sura: 40, ayah: 1, ayahEnd: 1, score: 0.8),
        Candidate(w0: ya, w1: ya, sura: 2, ayah: 103, ayahEnd: 103, score: 0.75),
      ]), fromServer: false);
      await tester.pump(const Duration(milliseconds: 200)); // heard while listening (the reader spoke again)
      s.recitation.debugState(Status.idle);
      await tester.pump(const Duration(seconds: 1));
      await take('07c_find_unsure_$tag');
      expect(find.byIcon(Icons.hearing_rounded), findsOneWidget);
      // typed as people type (the usual spelling, a slip): its places, in place of what was heard
      await tester.enterText(find.byType(TextField), 'اللة لا الاه الا هو الحى القيوم');
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(SoftCard), findsNWidgets(2)); // 2:255 and 3:2 (Warsh: 2:253, 3:1)
      await take('07e_find_typed_$tag');
      await tester.enterText(find.byType(TextField), 'قثصضشسيبلتنمكطظ');
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(tOf(lang).findTypedNone), findsOneWidget);
      await take('07f_find_typed_none_$tag');
      await tester.tap(find.byTooltip(lang == 'ar' ? 'محو النص' : 'Clear text'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byIcon(Icons.hearing_rounded), findsOneWidget); // what was heard, back
      if (tag == 'ar_light') {
        // an ayah found, opened: its ayah boxed (no word lit), and on the screen
        await tester.tap(find.byType(SoftCard).first);
        for (var i = 0; i < 15; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        await take('07d_found_opened_$tag');
        expect(tester.widgetList<MushafPage>(find.byType(MushafPage)).first.waiting, isFalse, reason: 'found: its ayah');
        final at = s.recitation.marker.value.current! + 1;
        expect(at, index.ayahStart(at), reason: 'from its ayah\'s first word');
        final list = tester.getRect(find.byType(CustomScrollView));
        expect(wordAt(s.recitation.marker.value.current! + 1).dy, inExclusiveRange(list.top, list.bottom));
      }
      s.recitation.debugState(Status.idle);
      s.recitation.clear();

      router.go('/settings');
      await tester.pump(const Duration(seconds: 1));
      await take('08_settings_$tag');
      await tester.drag(find.byType(ListView).last, const Offset(0, -3000));
      await take('08b_settings_end_$tag');
      expect(find.text('LinkedIn'), findsOneWidget); // the social media, before privacy
      router.go('/settings/contact'); // a question, a problem or an idea, to the team
      await tester.pump(const Duration(seconds: 1));
      await take('08c_contact_$tag');

      // helping Talqin, from the bottom bar
      router.go('/');
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text(tOf(lang).navSupport));
      await tester.pump(const Duration(seconds: 1));
      await take('09b_support_$tag');
      expect(find.text(tOf(lang).supportGiveBody), findsOneWidget);
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -3000));
      await tester.pump(const Duration(seconds: 1));
      await take('09b1_support_end_$tag');
      router.go('/settings/about');
      await tester.pump(const Duration(seconds: 1));
      for (var i = 0; i < 60 && find.textContaining('﴿').evaluate().isEmpty; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50))); // the Hafs text, read
        await tester.pump(const Duration(milliseconds: 100));
      }
      await take('09_about_$tag');
      // the ayah from the app's own text (its meaning under it in English), then the parts, down to the licenses
      expect(find.textContaining('﴿'), findsOneWidget);
      expect(find.text(enT.aboutAyahMeaning),
          tag.startsWith('en') ? findsOneWidget : findsNothing);
      await tester.drag(find.byType(ListView).last, const Offset(0, -650));
      await take('09a1_about_more_$tag');
      await tester.drag(find.byType(ListView).last, const Offset(0, -650));
      await take('09a2_about_support_$tag');
      await tester.drag(find.byType(ListView).last, const Offset(0, -3000));
      await take('09a3_about_end_$tag');
      // the licenses: the packages, fonts, drawing and runtimes, then one of them
      router.go('/settings/about/licenses');
      for (var i = 0; i < 40 && find.text('Almarai (font)').evaluate().isEmpty; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250))); // read from the assets
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pump(const Duration(seconds: 1));
      await take('09b_licenses_$tag');
      expect(find.text('Almarai (font)'), findsOneWidget);
      const warsh = 'KFGQPC Uthmanic Script Warsh (the Mushaf fonts, Maghribi and Mashriqi)';
      router.go('/settings/about/licenses/${Uri.encodeComponent(warsh)}');
      await tester.pump(const Duration(seconds: 1));
      await take('09c_license_$tag');
      expect(find.textContaining('King Fahd Glorious Quran Printing Complex'), findsWidgets);

      // signed out: the account step comes back alone (Google's button); then signed in: the profile, the dashboard
      // (sharing on from the start) and the settings, down to privacy
      s.account.debugAvailable = true;
      s.settings.guestOk = false;
      router.go('/account');
      await tester.pump(const Duration(seconds: 1));
      expect(router.state.matchedLocation, '/welcome');
      await take('10_account_$tag');
      // on without an account, from there: the dashboard, and the plans open all the same (kept on the device)
      await tester.scrollUntilVisible(find.text(tOf(lang).signUpWithout), 100);
      await tester.tap(find.text(tOf(lang).signUpWithout));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(s.settings.guestOk, isTrue);
      expect(router.state.matchedLocation, '/');
      await take('10a_home_guest_$tag');
      router.go('/plans');
      await tester.pump(); // the new page's first frame, then its way in
      await tester.pump(const Duration(seconds: 1));
      expect(router.state.matchedLocation, '/plans');
      expect(find.text(tOf(lang).plansTitle), findsWidgets);
      s.settings.guestOk = false;
      router.go('/account');
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(router.state.matchedLocation, '/welcome');
      // an email account: its own screen (signing in; a new one, a throwaway address and an easy password refused
      // before anything is made; the forgotten password); then one made, its email not confirmed yet: the account
      // step waits for it
      final tt = tOf(lang);
      await tester.tap(find.text(tt.signInEmail));
      await tester.pump(); // the new page's first frame (offstage), then its way in
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(EmailScreen), findsOneWidget);
      await take('10c_email_sign_in_$tag');
      await tester.tap(find.text(tt.emailToSignUp));
      await tester.pump(const Duration(milliseconds: 500));
      final fields = find.descendant(of: find.byType(EmailScreen), matching: find.byType(TextFormField));
      expect(fields, findsNWidgets(3)); // name, email, password
      await tester.enterText(fields.at(0), lang == 'ar' ? 'عبد الله' : 'Abdullah');
      await tester.enterText(fields.at(1), 'reader@yopmail.com');
      await tester.enterText(fields.at(2), 'salam');
      await tester.tap(find.text(tt.emailSignUpAction));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text(tt.emailBadProvider), findsOneWidget);
      expect(find.text(tt.passwordShort(8)), findsOneWidget);
      await take('10c1_email_refused_$tag');
      await tester.enterText(fields.at(1), 'reader@gmail.com');
      await tester.enterText(fields.at(2), 'salam2026');
      await tester.pump(const Duration(milliseconds: 300));
      await take('10c2_email_sign_up_$tag');
      await tester.tap(find.text(tt.emailToSignIn));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text(tt.emailForgotTitle));
      await tester.pump(const Duration(milliseconds: 500));
      await take('10c3_email_forgot_$tag');
      await tester.tap(find.descendant(of: find.byType(EmailScreen), matching: find.byType(BackButton)));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(EmailScreen), findsNothing);
      s.account.debugUnconfirmed = 'reader@gmail.com';
      await tester.pump(const Duration(seconds: 1));
      expect(router.state.matchedLocation, '/welcome');
      expect(find.byType(ConfirmEmail), findsOneWidget);
      await take('10d_email_confirm_$tag');
      s.account.debugUnconfirmed = null;
      await tester.pump(const Duration(milliseconds: 500));
      s.settings.setShareOf('debug', null); // never chosen with this account: the guest's yes carries over
      await tester.runAsync(() async {
        // signed in: the reader's recitations are read from the file (real reading, outside the test's own clock)
        s.account.debugProfile = (lang == 'ar' ? 'عبد الله' : 'Abdullah', 'reader@example.com');
        await s.activity.ready;
        await s.plans.ready;
        if (s.plans.plans.isEmpty) {
          // a Juz Amma plan: its first two lessons learned the two days before (reviewed today), the third today's
          final p = (await s.plans.add(
              preset: 'juz_amma', parts: presets(index).first.$2, perDay: 5, reciter: 'mahmoud_khalil_hussary'))!;
          final now = DateTime.now();
          for (final i in [0, 1]) {
            await s.plans.learned(p, p.lessons[i], 3 - i, index: index, now: now.subtract(Duration(days: 2 - i)));
          }
        }
      });
      await tester.pump(const Duration(seconds: 1));
      // signed in on the account step: on to what they say about themselves (never said), then the dashboard
      expect(router.state.matchedLocation, '/welcome');
      await take('10a_account_signed_in_$tag');
      await tester.tap(find.text(tOf(lang).next));
      await tester.pump(const Duration(seconds: 6)); // the account's kept choices waited for (none in the tests)
      await tester.pump(const Duration(milliseconds: 600));
      await take('10a1_about_you_step_$tag');
      await tester.tap(find.text(tOf(lang).next));
      await tester.pump(const Duration(seconds: 1));
      expect(router.state.matchedLocation, '/');
      router.go('/account');
      await tester.pump(const Duration(seconds: 1));
      await take('10b_account_in_$tag');
      // signing out is asked first
      await tester.tap(find.text(tOf(lang).signOut));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text(tOf(lang).signOutBody), findsOneWidget);
      await take('10b3_sign_out_$tag');
      await tester.tap(find.text(tOf(lang).cancel));
      await tester.pump(const Duration(milliseconds: 500));
      expect(s.account.signedIn, isTrue);
      // the social media at the end: a round arrow says there is more below, gone once there
      final moreBelow =
          find.descendant(of: find.byType(AccountScreen), matching: find.byIcon(Icons.keyboard_arrow_down_rounded));
      expect(moreBelow, findsOneWidget);
      await tester.drag(find.byType(ListView).last, const Offset(0, -1500));
      await take('10b2_account_end_$tag');
      expect(moreBelow, findsNothing);
      // the home as the website and the README show it: without the note that mistake detection is not open yet
      final soonWas = s.library.mistakesSoon;
      s.library.mistakesSoon = false;
      s.library.notifyListeners();
      router.go('/');
      await tester.pump(const Duration(seconds: 9));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(seconds: 1));
      expect((s.recordings.on, s.recordings.asks), (true, false)); // nothing asked again
      await take('10c_home_signed_in_$tag');
      // the dashboard's three parts, each opened (the page scrolled to it), for the website and the README; then the
      // one open before
      final partWas = s.settings.homeTab;
      Future<void> openPart(int i) async {
        await tester.ensureVisible(find.byKey(ValueKey('homePart$i')));
        await tester.tap(find.byKey(ValueKey('homePart$i')));
        await tester.pump(const Duration(seconds: 1));
      }

      for (final i in [0, 1, 2]) {
        if (s.settings.homeTab == i) await openPart((i + 1) % 3); // open already: another first (it scrolls up then)
        await openPart(i);
        await take('10c_home_part${i}_$tag');
      }
      await openPart(partWas);
      expect(s.settings.homeTab, partWas);
      s.library.mistakesSoon = soonWas;
      s.library.notifyListeners();
      router.go('/settings');
      await tester.pump(const Duration(seconds: 1));
      await take('10d_settings_signed_in_$tag');
      await tester.drag(find.byType(ListView).last, const Offset(0, -3000));
      await tester.pump(const Duration(milliseconds: 500));
      await take('10d2_settings_privacy_$tag');
      // sharing, on its own page: why, on or off, publishing, about them (each optional), deleting what was shared
      router.go('/settings/sharing');
      await tester.pump(const Duration(seconds: 1));
      await take('10a2_sharing_$tag');
      if (lang == 'ar') {
        await tester.tap(find.text(arT.countryLabel));
        await take('10a2b_country_$tag'); // every country, to search
        Navigator.of(tester.element(find.text(arT.countrySearch))).pop();
        await tester.pump(const Duration(milliseconds: 500));
      }
      // turning it off is asked once more (why it helps); kept on
      await tester.tap(find.byType(Switch).first);
      await tester.pump(const Duration(milliseconds: 500));
      await take('10a3_sharing_off_ask_$tag');
      await tester.tap(find.text(tOf(lang).shareKeep));
      await tester.pump(const Duration(milliseconds: 500));
      expect(s.recordings.sharing, isTrue);
      router.go('/settings/mushaf');
      await tester.pump(const Duration(seconds: 1));
      await take('10g_settings_mushaf_$tag');
      // the Complex's own font (the Maghribi dabt), chosen there: the text Mushaf drawn in it (the rest of the app: the
      // Warsh 6236 Mushaf's lines)
      final maghribi = find.text(tOf(lang).mushafMaghribi);
      await tester.scrollUntilVisible(maghribi, 300, scrollable: find.byType(Scrollable).first);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -300)); // (second: not under the bottom's edge)
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(maghribi);
      await tester.pump(const Duration(seconds: 1));
      expect((s.settings.quranScript, s.settings.mushaf, mushafFont),
          ('maghribi', MushafKind.font.name, 'UthmanicWarshMaghribi'));
      await take('10g2_settings_mushaf_maghribi_$tag');
      router.go('/quran');
      await tester.pump(const Duration(seconds: 2));
      await take('10g3_quran_maghribi_$tag');
      // the listening settings, with the reciters' audio on the phone (Al-Hussary's, written at the start)
      // (read from the files: real reading, a step at a time, outside the test's own clock)
      Future<void> until(Finder f) async {
        for (var i = 0; i < 150 && f.evaluate().isEmpty; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
          await tester.pump();
        }
      }

      router.go('/settings/listening');
      await tester.pump();
      await until(find.textContaining(tOf(lang).reciterSurahsOnPhone(4), skipOffstage: false));
      await tester.pump(const Duration(seconds: 1));
      await take('10h_settings_listening_$tag');
      await tester.drag(find.byType(ListView).last, const Offset(0, -600));
      await take('10h1_settings_listening_downloads_$tag');
      // a reciter's surahs: their sizes, the downloaded ones; all chosen, the button with their size
      router.go('/settings/listening/download/mahmoud_khalil_hussary');
      await tester.pump();
      await until(find.text(tOf(lang).reciterDownloaded));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(tOf(lang).reciterDownloaded), findsWidgets);
      await take('10h2_reciter_download_$tag');
      await tester.tap(find.text(tOf(lang).reciterSelectAll));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(FilledButton), findsOneWidget);
      await take('10h3_reciter_download_chosen_$tag');

      // the statistics, from the test reader's weeks; then a guest's
      router.go('/stats');
      await tester.pump(const Duration(seconds: 1));
      await take('11_stats_$tag');
      await tester.drag(find.byType(ListView).last, const Offset(0, -700));
      await take('11b_stats_more_$tag');
      await tester.drag(find.byType(ListView).last, const Offset(0, -3000));
      await take('11c_stats_end_$tag');

      // the daily wird: 10 minutes a day, a reminder at 8 in the evening; on the dashboard too
      s.wird.goal = const WirdGoal(WirdKind.minutes, 10);
      s.wird.remindAt = 20 * 60;
      router.go('/wird');
      await tester.pump(const Duration(seconds: 1));
      await take('12_wird_$tag');
      if (lang == 'en') {
        // read without the app listening: marked done, then taken back
        await tester.tap(find.text(enT.wirdMark));
        await tester.pump(const Duration(seconds: 1));
        expect(s.wird.doneToday, isFalse, reason: 'asked first');
        await tester.tap(find.text(enT.wirdMarkYes));
        await tester.pump(const Duration(seconds: 1));
        expect(find.text(enT.wirdMarkedToday), findsOneWidget);
        expect(s.wird.doneToday, isTrue);
        await take('12a_wird_marked_$tag');
        await tester.tap(find.text(enT.wirdUnmark));
        await tester.pump();
        expect(s.wird.doneToday, isFalse);
        // another goal shows at once, without leaving the screen (the goal card listens to the wird itself)
        Future<void> tap(Finder f) async {
          await tester.ensureVisible(f);
          await tester.pump();
          await tester.tap(f);
          await tester.pump();
        }

        await tap(find.text(enT.statsPages));
        await tap(find.text(goalText(enT, const WirdGoal(WirdKind.pages, 10))));
        expect(s.wird.goal, const WirdGoal(WirdKind.pages, 10));
        expect(find.text(enT.wirdKhatma(61)), findsOneWidget);
        await tap(find.text(goalText(enT, const WirdGoal(WirdKind.pages, 20))));
        expect(find.text(enT.wirdKhatma(31)), findsOneWidget);
        // the reader's own number: 7 pages (none above the Mushaf's pages)
        await tap(find.text(enT.wirdCustom));
        await tester.enterText(find.byType(TextField), '900');
        await tester.pump();
        expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, enT.save)).onPressed, isNull); // too many
        await tester.enterText(find.byType(TextField), '7');
        await tester.pump();
        await take('12d_wird_own_$tag');
        await tester.tap(find.text(enT.save));
        await tester.pumpAndSettle();
        expect(s.wird.goal, const WirdGoal(WirdKind.pages, 7));
        expect(find.text(goalText(enT, const WirdGoal(WirdKind.pages, 7))), findsOneWidget); // shown, to change it
        expect(find.text(enT.wirdKhatma(87)), findsOneWidget);
        s.wird.goal = const WirdGoal(WirdKind.minutes, 10);
        await tester.pump();
      }
      await tester.drag(find.byType(ListView).last, const Offset(0, -3000));
      await take('12b_wird_end_$tag');
      // the reminder by the prayers: the town, the prayers with today's adhan, how long after it, how worked out
      s.settings.prayerPlace = const PrayerPlace(ar: 'البليدة', en: 'Blida', country: 'DZ', lat: 36.47, lng: 2.828);
      s.settings.setRemindSalah('wird', const SalahRemind({Salah.fajr, Salah.maghrib, Salah.isha}, 15));
      await tester.pump(const Duration(seconds: 1));
      await tester.drag(find.byType(ListView).last, const Offset(0, -3000));
      expect(find.text(tOf(lang).salahFajr), findsOneWidget);
      await take('12f_wird_salah_$tag');
      final placeSheet = showPlaceSheet(tester.element(find.byType(Scaffold).last));
      for (var i = 0; i < 50 && find.byType(ListTile).evaluate().isEmpty; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200))); // the cities read
        await tester.pump();
      }
      await tester.enterText(find.byType(TextField).last, lang == 'ar' ? 'سطيف' : 'setif');
      await tester.pump(const Duration(milliseconds: 300));
      await take('12g_place_sheet_$tag');
      Navigator.of(tester.element(find.byType(TextField).last)).pop();
      await placeSheet;
      final methodSheet = showMethodSheet(tester.element(find.byType(Scaffold).last));
      await tester.pump(const Duration(seconds: 1));
      await take('12h_method_sheet_$tag');
      Navigator.of(tester.element(find.byType(SwitchListTile).last)).pop();
      await methodSheet;
      s.settings.setRemindSalah('wird', null);
      s.settings.prayerPlace = null;
      await tester.pump(const Duration(seconds: 1));
      router.go('/');
      await tester.pump(const Duration(seconds: 1));
      await take('12c_home_wird_$tag');
      s.wird.goal = null;

      // mistake checking closed for now (the server's "mistakes_soon"): asked for, it is coming soon
      s.library.mistakesSoon = true;
      final soonSheet = showMistakesSoon(tester.element(find.byType(Scaffold).last));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(tOf(lang).mistakesComingTitle), findsOneWidget);
      await take('12e_mistakes_soon_$tag');
      await tester.tap(find.byType(FilledButton).last);
      await tester.pump(const Duration(seconds: 1));
      await soonSheet;
      s.library.mistakesSoon = false;

      // memorization: the plans, a new one, today's lesson (listening, then from memory), the achievements
      final plan = s.plans.plans.first;
      // more plans than the screen holds: a hint that there is more below, which scrolls on
      final more = [
        for (final sura in [18, 67])
          (await tester.runAsync(() => s.plans.add(
              preset: 'own', parts: [Part(sura, 1, index.ayahCount(sura))], perDay: 4, reciter: s.settings.reciter)))!,
      ];
      router.go('/plans');
      await tester.pump(const Duration(seconds: 1));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byIcon(Icons.keyboard_arrow_down_rounded), findsOneWidget);
      await take('13_plans_$tag');
      await tester.tap(find.byIcon(Icons.keyboard_arrow_down_rounded));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100)); // the list scrolling on, frame by frame
      }
      await take('13a_plans_scrolled_$tag');
      for (final p in more) {
        await tester.runAsync(() => s.plans.remove(p.id));
      }
      router.go('/plans/new');
      await tester.pump(const Duration(seconds: 1));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100)); // the page built and slid in
      }
      await take('13b_new_plan_$tag');
      // the plan page's list: [f] brought to [align] of it
      final planList = find.descendant(of: find.byType(ListView).last, matching: find.byType(Scrollable)).first;
      Future<void> reach(Finder f, double align) async {
        await tester.scrollUntilVisible(f, 200, scrollable: planList);
        await tester.runAsync(() => Scrollable.ensureVisible(tester.element(f), alignment: align));
        await tester.pump(const Duration(milliseconds: 300));
      }

      // the way of memorizing, last, folded: opened (the ready ways), linked parts chosen (its steps on the plan's
      // first lesson under them)
      await reach(find.byKey(const ValueKey('way')), 0.1);
      await tester.tap(find.byKey(const ValueKey('way')));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await take('13b00_new_plan_way_$tag');
      await reach(find.text(tOf(lang).wayLinked), 0.4);
      await tester.tap(find.text(tOf(lang).wayLinked));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.drag(find.byType(ListView).last, const Offset(0, -300));
      await tester.pump(const Duration(milliseconds: 300));
      await take('13b0_new_plan_way_linked_$tag');
      // a way of the reader's own made from it: its numbered parts, a number typed (more than its most is its most),
      // the steps as they will be
      await reach(find.byKey(const ValueKey('way-new')), 0.4);
      await tester.tap(find.byKey(const ValueKey('way-new')));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100)); // the page built and slid in
      }
      final listens = find.descendant(of: find.byKey(const ValueKey('listen')), matching: find.byType(TextField));
      await tester.ensureVisible(listens);
      await tester.enterText(listens, '99');
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.widget<TextField>(listens).controller!.text, '$maxListens');
      await tester.enterText(listens, '3');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.drag(find.byType(ListView).last, const Offset(0, 3000));
      await tester.pump(const Duration(milliseconds: 300));
      await take('13b01_way_new_$tag');
      // the steps on its example: a tap on the button above Save
      await tester.tap(find.byKey(const ValueKey('preview')));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await take('13b02_way_new_steps_$tag');
      Navigator.of(tester.element(find.byType(WayExample))).pop();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.byTooltip(tOf(lang).wayGuideTitle));
      await tester.pump(const Duration(milliseconds: 600));
      await take('13b03_way_guide_$tag');
      Navigator.of(tester.element(find.text(tOf(lang).howPlansOk))).pop();
      await tester.pump(const Duration(milliseconds: 500));
      Navigator.of(tester.element(find.byType(WayScreen))).pop(); // left unsaved
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await reach(find.text(tOf(lang).wayWhole), 0.4);
      await tester.tap(find.text(tOf(lang).wayWhole));
      await tester.pump(const Duration(milliseconds: 300));
      await reach(find.byKey(const ValueKey('way')), 0.4);
      await tester.tap(find.byKey(const ValueKey('way'))); // folded again
      await tester.pump(const Duration(milliseconds: 600));
      await tester.drag(find.byType(ListView).last, const Offset(0, 3000)); // back to the top
      await tester.pump(const Duration(milliseconds: 300));
      // what to learn: a juz (from its end, if chosen), or juzs from one to another, how many ayahs that is
      await tester.scrollUntilVisible(find.text(tOf(lang).planScopeJuz), 100,
          scrollable: find.descendant(of: find.byType(ListView).last, matching: find.byType(Scrollable)).first);
      await tester.runAsync(() => Scrollable.ensureVisible(tester.element(find.text(tOf(lang).planScopeJuz)), alignment: 0.4));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text(tOf(lang).planScopeJuz));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(tOf(lang).planJuzBack), findsOneWidget);
      await take('13b1_new_plan_juz_$tag');
      await tester.tap(find.text(tOf(lang).planScopeJuzs));
      await tester.pump(const Duration(milliseconds: 300));
      await take('13b2_new_plan_juzs_$tag');
      // pages from one to another (each with the surah it begins with), two pages a day
      await tester.runAsync(() => Scrollable.ensureVisible(tester.element(find.text(tOf(lang).planScopePages).first), alignment: 0.3));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text(tOf(lang).planScopePages).first);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const ValueKey('fromPage')), findsOneWidget);
      await tester.runAsync(() => Scrollable.ensureVisible(tester.element(find.text(tOf(lang).planByPages)), alignment: 0.4));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text(tOf(lang).planByPages));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.descendant(
          of: find.ancestor(of: find.text(tOf(lang).planPagesLabel), matching: find.byType(Row)).first,
          matching: find.byIcon(Icons.add_circle_outline_rounded)));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.drag(find.byType(ListView).last, const Offset(0, -200));
      await tester.pump(const Duration(milliseconds: 300));
      await take('13b3_new_plan_pages_$tag');
      await tester.tap(find.text(tOf(lang).planByAyahs));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.drag(find.byType(ListView).last, const Offset(0, 3000)); // back to the top
      await tester.pump(const Duration(milliseconds: 300));
      await reach(find.text(tOf(lang).planScopeSurah), 0.4);
      await tester.tap(find.text(tOf(lang).planScopeSurah));
      await tester.pump(const Duration(milliseconds: 300));
      // the ready plans, folded at the bottom: opened (Juz Amma started already, its progress shown)
      await tester.drag(find.byType(ListView).last, const Offset(0, -3000));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(tOf(lang).planOrReady), findsOneWidget, reason: 'apart from making one\'s own');
      await take('13c0_new_plan_ready_folded_$tag');
      await tester.tap(find.byKey(const ValueKey('ready')));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.drag(find.byType(ListView).last, const Offset(0, -3000));
      await take('13c_new_plan_end_$tag');
      router.go('/plans/${plan.id}/edit'); // a plan changed: its practice and pace, its ayahs as they are
      await tester.pump(const Duration(seconds: 1));
      await take('13c3_edit_plan_$tag');
      router.go('/plans/${plan.id}/lesson');
      await tester.pump(const Duration(seconds: 1));
      await take('13d_lesson_listen_$tag');
      final steps = (plan.listened, plan.repeated);
      // the steps: listening (the next step under it), repeating (the step before and the next)
      for (final (listened, name) in [(0, 'listen'), (plan.listens, 'repeat')]) {
        plan
          ..listened = listened
          ..repeated = 0;
        router.go('/plans');
        await tester.pump(const Duration(seconds: 1));
        router.go('/plans/${plan.id}/lesson');
        await tester.pump(const Duration(seconds: 1));
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 100)); // the page built and slid in
        }
        await take('13d2_lesson_${name}_$tag');
      }
      // the step's card over the page (not begun): the text asked for
      expect(find.byKey(const ValueKey('introGo')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('introText')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const ValueKey('introGo')), findsNothing);
      // a tap on the page: the text only (the steps, the title and the controls hidden), another tap: all back
      await tester.tapAt(const Offset(180, 300));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(MicButton), findsNothing);
      await take('13d3_lesson_full_$tag');
      await tester.tapAt(const Offset(180, 300));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(MicButton), findsOneWidget);
      // the phone on its side: the page the whole height, the steps and the controls beside it
      tester.view.physicalSize = const Size(2340, 1080);
      tester.view.padding = const FakeViewPadding(top: 72, right: 144);
      await tester.pump(const Duration(milliseconds: 500));
      await take('13d4_lesson_sideways_$tag');
      expect(tester.getRect(find.byType(MicButton)).left, lang == 'ar' ? lessThan(300) : greaterThan(400));
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.padding = const FakeViewPadding(top: 72, bottom: 48);
      await tester.pump(const Duration(milliseconds: 500));
      // a lesson in linked parts (a page): the step it is at, of all, the lesson's other words faded; its steps listed;
      // an ayah held while repeating: its sheet (heard alone, its tafsir)
      final parted = (await tester.runAsync(() => s.plans.add(
          preset: 'own',
          parts: const [Part(67, 1, 30)],
          perDay: 12,
          reciter: s.settings.reciter,
          method: readyMethods.firstWhere((m) => m.id == 'linked'))))!;
      router.go('/plans/${parted.id}/lesson');
      await tester.pump(const Duration(seconds: 1));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.descendant(of: find.byKey(const ValueKey('steps')), matching: find.text(tOf(lang).stepListenPart(1))), findsOneWidget);
      await take('13d5_lesson_part_listen_$tag');
      // its parts, as the reader wants them: «عدّل المقاطع»
      await tester.tap(find.byKey(const ValueKey('partsEdit')));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byKey(const ValueKey('part.2')), findsOneWidget);
      await take('13d5a_lesson_parts_edit_$tag');
      // more parts (cut evenly), then one cut joined again by its dot
      await tester.tap(find.byKey(const ValueKey('parts.more')));
      await tester.pump(const Duration(milliseconds: 400));
      await take('13d5b_lesson_parts_more_$tag');
      final cut = find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key as ValueKey<String>).value.startsWith('cut.'));
      final firstCut = cutLesson(index, lessonWords(index, parted.current!), parted.method.copyWith(size: 4)).first.$2;
      expect(cut, findsWidgets);
      await tester.tap(find.byKey(ValueKey('cut.$firstCut')));
      await tester.pump(const Duration(milliseconds: 400));
      await take('13d5c_lesson_parts_joined_$tag');
      Navigator.of(tester.element(find.byKey(const ValueKey('parts.save')))).pop();
      await tester.pump(const Duration(milliseconds: 500));
      final partSteps = stepsOf(parted.method, index, lessonWords(index, parted.current!));
      await tester.runAsync(() => s.plans.goStep(parted, partSteps, 4)); // parts 1-2 together
      await tester.pump(const Duration(milliseconds: 500));
      await take('13d6_lesson_parts_linked_$tag');
      await tester.tap(find.textContaining(tOf(lang).stepOf(5, partSteps.length)));
      await tester.pump(const Duration(milliseconds: 600));
      await take('13d7_lesson_steps_$tag');
      Navigator.of(tester.element(find.text(tOf(lang).stepsAll))).pop();
      await tester.pump(const Duration(milliseconds: 500));
      tester.widget<LessonText>(find.byType(LessonText)).onHold!(index.firstWord(67, 2)!);
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text(tOf(lang).listenAyah), findsOneWidget);
      await take('13d8_lesson_hold_$tag');
      Navigator.of(tester.element(find.text(tOf(lang).listenAyah))).pop();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.runAsync(() => s.plans.remove(parted.id));
      await tester.runAsync(() => s.plans.skipSteps(plan));
      router.go('/plans/${plan.id}/review/1'); // a review: from memory, a word peeked at (a star less)
      await tester.pump(const Duration(seconds: 1));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100)); // the page built and slid in
      }
      // a hidden word tapped: the full screen, never the word (nor a star); held: the word, for a star
      final hiddenWord = find.text(index.q.text[index.firstWord(plan.lessons[1].sura, 1)! + 2]).first;
      await tester.tap(hiddenWord);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(AppBar), findsNothing, reason: 'tapped: the full screen');
      await tester.tap(hiddenWord);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(AppBar), findsOneWidget);
      expect(find.byIcon(Icons.star_rounded), findsNWidgets(3), reason: 'no star lost');
      // held: the word or its whole ayah, asked; a word: a star less
      await tester.longPress(hiddenWord);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const ValueKey('peek.ayah')), findsOneWidget);
      await take('13e1_peek_ask_$tag');
      await tester.tap(find.byKey(const ValueKey('peek.word')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byIcon(Icons.star_rounded), findsNWidgets(2), reason: 'held: seen, a star less');
      // no limit in a review: an ayah shown, another star (10 words or 3 ayahs: none left)
      await tester.longPress(find.text(index.q.text[index.firstWord(plan.lessons[1].sura, 1)! + 3]).first);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const ValueKey('peek.ayah')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byIcon(Icons.star_rounded), findsNWidgets(2), reason: 'a word and an ayah: 13 of 30 points');
      await take('13e_review_recite_$tag');
      // reciting: the marker where the reader is, on the words heard (the others hidden, their places kept)
      await tester.tap(find.byType(MicButton));
      // no microphone here: its failure settled first, however long it takes
      for (var i = 0; i < 40 && (s.recitation.error == null || s.recitation.status != Status.idle); i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pump(const Duration(milliseconds: 500));
      s.recitation.dismissError();
      s.recitation.debugState(Status.mic, Tracking.device);
      final l1 = index.firstWord(plan.lessons[1].sura, 1)!;
      s.recitation.debugTake(Interim(word: l1 + 3, hasSaid: true, said: (l1, l1 + 3)), fromServer: false);
      await tester.pump(const Duration(milliseconds: 500));
      await take('13e2_review_marker_$tag');
      // reciting: no title, no steps, the controls smaller under the page (as on the Quran page, never over the
      // text); a tap beside the words hides them too (the page alone), another shows them again; on its side too
      expect(find.byType(AppBar), findsNothing);
      expect(find.byType(MicButton), findsOneWidget);
      await tester.tapAt(const Offset(180, 500));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(MicButton), findsNothing, reason: 'tapped: the page alone');
      expect(find.byType(AppBar), findsNothing);
      await take('13e2b_review_marker_bars_$tag');
      await tester.tapAt(const Offset(180, 500));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(MicButton), findsOneWidget);
      expect(find.byType(AppBar), findsNothing);
      tester.view.physicalSize = const Size(2340, 1080);
      tester.view.padding = const FakeViewPadding(top: 72, right: 144);
      await tester.pump(const Duration(milliseconds: 500));
      await take('13e3_review_marker_sideways_$tag');
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.padding = const FakeViewPadding(top: 72, bottom: 48);
      await tester.pump(const Duration(milliseconds: 500));
      // paused: the bars back, the button says «go on» (a play sign), the last word heard still lit
      await tester.tap(find.byType(MicButton));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      s.recitation.debugState(Status.idle);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(AppBar), findsOneWidget);
      expect(find.text(tOf(lang).resume), findsOneWidget);
      expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
      await take('13e4_review_paused_$tag');
      s.recitation.clear();
      plan.listened = steps.$1;
      plan.repeated = steps.$2;
      router.go('/achievements');
      await tester.pump(const Duration(seconds: 1));
      await take('13f_achievements_$tag');
      celebrate(tester.element(find.byType(Scaffold).last),
          title: lang == 'ar' ? 'حفظت سورة الإخلاص' : 'You learned Al-Ikhlas',
          stars: 2,
          points: 35,
          badges: ['first_lesson'],
          note: AppLocalizations.of(tester.element(find.byType(Scaffold).last)).lessonClean); // as a lesson does
      await tester.pump(const Duration(milliseconds: 1500));
      await take('13g_celebrate_$tag');
      Navigator.of(tester.element(find.byType(Dialog))).pop();
      await tester.pump(const Duration(milliseconds: 500));
      router.go('/');
      await tester.pump(const Duration(seconds: 1));
      await take('13h_home_plan_$tag');
      // the review: juz 30 memorized long ago, al-Mulk lately (the recent past); today's, then what is memorized, how
      // much a day, the review days; adding more; how it works
      await tester.runAsync(() async {
        await s.plans.addMemorized(juzParts(index, 30, 30), recent: false);
        await s.plans.addMemorized([Part(67, 1, index.ayahCount(67))], recent: true,
            now: DateTime.now().subtract(const Duration(days: 1)));
      });
      router.go('/review');
      await tester.pump(const Duration(seconds: 1));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await take('13i_review_$tag');
      // the setup, folded under today's review: opened (on top then)
      await tester.scrollUntilVisible(find.text(tOf(lang).revSetup), 200,
          scrollable: find.descendant(of: find.byType(ReviewScreen), matching: find.byType(Scrollable)).first);
      await tester.tap(find.text(tOf(lang).revSetup));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await take('13i1_review_mine_$tag');
      final reviewList = find.descendant(of: find.byType(ReviewScreen), matching: find.byType(Scrollable)).first;
      await tester.drag(reviewList, const Offset(0, -700));
      await tester.pump(const Duration(milliseconds: 500));
      await take('13i2_review_amount_$tag');
      await tester.drag(reviewList, const Offset(0, 3000));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.byKey(const ValueKey('revAdd')));
      await tester.pump(const Duration(milliseconds: 800));
      await take('13i3_review_add_$tag');
      Navigator.of(tester.element(find.text(tOf(lang).revAddTitle))).pop();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.descendant(of: find.byType(AppBar), matching: find.byTooltip(tOf(lang).revHowTitle)));
      await tester.pump(const Duration(milliseconds: 800));
      await take('13i4_review_how_$tag');
      Navigator.of(tester.element(find.text(tOf(lang).howPlansOk))).pop();
      await tester.pump(const Duration(milliseconds: 500));
      // the setup's end: «save» folds it, today's review in sight under it
      final save = find.byKey(const ValueKey('revSetupSave'));
      await tester.scrollUntilVisible(save, 300, scrollable: reviewList);
      await tester.pump(const Duration(milliseconds: 300));
      await take('13i5_review_save_$tag');
      expect(find.text(tOf(lang).revToday), findsNothing, reason: 'the setup open: today\'s review after it is saved');
      await tester.tap(save);
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byKey(const ValueKey('revAdd')), findsNothing, reason: 'folded');
      expect(find.text(tOf(lang).revToday), findsOneWidget);
      await take('13i6_review_saved_$tag');
      for (final id in {for (final p in s.plans.hifz.portions) p.together}) {
        await tester.runAsync(() => s.plans.removeMemorized(id));
      }
      router.go('/');
      await tester.pump(const Duration(seconds: 1));

      // the account page with the day's checking time (some left, then used up; nothing of it while checking is closed);
      // the Quran page waiting in line for the judge, then checking stopped (the day's minutes used up) while
      // following goes on
      final today = DateTime.now();
      final midnight = DateTime(today.year, today.month, today.day + 1).toIso8601String();
      void minutes(double left) =>
          s.checking.apply({'limits': {'minutes_day': 60}, 'left': {'minutes': left}, 'resets': midnight});
      minutes(35);
      router.go('/account');
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(milliseconds: 500)); // the page on stage once its transition is done
      expect(find.text(tOf(lang).checkingToday), findsOneWidget);
      await take('15a_account_time_$tag');
      minutes(0);
      await tester.pump(const Duration(milliseconds: 500));
      await take('15b_account_time_used_$tag');
      s.library.mistakesSoon = true;
      s.library.notifyListeners();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text(tOf(lang).checkingToday), findsNothing);
      s.library.mistakesSoon = false;
      s.library.notifyListeners();
      minutes(35);
      s.settings.checkMistakes = true;
      router.go(quranAddress(word: index.startWord(2, 1)));
      await tester.pump(const Duration(seconds: 1));
      s.recitation.debugToServer = true;
      s.recitation.debugState(Status.mic, Tracking.device);
      s.recitation.debugLine({'type': 'queue', 'position': 3, 'wait_s': 40});
      await tester.pump(const Duration(milliseconds: 500));
      await take('15d_queue_$tag');
      s.recitation.debugLine({'type': 'following', 'why': 'limit', 'resets': midnight});
      await tester.pump(const Duration(milliseconds: 500));
      await take('15e_check_off_$tag');
      s.recitation.debugState(Status.idle);
      s.recitation.debugToServer = false;
      s.recitation.clear();
      // a mistake: its sheet (a close button; "report this verdict"), and the report's form
      s.recitation.debugToServer = true;
      s.recitation.debugState(Status.mic, Tracking.device);
      final a2 = index.firstWord(2, 2)!;
      s.recitation.debugTake(Message.fromJson({
        'type': 'piece', 't0': 0.0, 't1': 2.0, 'w0': a2, 'w1': a2 + 1,
        'words': [
          {'w': a2, 'v': 'ok', 't0': 0.1, 't1': 0.8},
          {'w': a2 + 1, 'v': 'letter', 'kind': 'letter', 'exp': index.q.text[a2 + 1], 'got': 'ٱلْكِتَٰبَ', 'conf': 72, 't0': 0.9, 't1': 1.6},
        ],
      })!);
      final v = s.recitation.verdicts[a2 + 1]!;
      final nav2 = router.routerDelegate.navigatorKey;
      showWordSheet(nav2.currentContext!, s.recitation, WordOf(v, index.q.text[a2 + 1]));
      await take('15f_word_report_$tag');
      await tester.tap(find.text(tOf(lang).reportThis).last);
      await take('15g_report_form_$tag');
      nav2.currentState!.pop();
      await tester.pump(const Duration(milliseconds: 500));
      nav2.currentState!.pop();
      await tester.pump(const Duration(milliseconds: 500));
      s.recitation.mode = Mode.follow; // ended without its result sheet (not this picture's)
      s.recitation.debugState(Status.idle);
      s.recitation.debugToServer = false;
      s.recitation.clear();
      await tester.pump(const Duration(milliseconds: 500));
      // a review recited from memory with mistakes checked: the option in the dock, then the verdicts on the
      // text (a tashkeel mistake, an unsure word)
      s.settings.checkMistakes = true;
      router.go('/plans/${plan.id}/review/1');
      await tester.pump(const Duration(seconds: 1));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100)); // the page built and slid in
      }
      await take('15i_review_option_$tag');
      await tester.tap(find.byType(MicButton));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100))); // no server here
      await tester.pump(const Duration(milliseconds: 500));
      s.recitation.dismissError();
      s.recitation.debugToServer = true;
      s.recitation.debugState(Status.mic, Tracking.device);
      final r1 = index.firstWord(plan.lessons[1].sura, 1)!;
      s.recitation.debugTake(Message.fromJson({
        'type': 'piece', 't0': 0.0, 't1': 3.0, 'w0': r1, 'w1': r1 + 3,
        'words': [
          {'w': r1, 'v': 'ok', 't0': 0.1, 't1': 0.6},
          {'w': r1 + 1, 'v': 'tashkeel', 'kind': 'tashkeel', 'exp': index.q.text[r1 + 1], 'got': 'هُوِ', 't0': 0.7, 't1': 1.2},
          {'w': r1 + 2, 'v': 'ok', 't0': 1.3, 't1': 1.9},
          {'w': r1 + 3, 'v': 'unsure', 'kind': 'letter', 'exp': index.q.text[r1 + 3], 'got': 'أَحَدُ', 't0': 2.0, 't1': 2.6},
        ],
      })!);
      await tester.pump(const Duration(milliseconds: 500));
      await take('15j_review_mistakes_$tag');
      s.recitation.mode = Mode.follow;
      s.recitation.debugState(Status.idle);
      s.recitation.debugToServer = false;
      s.recitation.clear();
      router.go('/');
      await tester.pump(const Duration(seconds: 1));
      // every place at the judge taken; and the saved mistakes
      router.go(quranAddress(word: index.startWord(2, 1)));
      await tester.pump(const Duration(seconds: 1));
      s.recitation.debugToServer = true;
      s.recitation.debugState(Status.mic, Tracking.device);
      s.recitation.debugLine({'type': 'following', 'why': 'full'});
      await tester.pump(const Duration(milliseconds: 500));
      await take('16d_full_$tag');
      s.recitation.debugState(Status.idle);
      s.recitation.debugToServer = false;
      s.recitation.clear();
      MistakesScreen.debugData = _mistakes(index);
      router.go('/mistakes');
      await tester.pump(const Duration(seconds: 1));
      await take('16e_mistakes_$tag');
      await tester.dragFrom(const Offset(180, 600), const Offset(0, -460)); // down to the mistakes themselves
      await take('16f_mistakes_list_$tag');
      MistakesScreen.debugData = null;
      // the mutashabihat: 2:2 held on the Quran page, its similar ones from its sheet (8:3, 27:3, 31:3, the words that
      // differ marked); then the page from the dashboard, Al-Baqarah's, and in review mode (the similar ones hidden)
      router.go(quranAddress(word: index.startWord(2, 1)));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(milliseconds: 500)); // the page on stage once its transition is done
      unawaited(showAyahSheet(tester.element(find.byType(QuranScreen)),
          index: index, word: index.firstWord(2, 2)! + 1, onFromHere: () {}));
      await tester.pump(const Duration(milliseconds: 300));
      final mutButton = find.widgetWithIcon(OutlinedButton, Icons.compare_arrows_rounded);
      for (var i = 0; i < 40 && tester.widget<OutlinedButton>(mutButton).onPressed == null; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump(const Duration(milliseconds: 100));
      }
      await take('16m_ayah_sheet_mut_$tag');
      await tester.ensureVisible(mutButton);
      await tester.tap(mutButton);
      await tester.pump(const Duration(seconds: 1));
      await take('16n_mutashabihat_ayah_$tag');
      expect(find.byType(MutashabihatScreen), findsNothing, reason: 'in a sheet, as the tafsir');
      // 27:3 among them, as the Warsh 6236 Mushaf prints it
      final w27 = index.firstWord(27, 3)! + 2;
      expect(find.byWidgetPredicate((w) => w is QuranStrip && w.from <= w27 && w.to >= w27), findsWidgets);
      // the whole surah's: their page
      await tester.ensureVisible(find.byKey(const ValueKey('mutWholeSurah')));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const ValueKey('mutWholeSurah')), warnIfMissed: true);
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(find.byType(MutashabihatScreen), findsOneWidget);
      router.go('/mutashabihat');
      await tester.pump(const Duration(seconds: 1));
      await take('16o_mutashabihat_$tag');
      await tester.tap(find.byType(SwitchListTile));
      await take('16p_mutashabihat_review_$tag');
      expect(find.widgetWithIcon(OutlinedButton, Icons.visibility_rounded), findsWidgets);
      // تحدّيات الحفظ: the page (what I memorize, today's challenge, the games, the ayahs
      // to review, the badges), what I memorize, a game's sheet; a passage from memory (heard, a word peeked at,
      // finished early: the result); a round (right, then words elsewhere: wrong, told where); a look-alike recited
      // (told as such); an ayah placed by tapping
      Future<void> slide() async {
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100)); // the page built and slid in
        }
      }

      Future<void> micOn() async {
        await tester.tap(find.byType(MicButton));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100))); // no microphone here
        await tester.pump(const Duration(milliseconds: 300)); // ...its failure settled
        s.recitation.dismissError();
        s.recitation.debugState(Status.mic, Tracking.device);
      }

      s.challenges.range = const MemoRange([Span.surah(1), Span.juz(30), Span.surah(2)]);
      if (s.challenges.weakSpots.isEmpty) {
        s.challenges.played(Game.nextAyah, 70, weak: [(78, 3), (2, 2)], answers: [Answered.right, Answered.wrong]);
      }
      router.go('/');
      await slide();
      router.go('/challenges');
      await slide();
      expect(find.text(tOf(lang).chHidden), findsOneWidget);
      await take('18b_challenges_$tag');
      await tester.tap(find.byTooltip(tOf(lang).howChTitle));
      await slide();
      await take('18b1_challenges_how_$tag');
      Navigator.of(tester.element(find.text(tOf(lang).howPlansOk))).pop();
      await slide();
      await tester.dragFrom(const Offset(180, 600), const Offset(0, -1600)); // the ayahs to review, the badges
      await slide();
      await take('18c_challenges_end_$tag');
      unawaited(showMemoRange(tester.element(find.byType(Scaffold).last)));
      await slide();
      await take('18d_range_$tag');
      Navigator.of(tester.element(find.byType(BottomSheet))).pop();
      await slide();
      unawaited(showGameSetup(tester.element(find.byType(Scaffold).last), Game.hidden));
      await slide();
      await take('18e_setup_hidden_$tag');
      Navigator.of(tester.element(find.byType(BottomSheet))).pop();
      await slide();
      // a passage: An-Naba 1-11 on medium (each ayah's first word shown)
      final n1 = index.firstWord(78, 1)!;
      router.go(GameSetup(Game.hidden, Level.medium, 1, const [Span.ayahs(78, 1, 78, 11)]).address);
      await slide();
      expect(find.text(tOf(lang).chHidden), findsOneWidget);
      await take('18f_hidden_$tag');
      await micOn();
      s.recitation.debugTake(Interim(word: n1 + 8, hasSaid: true, said: (n1, n1 + 8)), fromServer: false);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.longPress(find.text(index.q.text[n1 + 13]).first); // ayah 4's second word: hidden
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byIcon(Icons.visibility_rounded), findsOneWidget); // one word peeked at, counted
      await take('18g_hidden_reciting_$tag');
      s.recitation.debugState(Status.idle);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text(tOf(lang).chFinish));
      await slide();
      expect(find.text(tOf(lang).chBackToChallenges), findsOneWidget);
      await take('18h_result_$tag');
      await tester.tap(find.text(tOf(lang).chBackToChallenges));
      await slide();
      s.recitation.clear();
      // a round: the next ayah, three questions drawn as the test draws them
      final juz30 = const MemoRange([Span.juz(30)]).words(index);
      final qs = (await tester.runAsync(() => questions(index, s.mutashabihat, juz30, Game.nextAyah, 3, 7)))!;
      router.go(GameSetup(Game.nextAyah, Level.medium, 3, const [Span.juz(30)], seed: 7).address);
      await slide();
      expect(find.text(tOf(lang).chAskNext), findsOneWidget);
      await take('18i_round_$tag');
      await micOn();
      // the ayah recited to its end
      s.recitation.debugTake(Interim(word: qs[0].target.$2, hasSaid: true, said: (qs[0].target.$1, qs[0].target.$2)),
          fromServer: false);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(tOf(lang).chRight), findsOneWidget);
      await take('18j_round_right_$tag');
      await tester.tap(find.text(tOf(lang).next));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await slide();
      s.recitation.dismissError();
      s.recitation.clear();
      s.recitation.debugState(Status.mic, Tracking.device);
      final far = index.firstWord(2, 40)!;
      s.recitation.debugTake(Interim(word: far + 3, hasSaid: true, said: (far, far + 3)), fromServer: false);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining(tOf(lang).chWrongAt('').trim()), findsOneWidget);
      await take('18k_round_wrong_$tag');
      s.recitation.debugState(Status.idle);
      s.recitation.clear();
      // a look-alike: Al-Anfal 3 asked, Al-Baqarah 2 recited (its own words)
      final sim = const MemoRange([Span.surah(8)]).words(index);
      final sq = (await tester.runAsync(() => questions(index, s.mutashabihat, sim, Game.similar, 5, 3)))!;
      final asked = sq.indexWhere((x) => x.alike.isNotEmpty);
      expect(asked, isNonNegative);
      router.go(GameSetup(Game.similar, Level.medium, 5, const [Span.surah(8)], seed: 3).address);
      for (var i = 0; i < 40 && find.text(tOf(lang).chAskSimilar).evaluate().isEmpty; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50))); // the look-alikes read
        await tester.pump(const Duration(milliseconds: 100));
      }
      await slide();
      await take('18l_similar_$tag');
      if (asked == 0) {
        await micOn();
        final (m0, _) = sq[0].alike.first;
        s.recitation.debugTake(Interim(word: m0 + 4, hasSaid: true, said: (m0 + 1, m0 + 4)), fromServer: false);
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.textContaining(tOf(lang).chWrongAlike('').trim()), findsOneWidget);
        await take('18m_similar_alike_$tag');
        s.recitation.debugState(Status.idle);
        s.recitation.clear();
      }
      // an ayah to place: its surah, by a tap
      router.go(GameSetup(Game.whereIs, Level.easy, 3, const [Span.juz(30)], seed: 5).address);
      await slide();
      expect(find.text(tOf(lang).chWhichSurah), findsOneWidget);
      await take('18n_where_$tag');
      await tester.tap(find.byType(OutlinedButton).first);
      await tester.pump(const Duration(milliseconds: 300));
      await take('18o_where_answered_$tag');
      router.go('/');
      await slide();
      // for the website: Al-Fatiha recited from memory and checked (made up, as the reader's progress): a letter heard as
      // another (the ض of ٱلضَّآلِّينَ as a د), a fatha heard as a damma (أَنْعَمْتَ), a word it is not sure of; the
      // result, then the word's sheet: what was expected, and what was heard
      s.settings.checkMistakes = true;
      final f0 = index.startWord(1, 1)!;
      router.go(quranAddress(word: f0));
      await tester.pump(const Duration(seconds: 1));
      String bare(String w) => w.replaceAll(RegExp('[\u064B-\u065F\u0670\u06D6-\u06ED]'), '').replaceAll('ٱ', 'ا');
      final fatiha = [for (var w = f0; w < index.q.text.length && index.q.sura[w] == 1; w++) w];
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
      var at = 0.0;
      for (final ayah in {for (final w in fatiha) index.q.ayah[w]}) {
        final ws = fatiha.where((w) => index.q.ayah[w] == ayah).toList();
        s.recitation.debugTake(Message.fromJson({
          'type': 'piece', 't0': at, 't1': at + ws.length * 0.6, 'w0': ws.first, 'w1': ws.last,
          'words': [for (final (i, w) in ws.indexed) verdict(w, at + i * 0.6)],
        })!);
        at += ws.length * 0.6 + 0.8;
      }
      await tester.pump(const Duration(milliseconds: 500));
      await take('16g_check_page_$tag');
      s.recitation.debugState(Status.idle); // it ends: the result comes up
      await tester.pump(const Duration(seconds: 1));
      await take('16h_check_result_$tag');
      final nav4 = router.routerDelegate.navigatorKey;
      showWordSheet(nav4.currentContext!, s.recitation, WordOf(s.recitation.verdicts[dal]!, index.q.text[dal]));
      await take('16i_check_word_$tag');
      nav4.currentState!.pop(); // the word's sheet
      await tester.pump(const Duration(milliseconds: 500));
      nav4.currentState!.pop(); // the result
      await tester.pump(const Duration(milliseconds: 500));
      s.recitation.mode = Mode.follow;
      s.recitation.debugToServer = false;
      s.recitation.clear();
      s.settings.checkMistakes = false;
      router.go('/');
      await tester.pump(const Duration(seconds: 1));

      s.account.debugProfile = null;
      s.settings.guestOk = true; // a guest
      router.go('/stats');
      await tester.pump(const Duration(seconds: 1));
      await take('11d_stats_guest_$tag');
      // the email confirmed while the email screen waits for it (the reader back from the mail): it closes by itself,
      // signed in (once Firebase says so the card is gone at once: the screen itself goes on, not the card)
      router.go('/account');
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text(tOf(lang).signInEmail));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      s.account.debugUnconfirmed = 'reader@gmail.com'; // the account just made
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.descendant(of: find.byType(EmailScreen), matching: find.byType(ConfirmEmail)), findsOneWidget);
      s.account.debugProfile = (lang == 'ar' ? 'عبد الله' : 'Abdullah', 'reader@gmail.com'); // confirmed
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300))); // the server asked
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(EmailScreen), findsNothing);
      expect(router.state.matchedLocation, '/account');
      s.account.debugProfile = null;
      await tester.pump(const Duration(milliseconds: 300));
    }
    // a reader of long standing: their statistics added up in the background, a dot meanwhile on the dashboard
    final long = StringBuffer();
    for (var i = 0; i < 160; i++) {
      final w0 = (i * 487) % (index.length - 400);
      final began = DateTime.now().subtract(Duration(days: 160 - i));
      long.writeln(jsonEncode(Session.of(began, 'follow', 'warsh', 300, [for (var w = w0; w < w0 + 300; w++) w]).toJson()));
    }
    File('${activityDir.path}/debug.jsonl').writeAsStringSync(long.toString());
    s.account.debugProfile = ('Abdullah', 'reader@example.com');
    router.go('/');
    for (var i = 0; i < 100 && s.activity.sessions.length < 160; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20))); // the file read (real I/O)
      await tester.pump();
    }
    await tester.tap(find.byKey(const ValueKey('homePart0'))); // today's part: the wird and the statistics
    await tester.pump(const Duration(milliseconds: 500));
    expect(s.activity.statsReady, isFalse);
    expect(find.byType(LoadingDot), findsWidgets);
    await take('10e_home_stats_loading');
    for (var i = 0; i < 200 && !s.activity.statsReady; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50))); // the background isolate
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(LoadingDot), findsNothing);
    await take('10f_home_stats_ready');
    s.account.debugProfile = null;
    await tester.pump(const Duration(milliseconds: 300));

    // a computer's browser: the app in the middle, the window around it in the app's colors
    tester.view.physicalSize = const Size(1880, 900);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = FakeViewPadding.zero;
    for (final theme in [ThemeMode.dark, ThemeMode.light]) {
      s.settings.themeMode = theme;
      router.go(quranAddress(word: index.startWord(1, 1)));
      await tester.pump(const Duration(seconds: 1));
      await take('14_wide_${theme.name}');
    }
    router.go('/');
    await tester.pump(const Duration(seconds: 1));

    Future<void> settle() async {
      for (var i = 0; i < 10; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    // the pages swiped, as a book's (the default; the text too): the next one from the left
    s.settings.locale = const Locale('en');
    s.settings.themeMode = ThemeMode.light;
    s.settings.swipePages = true;
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    tester.view.padding = const FakeViewPadding(top: 72, bottom: 48);
    router.go(quranAddress(word: index.startWord(2, 6)));
    await settle();
    expect(find.byType(PageView), findsOneWidget);
    await take('17a_swipe_text');
    await tester.drag(find.byType(PageView), const Offset(300, 0));
    await settle();
    // the next page (its number in the top bar)
    expect(find.descendant(of: find.byType(AppBar), matching: find.textContaining(enT.pageN(4))), findsOneWidget);
    await take('17a2_swipe_text_next');

    // a phone on its side (its own bar on the right): its whole width, each page as wide as the screen, swiped or
    // scrolled down; the page images two side by side too, if chosen
    tester.view.physicalSize = const Size(2340, 1080);
    tester.view.padding = const FakeViewPadding(top: 72, right: 144);
    final mushafs = [MushafKind.font, for (final k in imageMushafs.keys) if (k.offered) k];
    for (final kind in mushafs) {
      s.settings.mushaf = kind.name;
      await settle();
      for (final swipe in [true, false]) {
        s.settings.swipePages = swipe;
        for (final two in kind == MushafKind.font ? [false] : [false, true]) {
          s.settings.landscapeTwo = two;
          router.go(quranAddress(word: index.startWord(2, 6)));
          await settle();
          expect(find.byType(PageView), swipe ? findsOneWidget : findsNothing);
          await take('17_sideways_${kind.name}_${swipe ? 'swipe' : 'scroll'}_${two ? 'two' : 'one'}');
        }
      }
    }
    // the reading mode's sheet: its parts side by side (the page images' two pages offered with them only)
    s.settings.landscapeTwo = false;
    s.settings.swipePages = true;
    await settle();
    await tester.tap(find.byIcon(Icons.menu_book_rounded).first);
    await take('17b_sideways_reading_mode');
    expect(find.text(enT.turnUpright), findsOneWidget);
    expect(find.text(enT.sidewaysTwo), findsOneWidget);
    await tester.tap(find.text(enT.pagesScroll), warnIfMissed: false); // the tile under its words
    await settle();
    expect(s.settings.swipePages, isFalse);
    s.settings.mushaf = MushafKind.font.name;
    s.settings.swipePages = true;
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.padding = const FakeViewPadding(top: 72, bottom: 48);
    router.go(quranAddress(word: index.startWord(2, 6)));
    await settle();
    await tester.tap(find.byIcon(Icons.menu_book_rounded).first);
    await take('17d_reading_mode');
    expect(find.text(enT.turnSideways), findsOneWidget);
    expect(find.text(enT.sidewaysTwo), findsNothing); // the text: one page as wide as the screen
    await tester.tapAt(const Offset(180, 100)); // the sheet closed
    router.go('/');
    await tester.pump(const Duration(seconds: 1));
  }, skip: data == null);
}
