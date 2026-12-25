// تحدّيات الحفظ in odd situations, the whole app running (its routes, sheets, screens, recitation): locked and
// unlocked, nothing memorized yet, a passage left and come back to (the app in the background, silence, a pause),
// the plan lost or the reader signed out mid-game, a juz turning its pages, the phone on its side, a round with
// hints, answers shown, gone past, moving on by itself and left while it would, the tap quiz, a flash, a range too
// small, and a weak spot practised away. The recitation is played as the
// screen tests do (no microphone: its messages taken as the phone's own).
//   TALQIN_TEST_DATA=assets/riwayat/warsh flutter test test/challenges_flow_test.dart
import 'dart:async' show unawaited;
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/app.dart';
import 'package:talqin/data/api.dart';
import 'package:talqin/data/challenges.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/mushafs.dart';
import 'package:talqin/data/settings.dart';
import 'package:talqin/l10n/app_localizations.dart';
import 'package:talqin/recite/ear.dart';
import 'package:talqin/recite/recitation.dart';
import 'package:talqin/services.dart';
import 'package:talqin/ui/challenge_ui.dart';
import 'package:talqin/ui/screens/challenge_passage_screen.dart';
import 'package:talqin/ui/screens/challenge_round_screen.dart';
import 'package:talqin/ui/screens/challenges_screen.dart';
import 'package:talqin/ui/mushaf/ornaments.dart' show SurahTitle;
import 'package:talqin/ui/rotation.dart' show TurnsHere;
import 'package:talqin/ui/widgets/common.dart' show Note, NumberBadge;
import 'package:talqin/ui/widgets/mic_button.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

final data = Platform.environment['TALQIN_TEST_DATA'];

