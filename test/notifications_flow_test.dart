// The dashboard (the index, finding an ayah and the bookmarks swiped sideways; the tools in their order; the bell), the
// notifications (a badge, a level, a newer version: counted on the bell, new once, each hidden or all
// with undo, a tap to what it is about), and the reader's level and every badge on the account page (no longer on the
// plans' page or the challenges'). The whole app running, as the screen tests do.
//   TALQIN_TEST_DATA=assets/riwayat/warsh flutter test test/notifications_flow_test.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/app.dart';
import 'package:talqin/data/api.dart';
import 'package:talqin/data/challenges.dart';
import 'package:talqin/data/inbox.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/settings.dart';
import 'package:talqin/data/updates.dart';
import 'package:talqin/l10n/app_localizations.dart';
import 'package:talqin/recite/ear.dart';
import 'package:talqin/recite/recitation.dart';
import 'package:talqin/services.dart';
import 'package:talqin/ui/update_sheet.dart' show UpdateWall;
import 'package:talqin/ui/challenge_ui.dart' show ChallengesCard;
import 'package:talqin/ui/checking_ui.dart' show MistakesCard;
import 'package:talqin/ui/screens/achievements_screen.dart';
import 'package:talqin/ui/screens/plans_screen.dart' show PlanCard;
import 'package:talqin/ui/screens/stats_screen.dart' show StatsSummary;
import 'package:talqin/ui/screens/wird_screen.dart' show WirdCard;
import 'package:talqin/ui/widgets/common.dart' show SoftCard;

final data = Platform.environment['TALQIN_TEST_DATA'];

