// The launch ended (by the staff on the dashboard, or by its date): the readers who had its gift are told once, in
// the staff's words, over the dashboard; OK only after 5 seconds, nothing else closes it. Core's own answers (its
// GET /v1/me/plan before and after the staff ended it, talqin-api plans.py). The whole app part needs the riwayah's
// data:  TALQIN_TEST_DATA=assets/riwayat/warsh flutter test test/launch_ended_test.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/app.dart';
import 'package:talqin/data/account.dart';
import 'package:talqin/data/api.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/settings.dart';
import 'package:talqin/data/subscription.dart';
import 'package:talqin/l10n/app_localizations.dart';
import 'package:talqin/recite/ear.dart';
import 'package:talqin/recite/recitation.dart';
import 'package:talqin/services.dart';
import 'package:talqin/ui/launch_ended.dart';
import 'package:talqin/ui/theme.dart';

final data = Platform.environment['TALQIN_TEST_DATA'];

const _ended = '2026-12-08T07:34:28+01:00';
const _titleAr = 'انتهت فترة الإطلاق';
const _bodyAr = 'شكرًا لمرافقتكم تلقين في فترة إطلاقه. انتهت هدية الإطلاق وعاد حسابكم إلى الخطة المجانية، '
    'والخطط متاحة الآن على www.talqin.app';

/// Core's answer for a reader on the launch's gift.
Map<String, dynamic> before() => {
      'plan': 'pro', 'source': 'launch', 'ends': '2027-01-01T00:00:00+01:00',
      'trial': {'available': false, 'ends': null, 'days_left': 0},
      'features': ['wird', 'memorization', 'streaks', 'statistics', 'checking', 'challenges', 'voice_session',
        'mistake_stats'],
      'limits': {'words_day': null, 'hours_week': 12.0}, 'used': {'words_today': 0, 'hours_week': 0.0},
      'left': {'words': null, 'hours': 12.0}, 'resets': '2026-12-13T00:00:00+01:00',
      'launch': {'plan': 'pro', 'until': '2027-01-01T00:00:00+01:00', 'open': true, 'ended': null, 'given': true},
    };