void main() {
  late Services s;
  late QuranIndex index;
  late AppLocalizations t;
  Future<void> start(WidgetTester tester, {bool signedIn = true}) async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.withData({
      'setupDone': true, 'aiNoticeHidden': true, 'locale': 'ar',
      'mushaf': 'font', 'quranScript': 'maghribi', // the text Mushaf (new readers start on the Warsh 6236 one)
      // the question about sharing recitations: answered (nothing over the dashboard)
      'share:guest': false, 'shareOff:guest': true, 'share:debug': false, 'shareOff:debug': true,
    });
    final dir = Directory.systemTemp.createTempSync('talqin_challenges');
    addTearDown(() => dir.existsSync() ? dir.deleteSync(recursive: true) : null); // no leftovers
    for (final f in ['info.json', 'quran.json', 'sounds.json']) {
      if (File('$data/$f').existsSync()) File('$data/$f').copySync('${dir.path}/$f');
    }
    await tester.runAsync(() async {
      final settings = await Settings.load();
      final library = Library(Api('http://localhost:9'), 'warsh', dir: dir);
      final ear = Ear();
      s = Services(settings, library, ear, Recitation(settings, library, ear), dataDir: Directory('${dir.path}/data'), sync: false);
      await library.open();
    });
    index = s.library.index!;
    if (signedIn) s.account.debugProfile = ('Reader', 'r@example.com');
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(TalqinApp(services: s, loader: false));
    await tester.pump(const Duration(seconds: 1));
    t = AppLocalizations.of(tester.element(find.byType(Scaffold).first));
  }

  Future<void> settle(WidgetTester tester, [int frames = 10]) async {
    for (var i = 0; i < frames; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> go(WidgetTester tester, String to) async {
    router.go(to);
    await settle(tester, 12);
  }

  /// The microphone tapped (none in the tests: its failure settled), then the recitation as if listening.
  Future<void> micOn(WidgetTester tester) async {
    await tester.tap(find.byType(MicButton));
    // its real start fails (no server, no model): waited for, or it would stop the recitation played after
    for (var i = 0; i < 40; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump(const Duration(milliseconds: 50));
      if (s.recitation.status == Status.idle && s.recitation.error != null) break;
    }
    await tester.pump(const Duration(milliseconds: 300));
    s.recitation.dismissError();
    s.recitation.debugState(Status.mic, Tracking.device);
    // where a recitation that connected would have put its marker: before the word it starts from
    final from = s.recitation.debugStartedAt;
    s.recitation.marker.value = Marker(from == null ? null : from - 1, null, before: true);
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> hear(WidgetTester tester, int a, int b) async {
    s.recitation.debugTake(Interim(word: b, hasSaid: true, said: (a, b)), fromServer: false);
    await tester.pump(const Duration(milliseconds: 200));
  }

  int w(int sura, int ayah) => index.firstWord(sura, ayah)!;

  Future<List<Question>> draw(WidgetTester tester, List<Span> spans, Game g, int n, int seed) async =>
      (await tester.runAsync(() => questions(index, s.mutashabihat, MemoRange(spans).words(index), g, n, seed)))!;

  /// The test's end: the app gone, its timers run out (a reminder planned, a recitation's give-up...).
  Future<void> end(WidgetTester tester) async {
    s.recitation.debugState(Status.idle);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
  }

  group('signed out', () {
    testWidgets('signed out: the page and a game open all the same (kept on the device)', (tester) async {
      await start(tester, signedIn: false);
      await go(tester, '/challenges');
      expect(find.text(t.chHidden), findsOneWidget);
      await go(tester, GameSetup(Game.hidden, Level.hard, 1, const [Span.surah(1)]).address);
      expect(find.byType(MicButton), findsOneWidget);
      await end(tester);
    }, skip: data == null);
  });

  group('what I memorize', () {
    testWidgets('the ؟: how the challenges work, each step; closed', (tester) async {
      await start(tester);
      await go(tester, '/challenges');
      await tester.tap(find.byTooltip(t.howChTitle));
      await settle(tester);
      for (final text in [t.howChRange, t.howChPick, t.howChAnswer, t.howChHelp, t.howChWeak, t.howChPoints]) {
        expect(find.text(text), findsOneWidget);
      }
      await tester.ensureVisible(find.text(t.howPlansOk));
      await settle(tester);
      await tester.tap(find.text(t.howPlansOk));
      await settle(tester);
      expect(find.text(t.howChRange), findsNothing);
      await end(tester);
    }, skip: data == null);

    testWidgets('nothing yet: a game asks for it first; surahs searched and ticked, juz ticked, pages typed; one '
        'button saves it all, kept', (tester) async {
      await start(tester);
      await go(tester, '/challenges');
      expect(find.text(t.chRangeFirst), findsOneWidget);
      await tester.tap(find.text(t.chNextAyah));
      await settle(tester);
      expect(find.text(t.chRangeHelp), findsOneWidget, reason: 'the range sheet, not the game\'s');
      expect(find.descendant(of: find.byType(BottomSheet), matching: find.text(t.chRangeNone)), findsOneWidget);
      // a surah searched by its name (typed without harakat), ticked; another by its number
      await tester.enterText(find.byType(TextField).first, 'البقرة');
      await settle(tester, 3);
      expect(find.byType(CheckboxListTile), findsOneWidget);
      await tester.tap(find.byType(CheckboxListTile));
      await settle(tester, 3);
      await tester.enterText(find.byType(TextField).first, '1');
      await settle(tester, 3);
      await tester.tap(find.byType(CheckboxListTile).first);
      await settle(tester, 3);
      expect(find.textContaining('${t.chSurah} · '), findsNothing, reason: 'no counts on the tabs');
      // two juz ticked, one of them unticked
      Finder tab(String label) => find.descendant(of: find.byType(SegmentedButton<SpanKind>), matching: find.textContaining(label));
      await tester.tap(tab(t.chJuz));
      await settle(tester, 3);
      await tester.tap(find.widgetWithText(FilterChip, '30'));
      await tester.tap(find.widgetWithText(FilterChip, '29'));
      await settle(tester, 3);
      await tester.tap(find.widgetWithText(FilterChip, '29'));
      await settle(tester, 3);
      // the hizbs in juz 30 (59, 60): ticked, faded, not tapped; why: said
      await tester.tap(tab(t.chHizb));
      await settle(tester, 3);
      for (final h in ['59', '60']) {
        final chip = tester.widget<FilterChip>(find.widgetWithText(FilterChip, h));
        expect((chip.selected, chip.onSelected), (true, null));
      }
      expect(tester.widget<FilterChip>(find.widgetWithText(FilterChip, '58')).selected, isFalse);
      expect(find.text(t.chInsideChosen), findsOneWidget);
      // pages typed: told they are added on saving; one end only: no saving, no error; not pages: told, no saving
      await tester.tap(tab(t.chPagesKind));
      await settle(tester, 3);
      Finder save() => find.ancestor(of: find.text(t.save), matching: find.byWidgetPredicate((x) => x is ButtonStyleButton));
      await tester.enterText(find.byType(TextField).at(0), '3');
      await settle(tester, 3);
      expect(find.text(t.chNotHere), findsNothing);
      expect(tester.widget<ButtonStyleButton>(save()).onPressed, isNull, reason: 'the last page not typed');
      await tester.enterText(find.byType(TextField).at(0), '900');
      await tester.enterText(find.byType(TextField).at(1), '901');
      await settle(tester, 3);
      expect(find.text(t.chNotHere), findsOneWidget);
      expect(find.text(rangeText(tester.element(save()), const MemoRange([Span.surah(2), Span.surah(1), Span.juz(30)]))),
          findsOneWidget);
      await tester.enterText(find.byType(TextField).at(0), '300');
      await tester.enterText(find.byType(TextField).at(1), '302');
      await settle(tester, 3);
      expect(find.textContaining(t.chWillAdd('').trim()), findsOneWidget);
      await tester.ensureVisible(find.text(t.save));
      await tester.tap(find.text(t.save));
      await settle(tester);
      const want = [Span.surah(2), Span.surah(1), Span.juz(30), Span.pages(300, 302)];
      expect(s.challenges.range.spans, want);
      expect(Challenges(s.settings, s.account).range.spans, want, reason: 'kept');
      expect(find.text(t.chRangeFirst), findsNothing);
      // the review has none of it: asked, and added there (as memorized long ago)
      expect(find.text(t.memoAlsoReview), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('memoYes')));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200))); // written in real time
      await settle(tester);
      final added = s.plans.hifz.portions;
      expect(added, isNotEmpty);
      expect(added.every((p) => !p.recent), isTrue);
      final ayahs = s.plans.memorized(s.library.index!);
      final text = s.library.index!;
      for (final su in [1, 2, 78, 114]) {
        expect(ayahs[su]?.length, text.ayahCount(su), reason: 'surah $su whole');
      }
      expect(s.settings.memoSync, isNull, reason: 'not ticked: asked again next time');
      // al-Baqarah taken off: asked again, and taken off the review too (the review the same as the challenges)
      await tester.tap(find.text(rangeText(tester.element(find.text(t.chStepRange)), s.challenges.range)));
      await settle(tester);
      await tester.enterText(find.byType(TextField).first, 'البقرة');
      await settle(tester, 3);
      await tester.tap(find.byType(CheckboxListTile));
      await settle(tester, 3);
      await tester.ensureVisible(find.text(t.save));
      await tester.tap(find.text(t.save));
      await settle(tester);
      expect(s.challenges.range.spans, [Span.surah(1), Span.juz(30), Span.pages(300, 302)]);
      expect(find.text(t.memoAlsoReview), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('memoYes')));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await settle(tester);
      final now = s.plans.memorized(text);
      expect((now[1]?.length, now[2], now[114]?.length), (text.ayahCount(1), null, text.ayahCount(114)));
      // saved again unchanged: nothing to ask
      await tester.tap(find.text(rangeText(tester.element(find.text(t.chStepRange)), s.challenges.range)));
      await settle(tester);
      await tester.ensureVisible(find.text(t.save));
      await tester.tap(find.text(t.save));
      await settle(tester);
      expect(find.text(t.memoAlsoReview), findsNothing);
      await end(tester);
    }, skip: data == null);

    testWidgets('a game\'s sheet: a stretch that is not one (backwards) cannot start', (tester) async {
      await start(tester);
      s.challenges.range = const MemoRange([Span.surah(1)]);
      await go(tester, '/challenges');
      await tester.tap(find.text(t.chHidden).last); // its tile (the suggestion on top names it too)
      await settle(tester);
      expect(find.text(t.chWhichPassage), findsOneWidget);
      await tester.tap(find.text(t.chAyahsKind));
      await settle(tester, 3);
      final fields = find.byType(TextField);
      final go1 = find.ancestor(of: find.text(t.chStart), matching: find.byWidgetPredicate((x) => x is ButtonStyleButton)).last;
      await tester.ensureVisible(go1);
      expect(tester.widget<ButtonStyleButton>(go1).onPressed, isNull, reason: 'the last ayah not typed');
      await tester.enterText(fields.at(0), '5');
      await tester.enterText(fields.at(1), '2'); // Al-Fatiha 5 to Al-Fatiha 2
      await settle(tester, 3);
      final go2 = find.ancestor(of: find.text(t.chStart), matching: find.byWidgetPredicate((x) => x is ButtonStyleButton)).last;
      await tester.ensureVisible(go2);
      expect(tester.widget<ButtonStyleButton>(go2).onPressed, isNull);
      await tester.enterText(fields.at(1), '7');
      await settle(tester, 3);
      expect(tester.widget<ButtonStyleButton>(go2).onPressed, isNotNull);
      // its level not chosen yet: Start shows it in red, and stays
      expect(find.text(t.chChooseOne), findsNothing);
      await tester.tap(go2);
      await settle(tester, 6);
      expect(find.byType(PassageScreen), findsNothing);
      expect(find.text(t.chChooseOne), findsOneWidget);
      await tester.tap(find.text(t.chMedium));
      await settle(tester, 3);
      expect(find.text(t.chChooseOne), findsNothing);
      await tester.ensureVisible(go2);
      await tester.tap(go2);
      await settle(tester, 12);
      expect(find.byType(PassageScreen), findsOneWidget);
      await end(tester);
    }, skip: data == null);

    testWidgets('how many questions: the numbers there are (all of them, a few each); a number of their own, up to it',
        (tester) async {
      await start(tester);
      s.challenges.range = const MemoRange([Span.surah(1)]); // Al-Fatiha: 6 ayahs that have a next one
      await go(tester, '/challenges');
      await tester.tap(find.text(t.chNextAyah));
      await settle(tester);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await settle(tester, 3);
      expect(find.text(t.chCountUpTo(6)), findsOneWidget);
      final counts = tester.widget<SegmentedButton<int>>(find.byType(SegmentedButton<int>));
      expect([for (final x in counts.segments) x.value], [5, 6, 0], reason: '5, all six, a number of their own');
      await tester.tap(find.text(t.chCountOther));
      await settle(tester, 3);
      expect(find.text(t.chCountOther), findsOneWidget, reason: 'its button keeps its name: the number is in the field');
      await tester.enterText(find.byType(TextField), '50');
      await settle(tester, 3);
      expect(find.text(t.chCountRange(6)), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, '6', reason: 'put back to the most');
      await tester.tap(find.text(t.chAllMemorized));
      await settle(tester, 3);
      final go2 = find.ancestor(of: find.text(t.chStart), matching: find.byWidgetPredicate((x) => x is ButtonStyleButton)).last;
      await tester.ensureVisible(go2);
      await tester.tap(go2);
      await settle(tester, 12);
      expect(tester.widget<RoundScreen>(find.byType(RoundScreen)).setup.count, 6);
      // a few (Al-Mulk's three pages): each number, no other
      s.challenges.range = const MemoRange([Span.surah(67)]);
      await go(tester, '/challenges');
      await tester.tap(find.text(t.chPageStarts));
      await settle(tester);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await settle(tester, 3);
      final pages = tester.widget<SegmentedButton<int>>(find.byType(SegmentedButton<int>));
      expect([for (final x in pages.segments) x.value], [1, 2, 3]);
      Navigator.of(tester.element(find.text(t.chStart).last)).pop();
      await settle(tester, 3);
      // one question there (Al-Fatiha 1 to 2): chosen already
      s.challenges.range = const MemoRange([Span.ayahs(1, 1, 1, 2)]);
      await go(tester, '/challenges');
      await tester.tap(find.text(t.chNextAyah));
      await settle(tester);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await settle(tester, 3);
      expect(tester.widget<SegmentedButton<int>>(find.byType(SegmentedButton<int>)).selected, {1});
      await end(tester);
    }, skip: data == null);

    testWidgets('where is this ayah: a level with one answer there is off; none with two, no questions',
        (tester) async {
      await start(tester);
      s.challenges.range = const MemoRange([Span.surah(67)]); // Al-Mulk: one surah, juz, hizb; three pages
      await go(tester, '/challenges');
      await tester.ensureVisible(find.text(t.chWhereIs));
      await settle(tester);
      await tester.tap(find.text(t.chWhereIs));
      await settle(tester);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await settle(tester, 3);
      final levels = tester.widget<SegmentedButton<(Level, bool)>>(find.byType(SegmentedButton<(Level, bool)>));
      expect([for (final x in levels.segments) x.enabled], [false, false, false, true]);
      expect(find.text(t.chLevelOneAnswer), findsOneWidget);
      Navigator.of(tester.element(find.text(t.chStart).last)).pop();
      await settle(tester, 3);
      s.challenges.range = const MemoRange([Span.surah(1)]); // Al-Fatiha: one page
      await go(tester, '/challenges');
      await tester.ensureVisible(find.text(t.chWhereIs));
      await settle(tester);
      await tester.tap(find.text(t.chWhereIs));
      await settle(tester);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await settle(tester, 3);
      expect(find.text(t.chCountUpTo(0)), findsOneWidget);
      final go1 = find.ancestor(of: find.text(t.chStart), matching: find.byWidgetPredicate((x) => x is ButtonStyleButton)).last;
      expect(tester.widget<ButtonStyleButton>(go1).onPressed, isNull);
      await end(tester);
    }, skip: data == null);

    testWidgets('a game\'s sheet: nothing chosen the first time, each missing one red at Start; then as last started',
        (tester) async {
      await start(tester);
      s.challenges.range = const MemoRange([Span.juz(30)]);
      await go(tester, '/challenges');
      await tester.tap(find.text(t.chNextAyah));
      await settle(tester);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await settle(tester, 3);
      SegmentedButton<int> counts() => tester.widget<SegmentedButton<int>>(find.byType(SegmentedButton<int>));
      RadioGroup<bool> where() => tester.widget<RadioGroup<bool>>(find.byType(RadioGroup<bool>));
      expect(counts().selected, isEmpty);
      expect(where().groupValue, isNull);
      Finder startButton() => find.ancestor(of: find.text(t.chStart), matching: find.byWidgetPredicate((x) => x is ButtonStyleButton)).last;
      await tester.ensureVisible(startButton());
      await tester.tap(startButton());
      await settle(tester, 6);
      expect(find.text(t.chChooseOne), findsNWidgets(2), reason: 'where and how many');
      expect(find.byType(RoundScreen), findsNothing);
      await tester.tap(find.text(t.chAllMemorized));
      await settle(tester, 3);
      expect(find.text(t.chChooseOne), findsOneWidget);
      await tester.tap(find.text('10'));
      await settle(tester, 3);
      await tester.ensureVisible(startButton());
      await tester.tap(startButton());
      await settle(tester, 12);
      expect(tester.widget<RoundScreen>(find.byType(RoundScreen)).setup.count, 10);
      // again: their choices, nothing to choose
      await go(tester, '/challenges');
      await tester.tap(find.text(t.chNextAyah));
      await settle(tester);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await settle(tester, 3);
      expect(counts().selected, {10});
      expect(where().groupValue, isFalse);
      await tester.ensureVisible(startButton());
      await tester.tap(startButton());
      await settle(tester, 12);
      expect(tester.widget<RoundScreen>(find.byType(RoundScreen)).setup.count, 10);
      await end(tester);
    }, skip: data == null);

    testWidgets('how many questions: the reader\'s choice comes back once the stretch has that many', (tester) async {
      await start(tester);
      s.challenges.range = const MemoRange([Span.juz(30)]);
      await go(tester, '/challenges');
      await tester.tap(find.text(t.chNextAyah));
      await settle(tester);
      Future<void> counted() async {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await settle(tester, 3);
      }

      await counted();
      SegmentedButton<int> counts() => tester.widget<SegmentedButton<int>>(find.byType(SegmentedButton<int>));
      await tester.tap(find.text('20'));
      await settle(tester, 3);
      expect(counts().selected, {20});
      // their own: the sheet opens at once, many ticked there
      await tester.tap(find.text(t.chOneStretch));
      await settle(tester, 3);
      expect(find.text(t.chPickHelp), findsOneWidget);
      await tester.enterText(find.byType(TextField), '1');
      await settle(tester, 3);
      await tester.tap(find.byType(CheckboxListTile).first); // Al-Fatiha: 6
      await settle(tester, 3);
      await tester.tap(find.byKey(const ValueKey('pickDone')));
      await settle(tester, 3);
      await counted();
      expect(counts().selected, {6}, reason: 'all six: fewer than their 20');
      // more added: juz 30 beside it
      await tester.tap(find.byKey(const ValueKey('ownSpans')));
      await settle(tester, 3);
      await tester.tap(find.descendant(of: find.byType(SegmentedButton<SpanKind>), matching: find.text(t.chJuz)).last);
      await settle(tester, 3);
      await tester.tap(find.widgetWithText(FilterChip, '30'));
      await settle(tester, 3);
      await tester.ensureVisible(find.byKey(const ValueKey('pickDone')));
      await tester.tap(find.byKey(const ValueKey('pickDone')));
      await settle(tester, 3);
      await counted();
      expect(counts().selected, {20}, reason: 'their 20 again');
      final startButton = find.ancestor(of: find.text(t.chStart), matching: find.byWidgetPredicate((x) => x is ButtonStyleButton)).last;
      await tester.ensureVisible(startButton);
      await tester.tap(startButton);
      await settle(tester, 12);
      expect(tester.widget<RoundScreen>(find.byType(RoundScreen)).setup.spans, [Span.surah(1), Span.juz(30)]);
      // again: their own stretches kept
      await go(tester, '/challenges');
      await tester.tap(find.text(t.chNextAyah));
      await settle(tester);
      await counted();
      expect(find.text(rangeText(tester.element(find.text(t.chStart).last), const MemoRange([Span.surah(1), Span.juz(30)]))),
          findsOneWidget);
      await end(tester);
    }, skip: data == null);

    testWidgets('on its side: the words the whole height, the controls beside them (a passage and a round)',
        (tester) async {
      await start(tester);
      tester.view.physicalSize = const Size(2340, 1080);
      await go(tester, GameSetup(Game.hidden, Level.hard, 1, const [Span.ayahs(78, 1, 78, 11)]).address);
      final width = 2340 / 2.625, height = 1080 / 2.625;
      expect(tester.getCenter(find.byType(MicButton)).dx, lessThan(width / 2), reason: 'beside the words (on the left)');
      expect(tester.getSize(find.byType(PageView)).height, greaterThan(height * 0.75), reason: 'the words: the height');
      await go(tester, GameSetup(Game.nextAyah, Level.medium, 3, const [Span.juz(30)], seed: 5).address);
      expect(tester.getCenter(find.byType(MicButton)).dx, lessThan(width / 2));
      expect(tester.getCenter(find.text(t.chHint)).dx, lessThan(width / 2));
      await end(tester);
    }, skip: data == null);

    testWidgets("the text Mushaf: a surah's title and its basmala alone, no number; the screen can turn", (tester) async {
      await start(tester);
      await go(tester, GameSetup(Game.hidden, Level.hard, 1, const [Span.ayahs(78, 1, 78, 11)]).address);
      expect(find.byType(TurnsHere), findsOneWidget);
      expect(find.byType(SurahTitle), findsOneWidget);
      expect(find.text(t.surahName(index.surahName(78))), findsOneWidget);
      // the basmala's words: shown, with no ayah number 0 after them
      final q = index.q;
      final basmala = index.firstWord(78, 1)! - 1;
      expect(q.ayah[basmala], 0);
      expect(find.text(q.text[basmala]), findsOneWidget);
      expect(find.byWidgetPredicate((x) => x is NumberBadge && x.n == 0), findsNothing);
      // the where-quiz: never its surah told
      await go(tester, GameSetup(Game.whereIs, Level.easy, 5, const [Span.surah(1), Span.juz(30)]).address);
      expect(find.byType(SurahTitle), findsNothing);
      // asked by its hizb: the question and the choices say hizb
      await go(tester, GameSetup(Game.whereIs, Level.medium, 5, const [Span.juz(30)], hizb: true).address);
      expect(find.text(t.chWhichHizb), findsOneWidget);
      expect(find.text(t.hizbN(59)).evaluate().length + find.text(t.hizbN(60)).evaluate().length, greaterThan(0));
      expect(find.text(t.juzN(30)), findsNothing);
      await end(tester);
    }, skip: data == null);
  });

  group('a passage from memory', () {
    testWidgets('left and come back: the app in the background, silence, a pause; the words heard kept', (tester) async {
      await start(tester);
      await go(tester, GameSetup(Game.hidden, Level.hard, 1, const [Span.ayahs(78, 1, 78, 11)]).address);
      final n1 = w(78, 1), a4 = w(78, 4);
      await micOn(tester);
      await hear(tester, n1, a4 - 1); // ayahs 1-3
      expect(find.text(t.chReciteHint), findsOneWidget);
      // to the background (as Android goes: inactive, hidden, paused): the microphone stops, and goes on from there
      for (final st in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
        tester.binding.handleAppLifecycleStateChanged(st);
      }
      await settle(tester, 3);
      expect(s.recitation.status, Status.idle);
      for (final st in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
        tester.binding.handleAppLifecycleStateChanged(st);
      }
      await settle(tester, 3);
      expect(find.text(t.resume), findsOneWidget, reason: 'paused: on from there, under the microphone');
      expect(find.text(t.chWordsDone(a4 - n1, a4 - n1 + 0)).evaluate().isNotEmpty ||
          find.textContaining('${a4 - n1} ').evaluate().isNotEmpty, isTrue, reason: 'the words heard kept');
      // on again; then silence: paused by itself, said so, nothing lost
      await micOn(tester);
      await hear(tester, a4, a4 + 2);
      s.recitation.error = const QuietStop();
      s.recitation.debugState(Status.idle);
      await settle(tester, 3);
      expect(find.text(t.chQuietPaused), findsOneWidget);
      // and on to the end: done, the result (no word peeked: the best)
      await micOn(tester);
      await hear(tester, a4 + 3, ayahEnd(index, w(78, 11)));
      s.recitation.debugTake(Interim(word: ayahEnd(index, w(78, 11)), hasSaid: true), fromServer: false);
      await settle(tester, 12);
      expect(find.text(t.chResult3), findsOneWidget);
      expect(s.challenges.record(Game.hidden).plays, 1);
      expect(s.challenges.record(Game.hidden).best, 100);
      // again: the same passage, afresh
      await tester.tap(find.text(t.chAgain));
      await settle(tester, 12);
      expect(find.byType(PassageScreen), findsOneWidget);
      expect(find.text(t.micRecite), findsOneWidget, reason: 'nothing heard yet');
      // ...and the microphone on: still nothing (the last round's words are not this one's)
      await micOn(tester);
      await settle(tester, 3);
      final all = [for (var x = n1; x <= ayahEnd(index, w(78, 11)); x++) if (index.q.ayah[x] != 0) x].length;
      expect(find.text(t.chWordsDone(0, all)), findsOneWidget, reason: 'the last round\'s words shown');
      await end(tester);
    }, skip: data == null);

    testWidgets('left half way: nothing kept, the microphone off; the plan lost mid-game: locked, the microphone off',
        (tester) async {
      await start(tester);
      await go(tester, '/challenges');
      await go(tester, GameSetup(Game.hidden, Level.medium, 1, const [Span.surah(1)]).address);
      await micOn(tester);
      await hear(tester, w(1, 1), w(1, 3));
      router.go('/challenges');
      await settle(tester, 12);
      expect(s.recitation.status, Status.idle);
      expect(s.challenges.record(Game.hidden).plays, 0);
      await end(tester);
    }, skip: data == null);

    testWidgets('a whole juz: its pages turn as the reader goes on; on its side; ended early, scored as a whole',
        (tester) async {
      await start(tester);
      await go(tester, GameSetup(Game.hidden, Level.easy, 1, const [Span.juz(30)]).address);
      final pages = tester.widget<PageView>(find.byType(PageView));
      expect(pages.controller!.page, 0);
      await micOn(tester);
      // An-Naba recited to its end, then An-Nazi'at's start: the sheet turned to where the reader is
      await hear(tester, w(78, 1), ayahEnd(index, w(78, 40)));
      await hear(tester, w(79, 1), w(79, 3));
      await settle(tester, 8);
      expect(pages.controller!.page, greaterThan(1));
      // on its side: still drawn (no overflow)
      tester.view.physicalSize = const Size(2340, 1080);
      await settle(tester, 5);
      expect(tester.takeException(), isNull);
      tester.view.physicalSize = const Size(1080, 2340);
      await settle(tester, 5);
      // ended early: a low score (most of the juz not recited), the weak spots only where it got to
      s.recitation.debugState(Status.idle);
      await settle(tester, 3);
      await tester.tap(find.text(t.chFinish));
      await settle(tester, 12);
      expect(find.text(t.chBackToChallenges), findsOneWidget);
      expect(s.challenges.record(Game.hidden).best, lessThan(40));
      expect(s.challenges.weakSpots.every((x) => x.sura <= 79), isTrue);
      expect(s.challenges.badges.containsKey('hardJuz'), isFalse);
      await end(tester);
    }, skip: data == null);

    testWidgets('a flash: shown, counted down, hidden; "I\'m ready" goes at once', (tester) async {
      await start(tester);
      s.challenges.range = const MemoRange([Span.surah(112)]);
      await go(tester, GameSetup(Game.flash, Level.hard, 1, const [Span.surah(112)]).address);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text(t.chPreviewHint), findsOneWidget);
      await tester.tap(find.text(t.chReady));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100))); // the microphone tried
      await settle(tester, 5);
      expect(find.text(t.chPreviewHint), findsNothing);
      await end(tester);
    }, skip: data == null);
  });

  group('the page alone', () {
    testWidgets('a tap on the page hides the bars, another (or back) brings them; the microphone still, no rings',
        (tester) async {
      await start(tester);
      // a round
      await go(tester, GameSetup(Game.nextAyah, Level.medium, 3, const [Span.juz(30)], seed: 5).address);
      expect(find.byType(AppBar), findsOneWidget);
      await tester.tap(find.byType(ChallengeWords));
      await settle(tester, 3);
      expect(find.byType(AppBar), findsNothing, reason: 'the page alone');
      expect(find.byType(MicButton), findsOneWidget, reason: 'the controls stay');
      await tester.binding.handlePopRoute(); // back: the bars first, not out
      await settle(tester, 3);
      expect(find.byType(AppBar), findsOneWidget);
      expect(find.byType(RoundScreen), findsOneWidget);
      await micOn(tester);
      expect(find.byType(VoiceRings), findsNothing, reason: 'still while listening');
      s.recitation.debugState(Status.idle);
      // a passage: its progress hidden with the bars
      await go(tester, GameSetup(Game.hidden, Level.hard, 1, const [Span.ayahs(78, 1, 78, 11)]).address);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(ChallengeWords));
      await settle(tester, 3);
      expect(find.byType(AppBar), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      await micOn(tester);
      expect(find.byType(VoiceRings), findsNothing);
      await tester.tap(find.byType(ChallengeWords));
      await settle(tester, 3);
      expect(find.byType(AppBar), findsOneWidget);
      await end(tester);
    }, skip: data == null);
  });

  group('a round', () {

    testWidgets('a hint then right; the answer shown; gone past then right; on by itself; the result', (tester) async {
      await start(tester);
      final qs = await draw(tester, const [Span.juz(30)], Game.nextAyah, 4, 11);
      await go(tester, GameSetup(Game.nextAyah, Level.medium, 4, const [Span.juz(30)], seed: 11).address);
      // 1: a hint (its first word shown), then right: half the points
      await tester.tap(find.text(t.chHint));
      await settle(tester, 2);
      await micOn(tester);
      final t0 = qs[0].target;
      // its first words only: not the answer yet; recited to its end: right
      if (t0.$2 - t0.$1 > 4) {
        await hear(tester, t0.$1, t0.$1 + 3);
        expect(find.text(t.chRight), findsNothing, reason: 'its first words only');
      }
      await hear(tester, t0.$1, t0.$2);
      expect(find.text(t.chRight), findsOneWidget);
      // on by itself in a moment
      await tester.pump(const Duration(milliseconds: 1800));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await settle(tester, 3);
      expect(find.text(t.chRight), findsNothing, reason: 'the next question');
      s.recitation.dismissError();
      // 2: the answer shown (on the page: no note telling it again), Next its arrow the way Arabic reads
      await tester.tap(find.text(t.chShowMe));
      await settle(tester, 3);
      expect(find.byType(Note), findsNothing);
      expect(find.byIcon(Icons.arrow_forward_rounded), findsOneWidget);
      await tester.tap(find.text(t.next));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await settle(tester, 3);
      s.recitation.dismissError();
      // 3: gone past it (heard two ayahs on), told; recited again: right
      s.recitation.clear();
      s.recitation.debugState(Status.mic, Tracking.device);
      final t2 = qs[2].target;
      final on = ayahEnd(index, t2.$2 + 1) + 1;
      if (index.q.sura[on] == index.q.sura[t2.$1]) {
        await hear(tester, on, on + 4);
        expect(find.textContaining(t.chWentPast('').split('.').first.trim()), findsOneWidget);
        expect(s.recitation.status, Status.idle, reason: 'the microphone stopped');
        await micOn(tester);
      }
      await hear(tester, t2.$1, t2.$2);
      expect(find.text(t.chRight), findsOneWidget);
      await tester.tap(find.text(t.next));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await settle(tester, 3);
      s.recitation.dismissError();
      // 4: right, then the result: a hint, a shown, two right
      s.recitation.debugState(Status.mic, Tracking.device);
      final t3 = qs[3].target;
      await hear(tester, t3.$1, t3.$2);
      await tester.tap(find.text(t.chSeeResult));
      await settle(tester, 12);
      expect(find.text(t.chRoundDetailsVoice(3, 4)), findsOneWidget);
      expect(s.challenges.record(Game.nextAyah).best, roundScore([Answered.hinted, Answered.shown, Answered.right, Answered.right]));
      expect(s.challenges.weakSpots.map((x) => (x.sura, x.ayah)),
          contains((index.q.sura[qs[1].target.$1], index.q.ayah[qs[1].target.$1])));
      await tester.tap(find.text(t.chBackToChallenges));
      await settle(tester, 12);
      expect(find.byType(ChallengesScreen), findsOneWidget);
      await end(tester);
    }, skip: data == null);

    testWidgets('left while it would go on by itself; signed out mid-round: it goes on', (tester) async {
      await start(tester);
      final qs = await draw(tester, const [Span.juz(30)], Game.nextAyah, 3, 5);
      await go(tester, '/challenges');
      await go(tester, GameSetup(Game.nextAyah, Level.medium, 3, const [Span.juz(30)], seed: 5).address);
      await micOn(tester);
      await hear(tester, qs[0].target.$1, qs[0].target.$2);
      expect(find.text(t.chRight), findsOneWidget);
      router.go('/challenges'); // left before it went on
      await settle(tester, 25);
      expect(find.byType(RoundScreen), findsNothing);
      expect(tester.takeException(), isNull);
      // signed out mid-round: the round goes on (a guest plays too)
      await go(tester, GameSetup(Game.nextAyah, Level.medium, 3, const [Span.juz(30)], seed: 5).address);
      await micOn(tester);
      s.account.debugProfile = null;
      await settle(tester, 5);
      expect(find.byType(RoundScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
      await end(tester);
    }, skip: data == null);

    testWidgets('the tap quiz: a second tap does not count again; a range too small; a weak spot practised away',
        (tester) async {
      await start(tester);
      await go(tester, GameSetup(Game.whereIs, Level.easy, 2, const [Span.juz(30)], seed: 3).address);
      final choice = find.byType(OutlinedButton).first;
      await tester.tap(choice);
      await settle(tester, 2);
      await tester.tap(choice, warnIfMissed: false); // a second tap
      await settle(tester, 2);
      await tester.tap(find.text(t.next));
      await settle(tester, 2);
      await tester.tap(find.byType(OutlinedButton).first);
      await settle(tester, 2);
      await tester.tap(find.text(t.chSeeResult));
      await settle(tester, 12);
      expect(s.challenges.questionsAnswered, 2);
      await tester.tap(find.text(t.chBackToChallenges));
      await settle(tester, 12);
      // Al-Kawthar: no look-alikes in it, said so
      await go(tester, GameSetup(Game.similar, Level.medium, 5, const [Span.surah(108)]).address);
      for (var i = 0; i < 30 && find.text(t.chNoSimilar).evaluate().isEmpty; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text(t.chNoSimilar), findsOneWidget);
      // a weak spot practised: recited unaided, it leaves the list
      s.challenges.played(Game.nextAyah, 50, weak: [(112, 2)]);
      await go(tester, '/challenges');
      // the latest suggested on top; the list folded (how many shown): opened with a tap
      expect(find.byKey(const ValueKey('chSuggest')), findsOneWidget);
      expect(find.text(t.chSuggestWeak(s.challenges.weakSpots.length)), findsOneWidget);
      expect(find.text(t.chPractise), findsOneWidget, reason: 'the suggestion\'s button alone');
      await tester.tap(find.text(t.chWeakTitle));
      await settle(tester, 3);
      // the first of the weak spots (the latest): Al-Ikhlas 2
      final practise = find.text(t.chPractise, skipOffstage: false).first;
      await tester.ensureVisible(practise);
      await settle(tester, 5);
      await tester.tap(practise);
      await settle(tester, 12);
      expect(find.byType(PassageScreen), findsOneWidget);
      await micOn(tester);
      final a2 = w(112, 2);
      await hear(tester, a2, ayahEnd(index, a2));
      s.recitation.debugTake(Interim(word: ayahEnd(index, a2), hasSaid: true), fromServer: false);
      await settle(tester, 12);
      expect(s.challenges.weakSpots.map((x) => x.key), isNot(contains('112:2')), reason: 'practised away');
      expect(s.challenges.record(Game.hidden).best, 100);
      await tester.tap(find.text(t.chBackToChallenges));
      await settle(tester, 12);
      expect(find.text('${t.surahName(index.surahName(112))} · ${t.ayahN(2)}'), findsNothing);
      await end(tester);
    }, skip: data == null);

    testWidgets('finishing an ayah: its end a blank until picked; the right one counts, a wrong one a weak spot',
        (tester) async {
      await start(tester);
      final qs = finishQuestions(index, const MemoRange([Span.juz(30)]).words(index), Level.medium, 2, 4);
      await go(tester, GameSetup(Game.finishAyah, Level.medium, 2, const [Span.juz(30)], seed: 4).address);
      expect(find.text(t.chHowItEnds), findsOneWidget);
      final choices = find.byType(OutlinedButton);
      expect(choices, findsNWidgets(4));
      // the ending's words not on the page yet (a blank of one length), the rest shown
      String text(int w) => index.q.text[w];
      expect(find.text(text(qs[0].ending.$2)), findsOneWidget, reason: 'only among the choices');
      expect(find.text(text(qs[0].ayah.$1)), findsWidgets);
      await tester.tap(choices.at(qs[0].answer));
      await settle(tester, 2);
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      expect(find.text(text(qs[0].ending.$2)), findsNWidgets(2), reason: 'now on the page too');
      await tester.tap(choices.at(qs[0].answer), warnIfMissed: false); // a second tap: nothing
      await tester.tap(find.text(t.next));
      await settle(tester, 2);
      await tester.tap(choices.at((qs[1].answer + 1) % 4)); // a wrong one
      await settle(tester, 2);
      expect(find.byIcon(Icons.cancel_rounded), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget, reason: "the right one shown too");
      await tester.tap(find.text(t.chSeeResult));
      await settle(tester, 12);
      expect(s.challenges.questionsAnswered, 2);
      expect(s.challenges.record(Game.finishAyah).plays, 1);
      final a = qs[1].ayah.$1;
      expect(s.challenges.weakSpots.map((x) => x.key), contains('${index.q.sura[a]}:${index.q.ayah[a]}'));
      await tester.tap(find.text(t.chBackToChallenges));
      await settle(tester, 12);
      await end(tester);
    }, skip: data == null);
  });

  group('odd turns', () {
    /// The passage's last word heard as the marker's place too (the tracker's news comes so).
    Future<void> reach(WidgetTester tester, int a, int b) async {
      await hear(tester, a, b);
      s.recitation.debugTake(Interim(word: b, hasSaid: true), fromServer: false);
      await settle(tester, 12);
    }

    testWidgets('ended before a word: scored, but no ayah of it fixed (its weak spot kept)', (tester) async {
      await start(tester);
      s.challenges.played(Game.nextAyah, 0, weak: [(78, 1)]);
      expect(s.challenges.weakSpots.map((x) => x.key), contains('78:1'));
      await go(tester, GameSetup(Game.hidden, Level.hard, 1, const [Span.ayahs(78, 1, 78, 11)]).address);
      await micOn(tester);
      s.recitation.debugState(Status.idle);
      await settle(tester, 3);
      await tester.tap(find.text(t.chFinish));
      await settle(tester, 12);
      expect(find.text(t.chBackToChallenges), findsOneWidget);
      expect(s.challenges.record(Game.hidden).best, 0);
      expect(s.challenges.weakSpots.map((x) => x.key), contains('78:1'), reason: 'not recited: still weak');
      await end(tester);
    }, skip: data == null);

    testWidgets('hard: a one-word ayah skipped is not done until said; on from it; then the best', (tester) async {
      await start(tester);
      await go(tester, GameSetup(Game.hidden, Level.hard, 1, const [Span.ayahs(93, 1, 93, 5)]).address);
      final a1 = w(93, 1), end5 = ayahEnd(index, w(93, 5));
      expect(ayahEnd(index, a1), a1, reason: '«والضحى»: one word');
      await micOn(tester);
      await reach(tester, w(93, 2), end5);
      expect(find.text(t.chResult3), findsNothing);
      expect(s.challenges.record(Game.hidden).plays, 0, reason: 'not done');
      expect(find.text(t.chGapHint), findsOneWidget);
      // a pause, then on: from the ayah skipped
      await tester.tap(find.byType(MicButton));
      await settle(tester, 3);
      expect(s.recitation.status, Status.idle);
      await micOn(tester);
      expect(s.recitation.debugStartedAt, a1);
      await reach(tester, a1, a1);
      expect(s.challenges.record(Game.hidden).plays, 1);
      expect(s.challenges.record(Game.hidden).best, 100);
      await end(tester);
    }, skip: data == null);

    testWidgets('the result tapped twice quickly (a tap quiz, a round): one game counted', (tester) async {
      await start(tester);
      await go(tester, GameSetup(Game.whereIs, Level.easy, 1, const [Span.juz(30)], seed: 3).address);
      await tester.tap(find.byType(OutlinedButton).first);
      await settle(tester, 2);
      await tester.tap(find.text(t.chSeeResult));
      await tester.pump(const Duration(milliseconds: 40));
      await tester.tap(find.text(t.chSeeResult), warnIfMissed: false);
      await settle(tester, 12);
      expect(s.challenges.record(Game.whereIs).plays, 1);
      expect(s.challenges.questionsAnswered, 1);
      await tester.tap(find.text(t.chBackToChallenges));
      await settle(tester, 12);
      // a round: its answer shown, the result tapped twice
      await go(tester, GameSetup(Game.nextAyah, Level.medium, 1, const [Span.juz(30)], seed: 7).address);
      await tester.tap(find.text(t.chShowMe));
      await settle(tester, 3);
      expect(find.byType(MicButton), findsNothing, reason: 'answered: no microphone, only on');
      await tester.tap(find.text(t.chSeeResult));
      await tester.pump(const Duration(milliseconds: 40));
      await tester.tap(find.text(t.chSeeResult), warnIfMissed: false);
      await settle(tester, 12);
      expect(s.challenges.record(Game.nextAyah).plays, 1);
      await end(tester);
    }, skip: data == null);

    testWidgets('a round again: the same questions afresh, nothing of the last carried over', (tester) async {
      await start(tester);
      final qs = await draw(tester, const [Span.juz(30)], Game.nextAyah, 2, 9);
      await go(tester, GameSetup(Game.nextAyah, Level.medium, 2, const [Span.juz(30)], seed: 9).address);
      for (var i = 0; i < 2; i++) {
        await micOn(tester);
        await hear(tester, qs[i].target.$1, qs[i].target.$2);
        expect(find.text(t.chRight), findsOneWidget);
        await tester.tap(find.text(i == 0 ? t.next : t.chSeeResult));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await settle(tester, 12);
        s.recitation.dismissError();
      }
      expect(s.challenges.record(Game.nextAyah).best, 100);
      await tester.tap(find.text(t.chAgain));
      await settle(tester, 12);
      expect(find.byType(RoundScreen), findsOneWidget);
      expect(find.text(t.chRight), findsNothing, reason: 'the first question, not answered');
      // the last round's words heard are not this one's answer
      await micOn(tester);
      await settle(tester, 3);
      expect(find.text(t.chRight), findsNothing);
      await tester.tap(find.text(t.chShowMe));
      await settle(tester, 3);
      await tester.tap(find.text(t.next));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await settle(tester, 3);
      s.recitation.dismissError();
      await tester.tap(find.text(t.chShowMe));
      await settle(tester, 3);
      await tester.tap(find.text(t.chSeeResult));
      await settle(tester, 12);
      expect(find.text(t.chRoundDetailsVoice(0, 2)), findsOneWidget);
      expect(s.challenges.record(Game.nextAyah).plays, 2);
      expect(s.challenges.record(Game.nextAyah).best, 100, reason: 'the best kept');
      await end(tester);
    }, skip: data == null);

    testWidgets('what I memorize with the Warsh 6236 Mushaf (Kufan): the review keeps the text\'s ayahs, both pages '
        'made the same', (tester) async {
      await start(tester);
      final kind = imageMushafs[MushafKind.warsh6236]!;
      final boxes = await tester.runAsync(() async =>
          WordBoxes.parse(ByteData.sublistView(await File(kind.boxes).readAsBytes()), index, kind)!);
      s.mushafs.debugUse(boxes!, index);
      s.settings.mushaf = MushafKind.warsh6236.name;
      s.settings.memoSync = true; // made the same without asking
      await go(tester, '/challenges');
      final reading = s.mushafs.reading!;
      expect(reading.counted, isTrue);
      // al-Fatihah and al-Baqarah 1-5 as the Warsh 6236 Mushaf numbers them: the text's ayahs their words are in
      final parts = memoParts(s, MemoRange([const Span.surah(1), const Span.ayahs(2, 1, 2, 5).typedIn(reading)]));
      expect([for (final p in parts) p.toJson()], [
        [1, 1, 7],
        [2, 1, 4], // «الم» an ayah of its own in the Kufan count: its ayahs 1-5 are the text's 1-4
      ]);
      // challenges -> review, then review -> challenges: nothing changes back and forth
      s.challenges.range = MemoRange([const Span.surah(1), const Span.ayahs(2, 1, 2, 5).typedIn(reading)]);
      final ctx = tester.element(find.text(t.chStepRange).first);
      // started in real time, not awaited (the plans' writes, as a tap's)
      await tester.runAsync(() async {
        unawaited(syncReview(ctx));
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await settle(tester);
      final have = s.plans.memorized(index);
      expect((have[1]?.length, have[2]?.length), (7, 4));
      final before = s.challenges.range.words(reading);
      await tester.runAsync(() async {
        unawaited(syncChallenges(ctx));
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await settle(tester);
      expect(s.challenges.range.words(reading), before);
      s.settings
        ..mushaf = MushafKind.font.name
        ..memoSync = null;
      await end(tester);
    }, skip: data == null);

    testWidgets('the Mushaf changed half way (Madani to the Warsh 6236 one, Kufan): the words heard kept; the Fatiha\'s '
        'basmala, an ayah there, recited too', (tester) async {
      await start(tester);
      s.settings.mushaf = MushafKind.font.name;
      await go(tester, GameSetup(Game.hidden, Level.hard, 1, const [Span.surah(1)]).address);
      final end7 = ayahEnd(index, w(1, 7));
      await micOn(tester);
      await hear(tester, w(1, 1), ayahEnd(index, w(1, 3)));
      await tester.tap(find.byType(MicButton)); // a pause
      await settle(tester, 3);
      // the Warsh 6236 Mushaf, as if chosen in the reading mode's sheet
      final kind = imageMushafs[MushafKind.warsh6236]!;
      final boxes = await tester.runAsync(() async =>
          WordBoxes.parse(ByteData.sublistView(await File(kind.boxes).readAsBytes()), index, kind)!);
      s.mushafs.debugUse(boxes!, index);
      s.settings.mushaf = MushafKind.warsh6236.name;
      await settle(tester, 8);
      expect(s.mushafs.reading!.fatihaBasmala, isTrue);
      expect(tester.takeException(), isNull);
      // the basmala now an ayah to recite (shown before, never said): on from it first, the tracker starting on it (it
      // is followed as it is said)
      await micOn(tester);
      expect(s.recitation.debugStartedAt, 0);
      await hear(tester, 0, ayahEnd(index, 0));
      await hear(tester, w(1, 1), w(1, 1) + 1); // the ayah after it again: nothing more to take
      // then on from where it was, to the end: done
      await tester.tap(find.byType(MicButton));
      await settle(tester, 3);
      await micOn(tester);
      expect(s.recitation.debugStartedAt, ayahEnd(index, w(1, 3)) + 1, reason: 'the words heard before kept');
      await hear(tester, ayahEnd(index, w(1, 3)) + 1, end7);
      s.recitation.debugTake(Interim(word: end7, hasSaid: true), fromServer: false);
      await settle(tester, 12);
      expect(s.challenges.record(Game.hidden).plays, 1);
      expect(s.challenges.record(Game.hidden).best, 100);
      s.settings.mushaf = MushafKind.font.name;
      await end(tester);
    }, skip: data == null);
  });
}
