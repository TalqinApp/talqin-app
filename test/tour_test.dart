// The walks through the pages (ui/tour.dart): each page's the first time it opens, its steps in order, once; skipped,
// not again; Settings shows them all again or turns them off; a page's (?) shows its own again; none over a sheet or
// while reciting. The bell at the top of the dashboard, contacting us in its bar. The whole app running.
//   TALQIN_TEST_DATA=assets/riwayat/warsh flutter test test/tour_test.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/app.dart';
import 'package:talqin/data/api.dart';
import 'package:talqin/data/challenges.dart';
import 'package:talqin/data/plans.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/settings.dart';
import 'package:talqin/data/stats.dart' show dayOf;
import 'package:talqin/data/wird.dart';
import 'package:talqin/l10n/app_localizations.dart';
import 'package:talqin/recite/ear.dart';
import 'package:talqin/recite/recitation.dart';
import 'package:talqin/services.dart';
import 'package:talqin/ui/challenge_ui.dart' show GameSetup;
import 'package:talqin/ui/screens/contact_screen.dart';
import 'package:talqin/ui/screens/plans_screen.dart' show PlanCard;
import 'package:talqin/ui/screens/wird_screen.dart' show WirdCard;
import 'package:talqin/ui/tour.dart';

final data = Platform.environment['TALQIN_TEST_DATA'];