/// Core's answer for the same reader once the staff ended the launch ([given]: false for a reader who never had it).
Map<String, dynamic> after({bool given = true, String title = _titleAr}) => {
      'plan': 'free', 'source': null, 'ends': null, 'trial': {'available': false, 'ends': null, 'days_left': 0},
      'features': ['wird'], 'limits': null, 'used': {'words_today': 0, 'hours_week': 0.0}, 'left': null, 'resets': null,
      'launch': {
        'plan': 'pro', 'until': '2027-01-01T00:00:00+01:00', 'open': false, 'ended': _ended,
        'notice': {
          'title': {'ar': title, 'en': 'The launch period has ended'},
          'message': {'ar': _bodyAr, 'en': 'Plans are now available at www.talqin.app'},
        },
        'given': given,
      },
    };

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test("the plan's answer: the end and its words, told only to who had the gift, only from the server", () {
    final sub = Subscription(Account.off(), () => Api('http://localhost:9'), enabled: false);
    sub.apply(before());
    expect((sub.onLaunch, sub.launchOpen, sub.launchEnded, sub.launchEndToTell), (true, true, null, false));
    sub.apply(after());
    expect((sub.plan, sub.onLaunch, sub.launchOpen, sub.launchGiven), ('free', false, false, true));
    expect(sub.launchEnded, _ended);
    expect((sub.launchTitle['ar'], sub.launchMessage['en']), (_titleAr, 'Plans are now available at www.talqin.app'));
    expect(sub.launchEndToTell, isFalse, reason: 'kept from before (no answer yet since the app opened): not told');
    sub.live = true;
    expect(sub.launchEndToTell, isTrue);
    sub.apply(after(given: false));
    expect(sub.launchEndToTell, isFalse, reason: 'never had the gift: nothing to tell');
    sub.apply(before()); // opened again by the staff: nothing told
    expect((sub.launchEnded, sub.launchTitle.isEmpty, sub.launchEndToTell), (null, true, false));
    // an older server (no end said): nothing told
    sub.apply(before()..['launch'] = {'plan': 'pro', 'until': '2027-01-01T00:00:00+01:00', 'open': false, 'given': true});
    expect((sub.launchOpen, sub.launchEnded, sub.launchEndToTell), (false, null, false));
  });

  Widget app(Widget home, {Locale locale = const Locale('ar')}) => MaterialApp(
        theme: talqinTheme(Brightness.light),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      );

  testWidgets('read first: OK only after 5 seconds; nothing else closes it', (tester) async {
    bool? answer;
    await tester.pumpWidget(app(Builder(
        builder: (context) => Center(
              child: TextButton(
                onPressed: () async => answer = await showDialog<bool>(
                    context: context,
                    barrierDismissible: false,
                    builder: (_) => const LaunchEndedDialog(title: _titleAr, message: _bodyAr)),
                child: const Text('open'),
              ),
            ))));
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(_titleAr), findsOneWidget);
    expect(find.text(_bodyAr), findsOneWidget);
    expect(find.text('حسنًا'), findsNothing);
    expect(find.text('5'), findsOneWidget, reason: 'the seconds left, in a filling ring');
    // the phone's back, and a tap beside it: still there
    await tester.binding.handlePopRoute();
    await tester.tapAt(const Offset(5, 5));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(LaunchEndedDialog), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2600));
    expect(find.text('حسنًا'), findsNothing, reason: '4.9 seconds: not yet');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('حسنًا'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.tap(find.text('حسنًا'));
    await tester.pumpAndSettle();
    expect(find.byType(LaunchEndedDialog), findsNothing);
    expect(answer, isTrue);
  });

  testWidgets("no words from the server: the app's own (in English too)", (tester) async {
    await tester.pumpWidget(app(const LaunchEndedDialog(title: ' ', message: null), locale: const Locale('en')));
    await tester.pump(const Duration(seconds: 6));
    expect(find.text('The launch period has ended'), findsOneWidget);
    expect(find.textContaining('Plans are now available at www.talqin.app'), findsOneWidget);
    expect(find.text('OK'), findsOneWidget);
  });

  testWidgets('over the dashboard, once, to the reader who had the gift', (tester) async {
    if (data == null) {
      markTestSkipped('TALQIN_TEST_DATA not set');
      return;
    }
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.withData(
        {'setupDone': true, 'aiNoteHidden': true, 'launchSeen': true, 'share:debug': true, 'shareAsked:debug': true});
    final dir = Directory.systemTemp.createTempSync('talqin_launch_ended');
    addTearDown(() => dir.existsSync() ? dir.deleteSync(recursive: true) : null);
    for (final f in ['info.json', 'quran.json', 'sounds.json']) {
      if (File('$data/$f').existsSync()) File('$data/$f').copySync('${dir.path}/$f');
    }
    late Services s;
    await tester.runAsync(() async {
      final settings = await Settings.load();
      final library = Library(Api('http://localhost:9'), 'warsh', dir: dir);
      final ear = Ear();
      s = Services(settings, library, ear, Recitation(settings, library, ear),
          dataDir: Directory('${dir.path}/data'), sync: false);
      await library.open();
    });
    s.account.debugProfile = ('Reader', 'reader@example.com');
    final sub = s.subscription;
    sub.apply(before());
    await tester.pumpWidget(TalqinApp(services: s, loader: false));
    Future<void> settle([int n = 10]) async {
      for (var i = 0; i < n; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await settle();
    expect(find.byType(LaunchEndedDialog), findsNothing, reason: 'the launch goes on');
    // the staff ended it: the plan kept from before says so, but nothing is told until the server says it now
    sub.apply(after());
    await settle();
    expect(find.byType(LaunchEndedDialog), findsNothing);
    // a page over the dashboard (the settings): told once back on the dashboard
    router.push('/settings');
    await settle();
    sub.live = true;
    sub.apply(after());
    await settle();
    expect(find.byType(LaunchEndedDialog), findsNothing);
    router.pop();
    await settle();
    expect(find.text(_titleAr), findsOneWidget);
    expect(find.text('حسنًا'), findsNothing);
    await settle(50);
    await tester.tap(find.text('حسنًا'));
    await settle();
    expect(find.byType(LaunchEndedDialog), findsNothing);
    expect(s.settings.launchEndTold('debug $_ended'), isTrue);
    // asked again (back in the app, the next opening): told once only, even with new words
    sub.apply(after(title: 'عنوان آخر'));
    await settle();
    expect(find.byType(LaunchEndedDialog), findsNothing);
    // another end later (opened again by the staff, then ended again): told again
    final again = after();
    (again['launch'] as Map)['ended'] = '2027-01-01T00:00:00+01:00';
    sub.apply(again);
    await settle();
    expect(find.byType(LaunchEndedDialog), findsOneWidget);
    await settle(50);
    await tester.tap(find.text('حسنًا'));
    await settle();
    await tester.pumpWidget(const SizedBox()); // the app closed: its timers gone
    await tester.pump(const Duration(seconds: 1));
  });
}
