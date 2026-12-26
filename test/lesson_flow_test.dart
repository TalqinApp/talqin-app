// A lesson of a plan in odd situations, the whole app running: each step done (listening skipped, passes heard to the
// end, reciting from memory), paused and on again, started over, the steps back and forth with the microphone on,
// words peeked at (and one too many), an ayah skipped, left half way and come back, the plan changed on the server
// meanwhile (sync), the Mushaf changed (its own count), and a review. The recitation is played as the screen tests do
// (no microphone: its messages taken as the phone's own).
//   TALQIN_TEST_DATA=assets/riwayat/warsh flutter test --dart-define=TALQIN_MAARIFAH=true test/lesson_flow_test.dart
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/app.dart';
import 'package:talqin/data/api.dart';
import 'package:talqin/data/challenges.dart' show Span;
import 'package:talqin/data/hifz.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/mushafs.dart';
import 'package:talqin/data/plans.dart';
import 'package:talqin/data/settings.dart';
import 'package:talqin/data/stats.dart' show dayOf;
import 'package:talqin/l10n/app_localizations.dart';
import 'package:talqin/recite/ear.dart';
import 'package:talqin/recite/recitation.dart';
import 'package:talqin/services.dart';
import 'package:talqin/ui/mushaf/image_page.dart' show LessonImages;
import 'package:talqin/ui/screens/lesson_screen.dart';
import 'package:talqin/ui/screens/review_screen.dart' show ReviewScreen, openReviewItem;
import 'package:talqin/ui/widgets/lesson_text.dart';
import 'package:talqin/ui/widgets/mic_button.dart';
import 'package:talqin/ui/widgets/common.dart' show CountBadge, SoftCard;
import 'package:talqin/ui/screens/find_screen.dart' show FindScreen;
import 'package:talqin/ui/screens/mutashabihat_screen.dart' show MutashabihatScreen;
import 'package:talqin/ui/mushaf/strip.dart' show QuranStrip;
import 'package:talqin_tracker/talqin_tracker.dart';

final data = Platform.environment['TALQIN_TEST_DATA'];