void main() {
  late Services s;
  late AppLocalizations t;
  Future<void> settle(WidgetTester tester, [int frames = 10]) async {
    for (var i = 0; i < frames; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> start(WidgetTester tester, {bool signedIn = true}) async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.withData({
      'setupDone': true, 'aiNoticeHidden': true, 'locale': 'ar',
      'share:guest': false, 'shareOff:guest': true, 'share:debug': false, 'shareOff:debug': true,
    });
    final dir = Directory.systemTemp.createTempSync('talqin_notices');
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
    // signed in, the plans and recitations read from the phone (real files, so out of the test's clock): what the
    // level counts
    await tester.runAsync(() async {
      if (signedIn) s.account.debugProfile = ('Reader', 'r@example.com');
      await Future.wait([s.plans.ready, s.activity.ready]);
    });
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(TalqinApp(services: s, loader: false));
    await settle(tester);
    t = AppLocalizations.of(tester.element(find.byType(Scaffold).first));
  }

  Future<void> go(WidgetTester tester, String to) async {
    router.go(to);
    await settle(tester, 12);
  }

  Future<void> end(WidgetTester tester) async {
    s.recitation.debugState(Status.idle);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
  }

  Finder bellCount(String n) => find.descendant(of: find.byType(Badge), matching: find.text(n));

  testWidgets('the dashboard: the row swiped to the bookmarks, the parts in their order, the bell in the bar',
      (tester) async {
    await start(tester);
    final width = tester.view.physicalSize.width / tester.view.devicePixelRatio;
    // the bar: the notifications where the bookmarks were
    expect(find.byIcon(Icons.notifications_outlined), findsOneWidget);
    expect(find.byIcon(Icons.bookmarks_outlined), findsNothing);
    // two tiles whole, the third (the bookmarks) peeking at the left edge (right to left)
    Rect at(String text) => tester.getRect(find.ancestor(of: find.text(text), matching: find.byType(SoftCard)).first);
    final marks = at(t.bookmarks);
    expect(marks.left, lessThan(0), reason: 'cut by the screen edge');
    expect(marks.right, inInclusiveRange(40, 80), reason: 'its start shows');
    expect(at(t.tileSurahTitle).right, greaterThan(at(t.modeFindTitle).right), reason: 'the index first, at the right');
    // swiped: it stops at the end, the bookmarks whole; a tap opens them
    await tester.drag(find.text(t.modeFindTitle), const Offset(120, 0));
    await settle(tester);
    expect(at(t.bookmarks).left, greaterThanOrEqualTo(0));
    expect(at(t.bookmarks).right, lessThanOrEqualTo(width));
    await tester.tap(find.text(t.bookmarks));
    await settle(tester);
    expect(find.byType(BottomSheet), findsOneWidget);
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await settle(tester);
    // a small swipe back: it goes back to its start, not in between
    await tester.drag(find.text(t.modeFindTitle), const Offset(-80, 0));
    await settle(tester);
    expect(at(t.tileSurahTitle).right, closeTo(width - 20, 1));
    // the parts in their order: today (the wird, the days in a row, the adhkar), memorizing (the lesson; the challenges and
    // the look-alikes; the mistakes), learning
    Offset c(Finder f) => tester.getCenter(f);
    final wird = c(find.byType(WirdCard)), days = c(find.byType(StatsSummary));
    final games = c(find.byType(ChallengesCard)), alike = c(find.text(t.mutTitle));
    expect([wird.dx > days.dx, games.dx > alike.dx], [true, true], reason: 'first at the right');
    expect([wird.dy == days.dy, (games.dy - alike.dy).abs() < 40], [true, true]);
    final down = [
      find.text(t.homeToday), find.byType(WirdCard), find.text(t.adhkarTitle), //
      find.text(t.homeMemorize), find.byType(PlanCard), find.byType(ChallengesCard), find.byType(MistakesCard),
      find.text(t.homeLearn), find.text(t.asbabTitle), find.text(t.wordsTitle), find.text(t.tajweedTitle),
      find.text(t.mutunTitle), find.text(t.hadithTitle), //
    ].map((f) => c(f).dy).toList();
    expect(down, [...down]..sort());
    // the adhkar and the learn part: each opens its page
    for (final (title, page) in [
      (t.adhkarTitle, '/adhkar'), (t.asbabTitle, '/asbab'), (t.wordsTitle, '/words'), //
      (t.tajweedTitle, '/tajweed'), (t.mutunTitle, '/mutun'), (t.hadithTitle, '/hadith'),
    ]) {
      await tester.ensureVisible(find.text(title));
      await settle(tester);
      await tester.tap(find.text(title));
      await settle(tester);
      expect(router.state.matchedLocation, page);
      router.pop();
      await settle(tester);
      expect(router.state.matchedLocation, '/');
    }
    await end(tester);
  }, skip: data == null);

  testWidgets('a badge and a level: counted on the bell, new once, a tap to the achievements; hidden, swiped, all',
      (tester) async {
    await start(tester);
    expect(s.inbox.notices, isEmpty, reason: 'what the reader had before is not told');
    s.challenges.played(Game.nextAyah, 100, answers: [Answered.right]); // the first challenge: a badge
    await settle(tester);
    expect(bellCount('1'), findsOneWidget);
    // ten more perfect games: 100 points and more, level 2
    for (var i = 0; i < 9; i++) {
      s.challenges.played(Game.nextAyah, 100, answers: [Answered.right]);
    }
    await settle(tester);
    expect([for (final n in s.inbox.notices) n.id], unorderedEquals(['badge:ch:first', 'level:2']));
    expect(bellCount('2'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.notifications_rounded));
    await settle(tester);
    expect(find.text(t.chBadgeEarned(t.chBadgeFirst)), findsOneWidget);
    expect(find.text(t.noticeLevel(2)), findsOneWidget);
    expect(s.inbox.unread, 0, reason: 'seen');
    // the badge: to the achievements, where it is earned among the challenges'
    await tester.tap(find.text(t.chBadgeEarned(t.chBadgeFirst)));
    await settle(tester);
    expect(find.byType(AchievementsScreen), findsOneWidget);
    expect(find.text(t.levelN(2)).evaluate().isNotEmpty || find.text('2').evaluate().isNotEmpty, isTrue);
    // back: the badge's notice opened (no longer standing out), the level's still new
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await settle(tester);
    expect([for (final n in s.inbox.notices) (n.id, n.opened)],
        unorderedEquals([('badge:ch:first', true), ('level:2', false)]));
    await go(tester, '/');
    expect(find.byType(Badge), findsOneWidget);
    expect(bellCount('2'), findsNothing, reason: 'none new now');
    // hidden with its ×: told, no undo, the alert gone by itself; swiped away; all hidden
    await go(tester, '/notifications');
    final first = s.inbox.notices.first;
    await tester.tap(find.byTooltip(t.noticeHide).first);
    await settle(tester, 4);
    expect(s.inbox.notices.length, 1);
    expect(find.text(t.noticeHidden), findsOneWidget);
    expect(find.text(t.undo), findsNothing);
    await settle(tester, 60);
    expect(find.text(t.noticeHidden), findsNothing, reason: 'gone by itself');
    s.inbox.restore([first]);
    await settle(tester, 4);
    expect(s.inbox.notices.length, 2);
    await tester.drag(find.byType(Dismissible).first, const Offset(-600, 0));
    await settle(tester);
    expect(s.inbox.notices.length, 1);
    await tester.tap(find.text(t.noticesHideAll));
    await settle(tester);
    expect(find.text(t.noticesEmpty), findsOneWidget);
    expect(find.text(t.noticesHideAll), findsNothing);
    // a hidden one is not told again
    s.challenges.played(Game.nextAyah, 100, answers: [Answered.right]);
    await settle(tester);
    expect(s.inbox.notices, isEmpty);
    await end(tester);
  }, skip: data == null);

  testWidgets('a newer version: told over the app, and put off', (tester) async {
    await start(tester);
    await go(tester, '/notifications');
    s.update.value = Release('99.0.0', {'ar': 'جديد'}, {'ar': ['شيء']}, 'https://example.com/talqin');
    await settle(tester);
    expect([for (final n in s.inbox.notices) n.kind], [NoticeKind.update]);
    expect(find.byType(UpdateWall), findsOneWidget);
    await tester.tap(find.text(t.updateLater));
    await settle(tester);
    expect(find.byType(UpdateWall), findsNothing); // the app as it was, until it is opened again
    // opened again: told again; the phone's back puts it off too, the page under it staying
    s.update.value = Release('99.0.0', {'ar': 'جديد'}, {'ar': ['شيء']}, 'https://example.com/talqin');
    await settle(tester);
    expect(find.byType(UpdateWall), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(UpdateWall), findsNothing);
    await settle(tester);
    expect(find.text(t.noticeUpdate('99.0.0')), findsOneWidget);
    await end(tester);
  }, skip: data == null);

  testWidgets('the level on the account page; not on the plans or the challenges', (tester) async {
    await start(tester);
    s.challenges.played(Game.nextAyah, 100, answers: [Answered.right]);
    await go(tester, '/account');
    expect(find.byType(LevelCard), findsOneWidget);
    await tester.tap(find.byType(LevelCard));
    await settle(tester);
    expect(find.byType(AchievementsScreen), findsOneWidget);
    expect(find.text(t.badgesLessons), findsOneWidget);
    await tester.scrollUntilVisible(find.text(t.chBadgeFirst), 300, scrollable: find.byType(Scrollable).last);
    expect(find.text(t.chBadgeFirst), findsOneWidget);
    await go(tester, '/plans');
    expect(find.byType(LevelCard), findsNothing);
    await go(tester, '/challenges');
    expect(find.byType(Chip), findsNothing, reason: 'no badges there');
    // at the end of the page (the round arrow that scrolls on gone)
    await tester.fling(find.byType(Scrollable).last, const Offset(0, -3000), 4000);
    await settle(tester);
    await tester.tap(find.text(t.chBadgesThere));
    await settle(tester);
    expect(find.byType(AchievementsScreen), findsOneWidget);
    await end(tester);
  }, skip: data == null);
}