void main() {
  late Services s;
  late AppLocalizations t;

  setUp(() => Tours.debugOn = true);
  tearDown(() {
    Tours.debugOn = null;
    Tours.running = false;
  });

  Future<void> settle(WidgetTester tester, [int frames = 10]) async {
    for (var i = 0; i < frames; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> start(WidgetTester tester, {Map<String, Object> more = const {}}) async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.withData({
      'setupDone': true, 'aiNoticeHidden': true, 'locale': 'ar',
      'share:guest': false, 'shareOff:guest': true, 'share:debug': false, 'shareOff:debug': true,
      ...more,
    });
    final dir = Directory.systemTemp.createTempSync('talqin_tours');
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
    await tester.runAsync(() async {
      s.account.debugProfile = ('Reader', 'r@example.com');
      await Future.wait([s.plans.ready, s.activity.ready]);
    });
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    router.go('/');
    await tester.pumpWidget(TalqinApp(services: s, loader: false));
    await tester.pump(const Duration(milliseconds: 200));
    t = AppLocalizations.of(tester.element(find.byType(Scaffold).first));
  }

  Future<void> go(WidgetTester tester, String to) async {
    router.go(to);
    await settle(tester, 4);
  }

  Future<void> end(WidgetTester tester) async {
    s.recitation.debugState(Status.idle);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
  }

  final next = find.byKey(const ValueKey('tourNext'));

  // the card's title now
  String title(WidgetTester tester) {
    final card = find.ancestor(of: next, matching: find.byType(Column)).first;
    return tester.widgetList<Text>(find.descendant(of: card, matching: find.byType(Text))).first.data!;
  }

  /// The walk shown, followed to its end: its titles, in order (none: no walk). [at]: looked at on each step.
  Future<List<String>> walk(WidgetTester tester, {void Function(String title)? at}) async {
    final titles = <String>[];
    for (var i = 0; i < 12 && next.evaluate().isNotEmpty; i++) {
      titles.add(title(tester));
      at?.call(titles.last);
      // the part lit is on the screen (scrolled to)
      final size = tester.view.physicalSize / tester.view.devicePixelRatio;
      expect(tester.getRect(next).bottom, lessThanOrEqualTo(size.height), reason: 'the card on the screen');
      await tester.tap(next);
      await settle(tester, 8);
    }
    expect(next, findsNothing, reason: 'over');
    expect(Tours.running, isFalse);
    return titles;
  }

  testWidgets('the dashboard: its walk once, the first time, its parts in order; the bell at the top, contact in the bar',
      (tester) async {
    await start(tester);
    expect(next, findsNothing, reason: 'not at once: the page settles first');
    await settle(tester, 12);
    expect(find.text(t.tourCount(1, 7)), findsOneWidget);
    // each part's step opens its tab (its cards shown, under the card's words)
    final parts = {t.tourHomeWird: (0, WirdCard), t.tourHomeMemorize: (1, PlanCard), t.tourHomeLearn: (2, null)};
    expect(
        await walk(tester, at: (title) {
          final p = parts[title];
          if (p == null) return;
          expect(s.settings.homeTab, p.$1, reason: title);
          if (p.$2 != null) expect(find.byType(p.$2!), findsOneWidget, reason: title);
          if (p.$1 == 2) expect(find.text(t.tafsirTitle), findsOneWidget, reason: title);
        }),
        [
          t.tourHomeQuran, t.tourHomeQuick, t.tourHomeWird, t.tourHomeMemorize, t.tourHomeLearn,
          t.tourHomeBar, t.tourHomeBell,
        ]);
    expect(s.settings.tourSeen('home'), isTrue);
    // away and back: not again
    await go(tester, '/support');
    await go(tester, '/');
    await settle(tester, 15);
    expect(next, findsNothing);
    // the bell at the top (its tooltip); contact us in the bar, where the bell was
    expect(find.byTooltip(t.notificationsTitle), findsOneWidget);
    expect(find.text(t.navContact), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
    await tester.tap(find.text(t.navContact));
    await settle(tester, 8);
    expect(find.byType(ContactScreen), findsOneWidget);
    await end(tester);
  }, skip: data == null);

  testWidgets('moved by its buttons only (a tap elsewhere: nothing), back too; skipped: closed, and not again; the '
      'keyboard: Esc closes too', (tester) async {
    await start(tester);
    await settle(tester, 12);
    expect(find.byKey(const ValueKey('tourBack')), findsNothing, reason: 'the first: nothing before it');
    await tester.tapAt(const Offset(20, 700)); // the dim
    await tester.pump(const Duration(milliseconds: 100));
    double glow() => ((tester.widget<AnimatedContainer>(find.byKey(const ValueKey('tourGlow'))).decoration!
            as BoxDecoration).boxShadow!.first.color.a);
    expect(glow(), greaterThan(0), reason: '«next» glows a moment: only the buttons move it');
    await settle(tester, 8);
    expect(glow(), 0);
    expect(find.text(t.tourCount(1, 7)), findsOneWidget, reason: 'a tap elsewhere does nothing');
    expect(title(tester), t.tourHomeQuran);
    await tester.tap(next);
    await settle(tester, 8);
    await tester.tap(next);
    await settle(tester, 8);
    expect(title(tester), t.tourHomeWird);
    await tester.tap(find.byKey(const ValueKey('tourBack')));
    await settle(tester, 8);
    expect(title(tester), t.tourHomeQuick, reason: 'back one');
    // the keyboard: the arrow toward the line's start goes back (right to left: the right arrow)
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await settle(tester, 8);
    expect(title(tester), t.tourHomeQuran);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await settle(tester, 8);
    expect(find.text(t.tourCount(2, 7)), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('tourSkip')));
    await settle(tester, 6);
    expect(next, findsNothing);
    expect(Tours.running, isFalse);
    await go(tester, '/plans');
    await settle(tester, 12);
    expect(next, findsOneWidget, reason: 'another page: its own');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester, 6);
    expect(next, findsNothing);
    await go(tester, '/');
    await settle(tester, 15);
    expect(next, findsNothing);
    await end(tester);
  }, skip: data == null);

  testWidgets('Settings: "tour the app": the dashboard\'s again, at once, then each page\'s', (tester) async {
    await start(tester, more: {'tour:home': true, 'tour:plansStart': true});
    await settle(tester, 15);
    expect(next, findsNothing, reason: 'seen');
    await go(tester, '/settings');
    await tester.scrollUntilVisible(find.byKey(const ValueKey('toursAgain')), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(find.byKey(const ValueKey('toursAgain')));
    await settle(tester, 4);
    // near its start (the round arrow for more below sits in the middle)
    await tester.tapAt(tester.getTopRight(find.byKey(const ValueKey('toursAgain'))) + const Offset(-40, 14));
    await settle(tester, 15);
    expect(title(tester), t.tourHomeQuran, reason: 'the dashboard\'s, from the start');
    await walk(tester);
    await go(tester, '/plans');
    await settle(tester, 12);
    expect(await walk(tester), [t.planReady, t.planNew], reason: 'seen before, shown again');
    await end(tester);
  }, skip: data == null);

  testWidgets('not over a sheet: it waits until the page is in front again', (tester) async {
    await start(tester, more: {'tour:home': true});
    await go(tester, '/challenges');
    // a sheet opened before the walk's moment
    showModalBottomSheet<void>(
        context: tester.element(find.byType(Scaffold).last), builder: (_) => const SizedBox(height: 200));
    await settle(tester, 20);
    expect(next, findsNothing, reason: 'the sheet in front');
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await settle(tester, 15);
    expect(next, findsOneWidget);
    expect(await walk(tester), [t.chSuggested, t.chStepRange, t.chStepGames, t.chRecords], reason: 'no places stumbled on: no step');
    await end(tester);
  }, skip: data == null);

  testWidgets('not while reciting: after it', (tester) async {
    await start(tester, more: {'tour:home': true});
    await go(tester, '/find');
    s.recitation.debugState(Status.mic);
    await settle(tester, 20);
    expect(next, findsNothing);
    s.recitation.debugState(Status.idle);
    await settle(tester, 15);
    expect(await walk(tester), [t.tourSearchType, t.tourFindMic]);
    await end(tester);
  }, skip: data == null);

  testWidgets('each page its walk: the plans (none, then one), a lesson, the review (nothing, then a day), the wird, '
      'the look-alikes, the index, the Quran page; the (?) shows it again', (tester) async {
    await start(tester, more: {'tour:home': true});
    await go(tester, '/plans');
    await settle(tester, 12);
    expect(await walk(tester), [t.planReady, t.planNew]);
    // one plan: the plans page's other walk; its lesson's
    final p = await tester.runAsync(() => s.plans.add(
        preset: 'own', parts: [const Part(78, 1, 11)], perDay: 5, reciter: s.settings.reciter, listens: 1, repeats: 2,
        mushaf: 'font'));
    await settle(tester, 15);
    expect(await walk(tester), [t.todayLesson, t.tourPlansPlan, t.memDays, t.lessonRemind, t.tourBadges, t.planNew]);
    await go(tester, '/plans/${p!.id}/lesson');
    await settle(tester, 12);
    // the step's card waits for the walk (it would cover the page the walk points to), then comes
    final card = find.byKey(const ValueKey('introGo'));
    expect(card, findsNothing, reason: 'the walk first');
    expect(await walk(tester), [t.tourLessonSteps, t.tourLessonMic, t.tourLessonPage]);
    await settle(tester, 4);
    expect(card, findsOneWidget, reason: 'after the walk');
    // a tap beside it: nothing (its buttons are the choice)
    await tester.tapAt(Offset(6, tester.getCenter(card).dy));
    await settle(tester, 4);
    expect(card, findsOneWidget);
    // its step's (?): the explanation, and the walk again from it
    await tester.tap(find.byKey(const ValueKey('stepHow')));
    await settle(tester, 6);
    await tester.tap(find.byKey(const ValueKey('howTour')));
    await settle(tester, 12);
    expect(title(tester), t.tourLessonSteps);
    expect(card, findsNothing, reason: 'hidden while the walk is shown');
    await walk(tester);
    await settle(tester, 4);
    expect(card, findsOneWidget);
    // the review: how to begin; then, something memorized, the review itself
    await go(tester, '/');
    await go(tester, '/review');
    await settle(tester, 12);
    expect(await walk(tester), [t.tourReviewSetup]);
    await tester.runAsync(() => s.plans.addMemorized([const Part(112, 1, 4)], recent: false));
    await settle(tester, 4);
    await go(tester, '/');
    await go(tester, '/review');
    await settle(tester, 12);
    expect(find.text(t.tourReviewTodayText), findsOneWidget, reason: 'something due: its button');
    expect(await walk(tester), [t.revToday, t.revNear, t.revFar, t.tourReviewItem, t.tourReviewSetup]);
    // the day's review done: no button to tap, said where it will be
    final day = s.plans.reviewDay(s.library.index!, dayOf(DateTime.now()));
    for (final i in [...day.near, ...day.far]) {
      await tester.runAsync(() => s.plans.reviewedPart(i.kind, i.key, 3, index: s.library.index!));
    }
    await go(tester, '/');
    s.settings.resetTours();
    await go(tester, '/review');
    await settle(tester, 12);
    expect(find.text(t.tourReviewTodayLaterText), findsOneWidget);
    expect(await walk(tester), [t.revToday, t.revNear, t.revFar, t.tourReviewSetup]);
    s.settings.setTourSeen('home');
    await go(tester, '/wird');
    await settle(tester, 12);
    expect(await walk(tester), [t.wirdPick]);
    await tester.runAsync(() async => s.wird.goal = const WirdGoal(WirdKind.pages, 2));
    await settle(tester, 15);
    expect(await walk(tester), [t.tourWirdToday, t.wirdGoal, t.wirdRemind]);
    await go(tester, '/mutashabihat');
    // its data read (real reading, outside the test's own clock)
    for (var i = 0; i < 30 && find.text(t.mutSurah).evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await settle(tester, 15);
    expect(await walk(tester), [t.mutSurah, t.tourMutCard, t.mutReview]);
    await go(tester, '/search');
    await settle(tester, 12);
    expect(await walk(tester), [t.tourSearchType, t.tourFindMic]);
    await go(tester, '/quran');
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
    await settle(tester, 15);
    expect(await walk(tester), [
      t.tourQuranMic, t.tourQuranSwipe, t.tourQuranFull, t.tourQuranHold, // the page: a hand shows each
      t.tourQuranOptions, t.tourQuranTools, t.tourQuranSurah,
    ]);
    await end(tester);
  }, skip: data == null);

  testWidgets('a new plan, a hidden passage, a question: their walks', (tester) async {
    await start(tester, more: {'tour:home': true});
    await go(tester, '/plans/new');
    await settle(tester, 12);
    // each step, those below the screen too; back to one scrolled past
    for (var i = 0; i < 3; i++) {
      await tester.tap(next);
      await settle(tester, 8);
    }
    expect(title(tester), t.planWay);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const ValueKey('tourBack')).hitTestable());
      await settle(tester, 8);
    }
    expect(title(tester), t.planMushaf, reason: 'back to the first');
    expect(await walk(tester),
        [t.planMushaf, t.planWhat, t.planHowMuch, t.planWay, t.memDays, t.planReady, t.planCreate]);
    await go(tester, GameSetup(Game.hidden, Level.hard, 1, const [Span.ayahs(78, 1, 78, 11)]).address);
    await settle(tester, 12);
    expect(await walk(tester), [t.tourChpWords, t.tourLessonMic]);
    await go(tester, GameSetup(Game.nextAyah, Level.medium, 3, const [Span.juz(30)], seed: 5).address);
    await settle(tester, 12);
    expect(find.text(t.tourChNextText), findsOneWidget);
    expect(await walk(tester), [t.tourChrAsk, t.tourLessonMic]);
    await end(tester);
  }, skip: data == null);

  testWidgets('each challenge its own walk; a flash\'s seconds wait for it', (tester) async {
    await start(tester, more: {'tour:home': true});
    // page starts: its own words
    await go(tester, GameSetup(Game.pageStarts, Level.medium, 3, const [Span.juz(30)], seed: 5).address);
    await settle(tester, 12);
    expect(find.text(t.tourChPageStartsText), findsOneWidget);
    expect(await walk(tester), [t.tourChrAsk, t.tourLessonMic]);
    // where is this ayah, finish the ayah: the ayah, then the choices
    await go(tester, GameSetup(Game.whereIs, Level.easy, 3, const [Span.juz(30)], seed: 5).address);
    await settle(tester, 12);
    expect(await walk(tester), [t.tourChWhere, t.tourChPick]);
    await go(tester, GameSetup(Game.finishAyah, Level.medium, 3, const [Span.juz(30)], seed: 5).address);
    await settle(tester, 12);
    expect(await walk(tester), [t.tourChFinish, t.tourChPick]);
    // a flash: while it shows the ayahs; their seconds held while it is open
    await go(tester, GameSetup(Game.flash, Level.easy, 1, const [Span.surah(1)], seed: 5).address);
    await settle(tester, 12);
    expect(title(tester), t.tourChFlash);
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(next, findsOneWidget);
    expect(s.recitation.busy, isFalse, reason: 'not hidden yet: the seconds waited');
    await tester.tap(next);
    await settle(tester, 8);
    expect(next, findsNothing);
    await end(tester);
  }, skip: data == null);
}