void main() {
  late Services s;
  late QuranIndex index;
  late AppLocalizations t;

  Future<void> start(WidgetTester tester) async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.withData({
      'setupDone': true, 'aiNoticeHidden': true, 'locale': 'ar',
      'share:guest': false, 'shareOff:guest': true, 'share:debug': false, 'shareOff:debug': true,
    });
    final dir = Directory.systemTemp.createTempSync('talqin_lessons');
    addTearDown(() => dir.existsSync() ? dir.deleteSync(recursive: true) : null);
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
    await tester.runAsync(() async {
      // signed in: the plans read from the file (real reading, outside the test's own clock)
      s.account.debugProfile = ('Reader', 'r@example.com');
      await s.plans.ready;
    });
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

  /// The plans written to their file meanwhile (real writing, outside the test's own clock), and the page after.
  Future<void> io(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// [act] done outside the test's own clock: what it starts (the plans written to their file) really runs, then the
  /// page after.
  Future<void> real(WidgetTester tester, void Function() act) async {
    await tester.runAsync(() async {
      act();
      await Future<void>.delayed(const Duration(milliseconds: 80));
    });
    await tester.pump(const Duration(milliseconds: 120));
  }

  /// A button tapped outside the test's own clock (it changes the plan, written to its file).
  Future<void> tapReal(WidgetTester tester, Finder f) async {
    await tester.runAsync(() async {
      await tester.tap(f);
      await Future<void>.delayed(const Duration(milliseconds: 150));
    });
    await settle(tester, 5);
  }

  Future<void> go(WidgetTester tester, String to) async {
    router.go(to);
    await settle(tester, 12);
  }

  Future<Plan> plan(WidgetTester tester, List<Part> parts,
      {int perDay = 5, int listens = 1, int repeats = 2, String mushaf = 'font'}) async {
    final p = await tester.runAsync(() => s.plans.add(
        preset: 'own', parts: parts, perDay: perDay, reciter: s.settings.reciter, listens: listens, repeats: repeats,
        mushaf: mushaf));
    return p!;
  }

  Plan stored(Plan p) => s.plans.byId(p.id)!;

  /// The microphone tapped (none in the tests: its failure settled), then the recitation as if listening.
  Future<void> micOn(WidgetTester tester) async {
    await tester.tap(find.byType(MicButton));
    // the real start failing (no microphone, no server here): settled first, however long it takes
    for (var i = 0; i < 40 && (s.recitation.error == null || s.recitation.status != Status.idle); i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pump(const Duration(milliseconds: 300));
    s.recitation.dismissError();
    s.recitation.debugState(Status.mic, Tracking.device);
    // where a recitation that connected would have put its marker: before the word it starts from
    final from = s.recitation.debugStartedAt;
    s.recitation.marker.value = Marker(from == null ? null : from - 1, null, before: true);
    await tester.pump(const Duration(milliseconds: 100));
  }

  /// The microphone tapped again: a pause.
  Future<void> micOff(WidgetTester tester) async {
    await tester.tap(find.byType(MicButton));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    s.recitation.debugState(Status.idle);
    await io(tester);
  }

  /// Words [a]..[b] recited, a few at a time, as the tracker hears them (the basmala's words left out).
  Future<void> recite(WidgetTester tester, int a, int b, {int step = 3}) async {
    for (var w = a; w <= b; w += step) {
      final e = min(w + step - 1, b);
      await real(tester, () => s.recitation.debugTake(Interim(word: e, hasSaid: true, said: (w, e)), fromServer: false));
    }
    await io(tester);
  }

  int w(int sura, int ayah) => index.firstWord(sura, ayah)!;
  int ayahEnd(int sura, int ayah) {
    final q = index.q;
    var e = w(sura, ayah);
    while (e + 1 < index.length && q.sura[e + 1] == sura && q.ayah[e + 1] == ayah) {
      e++;
    }
    return e;
  }

  /// How word [x] shows in the lesson now (hidden, heard, peeked...).
  WordLook lookOf(WidgetTester tester, int x) => tester.widget<LessonText>(find.byType(LessonText)).look(x);

  Future<void> end(WidgetTester tester) async {
    s.recitation.debugState(Status.idle);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
  }

  /// The celebration closed (a lesson or a review done); [heard]: a word of it, still shown as recited behind it (the
  /// lesson's last step kept, not the next lesson's first, the plan already at it).
  Future<void> closeCelebration(WidgetTester tester, {int? heard}) async {
    await settle(tester, 20);
    expect(find.text(t.continueAction), findsOneWidget, reason: 'the lesson celebrated');
    if (heard != null) expect(lookOf(tester, heard), WordLook.heard);
    await tapReal(tester, find.text(t.continueAction));
    await settle(tester, 12);
  }

  testWidgets('a whole lesson: listening skipped, two passes heard to the end, then from memory: done, 3 stars',
      (tester) async {
    await start(tester);
    final p = await plan(tester, [const Part(78, 1, 11)]);
    final l = p.lessons.first;
    expect((l.sura, l.from, l.to), (78, 1, 5));
    await go(tester, '/plans/${p.id}/lesson');
    expect(find.byType(LessonScreen), findsOneWidget);
    await tapReal(tester, find.text(t.skipSteps));
    await settle(tester);
    expect(stored(p).listened, stored(p).listens);
    // pass 1
    await micOn(tester);
    await recite(tester, w(78, 1), ayahEnd(78, 5));
    expect(stored(p).repeated, 1, reason: 'a pass heard to the end');
    // pass 2: from the first word again (the tracker sent back there)
    expect(s.recitation.marker.value.before, isTrue);
    await recite(tester, w(78, 1), ayahEnd(78, 5));
    expect(stored(p).repeated, 2);
    await settle(tester, 5);
    expect(s.recitation.busy, isFalse, reason: 'the passes done: the microphone off for the next step');
    // from memory: the words hidden, shown as heard
    await micOn(tester);
    await recite(tester, w(78, 1), ayahEnd(78, 5));
    await closeCelebration(tester, heard: w(78, 1));
    expect(stored(p).done[0]?.$2, 3, reason: 'no word peeked: three stars');
    expect(find.byType(LessonScreen), findsNothing, reason: 'no mistakes: the page closed');
    await end(tester);
  }, skip: data == null);

  testWidgets('a pass broken off: paused, on from there; started over; a pass of fewer than half the words is not one',
      (tester) async {
    await start(tester);
    final p = await plan(tester, [const Part(78, 1, 11)], repeats: 3);
    await tester.runAsync(() => s.plans.nextStep(p));
    await go(tester, '/plans/${p.id}/lesson');
    await micOn(tester);
    await recite(tester, w(78, 1), ayahEnd(78, 2));
    await micOff(tester);
    // paused: the button says it goes on from there (a play sign), the last word heard still lit, its ayah boxed
    expect(find.text(t.resume), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    expect(tester.widget<LessonText>(find.byType(LessonText)).marker, ayahEnd(78, 2));
    expect(find.text(t.startOver), findsOneWidget);
    // on again: from the word after the last heard, the pass goes on and counts
    await micOn(tester);
    await recite(tester, w(78, 3), ayahEnd(78, 5));
    expect(stored(p).repeated, 1);
    // the end alone (fewer than half the words): no pass
    s.recitation.seek(w(78, 4));
    await settle(tester, 2);
    await recite(tester, w(78, 4), ayahEnd(78, 5));
    expect(stored(p).repeated, 1, reason: 'not a pass: the end only');
    // paused, then started over from the first word: a whole pass counts
    await micOff(tester);
    await tester.tap(find.byKey(const ValueKey('lessonRestart')));
    await settle(tester, 3);
    await micOn(tester);
    await recite(tester, w(78, 1), ayahEnd(78, 5));
    expect(stored(p).repeated, 2);
    await end(tester);
  }, skip: data == null);

  testWidgets('the page images one at a time (swiped): another page looked at while reciting, the recited one comes '
      'back a moment after; started over: the first page at once', (tester) async {
    await start(tester);
    final kind = imageMushafs[MushafKind.warsh6236]!;
    final boxes = await tester.runAsync(() async =>
        WordBoxes.parse(ByteData.sublistView(await File(kind.boxes).readAsBytes()), index, kind)!);
    s.mushafs.debugUse(boxes!, index);
    s.settings.swipePages = true;
    final p = await plan(tester, [const Part(2, 1, 25)], perDay: 25, mushaf: 'warsh6236');
    await tester.runAsync(() => s.plans.skipSteps(p));
    await go(tester, '/plans/${p.id}/lesson');
    PageController turn() => tester.widget<PageView>(find.byType(PageView)).controller!;
    int page() => turn().page!.round();
    final pageOf = boxes.pages.wordPage;
    final first = pageOf[w(2, 1)];
    // the first word of the lesson's second page
    var second = w(2, 1);
    while (pageOf[second] == first) {
      second++;
    }
    expect(page(), 0);
    await micOn(tester);
    await recite(tester, w(2, 1), second + 2);
    await settle(tester, 6);
    expect(page(), 1, reason: 'the reader on the second page: turned there');
    // the reader looks back at the first page, and goes on reciting the second
    await tester.fling(find.byType(PageView), const Offset(-500, 0), 1500);
    await settle(tester, 8);
    expect(page(), 0);
    await recite(tester, second + 3, second + 5, step: 1);
    await settle(tester, 6);
    expect(page(), 0, reason: 'turned by hand a moment ago: left there');
    // a moment later, the reader still (a breath, no new word): back to the recited page by itself
    await tester.pump(const Duration(seconds: 5));
    await settle(tester, 6);
    expect(page(), 1, reason: 'the recited page back');
    // looked away again, then on reciting after the moment: back with the words too
    await tester.fling(find.byType(PageView), const Offset(-500, 0), 1500);
    await settle(tester, 8);
    expect(page(), 0);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 4300)));
    await recite(tester, second + 6, second + 8, step: 1);
    await settle(tester, 6);
    expect(page(), 1, reason: 'the recited page back');
    // paused there, started over: the first page at once (not when the microphone is on again)
    await micOff(tester);
    await settle(tester, 6);
    expect(page(), 1);
    await tester.tap(find.byKey(const ValueKey('lessonRestart')));
    await settle(tester, 8);
    expect(page(), 0, reason: 'started over: its first page');
    await end(tester);
  }, skip: data == null);

  testWidgets('a long lesson paused far down: the page stays where it was (not back to the first ayah), the controls '
      'under the page (not over it); a tap hides them while reciting, another shows them', (tester) async {
    await start(tester);
    final p = await plan(tester, [const Part(2, 1, 25)], perDay: 25);
    await tester.runAsync(() => s.plans.skipSteps(p));
    await go(tester, '/plans/${p.id}/lesson');
    final list = find.descendant(of: find.byType(LessonScreen), matching: find.byType(Scrollable)).first;
    double at() => tester.state<ScrollableState>(list).position.pixels;
    await micOn(tester);
    expect(find.byType(AppBar), findsNothing, reason: 'reciting: no title');
    await recite(tester, w(2, 1), ayahEnd(2, 20), step: 6);
    await settle(tester, 10);
    expect(at(), greaterThan(200), reason: 'the text follows the reader down');
    final followed = at();
    await tester.drag(list, const Offset(0, -700)); // read on down the page
    await settle(tester, 10);
    expect(at(), greaterThan(followed + 200), reason: 'far down');
    // the controls are under the page: the list ends above them
    final listBottom = tester.getRect(list).bottom, micTop = tester.getRect(find.byType(MicButton)).top;
    expect(listBottom, lessThanOrEqualTo(micTop + 1), reason: 'not floating over the text');
    // a tap on the page while reciting: the page alone (the controls hidden); another: back
    await tester.tapAt(Offset(tester.getRect(list).center.dx, tester.getRect(list).center.dy));
    await settle(tester, 4);
    expect(find.byType(MicButton), findsNothing, reason: 'tapped: the page alone');
    await tester.tapAt(Offset(tester.getRect(list).center.dx, tester.getRect(list).center.dy));
    await settle(tester, 4);
    expect(find.byType(MicButton), findsOneWidget);
    final before = at();
    await micOff(tester);
    await settle(tester, 10);
    expect(find.byType(AppBar), findsOneWidget, reason: 'paused: the bars back');
    expect(at(), closeTo(before, 120), reason: 'paused: the page where it was, not back at the top');
    expect(tester.widget<LessonText>(find.byType(LessonText)).marker, ayahEnd(2, 20), reason: 'the last word lit');
    // on again: still there
    await micOn(tester);
    await settle(tester, 10);
    expect(at(), greaterThan(200));
    await micOff(tester);
    await end(tester);
  }, skip: data == null);

  testWidgets('the steps back and forth with the microphone on: it stops, nothing heard carried over', (tester) async {
    await start(tester);
    final p = await plan(tester, [const Part(78, 1, 11)]);
    await tester.runAsync(() => s.plans.nextStep(p));
    await go(tester, '/plans/${p.id}/lesson');
    await micOn(tester);
    await recite(tester, w(78, 1), ayahEnd(78, 3));
    expect(find.text(t.skipSteps), findsNothing, reason: 'reciting: the page alone, no steps to skip');
    // paused, on to reciting from memory
    await micOff(tester);
    await tapReal(tester, find.text(t.skipSteps));
    expect(stored(p).repeated, stored(p).repeats);
    expect(find.text(t.resume), findsNothing, reason: 'another step: no pause carried over');
    expect(lookOf(tester, w(78, 2)), WordLook.hidden, reason: 'the words heard repeating not shown from memory');
    // the words of the last step not shown here: from memory, every word hidden
    await micOn(tester);
    await recite(tester, w(78, 1), ayahEnd(78, 2));
    await micOff(tester);
    expect(lookOf(tester, w(78, 2)), WordLook.heard);
    // back a step: repeating again, from nothing
    await tapReal(tester, find.text(t.stepBack));
    await settle(tester, 5);
    expect(stored(p).repeated, lessThan(stored(p).repeats));
    expect(lookOf(tester, w(78, 2)), WordLook.plain, reason: 'nothing heard in this step yet');
    await micOn(tester);
    await recite(tester, w(78, 1), ayahEnd(78, 5));
    expect(stored(p).repeated, greaterThan(0));
    await end(tester);
  }, skip: data == null);

  testWidgets('from memory: six words peeked (no star left), a seventh refused; an ayah skipped: not done until said',
      (tester) async {
    await start(tester);
    final p = await plan(tester, [const Part(78, 1, 11)]);
    await tester.runAsync(() => s.plans.skipSteps(p));
    await go(tester, '/plans/${p.id}/lesson');
    // the step's card: the text first
    expect(find.text(t.introRecite), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('introText')));
    await settle(tester, 4);
    expect(find.text(t.introRecite), findsNothing);
    // peeks: a word held shows (two for a star), no popup in a lesson
    final words = [w(78, 1), w(78, 1) + 1, w(78, 3), w(78, 3) + 1, w(78, 4), w(78, 5), w(78, 3) + 2];
    expect(maxPeeks, 6);
    for (final x in words.take(6)) {
      await tester.longPress(find.text(index.q.text[x]).first);
      await settle(tester, 2);
    }
    expect(find.byKey(const ValueKey('peek.word')), findsNothing, reason: 'a lesson: the word at once');
    await tester.longPress(find.text(index.q.text[words[6]]).first);
    await settle(tester, 2);
    expect(find.text(t.peekLimit(maxPeeks)), findsOneWidget, reason: 'a seventh: refused, said so');
    // ayah 1, then ayahs 3 to 5 (2 skipped)
    await micOn(tester);
    await recite(tester, w(78, 1), ayahEnd(78, 1));
    s.recitation.debugTake(Interim(word: w(78, 3), hasSaid: true, said: (w(78, 3), w(78, 3))), fromServer: false);
    await recite(tester, w(78, 3), ayahEnd(78, 5));
    expect(stored(p).done, isEmpty, reason: 'an ayah skipped');
    expect(find.text(t.lessonSkipped), findsOneWidget, reason: 'the end reached, an ayah skipped');
    // paused; on again: from the ayah skipped
    await micOff(tester);
    expect(find.text(t.lessonSkipped), findsOneWidget);
    await micOn(tester);
    expect(s.recitation.debugStartedAt, w(78, 2), reason: 'on from the ayah skipped');
    await recite(tester, w(78, 2), ayahEnd(78, 2));
    await closeCelebration(tester);
    expect(stored(p).done[0]?.$2, 0, reason: 'six words seen: no star');
    expect(find.byType(LessonScreen), findsNothing);
    await end(tester);
  }, skip: data == null);

  testWidgets('a whole short ayah skipped (one or two words): not done until said', (tester) async {
    await start(tester);
    // Ad-Duha 1-5: «والضحى» (one word, in both counts), ...
    final p = await plan(tester, [const Part(93, 1, 11)]);
    await tester.runAsync(() => s.plans.skipSteps(p));
    await go(tester, '/plans/${p.id}/lesson');
    final l = stored(p).lessons.first;
    expect((l.sura, l.from), (93, 1));
    expect(ayahEnd(93, 1) - w(93, 1) + 1, 1, reason: 'a one-word ayah');
    await micOn(tester);
    await recite(tester, w(93, 2), ayahEnd(93, l.to));
    expect(stored(p).done, isEmpty, reason: 'ayah 1 never said');
    expect(find.text(t.lessonSkipped), findsOneWidget);
    await micOff(tester);
    await micOn(tester);
    expect(s.recitation.debugStartedAt, w(93, 1), reason: 'on from the ayah skipped');
    await recite(tester, w(93, 1), ayahEnd(93, 1));
    await closeCelebration(tester);
    expect(stored(p).done.containsKey(0), isTrue);
    await end(tester);
  }, skip: data == null);

  testWidgets('a short ayah left out, its first word guessed as the next ayah began: taken back, not done', (tester) async {
    await start(tester);
    // An-Naba 6-10: «وخلقناكم أزواجا» (8) left out, «وجعلنا» (9's first word) first heard as «وخلقناكم»
    final p = await plan(tester, [const Part(78, 6, 10)]);
    await tester.runAsync(() => s.plans.skipSteps(p));
    await go(tester, '/plans/${p.id}/lesson');
    Future<void> placed(int a, int b) => real(
        tester,
        () => s.recitation.debugTake(
            Piece(t0: 0, t1: 1, heard: '', w0: a, w1: b, words: [
              for (var x = a; x <= b; x++) WordVerdict(w: x, v: Verdict.ok, t0: 0, t1: 1),
            ]),
            fromServer: false));
    await micOn(tester);
    await recite(tester, w(78, 6), ayahEnd(78, 7));
    await placed(w(78, 6), ayahEnd(78, 7));
    await real(tester,
        () => s.recitation.debugTake(Interim(word: w(78, 8), hasSaid: true, said: (w(78, 8), w(78, 8))), fromServer: false));
    await placed(w(78, 9), ayahEnd(78, 9));
    expect(s.recitation.said.contains(w(78, 8)), isFalse, reason: 'the guess taken back');
    await recite(tester, w(78, 10), ayahEnd(78, 10));
    await placed(w(78, 10), ayahEnd(78, 10));
    expect(stored(p).done, isEmpty, reason: 'ayah 8 never said');
    expect(lookOf(tester, w(78, 8)), isNot(WordLook.heard));
    expect(find.text(t.lessonSkipped), findsOneWidget);
    await micOff(tester);
    await micOn(tester);
    expect(s.recitation.debugStartedAt, w(78, 8), reason: 'on from the ayah left out');
    await recite(tester, w(78, 8), ayahEnd(78, 8));
    await closeCelebration(tester);
    expect(stored(p).done.containsKey(0), isTrue);
    await end(tester);
  }, skip: data == null);

  testWidgets('the plan changed on the server meanwhile (sync): the passes and the lesson still kept', (tester) async {
    await start(tester);
    final p = await plan(tester, [const Part(78, 1, 11)], repeats: 2);
    await tester.runAsync(() => s.plans.nextStep(p));
    await go(tester, '/plans/${p.id}/lesson');
    await micOn(tester);
    await recite(tester, w(78, 1), ayahEnd(78, 5));
    expect(stored(p).repeated, 1);
    // what the server had, merged with this phone's, comes back: every plan read again (new objects)
    final doc = s.plans.toDoc();
    await tester.runAsync(() => s.plans.applyDoc(doc));
    await settle(tester, 2);
    expect(identical(stored(p), p), isFalse, reason: 'the plans read again');
    await recite(tester, w(78, 1), ayahEnd(78, 5));
    expect(stored(p).repeated, 2, reason: 'the second pass kept in the plan as it is now');
    await settle(tester, 5);
    await micOn(tester);
    await recite(tester, w(78, 1), ayahEnd(78, 5));
    await closeCelebration(tester);
    expect(stored(p).done.containsKey(0), isTrue, reason: 'the lesson kept as learned');
    await end(tester);
  }, skip: data == null);

  testWidgets('the plan\'s Mushaf changed on another device mid-lesson (the Warsh 6236 one: Kufan): the microphone off, '
      'its words afresh as counted there; the steps kept', (tester) async {
    await start(tester);
    final kind = imageMushafs[MushafKind.warsh6236]!;
    final boxes = await tester.runAsync(() async =>
        WordBoxes.parse(ByteData.sublistView(await File(kind.boxes).readAsBytes()), index, kind)!);
    s.mushafs.debugUse(boxes!, index);
    final p = await plan(tester, [const Part(1, 1, 7)], perDay: 7, repeats: 2);
    await tester.runAsync(() => s.plans.nextStep(p));
    await go(tester, '/plans/${p.id}/lesson');
    expect(lookOf(tester, 0), WordLook.plain, reason: 'the Madani count: its basmala before the surah');
    await micOn(tester);
    await recite(tester, w(1, 1), ayahEnd(1, 5));
    expect(stored(p).repeated, 0);
    // another device chose the Warsh 6236 Mushaf for it: the plan comes back counted the Kufan way
    final k = recountPlan(stored(p), 'warsh6236', index, s.library.kufan!);
    final doc = s.plans.toDoc();
    doc['plans'] = [for (final j in doc['plans'] as List) (j as Map)['id'] == p.id ? k.toJson() : j];
    await tester.runAsync(() => s.plans.applyDoc(doc));
    await settle(tester, 5);
    expect(stored(p).mushaf, 'warsh6236');
    expect(s.recitation.status, Status.idle, reason: 'it listened for the words as counted before');
    expect(tester.takeException(), isNull);
    // a pass now: from the basmala (an ayah there) to the end, counted
    await micOn(tester);
    await recite(tester, 0, ayahEnd(1, 7));
    expect(stored(p).repeated, 1);
    expect(stored(p).mushaf, 'warsh6236');
    await end(tester);
  }, skip: data == null);

  testWidgets('left half way and come back: the microphone off, the step as it was, nothing heard shown',
      (tester) async {
    await start(tester);
    final p = await plan(tester, [const Part(78, 1, 11)]);
    await tester.runAsync(() => s.plans.skipSteps(p));
    await go(tester, '/plans/${p.id}/lesson');
    await micOn(tester);
    await recite(tester, w(78, 1), ayahEnd(78, 3));
    await go(tester, '/plans');
    expect(s.recitation.status, Status.idle, reason: 'the page left: the microphone off');
    expect(stored(p).done, isEmpty);
    await go(tester, '/plans/${p.id}/lesson');
    expect(lookOf(tester, w(78, 2)), WordLook.hidden, reason: 'from memory again: hidden');
    await micOn(tester);
    await recite(tester, w(78, 1), ayahEnd(78, 5));
    await closeCelebration(tester);
    expect(stored(p).done[0]?.$2, 3);
    await end(tester);
  }, skip: data == null);

  testWidgets('a review: from memory alone; done, its next review later', (tester) async {
    await start(tester);
    final p = await plan(tester, [const Part(78, 1, 11)]);
    await tester.runAsync(() => s.plans.skipSteps(p));
    await tester.runAsync(() => s.plans.learned(p, p.lessons.first, 3, index: index));
    final before = stored(p).reviews[0];
    await go(tester, '/plans/${p.id}/review/0');
    expect(find.text(t.reviewTitle), findsOneWidget);
    expect(find.text(t.skipSteps), findsNothing);
    // its surah's introduction from the title; not while reciting (no title then)
    await tester.tap(find.byKey(const ValueKey('surahInfo')));
    for (var i = 0; i < 20 && find.byKey(const ValueKey('infoGoal')).evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await settle(tester, 3);
    }
    expect(find.text(t.surahName(index.surahName(78))), findsWidgets);
    expect(find.byKey(const ValueKey('infoGoal')), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded).last);
    await settle(tester, 6);
    expect(find.byKey(const ValueKey('infoGoal')), findsNothing);
    await micOn(tester);
    expect(find.byKey(const ValueKey('surahInfo')), findsNothing);
    await recite(tester, w(78, 1), ayahEnd(78, 5));
    await closeCelebration(tester);
    expect(stored(p).reviews[0]!.$1, greaterThan(before!.$1), reason: 'a stage on');
    await end(tester);
  }, skip: data == null);

  testWidgets('a plan\'s lesson reviewed in the Mushaf chosen for reviews (the Warsh 6236 one, Kufan; its plan Madani): asked '
      'first, its ayahs counted there, still its plan\'s review', (tester) async {
    await start(tester);
    final kind = imageMushafs[MushafKind.warsh6236]!;
    final boxes = await tester.runAsync(() async =>
        WordBoxes.parse(ByteData.sublistView(await File(kind.boxes).readAsBytes()), index, kind)!);
    s.mushafs.debugUse(boxes!, index);
    final p = await plan(tester, [const Part(78, 1, 11)]);
    await tester.runAsync(() => s.plans.skipSteps(p));
    await tester.runAsync(() => s.plans.learned(p, p.lessons.first, 3, index: index));
    final before = stored(p).reviews[0]!;
    await go(tester, '/review');
    final l = stored(p).lessons.first;
    final item = ReviewItem('lesson', '${p.id}/0', l.pieces, plan: stored(p), lesson: l);
    expect(s.settings.reviewMushaf, isNull);
    openReviewItem(tester.element(find.byType(ReviewScreen)), item);
    await settle(tester, 8);
    expect(find.byType(LessonScreen), findsNothing, reason: 'asked first');
    await tester.tap(find.byKey(const ValueKey('revMushaf-warsh6236')));
    await settle(tester, 12);
    expect(s.settings.reviewMushaf, 'warsh6236');
    final screen = tester.widget<LessonScreen>(find.byType(LessonScreen));
    expect((screen.part, screen.partKey), ('lesson', '${p.id}/0'), reason: 'another Mushaf than its plan\'s');
    expect(find.text(t.reviewTitle), findsOneWidget);
    expect(find.byType(LessonImages), findsOneWidget, reason: 'the Warsh 6236 pages');
    await micOn(tester);
    await recite(tester, w(78, 1), ayahEnd(78, 11));
    await closeCelebration(tester);
    expect(stored(p).reviews[0]!.$1, greaterThan(before.$1), reason: 'its plan\'s review a stage on');
    expect(stored(p).mushaf, 'font', reason: 'the plan itself unchanged');
    // in its own Mushaf: the plan's own review page, as before
    s.settings.reviewMushaf = 'font';
    await go(tester, '/review');
    openReviewItem(tester.element(find.byType(ReviewScreen)), item);
    await settle(tester, 12);
    expect(tester.widget<LessonScreen>(find.byType(LessonScreen)).part, isNull);
    await end(tester);
  }, skip: data == null);

  testWidgets('the mutashabihat page: an ayah found by typing its words (the search page), the ones like it shown',
      (tester) async {
    await start(tester);
    await go(tester, '/mutashabihat');
    for (var i = 0; i < 50 && find.byKey(const ValueKey('mutSearch')).evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100))); // its data read
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.byKey(const ValueKey('mutSearch')));
    await settle(tester, 6);
    expect(find.byType(FindScreen), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'الذين يقيمون الصلاة ويؤتون الزكاة وهم بالاخرة هم يوقنون');
    await tester.pump(const Duration(milliseconds: 300));
    await settle(tester, 4);
    final index = s.library.index!;
    Finder strip(int w) => find.byWidgetPredicate((x) => x is QuranStrip && x.from <= w && x.to >= w);
    final w27 = index.firstWord(27, 3)! + 4, w31 = index.firstWord(31, 3)! + 4; // the text's count (Kufan 31:4)
    final card = find.ancestor(of: strip(w27), matching: find.byType(SoftCard));
    expect(card, findsOneWidget, reason: 'An-Naml 3 among the places');
    await tester.ensureVisible(card);
    await settle(tester, 2);
    await tester.tap(card);
    for (var i = 0; i < 50 && strip(w31).evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100))); // its groups read
      await tester.pump(const Duration(milliseconds: 100));
    }
    await settle(tester, 6);
    expect(find.byType(FindScreen), findsNothing, reason: 'back on the mutashabihat page');
    expect(find.byType(MutashabihatScreen), findsOneWidget);
    expect(strip(w27), findsWidgets);
    expect(strip(w31), findsWidgets, reason: 'Luqman 4, like it');
    await end(tester);
  }, skip: data == null);

  testWidgets('the review\'s setup: the Mushaf to review in, chosen there, shown chosen at once', (tester) async {
    await start(tester);
    await go(tester, '/review'); // nothing memorized yet: the setup open
    bool on(String k) => tester
        .widget<CountBadge>(find.descendant(of: find.byKey(ValueKey('revMushaf-$k')), matching: find.byType(CountBadge)).first)
        .on;
    expect((on('warsh6236'), on('font')), (false, false), reason: 'none chosen yet');
    for (final k in ['warsh6236', 'font']) {
      await tester.ensureVisible(find.byKey(ValueKey('revMushaf-$k')));
      await settle(tester, 2);
      await tester.tap(find.byKey(ValueKey('revMushaf-$k')));
      await settle(tester, 3);
      expect(s.settings.reviewMushaf, k);
      expect((on('warsh6236'), on('font')), (k == 'warsh6236', k == 'font'));
    }
    await end(tester);
  }, skip: data == null);

  /// [f] brought into view on the review page (built further down when not yet).
  Future<void> reach(WidgetTester tester, Finder f) async {
    final list = find.descendant(of: find.byType(ReviewScreen), matching: find.byType(Scrollable)).first;
    for (var i = 0; i < 40 && f.evaluate().isEmpty; i++) {
      await tester.drag(list, const Offset(0, -200));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.runAsync(() => Scrollable.ensureVisible(tester.element(f.first), alignment: 0.4));
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('the review page: the whole Quran added, a juz a day (its two hizbs), one marked reviewed alone',
      (tester) async {
    await start(tester);
    await go(tester, '/review');
    final list = find.descendant(of: find.byType(ReviewScreen), matching: find.byType(Scrollable)).first;
    expect(find.text(t.revStartHelp), findsOneWidget);
    // a step's explanation behind its (?), not under it
    expect(find.text(t.revMineHelp), findsNothing);
    await tester.tap(find.byTooltip(t.whatIsThis).first);
    await settle(tester, 4);
    expect(find.text(t.revMineHelp), findsOneWidget);
    await tester.tap(find.text(t.howPlansOk));
    await settle(tester, 4);
    Future<void> add() async {
      // when it was memorized: nothing chosen at first, the button waits for it
      expect(tester.widget<FilledButton>(find.byKey(const ValueKey('addDone'))).onPressed, isNull);
      await tester.ensureVisible(find.byKey(const ValueKey('addLong')));
      await settle(tester, 2);
      await tester.tap(find.byKey(const ValueKey('addLong')));
      await settle(tester, 2);
      await tester.ensureVisible(find.byKey(const ValueKey('addDone')));
      await settle(tester, 4);
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const ValueKey('addDone')));
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await settle(tester, 8);
    }

    // in real time: the sheet's answer, and the plans written after it, in real time too
    await tester.runAsync(() async => tester.tap(find.byKey(const ValueKey('revAdd'))));
    await settle(tester, 8);
    expect(find.text(t.revAddTitle), findsOneWidget);
    // the challenges' sheet: nothing ticked, so nothing to add yet; pages of the reader's Mushaf: page 1 is al-Fatihah
    expect(tester.widget<FilledButton>(find.byKey(const ValueKey('addDone'))).onPressed, isNull);
    await tester.tap(find.text(t.chPagesKind));
    await settle(tester, 4);
    await tester.enterText(find.widgetWithText(TextField, t.chFromPage), '1');
    await tester.enterText(find.widgetWithText(TextField, t.chToPage), '1');
    await settle(tester, 4);
    await add();
    expect([for (final p in s.plans.hifz.portions.single.parts) p.toJson()], [
      [1, 1, 7],
    ]);
    expect(s.plans.hifz.portions.single.recent, isFalse);
    // the challenges have none of it: asked whether to change them too; yes (not ticked: asked again next time)
    Future<void> answer({bool keep = false}) async {
      expect(find.text(t.memoAlsoChallenges), findsOneWidget);
      if (keep) {
        await tester.tap(find.byKey(const ValueKey('memoKeep')));
        await settle(tester, 2);
      }
      await tester.tap(find.byKey(const ValueKey('memoYes')));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100))); // its answer, in real time
      await settle(tester, 6);
    }

    await answer();
    expect(s.challenges.range.spans, [const Span.surah(1)]);
    expect(s.settings.memoSync, isNull);
    // taken off the review: asked again, the challenges emptied too
    await reach(tester, find.byTooltip(t.revRemove));
    await tester.runAsync(() async {
      await tester.tap(find.byTooltip(t.revRemove));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await settle(tester, 8);
    await answer();
    expect(s.challenges.range.isEmpty, isTrue);
    expect(s.plans.hifz.portions, isEmpty);
    // added again: asked again; ticked: not asked after
    await reach(tester, find.byKey(const ValueKey('revAdd')));
    await tester.runAsync(() async => tester.tap(find.byKey(const ValueKey('revAdd'))));
    await settle(tester, 8);
    await tester.tap(find.text(t.chPagesKind));
    await settle(tester, 4);
    await tester.enterText(find.widgetWithText(TextField, t.chFromPage), '1');
    await tester.enterText(find.widgetWithText(TextField, t.chToPage), '1');
    await settle(tester, 4);
    await add();
    await answer(keep: true);
    expect(s.challenges.range.spans, [const Span.surah(1)]);
    expect(s.settings.memoSync, isTrue);
    // again: al-Fatihah ticked and faded (memorized already); the whole Quran: only the rest added, the challenges
    // changed without asking
    await reach(tester, find.byKey(const ValueKey('revAdd')));
    await tester.runAsync(() async => tester.tap(find.byKey(const ValueKey('revAdd'))));
    await settle(tester, 8);
    final fatiha = tester.widget<CheckboxListTile>(find.byType(CheckboxListTile).first);
    expect((fatiha.value, fatiha.onChanged), (true, null));
    expect(find.text(t.memoHadFaded), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byKey(const ValueKey('addDone'))).onPressed, isNull, reason: 'nothing new');
    // page 1 typed again: memorized already, said; nothing added
    await tester.tap(find.text(t.chPagesKind));
    await settle(tester, 4);
    await tester.enterText(find.widgetWithText(TextField, t.chFromPage), '1');
    await tester.enterText(find.widgetWithText(TextField, t.chToPage), '1');
    await settle(tester, 4);
    expect(find.text(t.memoHadAll), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byKey(const ValueKey('addDone'))).onPressed, isNull);
    await tester.enterText(find.widgetWithText(TextField, t.chFromPage), '');
    await tester.enterText(find.widgetWithText(TextField, t.chToPage), '');
    await settle(tester, 4);
    await tester.tap(find.byKey(const ValueKey('memoWhole')));
    await settle(tester, 4);
    await add();
    expect(find.text(t.memoAlsoChallenges), findsNothing);
    expect(s.plans.hifz.portions.last.parts.first.sura, 2, reason: 'al-Fatihah not added twice');
    expect(s.challenges.range.spans, [for (var x = 1; x <= 114; x++) Span.surah(x)]);
    expect(find.text(t.revMineAmount('30')), findsOneWidget);
    expect(find.byKey(const ValueKey('revAdd')), findsNothing, reason: 'all of it memorized: nothing to add');
    await reach(tester, find.byKey(const ValueKey('amount1juz')));
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const ValueKey('amount1juz')));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await settle(tester, 6);
    expect(s.plans.hifz.amount, const ReviewAmount(1, 'juz'));
    final r = s.plans.reviewDay(index, dayOf(DateTime.now()));
    expect(r.far, hasLength(2));
    expect(r.roundDays, 30);
    // the setup open: today's review not shown yet; saved (folded): under it
    expect(find.text(t.revToday), findsNothing, reason: 'the setup first');
    await reach(tester, find.byKey(const ValueKey('revSetupSave')));
    await tester.tap(find.byKey(const ValueKey('revSetupSave')));
    await settle(tester, 6);
    expect(find.byKey(const ValueKey('revAdd')), findsNothing, reason: 'folded');
    await reach(tester, find.text(t.revLeft(2)));
    expect(find.text(t.revLeft(2)), findsOneWidget);
    await reach(tester, find.byKey(ValueKey('self${r.far.first.key}')));
    // asked first: not now, nothing recorded; then yes
    await tester.tap(find.byKey(ValueKey('self${r.far.first.key}')));
    await settle(tester, 4);
    expect(find.text(t.revSelfYes), findsOneWidget);
    await tester.tap(find.text(t.cancel));
    await settle(tester, 4);
    expect(s.plans.hifz.marks, isEmpty);
    await tester.tap(find.byKey(ValueKey('self${r.far.first.key}')));
    await settle(tester, 4);
    await tester.runAsync(() async {
      await tester.tap(find.text(t.revSelfYes));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await settle(tester, 6);
    expect(find.text(t.revLeft(1)), findsOneWidget);
    expect(s.plans.hifz.marks, {r.far.first.key});
    // taken back (a tap by mistake), then marked again
    final undo = find.byKey(ValueKey('undo${r.far.first.key}'));
    expect(undo, findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(undo);
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await settle(tester, 6);
    expect(s.plans.hifz.marks, isEmpty);
    expect(find.text(t.revLeft(2)), findsOneWidget);
    await tester.tap(find.byKey(ValueKey('self${r.far.first.key}')));
    await settle(tester, 4);
    await tester.runAsync(() async {
      await tester.tap(find.text(t.revSelfYes));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await settle(tester, 6);
    expect(s.plans.hifz.marks, {r.far.first.key});
    // the setup opened again: today's review hidden while it is changed
    await tester.drag(list, const Offset(0, 4000));
    await settle(tester, 4);
    await tester.tap(find.text(t.revSetup));
    await settle(tester, 6);
    expect(find.text(t.revLeft(1)), findsNothing, reason: 'the setup open');
    // a custom amount: so many pages
    await reach(tester, find.byKey(const ValueKey('amountCustom')));
    await tester.tap(find.byKey(const ValueKey('amountCustom')));
    await settle(tester, 4);
    await reach(tester, find.text(t.reviewUnitPage));
    await tester.runAsync(() async {
      await tester.tap(find.text(t.reviewUnitPage));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await settle(tester, 4);
    expect(s.plans.hifz.amount, const ReviewAmount(1, 'page'));
    await end(tester);
  }, skip: data == null);

  testWidgets('a part of the distant past recited from memory: the share done, the round goes on after it',
      (tester) async {
    await start(tester);
    final last = index.ayahCount(78);
    await tester.runAsync(() => s.plans.addMemorized([Part(78, 1, last)], recent: false));
    await go(tester, '/'); // the page opened afresh (the router is the app's own: it stays where a test left it)
    await go(tester, '/review');
    final item = s.plans.reviewDay(index, dayOf(DateTime.now())).far.single;
    expect(item.key, '78:1-$last');
    // on top, the one thing to do: its part named, one big button (the part's own button too, under it)
    expect(find.text(t.revLeft(1)), findsOneWidget);
    expect(find.text(t.todayStartReview), findsOneWidget);
    expect(find.byKey(ValueKey('recite${item.key}')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('revStart')));
    await settle(tester, 8);
    // the Mushaf to review in, asked the first time
    expect(find.byType(LessonScreen), findsNothing);
    await tester.tap(find.byKey(const ValueKey('revMushaf-font')));
    await settle(tester, 12);
    expect(s.settings.reviewMushaf, 'font');
    expect(find.byType(LessonScreen), findsOneWidget);
    expect(find.text(t.reviewTitle), findsOneWidget);
    await micOn(tester);
    await recite(tester, w(78, 1), ayahEnd(78, last));
    await closeCelebration(tester);
    expect(s.plans.hifz.farDay, dayOf(DateTime.now()));
    expect(s.plans.hifz.at, (78 + 1, 1));
    expect(s.plans.hifz.weak, isEmpty, reason: 'no peek');
    // back on the review page: done, no button, what comes next
    expect(find.byType(ReviewScreen), findsOneWidget);
    expect(find.text(t.todayReviewDone), findsOneWidget);
    expect(find.byKey(const ValueKey('revStart')), findsNothing);
    expect(find.text(t.todayNextReview(t.todayTomorrow)), findsOneWidget, reason: 'every day a review day');
    await end(tester);
  }, skip: data == null);

  testWidgets('the plans page: today\'s lesson on top, one button opens it; learned, done and the next day said',
      (tester) async {
    await start(tester);
    final p = await plan(tester, [const Part(78, 1, 11)]);
    await go(tester, '/plans');
    expect(find.text(t.todayLesson), findsOneWidget);
    expect(find.text(t.planBegin), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('planStart')));
    await settle(tester, 12);
    expect(find.byType(LessonScreen), findsOneWidget);
    // the listening step: its card says what to do (how many times), its (?) says more; the play button what it does
    expect(find.text(t.introListen(t.introTimes(stored(p).method.listen))), findsOneWidget);
    expect(find.text(t.introGoListen), findsOneWidget);
    expect(find.text(t.micListen), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('stepHow')));
    await settle(tester, 6);
    expect(find.textContaining(t.listenHint), findsOneWidget);
    await tester.tap(find.text(t.howPlansOk));
    await settle(tester, 6);
    // on to repeating: its card, and the microphone says so
    await tapReal(tester, find.text(t.skipSteps));
    expect(find.text(t.introGoRepeat), findsOneWidget);
    expect(find.text(t.micRepeat), findsOneWidget);
    // learned (from memory, to the end): the plans page says it is done for today
    await tester.runAsync(() => s.plans.skipSteps(stored(p)));
    await settle(tester, 4);
    expect(find.text(t.micRecite), findsOneWidget);
    await micOn(tester);
    await recite(tester, w(78, 1), ayahEnd(78, 5));
    await closeCelebration(tester);
    await go(tester, '/');
    await go(tester, '/plans');
    expect(find.text(t.todayLessonDone), findsOneWidget);
    expect(find.byKey(const ValueKey('planStart')), findsNothing);
    await end(tester);
  }, skip: data == null);
}
