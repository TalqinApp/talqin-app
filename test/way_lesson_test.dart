// Lessons by a way of memorizing (methods.dart), the whole app running, the reciter a pretend one (it says what it was
// asked to play; a round heard when the test says so): the parts listened to and repeated one by one, linked, the
// whole lesson last; the words outside the step faded; a part recited from memory twice (the second pass hidden again,
// a word held shown at no cost); a long ayah cut at its pauses (only its words played and followed); an ayah held while
// listening (the reciter paused, on again after; heard alone, the step's listening goes on later from the ayah it was
// at, nothing counted) and while repeating (the microphone paused); none held while reciting it all; the steps' list
// (a tap goes to one); the way changed on another device mid-lesson. And the plan page: a ready way chosen, one made
// (its steps shown as they change), kept, used, deleted (the plan keeps its copy).
//   TALQIN_TEST_DATA=assets/riwayat/warsh flutter test test/way_lesson_test.dart
import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/app.dart';
import 'package:talqin/data/api.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/methods.dart';
import 'package:talqin/data/mushafs.dart' show MushafKind;
import 'package:talqin/data/plans.dart';
import 'package:talqin/data/stats.dart' show dayOf;
import 'package:talqin/data/settings.dart';
import 'package:talqin/l10n/app_localizations.dart';
import 'package:talqin/recite/ear.dart';
import 'package:talqin/recite/listen.dart';
import 'package:talqin/recite/recitation.dart';
import 'package:talqin/services.dart';
import 'package:talqin/ui/screens/new_plan_screen.dart' show NewPlanScreen, PlanCount;
import 'package:talqin/ui/screens/plans_screen.dart' show PlanCard, PlansScreen;
import 'package:talqin/ui/screens/lesson_screen.dart' show LessonScreen, stepCardsHidden;
import 'package:talqin/ui/screens/mutashabihat_screen.dart' show MutashabihatScreen;
import 'package:talqin/ui/mushaf/strip.dart' show QuranStrip;
import 'package:talqin/ui/screens/review_screen.dart' show ReviewScreen;
import 'package:talqin/ui/screens/way_screen.dart';
import 'package:talqin/ui/theme.dart';
import 'package:talqin/ui/way_ui.dart' show WayExample, lessonWhere, waySummary;
import 'package:talqin/ui/widgets/common.dart' show HomeButton, StepNumber;
import 'package:talqin/ui/widgets/lesson_text.dart';
import 'package:talqin/ui/widgets/mic_button.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

final data = Platform.environment['TALQIN_TEST_DATA'];

/// A reciter that plays nothing: what it was asked, kept; a round heard to its end when the test says ([round]).
class FakePlayer extends ReciterPlayer {
  FakePlayer(super.audio, [super.settings]);
  final played = <({List<(int, int)> ayahs, int times, (int, int)? clip, int start, int lead})>[];
  VoidCallback? _round;
  Completer<void>? _done;
  int _left = 0;
  int fakeAt = 0; // where in its ayahs it is

  @override
  int get at => fakeAt;

  @override
  Future<void> play({
    required QuranIndex index,
    required String riwayah,
    required String reciter,
    required List<(int, int)> ayahs,
    int times = 1,
    bool free = false,
    VoidCallback? onRound,
    (int, int)? clip,
    int start = 0,
    int lead = 0,
  }) {
    final before = _done;
    _done = null;
    before?.complete(); // the one before ends (a new play ends it)
    played.add((ayahs: ayahs, times: times, clip: clip, start: start, lead: lead));
    _round = onRound;
    _left = times;
    fakeAt = start;
    playing = true;
    paused = false;
    loading = false;
    now = ayahs[start.clamp(0, ayahs.length - 1)];
    notifyListeners();
    return (_done = Completer<void>()).future;
  }

  /// One round heard to its end (the last: it stops).
  void heard() {
    _round?.call();
    if (--_left <= 0) _finish();
  }

  void _finish() {
    playing = paused = false;
    now = null;
    notifyListeners();
    final d = _done;
    _done = null;
    d?.complete();
  }

  @override
  Future<void> pause() async {
    if (!playing) return;
    paused = true;
    notifyListeners();
  }

  @override
  Future<void> resume() async {
    paused = false;
    notifyListeners();
  }

  @override
  Future<void> stop() async => _finish();
}

