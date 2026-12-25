// The adhkar and the learn part (the word meanings, the reasons of revelation, the poems, the hadiths): their files are whole and point to ayahs, words and verses that are there; every page opens and does what
// it is for. With TALQIN_SHOTS=<folder>, a picture of each (TALQIN_LANG=en, TALQIN_DARK=1, TALQIN_SMALL=1).
//   TALQIN_TEST_DATA=assets/riwayat/warsh flutter test test/learn_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/app.dart';
import 'package:talqin/data/api.dart';
import 'package:talqin/data/books.dart';
import 'package:talqin/data/learn.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/settings.dart';
import 'package:talqin/data/tafsir.dart';
import 'package:talqin/l10n/app_localizations.dart';
import 'package:talqin/recite/ear.dart';
import 'package:talqin/recite/listen.dart' show ReciterPlayer;
import 'package:talqin/recite/recitation.dart';
import 'package:talqin/services.dart';
import 'package:talqin/ui/learn_ui.dart';
import 'package:talqin/ui/screens/book_screen.dart';
import 'package:talqin/ui/widgets/common.dart';
import 'package:talqin/ui/widgets/sheet.dart';

final env = Platform.environment;
final data = env['TALQIN_TEST_DATA'], shots = env['TALQIN_SHOTS'];

Learn _files() => Learn(read: (name) => File('assets/learn/$name.json').readAsString());