void main() {
  late Services s;
  late QuranIndex index;
  late AppLocalizations t;
  late FakePlayer player;

  setUp(() => ReciterPlayer.make = FakePlayer.new);
  tearDown(() => ReciterPlayer.make = ReciterPlayer.new);

  Future<void> start(WidgetTester tester) async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.withData({
      'setupDone': true, 'aiNoticeHidden': true, 'locale': 'ar',
      'share:guest': false, 'shareOff:guest': true, 'share:debug': false, 'shareOff:debug': true,
    });
    final dir = Directory.systemTemp.createTempSync('talqin_ways');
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
    player = s.player as FakePlayer;
    await tester.runAsync(() async {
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

  Future<void> io(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> real(WidgetTester tester, void Function() act) async {
    await tester.runAsync(() async {
      act();
      await Future<void>.delayed(const Duration(milliseconds: 80));
    });
    await tester.pump(const Duration(milliseconds: 120));
  }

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

  Future<Plan> plan(WidgetTester tester, List<Part> parts, Method m, {int perDay = 12}) async =>
      (await tester.runAsync(() => s.plans.add(
          preset: 'own', parts: parts, perDay: perDay, reciter: s.settings.reciter, method: m)))!;

  Plan stored(Plan p) => s.plans.byId(p.id)!;

  Future<void> micOn(WidgetTester tester) async {
    await tester.tap(find.byType(MicButton));
    for (var i = 0; i < 40 && (s.recitation.error == null || s.recitation.status != Status.idle); i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pump(const Duration(milliseconds: 300));
    s.recitation.dismissError();
    s.recitation.debugState(Status.mic, Tracking.device);
    final from = s.recitation.debugStartedAt;
    s.recitation.marker.value = Marker(from == null ? null : from - 1, null, before: true);
    await tester.pump(const Duration(milliseconds: 100));
  }

  /// Words [a]..[b] recited, a few at a time, as the tracker hears them.
  Future<void> recite(WidgetTester tester, int a, int b, {int step = 3}) async {
    for (var w = a; w <= b; w += step) {
      final e = min(w + step - 1, b);
      await real(tester, () => s.recitation.debugTake(Interim(word: e, hasSaid: true, said: (w, e)), fromServer: false));
    }
    await io(tester);
  }

  /// A round of the step's listening heard (the pretend reciter at its end), the plan written after.
  Future<void> round(WidgetTester tester) async {
    await real(tester, player.heard);
    await io(tester);
  }

  /// A text in the steps' bar on top (the step's card over the page says it too).
  Finder inBar(String text) => find.descendant(of: find.byKey(const ValueKey('steps')), matching: find.text(text));

  Future<void> play(WidgetTester tester) async {
    await tapReal(tester, find.byIcon(Icons.play_arrow_rounded));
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

  BuildContext context(WidgetTester tester) => tester.element(find.byType(Scaffold).last);
  WordLook lookOf(WidgetTester tester, int x) => tester.widget<LessonText>(find.byType(LessonText)).look(x);
  List<LessonStep> stepsNow(Plan p) => stepsOf(stored(p).method, index, lessonWords(index, stored(p).current!));

  Future<void> end(WidgetTester tester) async {
    s.recitation.debugState(Status.idle);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
  }

  Future<void> closeCelebration(WidgetTester tester) async {
    await settle(tester, 20);
    expect(find.text(t.continueAction), findsOneWidget, reason: 'the lesson celebrated');
    await tapReal(tester, find.text(t.continueAction));
    await settle(tester, 12);
  }

  const linked = Method(id: 'x', split: CutBy.parts, size: 3, listen: 1, repeat: 1, link: Link.all, linkRepeat: 1, whole: 1);

  testWidgets('three linked parts: each listened to and repeated, linked, the whole repeated, then recited: done',
      (tester) async {
    await start(tester);
    final p = await plan(tester, [const Part(67, 1, 12)], linked);
    final steps = stepsNow(p);
    expect(steps.length, 9);
    final (p1, p2, p3) = (steps[0], steps[2], steps[5]);
    await go(tester, '/plans/${p.id}/lesson');
    expect(find.textContaining(t.stepOf(1, 9)), findsOneWidget);
    expect(inBar(t.stepListenPart(1)), findsOneWidget);
    expect((lookOf(tester, p1.first), lookOf(tester, p2.first), lookOf(tester, p3.last)),
        (WordLook.plain, WordLook.faded, WordLook.faded), reason: 'part 1 at hand, the others faded');

    // 1. part 1 listened to: its ayahs (the basmala first: Al-Mulk 1), once
    await play(tester);
    final first = player.played.last;
    expect(first.ayahs.first, (67, 0));
    expect(first.ayahs.skip(1).first, (67, 1));
    expect(first.ayahs.last, (67, index.q.ayah[p1.last]));
    expect((first.clip, first.times, first.start, first.lead), (null, 1, 0, 1), reason: 'whole ayahs: nothing cut');
    await round(tester);
    expect((stored(p).stage, stored(p).count), (1, 0), reason: 'listened to its times: on to repeating it');
    // 2. repeated
    await micOn(tester);
    expect(s.recitation.debugStartedAt, index.recitedFrom(p1.first));
    await recite(tester, p1.first, p1.last);
    await settle(tester, 5);
    expect(stored(p).stage, 2);
    expect(s.recitation.busy, isFalse, reason: 'the step done: the microphone off');
    // 3. part 2 listened to (no basmala), 4. repeated
    await play(tester);
    expect((player.played.last.ayahs.first, player.played.last.lead), ((67, index.q.ayah[p2.first]), 0));
    await round(tester);
    await micOn(tester);
    await recite(tester, p2.first, p2.last);
    await settle(tester, 5);
    // 5. parts 1-2 together: part 3 faded only
    expect(inBar(t.stepRepeatParts(1, 2)), findsOneWidget);
    expect((lookOf(tester, p1.first), lookOf(tester, p2.last), lookOf(tester, p3.first)),
        (WordLook.plain, WordLook.plain, WordLook.faded));
    await micOn(tester);
    await recite(tester, p1.first, p2.last);
    await settle(tester, 5);
    expect(stored(p).stage, 5);
    // 6-7. part 3
    await play(tester);
    await round(tester);
    await micOn(tester);
    await recite(tester, p3.first, p3.last);
    await settle(tester, 5);
    // 8. the whole lesson repeated (nothing faded)
    expect(inBar(t.stepRepeatWhole), findsOneWidget);
    expect(lookOf(tester, p3.last), WordLook.plain);
    await micOn(tester);
    await recite(tester, p1.first, p3.last);
    await settle(tester, 5);
    // 9. from memory: all hidden
    expect(stored(p).stage, 8);
    expect(lookOf(tester, p2.first), WordLook.hidden);
    await micOn(tester);
    await recite(tester, p1.first, p3.last);
    await closeCelebration(tester);
    expect(stored(p).done[0]?.$2, 3);
    expect((stored(p).stage, stored(p).count), (0, 0), reason: 'the next lesson from its first step');
    await end(tester);
  }, skip: data == null);

  testWidgets('a part recited from memory twice: hidden again for the second time, a word held shown at no cost',
      (tester) async {
    await start(tester);
    const m = Method(id: 'x', split: CutBy.parts, size: 2, listen: 0, repeat: 0, test: 2);
    final p = await plan(tester, [const Part(78, 1, 11)], m, perDay: 8);
    final steps = stepsNow(p);
    expect([for (final x in steps) x.kind], [StepKind.test, StepKind.test, StepKind.recite]);
    final a = steps[0];
    await go(tester, '/plans/${p.id}/lesson');
    expect(inBar(t.stepTestPart(1)), findsOneWidget);
    expect((lookOf(tester, a.first), lookOf(tester, steps[1].first)), (WordLook.hidden, WordLook.faded));
    // a word held: shown, free
    tester.widget<LessonText>(find.byType(LessonText)).onPeek!(a.last);
    await settle(tester, 2);
    expect(lookOf(tester, a.last), WordLook.heard);
    await micOn(tester);
    await recite(tester, a.first, a.last);
    await settle(tester, 3);
    expect((stored(p).stage, stored(p).count), (0, 1));
    expect(s.recitation.busy, isTrue, reason: 'once more: the microphone on, from the part\'s first word');
    expect(lookOf(tester, a.first), WordLook.hidden, reason: 'the second time hidden again');
    expect(lookOf(tester, a.last), WordLook.hidden);
    // half of it said again: shown as said, the rest hidden still
    final half = (a.first + a.last) ~/ 2;
    await recite(tester, a.first, half);
    expect((lookOf(tester, a.first), lookOf(tester, a.last)), (WordLook.heard, WordLook.hidden));
    await recite(tester, half + 1, a.last);
    await settle(tester, 5);
    expect((stored(p).stage, stored(p).count), (1, 0));
    expect(s.recitation.busy, isFalse);
    await end(tester);
  }, skip: data == null);

  testWidgets('the whole lesson listened to first: its basmala then, not in part 1\'s listening after', (tester) async {
    await start(tester);
    const m = Method(id: 'x', split: CutBy.parts, size: 2, first: 1, listen: 2, repeat: 1);
    final p = await plan(tester, [const Part(67, 1, 12)], m);
    final steps = stepsNow(p);
    expect((steps[0].kind, steps[0].whole, steps[1].kind, steps[1].from), (StepKind.listen, true, StepKind.listen, 1));
    await go(tester, '/plans/${p.id}/lesson');
    await play(tester);
    expect((player.played.last.ayahs.first, player.played.last.lead), ((67, 0), 1), reason: 'the first step: the basmala');
    await round(tester);
    expect(stored(p).stage, 1);
    await play(tester);
    expect((player.played.last.ayahs.first, player.played.last.lead), ((67, 1), 0),
        reason: 'part 1 from its first ayah, the basmala heard already');
    await end(tester);
  }, skip: data == null);

  testWidgets('the step cards after the first hidden by the reader (a box ticked): not shown again until the app is opened again',
      (tester) async {
    await start(tester);
    stepCardsHidden = false;
    addTearDown(() => stepCardsHidden = false);
    final p = await plan(tester, [const Part(67, 1, 12)], linked);
    final p1 = stepsNow(p)[0];
    await go(tester, '/plans/${p.id}/lesson');
    expect(find.text(t.introGoListen), findsOneWidget);
    expect(find.byKey(const ValueKey('introHide')), findsNothing, reason: 'the first step\'s card: never hidden');
    await tester.tap(find.byKey(const ValueKey('introText')));
    await settle(tester, 3);
    await play(tester);
    await round(tester);
    expect(stored(p).stage, 1);
    expect(find.text(t.introGoRepeat), findsOneWidget);
    // ticked, unticked, ticked: this card stays until it is begun or its text shown
    Checkbox box() => tester.widget<Checkbox>(find.descendant(of: find.byKey(const ValueKey('introHide')), matching: find.byType(Checkbox)));
    expect(box().value, isFalse);
    for (final v in [true, false, true]) {
      await tester.tap(find.byKey(const ValueKey('introHide')));
      await settle(tester, 3);
      expect((stepCardsHidden, box().value), (v, v));
      expect(find.text(t.introGoRepeat), findsOneWidget);
    }
    await tester.tap(find.byKey(const ValueKey('introText')));
    await settle(tester, 3);
    expect(find.text(t.introGoRepeat), findsNothing);
    await micOn(tester);
    await recite(tester, p1.first, p1.last);
    await settle(tester, 5);
    expect(stored(p).stage, 2);
    expect(find.text(t.introGoListen), findsNothing, reason: 'hidden: the next step\'s card too');
    // the app opened again (nothing kept): the cards back
    stepCardsHidden = false;
    await go(tester, '/');
    await go(tester, '/plans/${p.id}/lesson');
    expect(find.text(t.introGoListen), findsOneWidget);
    await end(tester);
  }, skip: data == null);

  testWidgets('the King Fahd text in a lesson: its size from the Tt button (as the Quran page\'s); the mutashabihat lit (held: its sheet) '
      'when chosen, a tap on one opening nothing', (tester) async {
    await start(tester);
    final p = await plan(tester, [const Part(2, 1, 5)], const Method(id: 'x', listen: 1, repeat: 1));
    await go(tester, '/plans/${p.id}/lesson');
    await tester.tap(find.byKey(const ValueKey('introText')));
    await settle(tester, 3);
    double sizeOf(int w) => tester
        .widget<Text>(find.descendant(of: find.byType(LessonText), matching: find.text(index.q.text[w])).first)
        .style!
        .fontSize!;
    expect(sizeOf(w(2, 3)), closeTo(25 * s.settings.quranSize / 27, 0.01));
    await tester.tap(find.byKey(const ValueKey('textSize')));
    await settle(tester, 6);
    expect(find.byType(Slider), findsOneWidget);
    s.settings.quranSize = 36;
    await settle(tester, 3);
    expect(sizeOf(w(2, 3)), closeTo(25 * 36 / 27, 0.01), reason: 'the page behind it grows as the slider moves');
    await tester.tapAt(const Offset(20, 40)); // beside the sheet
    await settle(tester, 6);
    // the mutashabihat: none lit at first; lit, the ayahs like others (2:2, not 2:3)
    final c = TalqinColors.light;
    Color? behind(int word) {
      final box = find
          .ancestor(of: find.descendant(of: find.byType(LessonText), matching: find.text(index.q.text[word])).first,
              matching: find.byType(Container))
          .first;
      return (tester.widget<Container>(box).decoration as BoxDecoration?)?.color;
    }

    expect(behind(w(2, 2)), isNull);
    await tester.runAsync(() => s.mutashabihat.readAyahs());
    s.settings.pageAlike = true;
    await settle(tester, 3);
    expect(behind(w(2, 2)), c.alikeBg);
    expect(behind(w(2, 3)), isNull);
    // a tap on one opens nothing (lit only to be seen); held, as any ayah: its sheet
    Future<void> tapWord(int word, {bool hold = false}) async {
      final f = find.descendant(of: find.byType(LessonText), matching: find.text(index.q.text[word])).first;
      await tester.ensureVisible(f);
      await settle(tester, 3);
      hold ? await tester.longPress(f) : await tester.tap(f);
      await settle(tester, 8);
    }

    await tapWord(w(2, 2));
    expect(find.text(t.listenAyah), findsNothing);
    await tapWord(w(2, 2), hold: true);
    expect(find.text(t.listenAyah), findsOneWidget);
    // there, the ayahs like it: how many; their sheet over this one, nothing in it leaving the lesson
    final groups = (await tester.runAsync(() => s.mutashabihat.of(2, 2)))!;
    final n = <Object>{for (final g in groups) ...g.muts}.length;
    expect(n, greaterThan(0));
    await settle(tester, 4);
    expect(find.text(t.mutAction(n)), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('ayahAlike')));
    await settle(tester, 3);
    await tester.tap(find.byKey(const ValueKey('ayahAlike')));
    await settle(tester, 6);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200))); // its groups read
    await settle(tester, 6);
    expect(find.byType(MutashabihatScreen), findsNothing);
    expect(find.text(t.mutCredit), findsOneWidget);
    expect(find.byKey(const ValueKey('mutWholeSurah')), findsNothing, reason: 'nothing that leaves the lesson');
    final w83 = s.library.index!.firstWord(8, 3)! + 2; // 8:3 among them
    expect(find.byWidgetPredicate((x) => x is QuranStrip && x.from <= w83 && x.to >= w83), findsWidgets);
    await tester.tap(find.byWidgetPredicate((x) => x is QuranStrip && x.from <= w83 && x.to >= w83).first);
    await settle(tester, 6);
    expect(find.byType(LessonScreen), findsOneWidget, reason: 'a tap there: still in the lesson');
    await tester.tap(find.byTooltip(MaterialLocalizations.of(tester.element(find.byType(LessonScreen))).closeButtonTooltip).last);
    await settle(tester, 6);
    expect(find.text(t.mutCredit), findsNothing);
    expect(find.text(t.listenAyah), findsOneWidget, reason: 'back to the ayah\'s sheet');
    await end(tester);
  }, skip: data == null);

  testWidgets('short surahs on a page as one lesson (Al-Ikhlas, Al-Falaq, An-Nas): named so, each one\'s basmala heard '
      'once, parts never cut after a basmala, repeated and recited as one: done', (tester) async {
    await start(tester);
    final pageOf = pagesOf(index, index.fontPages);
    final p = (await tester.runAsync(() => s.plans.add(
        preset: 'juz_amma', parts: presets(index).first.$2, perDay: 5, pages: 1, pageOf: pageOf,
        reciter: s.settings.reciter, method: const Method(id: 'x', listen: 1, repeat: 1))))!;
    final l = p.lessons.first;
    expect([for (final x in l.pieces) x.sura], [112, 113, 114]);
    // cut in parts by another way: no part ends on a basmala (it goes with its surah's first ayah)
    final words = lessonWords(index, l);
    for (final m in [linked, const Method(id: 'y', split: CutBy.ayahs, size: 1)]) {
      for (final part in cutLesson(index, words, m)) {
        expect(index.q.ayah[part.$2], isNot(0), reason: 'a part ends on an ayah, never on a basmala');
      }
    }
    await go(tester, '/plans/${p.id}/lesson');
    expect(find.textContaining(context(tester).surahName(113)), findsWidgets);
    await play(tester);
    final heard = player.played.last.ayahs;
    expect(heard.first, (112, 0), reason: 'its basmala first');
    expect(heard.where((a) => a.$2 == 0).toList(), [(112, 0), (113, 0), (114, 0)], reason: 'each basmala once');
    expect(heard.last, (114, 6));
    expect(player.played.last.clip, isNull);
    await round(tester);
    await micOn(tester);
    await recite(tester, words.$1, words.$2);
    await settle(tester, 5);
    expect(stored(p).stage, 2);
    await micOn(tester);
    await recite(tester, words.$1, words.$2);
    await closeCelebration(tester);
    expect(stored(p).done[0]?.$2, 3);
    expect(s.plans.learnedAyahs()[113]?.length, 5);
    await end(tester);
  }, skip: data == null);

  testWidgets('a long ayah cut at its pauses (Al-Baqarah 282): only a part\'s words played and followed',
      (tester) async {
    await start(tester);
    const m = Method(id: 'x', split: CutBy.parts, size: 3, listen: 1, repeat: 1);
    final p = await plan(tester, [const Part(2, 282, 282)], m);
    final steps = stepsNow(p);
    final p1 = steps[0], p2 = steps[2];
    expect((p1.kind, p2.kind, p2.from), (StepKind.listen, StepKind.listen, 2));
    await go(tester, '/plans/${p.id}/lesson');
    expect(find.textContaining(t.stepAyahPart(282)), findsWidgets, reason: 'what to do, with the part\'s ayah');
    await play(tester);
    expect(player.played.last.ayahs, [(2, 282)]);
    expect(player.played.last.clip, (p1.first, p1.last), reason: 'cut inside the ayah: its words only');
    await round(tester);
    await micOn(tester);
    expect(s.recitation.debugStartedAt, p1.first);
    await recite(tester, p1.first, p1.last);
    await settle(tester, 5);
    expect(stored(p).stage, 2);
    await play(tester);
    expect(player.played.last.clip, (p2.first, p2.last));
    await round(tester);
    await micOn(tester);
    expect(s.recitation.debugStartedAt, p2.first, reason: 'from the part\'s first word, inside the ayah');
    await end(tester);
  }, skip: data == null);

  testWidgets('an ayah held while listening: paused, on again after; heard alone, the listening later from there',
      (tester) async {
    await start(tester);
    const m = Method(id: 'x', listen: 2, repeat: 1, ayahRepeats: 2);
    final p = await plan(tester, [const Part(78, 1, 11)], m, perDay: 5);
    await go(tester, '/plans/${p.id}/lesson');
    await play(tester);
    expect(player.played.last.ayahs.take(5).toList(), [(78, 0), (78, 1), (78, 1), (78, 2), (78, 2)],
        reason: 'each ayah twice running, the basmala once');
    expect(player.played.last.lead, 1, reason: 'the basmala in the first round only');
    await round(tester);
    expect((stored(p).stage, stored(p).count), (0, 1));
    player.fakeAt = 4; // the second round at ayah 2
    // held, then the sheet closed: paused meanwhile, on again after
    final hold = tester.widget<LessonText>(find.byType(LessonText)).onHold!;
    hold(w(78, 3));
    await settle(tester, 6);
    expect(player.paused, isTrue);
    expect(find.text(t.listenAyah), findsOneWidget);
    expect(find.text(t.tafsirAction), findsOneWidget);
    await tester.tapAt(const Offset(20, 40)); // beside the sheet
    await settle(tester, 8);
    expect(find.text(t.listenAyah), findsNothing);
    expect((player.playing, player.paused), (true, false), reason: 'on again as it was');
    // held again, the ayah heard alone: the step's listening left (not counted), the ayah alone played
    hold(w(78, 3));
    await settle(tester, 6);
    await tapReal(tester, find.text(t.listenAyah));
    expect(player.played.last.ayahs, [(78, 3)]);
    expect((stored(p).stage, stored(p).count), (0, 1), reason: 'heard alone: nothing counted');
    await real(tester, player.heard); // the ayah heard to its end
    await settle(tester, 3);
    expect(player.playing, isFalse);
    // play: the step's listening on from where it was left, its one round left
    await play(tester);
    expect((player.played.last.start, player.played.last.times), (4, 1));
    expect(player.played.last.ayahs.first, (78, 0));
    await round(tester);
    expect((stored(p).stage, stored(p).count), (1, 0), reason: 'that round counted: on to repeating');
    // the next step's card over the page; asked for the text, a real hold on a word of the page: the sheet
    expect(find.text(t.introGoRepeat), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('introText')));
    await settle(tester, 4);
    await tester.longPress(find.text(index.q.text[w(78, 2)]).first);
    await settle(tester, 6);
    expect(find.text(t.listenAyah), findsOneWidget);
    await tester.tapAt(const Offset(20, 40));
    await settle(tester, 8);
    await end(tester);
  }, skip: data == null);

  testWidgets('an ayah held while repeating: the microphone paused, on from where it was; none held reciting it all',
      (tester) async {
    await start(tester);
    const m = Method(id: 'x', listen: 0, repeat: 2);
    final p = await plan(tester, [const Part(78, 1, 11)], m, perDay: 5);
    await go(tester, '/plans/${p.id}/lesson');
    expect(find.text(t.introRepeat(t.introTimes(2))), findsOneWidget);
    await micOn(tester);
    expect(find.text(t.introRepeat(t.introTimes(2))), findsNothing, reason: 'begun: its card gone');
    await recite(tester, w(78, 1), ayahEnd(78, 2));
    final hold = tester.widget<LessonText>(find.byType(LessonText)).onHold!;
    hold(w(78, 2));
    await settle(tester, 6);
    expect(s.recitation.status, isNot(Status.mic), reason: 'paused for the sheet');
    s.recitation.debugState(Status.idle);
    await tester.tapAt(const Offset(20, 40));
    await settle(tester, 8);
    expect(find.text(t.resume), findsOneWidget, reason: 'paused: on from there');
    // an ayah heard alone here: the keyboard's space pauses the reciter and goes on, the microphone stays off
    player.play(
        index: s.library.index!, riwayah: 'warsh', reciter: s.settings.reciter, ayahs: const [(78, 2)]).ignore();
    await settle(tester, 4);
    for (final paused in [true, false]) {
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await settle(tester, 4);
      expect((player.paused, player.playing, s.recitation.started), (paused, true, false));
    }
    await player.stop();
    await settle(tester, 4);
    // on again: from the word after the last heard; the pass counts
    await micOn(tester);
    expect(s.recitation.debugStartedAt, w(78, 3));
    await recite(tester, w(78, 3), ayahEnd(78, 5));
    expect((stored(p).stage, stored(p).count), (0, 1));
    // reciting it all from memory: nothing held opens a sheet (a hidden word held is a peek)
    await tester.runAsync(() => s.plans.skipSteps(stored(p), stepsNow(p)));
    await settle(tester, 4);
    s.recitation.debugState(Status.idle);
    await settle(tester, 4);
    expect(tester.widget<LessonText>(find.byType(LessonText)).onHold, isNull);
    expect(find.text(t.introRecite), findsOneWidget, reason: 'the last step: its card');
    await end(tester);
  }, skip: data == null);

  testWidgets('a step begun: the page brought to its first words (near the top); back to the first: the top',
      (tester) async {
    await start(tester);
    final p = await plan(tester, [const Part(67, 1, 12)], linked);
    final steps = stepsNow(p);
    await go(tester, '/plans/${p.id}/lesson');
    ScrollPosition list() => Scrollable.of(tester.element(find.byType(LessonText))).position;
    double topOf(int w) {
      // the word's own box (its text may be found elsewhere too): the one whose place matches the step's word
      final all = find.text(index.q.text[w]);
      final tops = [for (var i = 0; i < all.evaluate().length; i++) tester.getRect(all.at(i)).top];
      return tops.reduce((a, b) => (a - 200).abs() < (b - 200).abs() ? a : b);
    }

    expect(list().pixels, 0);
    // on to listening to part 3 (from the steps' list): its first words near the top
    await tapReal(tester, find.textContaining(t.stepOf(1, 9)));
    await settle(tester, 4);
    await tapReal(tester, find.text(t.stepListenPart(3)).last);
    await settle(tester, 8);
    expect(stored(p).stage, 5);
    expect(list().pixels, greaterThan(150), reason: 'scrolled down to part 3');
    final listTop = tester.getRect(find.byType(LessonText)).top + list().pixels; // the list's own top on the screen
    expect(topOf(steps[5].first), lessThan(listTop + list().viewportDimension * 0.3), reason: 'near the top');
    // the reader scrolls a little: left there (the same step)
    await tester.drag(find.byType(LessonText), const Offset(0, 120));
    await settle(tester, 6);
    final moved = list().pixels;
    await tester.pump(const Duration(seconds: 1));
    expect(list().pixels, moved);
    // back to the first step: the top again
    await tapReal(tester, find.textContaining(t.stepOf(6, 9)));
    await settle(tester, 4);
    await tapReal(tester, find.text(t.stepListenPart(1)).last);
    await settle(tester, 8);
    expect(list().pixels, 0);
    await end(tester);
  }, skip: data == null);

  testWidgets('the steps\' list: a tap on one goes to it; the way changed on another device: its steps from the first',
      (tester) async {
    await start(tester);
    final p = await plan(tester, [const Part(67, 1, 12)], linked);
    await go(tester, '/plans/${p.id}/lesson');
    await tapReal(tester, find.textContaining(t.stepOf(1, 9)));
    await settle(tester, 4);
    expect(find.text(t.stepsAll), findsOneWidget);
    await tapReal(tester, find.text(t.stepRepeatParts(1, 2)).last);
    await settle(tester, 6);
    expect(stored(p).stage, 4);
    expect(find.textContaining(t.stepOf(5, 9)), findsOneWidget);
    await micOn(tester);
    // another device changed the plan's way (one more part): the microphone off, its steps from the first
    final doc = s.plans.toDoc();
    final plans = [for (final x in doc['plans'] as List) {...(x as Map<String, dynamic>)}];
    plans.first['method'] = linked.copyWith(size: 4).toJson();
    plans.first['at'] = [0, 0];
    plans.first['updated'] = (plans.first['updated'] as int) + 1;
    await tester.runAsync(() => s.plans.applyDoc({...doc, 'plans': plans}));
    await settle(tester, 6);
    expect(s.recitation.busy, isFalse);
    expect(find.textContaining(t.stepOf(1, stepsNow(p).length)), findsOneWidget);
    await end(tester);
  }, skip: data == null);

  /// On the plan page (its way of memorizing at its end): [f] scrolled to, then tapped.
  Future<void> tapPlan(WidgetTester tester, Finder f) async {
    final list = find.descendant(of: find.byType(NewPlanScreen), matching: find.byType(Scrollable)).first;
    for (var i = 0; i < 50 && f.evaluate().isEmpty; i++) {
      await tester.drag(list, const Offset(0, -200)); // not built yet: further down
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.runAsync(() => Scrollable.ensureVisible(tester.element(f.first), alignment: 0.3));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(f.first);
  }

  /// A new plan's steps chosen (none is at first): the text in Maghribi dabt, Al-Mulk, ayahs a day, the whole lesson,
  /// every day for memorizing; those left out chosen otherwise by the test.
  Future<void> choosePlan(WidgetTester tester,
      {bool mushaf = true, bool what = true, bool pace = true, bool way = true, bool days = true}) async {
    if (mushaf) {
      await tapPlan(tester, find.text(t.readingMaghribi));
      await settle(tester, 2);
    }
    if (what) {
      await tapPlan(tester, find.text(t.planScopeSurah));
      await settle(tester, 2);
      await tapPlan(tester, find.byType(DropdownButtonFormField<int>));
      await settle(tester, 4);
      final mulk = find.textContaining('67. ');
      final menu = find.byType(Scrollable).last;
      for (var i = 0; i < 60 && mulk.evaluate().isEmpty; i++) {
        await tester.drag(menu, const Offset(0, -300)); // the menu's surahs built as they come
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.ensureVisible(mulk.last);
      await settle(tester, 2);
      await tester.tap(mulk.last);
      await settle(tester, 4);
    }
    if (pace) {
      await tapPlan(tester, find.text(t.planByAyahs));
      await settle(tester, 2);
    }
    if (way) {
      await tapPlan(tester, find.text(t.wayWhole));
      await settle(tester, 3);
    }
    // the days: chosen with the first plan, kept for the next ones
    if (days && s.plans.plans.isEmpty) {
      for (var d = 1; d <= 7; d++) {
        await tapPlan(tester, find.byKey(ValueKey('memorizeDay$d')));
        await settle(tester, 1);
      }
    }
  }

  testWidgets('the plan page: a ready way chosen; one made (its steps as they change), kept, used, then deleted',
      (tester) async {
    await start(tester);
    await go(tester, '/plans/new');
    await choosePlan(tester, way: false);
    await tapPlan(tester, find.text(t.wayLinked));
    await settle(tester, 3);
    expect(find.textContaining(t.wayLinked), findsWidgets);
    // its steps on the plan's first lesson, under the ways
    expect(find.text(t.wayFirstLesson), findsOneWidget);
    expect(find.byKey(const ValueKey('way-short')), findsNothing);
    // six steps shown, the rest behind a button: tapped, all of them
    final numbers = find.descendant(of: find.byType(WayExample), matching: find.byType(StepNumber));
    expect(numbers, findsNWidgets(6));
    final more = find.byKey(const ValueKey('way-more'));
    await tester.scrollUntilVisible(more, 200,
        scrollable: find.descendant(of: find.byType(NewPlanScreen), matching: find.byType(Scrollable)).first);
    await settle(tester, 2);
    await tester.tap(more);
    await settle(tester, 3);
    expect(more, findsNothing);
    expect(numbers.evaluate().length, greaterThan(6));
    expect(find.byKey(const ValueKey('way-all')), findsOneWidget, reason: 'scrolled in its own box, not the page longer');
    // one ayah a day (Al-Mulk 1, one short ayah): too short for three parts, said so (the page's own scroll, not the
    // steps' box)
    final page = find.descendant(of: find.byType(NewPlanScreen), matching: find.byType(Scrollable)).first;
    tester.state<ScrollableState>(page).position.jumpTo(0); // (a drag in its middle would scroll the steps' box)
    await settle(tester, 2);
    Finder perDay(IconData icon) =>
        find.descendant(of: find.widgetWithText(PlanCount, t.planAyahsLabel), matching: find.byIcon(icon)).first;
    await tester.scrollUntilVisible(find.widgetWithText(PlanCount, t.planAyahsLabel), -200, scrollable: page);
    await settle(tester, 2);
    for (var i = 0; i < 4; i++) {
      await tester.tap(perDay(Icons.remove_circle_outline_rounded));
      await settle(tester, 2);
    }
    await tester.scrollUntilVisible(find.byType(WayExample), 200, scrollable: page);
    await settle(tester, 2);
    expect(find.text(t.wayShort(1)), findsOneWidget);
    expect(find.descendant(of: find.byType(WayExample), matching: find.byType(StepNumber)), findsNWidgets(3),
        reason: 'one part: listened to, repeated, recited');
    await tester.scrollUntilVisible(find.widgetWithText(PlanCount, t.planAyahsLabel), -200, scrollable: page);
    await settle(tester, 2);
    for (var i = 0; i < 4; i++) {
      await tester.tap(perDay(Icons.add_circle_outline_rounded));
      await settle(tester, 2);
    }
    expect(find.byKey(const ValueKey('way-short')), findsNothing);
    // made from the one chosen: four parts
    await tapPlan(tester, find.text(t.wayNew));
    await settle(tester, 8);
    expect(find.byType(WayScreen), findsOneWidget);
    final list = find.descendant(of: find.byType(WayScreen), matching: find.byType(Scrollable)).first;
    // how many steps: on the button above Save, always in sight
    Finder count(int n) => find.descendant(of: find.byKey(const ValueKey('preview')), matching: find.text(t.wayStepsCount(n)));
    expect(count(9), findsOneWidget, reason: 'Al-Mulk\'s first page, three linked parts');
    await tester.scrollUntilVisible(find.byKey(const ValueKey('size-parts')), -300, scrollable: list);
    final plus = find.descendant(of: find.byKey(const ValueKey('size-parts')), matching: find.byIcon(Icons.add_circle_outline_rounded));
    await tester.tap(plus);
    await settle(tester, 2);
    expect(count(12), findsOneWidget, reason: 'four parts: three more steps');
    // the steps themselves, in a sheet: the example a whole page
    await tester.tap(find.byKey(const ValueKey('preview')));
    await settle(tester, 4);
    expect(find.byType(WayExample), findsOneWidget);
    expect(find.textContaining(t.wayExamplePage('')), findsOneWidget);
    expect(find.descendant(of: find.byType(WayExample), matching: find.byType(StepNumber)), findsNWidgets(12));
    // what each part is, above the steps that name them
    final parts = find.descendant(of: find.byKey(const ValueKey('way-parts')), matching: find.byType(Text));
    expect(parts, findsNWidgets(4));
    expect(tester.widget<Text>(parts.first).data, startsWith(t.wayPartIs(1, '')));
    await tester.binding.handlePopRoute(); // closed (back: the sheet first, not the page)
    await settle(tester, 4);
    expect(find.byType(WayExample), findsNothing);
    expect(find.text(t.unsavedTitle), findsNothing);
    // back, changed and not saved: asked; stayed, as it was
    await tester.binding.handlePopRoute();
    await settle(tester, 4);
    expect(find.text(t.unsavedTitle), findsOneWidget);
    await tester.tap(find.text(t.stayHere));
    await settle(tester, 4);
    expect(find.byType(WayScreen), findsOneWidget);
    expect(count(12), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const ValueKey('wayName')), -300, scrollable: list);
    await tester.enterText(find.byKey(const ValueKey('wayName')), 'أربعة أجزاء');
    await tapReal(tester, find.text(t.waySave));
    await settle(tester, 8);
    expect(find.byType(WayScreen), findsNothing);
    expect(s.plans.methods.single.name, 'أربعة أجزاء');
    expect(find.text(t.wayMine), findsOneWidget);
    // the plan made with it
    await tapReal(tester, find.text(t.planCreate));
    await settle(tester, 8);
    final made = s.plans.plans.single;
    expect((made.method.name, made.method.size, made.method.link), ('أربعة أجزاء', 4, Link.all));
    // deleted: the plan keeps its copy, shown as its own way
    await go(tester, '/plans/${made.id}/edit');
    await tapPlan(tester, find.text(t.planWay));
    await settle(tester, 6);
    await tapPlan(tester, find.text(t.planDelete));
    await settle(tester, 4);
    await tapReal(tester, find.text(t.planDelete).last);
    await settle(tester, 6);
    expect(s.plans.methods, isEmpty);
    expect(find.text(t.wayThisPlan), findsOneWidget);
    expect(s.plans.plans.single.method.size, 4);
    await end(tester);
  }, skip: data == null);

  testWidgets('a ready way changed with its pencil: its name kept, its numbers shown, used; back to the original',
      (tester) async {
    await start(tester);
    await go(tester, '/plans/new');
    await choosePlan(tester, way: false);
    // a way's card: who it suits; chosen, what it does and its pencil
    final help = t.wayLinkedHelp;
    expect(find.text(t.wayForLinked), findsOneWidget);
    expect(find.text(help), findsNothing);
    expect(find.byKey(const ValueKey('way-edit-linked')), findsNothing);
    await tapPlan(tester, find.text(t.wayLinked));
    await settle(tester, 3);
    expect(find.text(help), findsOneWidget);
    await tapPlan(tester, find.byKey(const ValueKey('way-edit-linked')));
    await settle(tester, 8);
    expect(find.text(t.wayEditReady(t.wayLinked)), findsOneWidget);
    expect(find.byKey(const ValueKey('wayName')), findsNothing, reason: 'a ready way keeps its name');
    expect(find.byKey(const ValueKey('wayRestore')), findsNothing, reason: 'as it comes: nothing to go back to');
    // four parts
    final list = find.descendant(of: find.byType(WayScreen), matching: find.byType(Scrollable)).first;
    await tester.tap(find.descendant(
        of: find.byKey(const ValueKey('size-parts')), matching: find.byIcon(Icons.add_circle_outline_rounded)));
    await settle(tester, 2);
    await tester.scrollUntilVisible(find.byKey(const ValueKey('wayRestore')), -300, scrollable: list);
    expect(find.byKey(const ValueKey('wayRestore')), findsOneWidget);
    await tapReal(tester, find.text(t.waySave));
    await settle(tester, 8);
    final changed = s.plans.readyWays.firstWhere((m) => m.id == 'linked');
    expect(changed.size, 4);
    expect(s.plans.methods, isEmpty, reason: 'not one of the reader\'s own');
    // its tile: the same name, its numbers (not the original's words), chosen
    expect(find.text(t.wayLinked), findsOneWidget);
    expect(find.text(help), findsNothing);
    expect(find.text(waySummary(t, changed)), findsWidgets);
    await tapReal(tester, find.text(t.planCreate));
    await settle(tester, 8);
    expect((s.plans.plans.single.method.id, s.plans.plans.single.method.size), ('linked', 4));
    // back to the original: the tile's words again; the plan made keeps its four parts
    await go(tester, '/plans/new');
    await tapPlan(tester, find.text(t.wayLinked));
    await settle(tester, 3);
    await tapPlan(tester, find.byKey(const ValueKey('way-edit-linked')));
    await settle(tester, 8);
    await tester.tap(find.byKey(const ValueKey('wayRestore')));
    await settle(tester, 2);
    expect(find.byKey(const ValueKey('wayRestore')), findsNothing);
    await tapReal(tester, find.text(t.waySave));
    await settle(tester, 8);
    expect(s.plans.readyWays.firstWhere((m) => m.id == 'linked').size, 3);
    expect(find.text(help), findsOneWidget);
    expect(s.plans.plans.single.method.size, 4);
    await end(tester);
  }, skip: data == null);

  testWidgets('memorizing days: step 5 of the plan page, for every plan (no new lesson on the others); review days on '
      'the review page (nothing due on the others)', (tester) async {
    await start(tester);
    final today = DateTime.now().weekday;
    await go(tester, '/plans/new');
    expect(find.text(t.planReviewDays), findsNothing, reason: 'the old review days card is gone');
    // every day but today for memorizing (none at first), step 5
    await choosePlan(tester, days: false);
    for (var d = 1; d <= 7; d++) {
      if (d == today) continue;
      await tapPlan(tester, find.byKey(ValueKey('memorizeDay$d')));
      await settle(tester, 1);
    }
    expect(s.plans.hifz.weekdays, isEmpty, reason: 'kept on saving only');
    await tester.ensureVisible(find.text(t.planCreate));
    await tapReal(tester, find.text(t.planCreate));
    await settle(tester, 8);
    final p = s.plans.plans.single;
    expect(s.plans.hifz.weekdays, {today});
    expect(stored(p).reviewWeekdays, {today}, reason: 'every plan (as older apps read it)');
    await go(tester, '/plans');
    expect(find.text(t.planBegin), findsNothing, reason: 'no new lesson today');
    expect(find.text(t.revDayNote), findsOneWidget);
    // the plans list shows them, a tap changes them: today back, then off again
    final row = find.byKey(const ValueKey('memorizeDays'));
    await tester.scrollUntilVisible(row, 200, scrollable: find.byType(Scrollable).first);
    await tapReal(tester, row);
    await settle(tester, 6);
    await tapReal(tester, find.byKey(ValueKey('memorizeDay$today')).last);
    expect(stored(p).reviewWeekdays, isEmpty);
    await tapReal(tester, find.byKey(ValueKey('memorizeDay$today')).last);
    expect(stored(p).reviewWeekdays, {today});
    await tester.tapAt(const Offset(20, 20)); // the sheet closed
    await settle(tester, 6);
    // a plan started after takes them too
    final other = (await tester.runAsync(() => s.plans.add(
        preset: 'own', parts: const [Part(67, 1, 30)], perDay: 5, reciter: s.settings.reciter)))!;
    expect(other.reviewWeekdays, {today});
    await tester.runAsync(() => s.plans.remove(other.id));

    // the review days: today taken off, nothing due today
    await tester.runAsync(() => s.plans.addMemorized(const [Part(67, 1, 30)], recent: false));
    await go(tester, '/review');
    expect(find.text(t.revRestToday), findsNothing);
    await tapReal(tester, find.text(t.revSetup));
    await settle(tester, 4);
    final day = find.byKey(ValueKey('reviewDay$today'));
    final list = find.descendant(of: find.byType(ReviewScreen), matching: find.byType(Scrollable)).first;
    for (var i = 0; i < 30 && day.evaluate().isEmpty; i++) {
      await tester.drag(list, const Offset(0, -200));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.runAsync(() => Scrollable.ensureVisible(tester.element(day), alignment: 0.5));
    await settle(tester, 4);
    await tapReal(tester, day);
    await settle(tester, 4);
    expect(s.plans.hifz.reviewOn, isNot(contains(today)));
    expect(s.plans.reviewDay(index, dayOf(DateTime.now())).rest, isTrue);
    // saved: the setup folded, today's review under it says so
    expect(find.text(t.revRestToday), findsNothing, reason: 'the setup open: today\'s review after it is saved');
    await tester.scrollUntilVisible(find.byKey(const ValueKey('revSetupSave')), 200, scrollable: list);
    await tester.tap(find.byKey(const ValueKey('revSetupSave')));
    await settle(tester, 6);
    await tester.scrollUntilVisible(find.text(t.revRestToday), 200, scrollable: list);
    expect(find.text(t.revRestToday), findsOneWidget);
    // and back: memorizing again today
    await tester.runAsync(() => s.plans.setReviewOn({1, 2, 3, 4, 5, 6, 7}));
    await tester.runAsync(() => s.plans.setMemorizeOn({1, 2, 3, 4, 5, 6, 7}));
    expect(stored(p).reviewWeekdays, isEmpty);
    await go(tester, '/plans');
    expect(find.text(t.planBegin), findsOneWidget);
    await end(tester);
  }, skip: data == null);
  testWidgets('the plan page offers the Warsh 6236 Mushaf and the text in its Maghribi dabt, set on saving', (tester) async {
    await start(tester);
    s.settings.mushaf = MushafKind.warsh6236.name;
    await go(tester, '/plans/new');
    expect(find.text(t.mushafWarsh6236), findsOneWidget);
    expect(find.text(t.readingMaghribi), findsOneWidget);
    await tapReal(tester, find.text(t.readingMaghribi));
    await settle(tester, 4);
    await choosePlan(tester, mushaf: false);
    await tester.ensureVisible(find.text(t.planCreate));
    await tapReal(tester, find.text(t.planCreate));
    await settle(tester, 8);
    expect(s.plans.plans.single.mushaf, MushafKind.font.name);
    expect(s.settings.quranScript, 'maghribi');
    // the Warsh 6236 Mushaf chosen for a plan
    await go(tester, '/plans/new');
    await tapReal(tester, find.text(t.mushafWarsh6236));
    await settle(tester, 4);
    await choosePlan(tester, mushaf: false);
    await tester.ensureVisible(find.text(t.planCreate));
    await tapReal(tester, find.text(t.planCreate));
    await settle(tester, 8);
    expect(s.plans.plans.map((p) => p.mushaf), containsAll([MushafKind.font.name, MushafKind.warsh6236.name]));
    await end(tester);
  }, skip: data == null);

  testWidgets('the text fading as it is repeated, hints from memory fewer each time; each step\'s card says so; a word '
      'hidden held: shown at no cost', (tester) async {
    await start(tester);
    const m = Method(id: 'x', listen: 0, repeat: 3, fade: true, test: 2, hints: true);
    final p = await plan(tester, [const Part(67, 1, 12)], m, perDay: 3);
    final steps = stepsNow(p);
    expect([for (final x in steps) x.kind], [StepKind.repeat, StepKind.test, StepKind.recite]);
    final r = steps[0], te = steps[1];
    await go(tester, '/plans/${p.id}/lesson');
    expect(find.text(t.introRepeatFade(t.introTimes(3))), findsOneWidget);
    // the first time: all of it shown
    await micOn(tester);
    expect({for (var x = r.first; x <= r.last; x++) lookOf(tester, x)}, {WordLook.plain});
    await recite(tester, r.first, r.last);
    await settle(tester, 3);
    expect(stored(p).count, 1);
    // the second: the ends of the ayahs hidden
    final one = hiddenIn(index, r, 1);
    expect(one, isNotEmpty);
    for (var x = r.first; x <= r.last; x++) {
      expect(lookOf(tester, x), one.contains(x) ? WordLook.hidden : WordLook.plain, reason: 'word $x');
    }
    tester.widget<LessonText>(find.byType(LessonText)).onPeek!(one.last);
    await settle(tester, 2);
    expect(lookOf(tester, one.last), WordLook.plain, reason: 'held: shown, free');
    expect(find.byIcon(Icons.star_outline_rounded), findsNothing, reason: 'no star lost');
    await recite(tester, r.first, r.last);
    await settle(tester, 3);
    // the third: more hidden; heard, shown
    final two = hiddenIn(index, r, 2);
    expect(two.length, greaterThan(one.length));
    expect({for (final x in two) lookOf(tester, x)}, {WordLook.hidden});
    await recite(tester, r.first, r.last);
    await settle(tester, 5);
    expect(stored(p).stage, 1, reason: 'repeated its three times');
    // from memory: its card; half of each ayah shown as a hint, then its first word
    expect(find.text(t.introTestHints(t.introTimes(2))), findsOneWidget);
    for (final (pass, hidden) in [(0, hiddenIn(index, te, 0)), (1, hiddenIn(index, te, 1))]) {
      if (pass == 0) await micOn(tester);
      for (var x = te.first; x <= te.last; x++) {
        expect(lookOf(tester, x), hidden.contains(x) ? WordLook.hidden : WordLook.plain, reason: 'pass $pass, word $x');
      }
      await recite(tester, te.first, te.last);
      await settle(tester, 3);
    }
    // the last time from memory turned to reciting it all (the same words): not counted for it, nothing learned yet
    expect((stored(p).stage, stored(p).count), (2, 0));
    expect(stored(p).done, isEmpty);
    expect(find.text(t.introRecite), findsOneWidget, reason: 'the last step\'s card');
    await micOn(tester);
    await recite(tester, te.first, te.last);
    await closeCelebration(tester);
    expect(stored(p).done[0]?.$2, 3);
    await end(tester);
  }, skip: data == null);

  testWidgets('the steps by part in their sheet (its ayahs, how far, «you\'re here», a button to go on); the plans page '
      'says where the lesson is', (tester) async {
    await start(tester);
    final p = await plan(tester, [const Part(67, 1, 12)], linked);
    await go(tester, '/plans/${p.id}/lesson');
    expect(find.text(t.introGoListen), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('introText')));
    await settle(tester, 3);
    expect(find.text(t.introGoListen), findsNothing, reason: 'the text asked for: the card gone');
    await play(tester);
    await round(tester);
    expect(stored(p).stage, 1);
    await tapReal(tester, find.textContaining(t.stepOf(2, 9)));
    await settle(tester, 4);
    for (final g in [1, 2, 3, 4]) {
      expect(find.byKey(ValueKey('stepGroup$g')), findsOneWidget);
    }
    expect(find.byKey(const ValueKey('stepGroup0')), findsNothing, reason: 'nothing listened to before the parts');
    Finder group(int g, Finder f) => find.descendant(of: find.byKey(ValueKey('stepGroup$g')), matching: f);
    expect(group(1, find.textContaining(t.stepsPart(1, 3))), findsOneWidget);
    expect(group(4, find.textContaining(t.stepsEnd)), findsOneWidget);
    expect(find.text(t.stepsHere), findsOneWidget);
    // part 1 not done: a bar; none checked yet
    expect(find.descendant(of: find.byKey(const ValueKey('stepGroup1')), matching: find.byType(LinearProgressIndicator)),
        findsOneWidget);
    await tapReal(tester, find.byKey(const ValueKey('stepsGoOn')));
    await settle(tester, 4);
    expect(find.text(t.stepsAll), findsNothing);
    expect(stored(p).stage, 1, reason: 'going on: where it was');
    // the plans page: today's card and the plan's say where the lesson is
    await go(tester, '/plans');
    final where = lessonWhere(t, stepsNow(p), 1)!;
    expect(where, startsWith(t.stepsPart(1, 3)));
    expect(find.text(where), findsNWidgets(2));
    await end(tester);
  }, skip: data == null);

  testWidgets('a new plan said in a line above its button; a way that fades chosen from its card, its hints turned off, '
      'used; what was memorized on the statistics page\'s map', (tester) async {
    await start(tester);
    await go(tester, '/plans/new');
    // nothing chosen: no line; the button: each step left in red, the page at the first (the Mushaf)
    final summary = find.byKey(const ValueKey('planSummary'));
    expect(summary, findsNothing);
    expect(find.text(t.chChooseOne), findsOneWidget, reason: 'no way chosen: the way open, to choose one');
    await tapReal(tester, find.text(t.planCreate));
    await settle(tester, 6);
    expect(s.plans.plans, isEmpty);
    final c = tester.element(find.byType(NewPlanScreen)).colors;
    Color? titleColour(String title) => tester.widget<Text>(find.text(title, skipOffstage: false).first).style?.color;
    for (final title in [t.planMushaf, t.planWhat, t.planHowMuch, t.planWay, t.memDays]) {
      expect(titleColour(title), c.danger, reason: '$title: left to choose');
    }
    expect(tester.getTopLeft(find.text(t.planMushaf)).dy, lessThan(200), reason: 'scrolled to the first');
    await choosePlan(tester, way: false);
    for (final title in [t.planMushaf, t.planWhat, t.planHowMuch, t.memDays]) {
      expect(titleColour(title), isNot(c.danger), reason: '$title: chosen');
    }
    expect(titleColour(t.planWay), c.danger);
    expect(summary, findsNothing, reason: 'the way still to choose');
    await tapReal(tester, find.text(t.planCreate));
    await settle(tester, 6);
    expect(s.plans.plans, isEmpty);
    expect(find.text(t.wayForFade), findsOneWidget);
    expect(find.text(t.wayFadeHelp), findsNothing, reason: 'not chosen: who it suits only');
    await tapPlan(tester, find.text(t.wayFade));
    await settle(tester, 3);
    expect(find.text(t.wayFadeHelp), findsOneWidget);
    expect(summary, findsOneWidget, reason: 'all chosen');
    // the way chosen shown from its top
    final top = tester.getTopLeft(find.byKey(const ValueKey('way-fade'))).dy;
    expect(top, inInclusiveRange(0, 160));
    await tapPlan(tester, find.byKey(const ValueKey('way-edit-fade')));
    await settle(tester, 8);
    final list = find.descendant(of: find.byType(WayScreen), matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(find.byKey(const ValueKey('hints')), 200, scrollable: list);
    expect(tester.widget<Switch>(find.descendant(of: find.byKey(const ValueKey('fade')), matching: find.byType(Switch))).value,
        isTrue);
    await tester.tap(find.byKey(const ValueKey('hints')));
    await settle(tester, 2);
    await tapReal(tester, find.text(t.waySave));
    await settle(tester, 8);
    final changed = s.plans.readyWays.firstWhere((m) => m.id == 'fade');
    expect((changed.fade, changed.hints), (true, false));
    expect(find.text(t.wayFadeHelp), findsNothing, reason: 'changed: its numbers');
    final said = tester.widget<Text>(summary).data!;
    await tapReal(tester, find.text(t.planCreate));
    await settle(tester, 8);
    final made = s.plans.plans.single;
    expect((made.method.id, made.method.fade, made.method.hints), ('fade', true, false));
    expect(said, contains(t.planSumLessons(made.lessons.length)));
    // the map, on the statistics page: none while nothing is memorized; al-Mulk memorized: juz 29, its surah in it
    await go(tester, '/stats');
    final stats = find.byType(Scrollable).first;
    await tester.drag(stats, const Offset(0, -4000));
    await settle(tester, 4);
    expect(find.byKey(const ValueKey('hifzMap')), findsNothing);
    await tester.runAsync(() => s.plans.addMemorized([Part(67, 1, index.ayahCount(67))], recent: false));
    await settle(tester, 4);
    await tester.scrollUntilVisible(find.byKey(const ValueKey('juz29')), 300, scrollable: stats);
    await settle(tester, 2);
    expect(find.byKey(const ValueKey('hifzMap')), findsOneWidget);
    await tapReal(tester, find.byKey(const ValueKey('juz29')));
    await settle(tester, 6);
    expect(find.text(t.juzN(29)), findsOneWidget);
    // counted as the Mushaf read counts them (the Warsh 6236 one: Kufan, al-Mulk 30 ayahs; the Madani count: 31)
    final mulk = s.mushafs.reading!.ayahCount(67);
    expect(find.text(t.wirdOfAyahs('$mulk', mulk)), findsOneWidget);
    expect(find.byKey(const ValueKey('mapReview')), findsNothing, reason: 'nothing to review');
    await end(tester);
  }, skip: data == null);

  testWidgets('the map: a juz\'s sheet opens at the first surah memorized in it (juz 30: An-Nas, its last)', (tester) async {
    await start(tester);
    await tester.runAsync(() => s.plans.addMemorized(const [Part(114, 1, 6)], recent: false));
    await go(tester, '/stats');
    final stats = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.byKey(const ValueKey('juz30')), 300, scrollable: stats);
    await settle(tester, 2);
    await tapReal(tester, find.byKey(const ValueKey('juz30')));
    await settle(tester, 8);
    expect(find.text(t.juzN(30)), findsOneWidget);
    expect(find.text(t.wirdOfAyahs('6', 6)).hitTestable(), findsOneWidget, reason: 'An-Nas in view');
    await end(tester);
  }, skip: data == null);

  testWidgets('the plan\'s button tapped twice quickly: one plan made; saved twice: the plans page stays', (tester) async {
    await start(tester);
    await go(tester, '/plans');
    router.push('/plans/new');
    await settle(tester, 12);
    await choosePlan(tester);
    final create = find.text(t.planCreate);
    await tester.ensureVisible(create);
    await settle(tester, 2);
    // both before the first is written
    await tester.tap(create);
    await tester.tap(create);
    for (var i = 0; i < 6 && find.byType(PlansScreen).evaluate().isEmpty; i++) {
      await io(tester);
    }
    await settle(tester, 8);
    expect(s.plans.plans, hasLength(1));
    expect(find.byType(PlansScreen), findsOneWidget);
    // its page to change it, saved twice: back on the plans page (not one page further)
    router.push('/plans/${s.plans.plans.single.id}/edit');
    await settle(tester, 12);
    final save = find.text(t.save);
    await tester.ensureVisible(save);
    await settle(tester, 2);
    await tester.tap(save);
    await tester.tap(save);
    for (var i = 0; i < 6 && find.byType(NewPlanScreen).evaluate().isNotEmpty; i++) {
      await io(tester);
    }
    await io(tester);
    await settle(tester, 8);
    expect(find.byType(PlansScreen), findsOneWidget);
    expect(find.byType(NewPlanScreen), findsNothing);
    await end(tester);
  }, skip: data == null);

  testWidgets('a plan changed, not saved: back asks (stay: still there; leave: out, unchanged); Home asks too; nothing '
      'changed: no question', (tester) async {
    await start(tester);
    await go(tester, '/plans/new');
    await choosePlan(tester);
    await tapPlan(tester, find.text(t.planCreate));
    for (var i = 0; i < 6 && find.byType(PlansScreen).evaluate().isEmpty; i++) {
      await io(tester);
    }
    await settle(tester, 8);
    final p = s.plans.plans.single;
    final days = p.reviewWeekdays.toSet();
    Future<void> open() async {
      router.push('/plans/${p.id}/edit');
      await settle(tester, 12);
      expect(find.byType(NewPlanScreen), findsOneWidget);
    }

    // nothing changed: out at once
    await open();
    await tester.binding.handlePopRoute();
    await settle(tester, 8);
    expect(find.byType(NewPlanScreen), findsNothing);
    expect(find.text(t.unsavedTitle), findsNothing);
    // a day changed: asked; stay
    await open();
    final day = find.byKey(const ValueKey('memorizeDay1'));
    final page = find.descendant(of: find.byType(NewPlanScreen), matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(day, 300, scrollable: page);
    await settle(tester, 2);
    await tester.tap(day);
    await settle(tester, 3);
    await tester.binding.handlePopRoute();
    await settle(tester, 4);
    expect(find.text(t.unsavedTitle), findsOneWidget);
    await tester.tap(find.text(t.stayHere));
    await settle(tester, 4);
    expect(find.byType(NewPlanScreen), findsOneWidget);
    // Home: asked too; leave: home, the plan as it was
    await tester.tap(find.byType(HomeButton));
    await settle(tester, 4);
    expect(find.text(t.unsavedTitle), findsOneWidget);
    await tester.tap(find.text(t.unsavedLeave));
    await settle(tester, 8);
    expect(find.byType(NewPlanScreen), findsNothing);
    expect(router.state.matchedLocation, '/');
    expect(s.plans.plans.single.reviewWeekdays.toSet(), days);
    await end(tester);
  }, skip: data == null);

  testWidgets('the home page\'s memorizing tile: a plan finished, another\'s lesson done today: that one, not the first',
      (tester) async {
    await start(tester);
    final done = await plan(tester, const [Part(113, 1, 5)], linked, perDay: 5);
    final going = await plan(tester, [Part(67, 1, index.ayahCount(67))], linked, perDay: 6);
    await tester.runAsync(() async {
      await s.plans.learned(stored(done), stored(done).lessons.single, fullStars, index: index);
      await s.plans.learned(stored(going), stored(going).lessons.first, fullStars, index: index);
    });
    await go(tester, '/');
    final tile = find.byType(PlanCard);
    await tester.scrollUntilVisible(tile, 300, scrollable: find.byType(Scrollable).first);
    await settle(tester, 2);
    expect(find.descendant(of: tile, matching: find.text(t.planTodayDone)), findsOneWidget);
    expect(find.descendant(of: tile, matching: find.text(t.planFinished)), findsNothing);
    await end(tester);
  }, skip: data == null);

  testWidgets('the parts edited: a dot cuts or joins, + and − cut evenly; kept for that lesson, the way the same',
      (tester) async {
    await start(tester);
    const m = Method(id: 'parts', split: CutBy.parts, size: 3, whole: 10);
    final p = await plan(tester, [const Part(78, 1, 11)], m);
    final words = lessonWords(index, stored(p).current!);
    await go(tester, '/plans/${p.id}/lesson');
    expect(find.text('${t.partsEdit} (3)'), findsOneWidget);
    await tapReal(tester, find.byKey(const ValueKey('partsEdit')));
    expect(find.byKey(const ValueKey('part.2')), findsOneWidget);
    await tapReal(tester, find.byKey(const ValueKey('parts.more')));
    expect(find.byKey(const ValueKey('part.3')), findsOneWidget, reason: 'four parts');
    final four = cutLesson(index, words, m.copyWith(size: 4));
    // the first cut joined again: three parts, cut where the reader left them
    await tapReal(tester, find.byKey(ValueKey('cut.${four.first.$2}')));
    expect(find.byKey(const ValueKey('part.3')), findsNothing);
    await tapReal(tester, find.byKey(const ValueKey('parts.save')));
    await io(tester);
    final cuts = [four[1].$2, four[2].$2];
    expect(stored(p).cuts[words.$1], cuts);
    expect(stored(p).method.sameSteps(m), isTrue, reason: 'the way the same');
    expect(stored(p).partsOf(index, words).map((x) => x.$2).take(2), cuts);
    expect(find.text('${t.partsEdit} (3)'), findsOneWidget);
    expect(stepsNow(p).length, stepsFor(m, stored(p).partsOf(index, words)).length);
    // as the way cuts it again: nothing kept
    await tapReal(tester, find.byKey(const ValueKey('partsEdit')));
    await tapReal(tester, find.byKey(const ValueKey('parts.way')));
    await tapReal(tester, find.byKey(const ValueKey('parts.save')));
    await io(tester);
    expect(stored(p).cuts, isEmpty);
    await end(tester);
  }, skip: data == null);
}