void main() {
  late Services s;
  late AppLocalizations t;
  late List<AdhkarGroup> adhkar;
  late List<Poem> poems;
  late List<HadithChapter> hadiths;
  final shot = GlobalKey();

  Future<void> settle(WidgetTester tester, [int frames = 10]) async {
    for (var i = 0; i < frames; i++) {
      // the files read in [start], out of the test's clock: handed to the page in real time
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<Library> library() async {
    final dir = Directory.systemTemp.createTempSync('talqin_learn');
    addTearDown(() => dir.existsSync() ? dir.deleteSync(recursive: true) : null);
    for (final f in ['info.json', 'quran.json', 'sounds.json']) {
      if (File('$data/$f').existsSync()) File('$data/$f').copySync('${dir.path}/$f');
    }
    final l = Library(Api('http://localhost:9'), 'warsh', dir: dir);
    await l.open();
    return l;
  }

  Future<void> start(WidgetTester tester) async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.withData({
      'setupDone': true, 'aiNoticeHidden': true, 'locale': env['TALQIN_LANG'] ?? 'ar',
      'theme': env['TALQIN_DARK'] != null ? 'dark' : 'light',
      'share:guest': false, 'shareOff:guest': true, 'share:debug': false, 'shareOff:debug': true,
    });
    await tester.runAsync(() async {
      if (shots != null) {
        for (final (family, files) in [
          ('Almarai', ['assets/fonts/Almarai-Regular.ttf', 'assets/fonts/Almarai-Bold.ttf']),
          ('UthmanicWarsh', ['assets/fonts/uthmanic_warsh.ttf']),
          ('UthmanicWarshMaghribi', ['assets/fonts/uthmanic_warsh_maghribi.ttf']),
          ('UthmanicHafs', ['assets/fonts/uthmanic_hafs.ttf']),
          ('MaterialIcons', ['${env['FLUTTER_ROOT'] ?? '/opt/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']),
        ]) {
          final loader = FontLoader(family);
          for (final f in files) {
            loader.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
          }
          await loader.load();
        }
      }
      final settings = await Settings.load();
      final l = await library();
      final ear = Ear();
      s = Services(settings, l, ear, Recitation(settings, l, ear), dataDir: Directory('${(await l.dir).path}/data'), sync: false);
      s.account.debugProfile = ('Reader', 'r@example.com');
      await Future.wait([s.plans.ready, s.activity.ready]);
      // read before the pages ask (out of the test's clock)
      final learn = s.learn;
      await Future.wait([learn.words, learn.asbab, learn.surahs, s.tafsirs.surah('muyassar', 1), s.tafsirs.hafsOf('warsh', 1, 1, count: 7)]);
      (adhkar, poems, hadiths) = (await learn.adhkar, await learn.poems, await learn.hadiths);
    });
    tester.view.physicalSize = env['TALQIN_SMALL'] != null ? const Size(960, 1600) : const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    if (env['TALQIN_WIDE'] != null) {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
    }
    addTearDown(tester.view.reset);
    await tester.pumpWidget(RepaintBoundary(key: shot, child: TalqinApp(services: s, loader: false)));
    await settle(tester);
    t = AppLocalizations.of(tester.element(find.byType(Scaffold).first));
  }

  Future<void> go(WidgetTester tester, String to) async {
    router.go(to);
    await settle(tester, 12);
    expect(tester.takeException(), isNull, reason: to);
  }

  Future<void> take(WidgetTester tester, String name) async {
    if (shots == null) return;
    await tester.runAsync(() async {
      final ro = shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await ro.toImage(pixelRatio: 2);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      (File('$shots/$name.png')..createSync(recursive: true)).writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  Future<void> end(WidgetTester tester) async {
    s.recitation.debugState(Status.idle);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
  }

  test('the files: every ayah, word and verse they point to is there', () async {
    final index = (await library()).index!;
    final learn = _files();
    int wordsIn(int sura, int ayah) => ReciterPlayer.wordsOf(index, sura, ayah).length;

    for (final g in await learn.adhkar) {
      for (final d in g.items) {
        expect(d.times, greaterThan(0));
        expect(d.hadiths, isNotEmpty, reason: '${g.id}: ${d.text}');
        expect(d.text.isEmpty, d.quran.isNotEmpty);
        for (final q in d.quran) {
          expect(wordsIn(q.sura, q.from) > q.skip && wordsIn(q.sura, q.to) > 0, isTrue, reason: '$q');
        }
      }
    }
    final words = await learn.words;
    expect([for (var s = 1; s <= 114; s++) words.ayahs(s)].reduce((a, b) => a + b), 6236); // Hafs's count
    for (var s = 1; s <= 114; s++) {
      for (var a = 1; a <= words.ayahs(s); a++) {
        expect(words.text(s, a), isNotEmpty);
        expect(words.words(s, a).every((w) => w.word.isNotEmpty && w.meaning.isNotEmpty), isTrue, reason: '$s:$a');
      }
    }
    final asbab = await learn.asbab;
    expect(asbab.length, 114);
    for (final (i, all) in asbab.indexed) {
      for (final r in all) {
        expect(r.from <= r.to && r.from > 0 && r.to <= index.ayahCount(i + 1), isTrue, reason: '${i + 1}:${r.from}');
        for (final x in r.stories) {
          expect(parseTafsir(x).$1, isNotEmpty);
        }
      }
    }
    final surahs = await learn.surahs;
    expect(surahs.length, 114);
    expect(surahs.where((x) => x.makki).length, 86); // Tafsir Center's count (86 Makki, 28 Madani)
    expect({for (final x in surahs) x.order}.length, 114);
    for (final (i, x) in surahs.indexed) {
      expect(x.goal, isNotEmpty, reason: '${i + 1}');
      for (final g in x.virtues) {
        expect(g.title, isNotEmpty);
        // every hadith: from al-Bukhari or Muslim, or its grade shown
        expect(g.hadiths.every((h) => h.text.isNotEmpty && (h.by != null || (h.grade ?? '').isNotEmpty)), isTrue);
      }
    }
    for (final p in await learn.poems) {
      var n = 1;
      for (final c in p.chapters) {
        expect(c.first, n, reason: '${p.id}: ${c.title}');
        n += c.verses.length;
      }
      expect(n - 1, p.count);
    }
    final ids = [for (final c in await learn.hadiths) ...c.items.map((h) => h.id)];
    expect(ids.toSet().length, ids.length);
  }, skip: data == null);

  test('a book: kept once whole, not when cut short', () async {
    final dir = Directory.systemTemp.createTempSync('talqin_books');
    addTearDown(() => dir.deleteSync(recursive: true));
    const book = Book('b', '', '', null, bytes: 5, pages: 1);
    Books serving(List<int> bytes, [int status = 200]) =>
        Books(dir: dir, client: () => MockClient((_) async => http.Response.bytes(bytes, status)));
    final pdf = '%PDF-'.codeUnits; // a PDF's first bytes
    for (final bad in [
      serving(pdf.sublist(0, 3)),
      serving([...pdf, 6]),
      serving(pdf, 503),
      serving('<html'.codeUnits), // a page in its place (a domain not renewed)
    ]) {
      await expectLater(bad.download(book, (_) {}), throwsA(isA<BookDownloadFailed>()));
      expect(await bad.kept(book), isNull);
      expect(dir.listSync(), isEmpty);
    }
    final good = serving(pdf);
    var done = 0.0;
    await good.download(book, (d) => done = d);
    expect(done, 1);
    expect(File((await good.kept(book))!).readAsBytesSync(), pdf);
  });

  testWidgets('the adhkar: the cards, one said as many times as it should be, all again', (tester) async {
    await start(tester);
    await go(tester, '/adhkar');
    await take(tester, 'adhkar');
    final group = adhkar.first;
    final english = env['TALQIN_LANG'] == 'en';
    await tester.tap(find.text(english ? group.english : group.title));
    await settle(tester, 12);
    expect(router.state.matchedLocation, '/adhkar/morning');
    expect(find.text(t.adhkarSaid(0, group.items.length)), findsOneWidget);
    await take(tester, 'adhkar_morning');
    Future<void> tap(Finder f) async {
      await tester.ensureVisible(f.first);
      await settle(tester, 6);
      await tester.tap(f.first);
      await settle(tester, 8);
    }

    // its hadith, read whole
    await tap(find.text(t.adhkarHadith));
    expect(find.text(group.items.first.hadiths.first.$2), findsOneWidget);
    await take(tester, 'adhkar_hadith');
    await tap(find.text(t.adhkarHadith));
    // one said once, one three times
    await tap(find.text('×1'));
    expect(find.text(t.adhkarSaid(1, group.items.length)), findsOneWidget);
    for (final x in ['×3', '1/3', '2/3']) {
      await tap(find.text(x));
    }
    expect(find.text(t.adhkarSaid(2, group.items.length)), findsOneWidget);
    await take(tester, 'adhkar_said');
    // left and opened again: where it was
    router.pop();
    await settle(tester);
    await go(tester, '/adhkar/morning');
    expect(find.text(t.adhkarSaid(2, group.items.length)), findsOneWidget);
    await tester.tap(find.byTooltip(t.adhkarAgain));
    await settle(tester);
    expect(find.text(t.adhkarSaid(0, group.items.length)), findsOneWidget);
    for (final g in adhkar) {
      await go(tester, '/adhkar/${g.id}');
      await take(tester, 'adhkar_${g.id}');
    }
    await end(tester);
  }, skip: data == null);

  testWidgets('the word meanings: said to be Hafs, another surah, all the words of an ayah', (tester) async {
    await start(tester);
    await go(tester, '/words');
    // that it follows Hafs: behind the bulb in the top bar
    expect(find.text(t.wordsNote), findsNothing);
    await tester.tap(find.byKey(const ValueKey('aboutPage')));
    await settle(tester, 6);
    expect(find.text(t.wordsNote), findsOneWidget);
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await settle(tester, 6);
    await take(tester, 'words');
    await tester.tap(find.byType(DropdownButtonFormField<int>).first);
    await settle(tester);
    await tester.tap(find.textContaining('2 · ').last);
    await settle(tester);
    final learn = await tester.runAsync(() => s.learn.words);
    expect(find.text(learn!.text(2, 2)), findsOneWidget);
    final known = learn.words(2, 2).firstWhere((w) => w.known);
    expect(find.textContaining(known.meaning), findsNothing);
    await tester.ensureVisible(find.text(t.wordsAll).first);
    await settle(tester, 4);
    await tester.tap(find.text(t.wordsAll).first);
    await settle(tester, 4);
    expect(find.textContaining(known.meaning), findsWidgets);
    await take(tester, 'words_baqarah');
    // a long meaning: its whole, then cut again
    final more = find.bySemanticsLabel(RegExp(t.learnMore));
    expect(more, findsWidgets);
    await tester.ensureVisible(more.first);
    await settle(tester, 4);
    await tester.tap(more.first);
    await settle(tester, 4);
    expect(find.bySemanticsLabel(RegExp(t.learnLess)), findsWidgets);
    await take(tester, 'words_more');
    await end(tester);
  }, skip: data == null);

  testWidgets('the tafsir: a surah, then the one after it', (tester) async {
    await start(tester);
    await go(tester, '/tafsir');
    expect(find.text(env['TALQIN_LANG'] == 'en' ? 'Al-Muyassar' : 'التفسير الميسر'), findsOneWidget);
    await take(tester, 'tafsir');
    await tester.scrollUntilVisible(find.byType(NextButton), 400,
        scrollable: find.descendant(of: find.byType(ListView).last, matching: find.byType(Scrollable)).first);
    await take(tester, 'tafsir_end');
    await tester.tap(find.byType(NextButton));
    for (var i = 0; i < 20 && find.byType(QuranWords).evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await settle(tester, 3);
    }
    await take(tester, 'tafsir_baqarah');
    expect(find.byType(QuranWords), findsWidgets);
    await end(tester);
  }, skip: data == null);

  testWidgets('the reasons of revelation: read whole, with the sources', (tester) async {
    await start(tester);
    await go(tester, '/asbab');
    await take(tester, 'asbab');
    await tester.ensureVisible(find.text(t.learnMore).first);
    await settle(tester, 3);
    await tester.tap(find.text(t.learnMore).first);
    await settle(tester, 3);
    expect(find.textContaining('(1) '), findsWidgets);
    expect(find.text(t.learnLess), findsWidgets);
    await take(tester, 'asbab_open');
    // closed again by its button; a tap anywhere on the card (here its line under the ayahs) opens it too
    await tester.ensureVisible(find.text(t.learnLess).first);
    await settle(tester, 3);
    await tester.tap(find.text(t.learnLess).first);
    await settle(tester, 3);
    expect(find.text(t.learnLess), findsNothing);
    final card = find.ancestor(of: find.text(t.learnMore).first, matching: find.byType(SoftCard)).first;
    final line = find.descendant(of: card, matching: find.byType(Divider)).first;
    await tester.ensureVisible(line);
    await settle(tester, 3);
    await tester.tap(line);
    await settle(tester, 3);
    expect(find.text(t.learnLess), findsOneWidget);
    await end(tester);
  }, skip: data == null);

  testWidgets("the surahs' introduction: Al-Mulk's goal, names and virtues, one heading's other hadiths", (tester) async {
    await start(tester);
    await go(tester, '/surahs?sura=67');
    expect(find.text('إظهار كمال ملك الله وقدرته؛ بعثًا على خشيته، وتحذيرًا من عقابه.', findRichText: true), findsOneWidget);
    expect(find.text(t.surahInfoMakki), findsOneWidget);
    expect(find.text(t.surahInfoOrder(77)), findsOneWidget);
    expect(find.textContaining('سورة المنجية', findRichText: true), findsOneWidget);
    await take(tester, 'surah_info');
    final more = find.text(t.surahInfoMore(1));
    await tester.ensureVisible(more.first);
    await settle(tester, 3);
    expect(find.textContaining('خاصمت عن صاحبها', findRichText: true), findsNothing);
    await tester.tap(more.first);
    await settle(tester, 3);
    expect(find.textContaining('خاصمت عن صاحبها', findRichText: true), findsOneWidget); // hadith 312, hasan
    expect(find.textContaining(t.surahInfoGrade('إسناده حسن')), findsWidgets);
    await tester.ensureVisible(find.textContaining(t.surahInfoHadiths));
    await settle(tester, 3);
    await take(tester, 'surah_info_end');
    // the home's learning part leads there
    await go(tester, '/');
    await tester.tap(find.byKey(const ValueKey('homePart2')));
    await settle(tester, 3);
    await tester.scrollUntilVisible(find.text(t.surahInfoTitle), 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text(t.surahInfoTitle));
    await settle(tester, 12);
    // what the page is: behind the (?) in its top bar
    expect(find.textContaining(t.surahInfoNote), findsNothing);
    await tester.tap(find.byKey(const ValueKey('aboutPage')));
    await settle(tester, 6);
    expect(find.textContaining(t.surahInfoNote), findsOneWidget);
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await settle(tester, 6);
    expect(find.text(t.surahInfoOrder(5)), findsOneWidget); // Al-Fatihah, the fifth to come down
    await end(tester);
  }, skip: data == null);

  testWidgets("a surah's name tapped on the Quran page: its introduction in a sheet, the page's other surahs a tap away",
      (tester) async {
    await start(tester);
    final index = s.library.index!;
    await go(tester, quranAddress(word: index.firstWord(67, 1)));
    await tester.tap(find.byKey(const ValueKey('surahInfo')));
    await settle(tester, 12);
    expect(find.text('إظهار كمال ملك الله وقدرته؛ بعثًا على خشيته، وتحذيرًا من عقابه.', findRichText: true), findsOneWidget);
    await take(tester, 'surah_info_sheet');
    await tester.tap(find.byIcon(Icons.close_rounded).last);
    await settle(tester, 6);
    expect(find.byKey(const ValueKey('infoGoal')), findsNothing);
    // the last page: Al-Falaq and An-Nas (with Al-Ikhlas in some Mushafs)
    await go(tester, quranAddress(word: index.firstWord(114, 1)));
    await tester.tap(find.byKey(const ValueKey('surahInfo')));
    await settle(tester, 12);
    await take(tester, 'surah_info_sheet_last');
    expect(find.byKey(const ValueKey('infoSura113')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('infoSura114')));
    await settle(tester, 6);
    expect(find.text(t.surahName(index.surahName(114))), findsWidgets);
    expect(find.byKey(const ValueKey('infoGoal')), findsOneWidget);
    await take(tester, 'surah_info_sheet_nas');
    await end(tester);
  }, skip: data == null);

  testWidgets('a jump from the Quran page: back to the page the reader was on, chained jumps too; from home, none',
      (tester) async {
    await start(tester);
    final index = s.library.index!;
    final mulk = index.firstWord(67, 1)!, kursi = index.firstWord(2, 255)!, page = index.pageOf(mulk);
    Finder back(int p) => find.text(t.quranBack(p));
    for (final swipe in [true, false]) {
      s.settings.swipePages = swipe;
      await go(tester, '/');
      await go(tester, quranAddress(word: mulk));
      expect(find.byKey(const ValueKey('quranBack')), findsNothing, reason: 'opened from home');
      // a jump on the same page: nothing to go back to
      await go(tester, quranAddress(word: index.firstWord(67, 2), mark: true));
      expect(find.byKey(const ValueKey('quranBack')), findsNothing, reason: 'the same page');
      // from the search, opened over the page
      router.push('/search');
      await settle(tester, 12);
      await go(tester, quranAddress(word: kursi, mark: true));
      expect(back(page), findsOneWidget, reason: 'swipe $swipe');
      await take(tester, 'quran_back_${swipe ? 'swiped' : 'list'}');
      // another jump before going back: still the first page
      await go(tester, quranAddress(word: index.firstWord(3, 1), mark: true));
      expect(back(page), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('quranBack')));
      await settle(tester, 12);
      expect(find.byKey(const ValueKey('quranBack')), findsNothing);
      expect(find.textContaining(t.surahName(index.surahName(67))), findsWidgets);
      expect(index.pageOf(s.settings.lastWord!), page);
      // closed: not offered again
      await go(tester, quranAddress(word: kursi, mark: true));
      await tester.tap(find.byKey(const ValueKey('quranBackHide')));
      await settle(tester, 6);
      expect(find.byKey(const ValueKey('quranBack')), findsNothing);
      // home, then a place opened from there: no way back offered
      await go(tester, '/');
      await go(tester, quranAddress(word: mulk));
      expect(find.byKey(const ValueKey('quranBack')), findsNothing);
    }
    await end(tester);
  }, skip: data == null);

  testWidgets('one search: the surahs, then typed a surah, a page or an ayah; the microphone at the bottom', (tester) async {
    await start(tester);
    final index = s.library.index!;
    final mulk = index.firstWord(67, 1)!;
    await go(tester, quranAddress(word: mulk));
    final marker = s.recitation.marker.value;
    await tester.tap(find.byTooltip(t.searchTitle));
    await settle(tester, 12);
    expect(find.text(t.searchTitle), findsWidgets);
    expect(find.text(index.surahName(1)), findsOneWidget, reason: 'the surahs, nothing typed');
    expect(find.byTooltip(t.startReciting), findsOneWidget);
    await take(tester, 'search_surahs');
    // a surah's name
    await tester.enterText(find.byType(TextField), 'الملك');
    await settle(tester, 4);
    await take(tester, 'search_name');
    expect(find.text(index.surahName(67)), findsOneWidget);
    // a number: its page, its surah
    await tester.enterText(find.byType(TextField), '٢٠');
    await settle(tester, 4);
    expect(find.text(t.goToPage(20)), findsOneWidget);
    expect(find.text(index.surahName(20)), findsOneWidget);
    // an ayah's words
    await tester.enterText(find.byType(TextField), 'هل أتاك حديث');
    await settle(tester, 4);
    expect(find.text(t.findPlaces(5)), findsOneWidget);
    await take(tester, 'search_ayah');
    // cleared: the surahs again; left: the Quran page as it was (the recitation was not this page's)
    await tester.tap(find.byTooltip(MaterialLocalizations.of(tester.element(find.byType(TextField))).clearButtonTooltip));
    await settle(tester, 4);
    expect(find.text(index.surahName(1)), findsOneWidget);
    router.pop();
    await settle(tester, 12);
    expect(s.recitation.marker.value.current, marker.current);
    expect(s.recitation.mode, isNot(Mode.find));
    // a surah tapped: there
    router.push('/search');
    await settle(tester, 12);
    await tester.tap(find.text(index.surahName(2)));
    await settle(tester, 12);
    expect(find.textContaining(t.surahName(index.surahName(2))), findsWidgets);
    expect(find.text(t.quranBack(index.pageOf(mulk))), findsOneWidget);
    // an ayah to pick (the mutashabihat page): no surahs, the ayah tapped given back
    final picked = router.push<int>('/find?pick=1');
    await settle(tester, 12);
    expect(find.text(t.modeFindTitle), findsOneWidget);
    expect(find.text(index.surahName(1)), findsNothing);
    await tester.enterText(find.byType(TextField), 'تبارك الذي بيده الملك');
    await settle(tester, 4);
    expect(find.text(index.surahName(67)), findsNothing, reason: 'no surahs to pick');
    await tester.tap(find.textContaining(t.surahName(index.surahName(67))).first);
    await settle(tester, 12);
    expect(index.q.sura[(await picked)!], 67);
    await end(tester);
  }, skip: data == null);

  testWidgets('a book: its pages to choose from, the one read in view, one typed', (tester) async {
    await start(tester);
    Future<int?> choose(int page, int all, Future<void> Function() act) async {
      final got = showSheet<int>(tester.element(find.byType(Scaffold).last),
          builder: (_) => BookPageChoice(page: page, all: all));
      await settle(tester, 12);
      expect(find.text('$page'), findsOneWidget);
      await act();
      await settle(tester, 12);
      return got;
    }

    expect(await choose(7, 24, () async {
      await take(tester, 'book_pages');
      expect(find.byType(TextField), findsNothing);
      await tester.tap(find.text('12'));
    }), 12);
    expect(await choose(250, 379, () async {
      await take(tester, 'book_pages_long');
      await tester.enterText(find.byType(TextField), '١٢٣');
      await settle(tester, 3);
      expect(find.text('250'), findsNothing);
      await tester.testTextInput.receiveAction(TextInputAction.go);
    }), 123);
    await end(tester);
  }, skip: data == null);

  testWidgets('tajweed: the published books', (tester) async {
    booksInApp = true;
    addTearDown(() => booksInApp = false);
    await start(tester);
    await go(tester, '/tajweed');
    expect(find.byType(BookCard), findsNWidgets(3));
    await take(tester, 'tajweed');
    // the one read in the app: asked before its download
    await tester.tap(find.text(nujum.title));
    await settle(tester, 12);
    expect(router.state.matchedLocation, '/book/nujum');
    expect(find.text(t.bookDownload(nujum.megabytes)), findsOneWidget);
    await take(tester, 'book');
    await end(tester);
  }, skip: data == null);

  testWidgets('the poems: a chapter, the next, the second halves hidden until tapped', (tester) async {
    await start(tester);
    await go(tester, '/mutun');
    await take(tester, 'mutun');
    final poem = poems.firstWhere((p) => p.id == 'tuhfah');
    await go(tester, '/mutun/tuhfah');
    await take(tester, 'poem');
    final (first, second) = poem.verse(1);
    expect(find.text(second), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await settle(tester, 4);
    expect([find.text(first), find.text(second)], [findsOneWidget, findsNothing]);
    await tester.tap(find.text(first));
    await settle(tester, 3);
    expect(find.text(second), findsOneWidget);
    await take(tester, 'poem_hidden');
    final next = find.byType(NextButton);
    await tester.scrollUntilVisible(next, 400, scrollable: find.byType(Scrollable).first);
    await settle(tester, 6);
    await tester.tap(next);
    await settle(tester, 6);
    expect(find.text(poem.chapters[1].verses.first.$1), findsOneWidget);
    for (final p in poems) {
      await go(tester, '/mutun/${p.id}');
      await take(tester, 'poem_${p.id}');
    }
    await end(tester);
  }, skip: data == null);

  testWidgets('the hadiths: the chapters, one with its explanation, the next', (tester) async {
    await start(tester);
    await go(tester, '/hadith');
    await take(tester, 'hadith');
    final all = hadiths;
    final english = env['TALQIN_LANG'] == 'en';
    HadithText text(Hadith h) => english ? h.english ?? h.arabic : h.arabic;
    // another chapter: its hadiths, then back to the first
    Future<void> choose(HadithChapter x) async {
      await tester.tap(find.text(english ? x.english : x.title).first);
      await settle(tester, 6);
    }

    await choose(all[1]);
    expect(find.text(text(all[1].items.first).title), findsOneWidget);
    expect(find.text(text(all.first.items.first).title), findsNothing);
    await take(tester, 'hadith_second');
    await choose(all.first);
    await tester.tap(find.text(text(all.first.items.first).title));
    await settle(tester, 12);
    expect(router.state.matchedLocation, '/hadith/${all.first.items.first.id}');
    expect(find.text(t.hadithExplain), findsOneWidget);
    await take(tester, 'hadith_one');
    await tester.scrollUntilVisible(find.byType(NextButton), 400, scrollable: find.byType(Scrollable).first);
    await settle(tester, 6);
    await take(tester, 'hadith_one_end');
    await tester.tap(find.byType(NextButton));
    await settle(tester, 12);
    expect(router.state.matchedLocation, '/hadith/${all.first.items[1].id}');
    router.pop();
    await settle(tester, 8);
    await choose(all.last);
    expect(find.text(text(all.last.items.first).title), findsOneWidget);
    expect(find.byType(LoadingDot), findsNothing);
    await end(tester);
  }, skip: data == null);
}
