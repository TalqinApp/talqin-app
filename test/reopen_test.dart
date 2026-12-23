// The app left on the Quran page opens there again; left anywhere else, on the dashboard. A page opened before the
// Mushaf text is read waits for it; an address the app does not have opens the dashboard. Needs the riwayah's data:
//   TALQIN_TEST_DATA=assets/riwayat/warsh flutter test test/reopen_test.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/app.dart';
import 'package:talqin/data/api.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/settings.dart';
import 'package:talqin/recite/ear.dart';
import 'package:talqin/recite/recitation.dart';
import 'package:talqin/services.dart';
import 'package:talqin/ui/screens/home_screen.dart';
import 'package:talqin/ui/screens/new_plan_screen.dart';
import 'package:talqin/ui/screens/quran_screen.dart';

final data = Platform.environment['TALQIN_TEST_DATA'];

void main() {
  testWidgets('left on the Quran page: the app opens there again, over the dashboard', (tester) async {
    // as the phone kept it: the steps done, the Quran page shown when the app was left
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.withData(
        {'setupDone': true, 'reopenQuran': true, 'aiNoticeHidden': true, 'launchSeen': true});
    final dir = Directory.systemTemp.createTempSync('talqin_reopen');
    addTearDown(() => dir.existsSync() ? dir.deleteSync(recursive: true) : null); // no leftovers
    for (final f in ['info.json', 'quran.json', 'sounds.json']) {
      if (File('$data/$f').existsSync()) File('$data/$f').copySync('${dir.path}/$f');
    }
    late Services s;
    await tester.runAsync(() async {
      final settings = await Settings.load();
      final library = Library(Api('http://localhost:9'), 'warsh', dir: dir);
      final ear = Ear();
      s = Services(settings, library, ear, Recitation(settings, library, ear), dataDir: Directory('${dir.path}/data'), sync: false);
      await library.open();
    });
    final index = s.library.index!;
    s.settings.setLastWord(index.startWord(18, 10)!);
    await tester.pumpWidget(TalqinApp(services: s, loader: false));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(QuranScreen), findsOneWidget, reason: 'the Quran page again');
    expect(s.settings.reopenQuran, isTrue);
    // back: the dashboard under it; left there, the app opens on the dashboard next time
    router.go('/');
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(QuranScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(s.settings.reopenQuran, isFalse);
    // the Quran page with another page over it (the settings): the dashboard next time too
    router.go(quranAddress());
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(s.settings.reopenQuran, isTrue);
    router.push('/settings');
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(s.settings.reopenQuran, isFalse);
    router.pop();
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(s.settings.reopenQuran, isTrue, reason: 'the Quran page shown again');
    // one Quran page making way for another (another place): still the Quran page
    router.go(quranAddress(word: index.startWord(2, 1)));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(s.settings.reopenQuran, isTrue);
    await tester.pumpWidget(const SizedBox()); // the app closed: its timers gone
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('a page opened before the Mushaf text is read (a browser reloading it): shown once it is', (tester) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({'setupDone': true, 'aiNoticeHidden': true, 'launchSeen': true});
    final dir = Directory.systemTemp.createTempSync('talqin_reopen');
    addTearDown(() => dir.existsSync() ? dir.deleteSync(recursive: true) : null);
    for (final f in ['info.json', 'quran.json', 'sounds.json']) {
      if (File('$data/$f').existsSync()) File('$data/$f').copySync('${dir.path}/$f');
    }
    late Services s;
    await tester.runAsync(() async {
      final settings = await Settings.load();
      final library = Library(Api('http://localhost:9'), 'warsh', dir: dir);
      final ear = Ear();
      s = Services(settings, library, ear, Recitation(settings, library, ear), dataDir: Directory('${dir.path}/data'), sync: false);
    });
    expect(s.library.index, isNull);
    await tester.pumpWidget(TalqinApp(services: s, loader: false));
    router.go('/plans/new');
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tester.takeException(), isNull, reason: 'no page built on a text not read yet');
    expect(find.text('2'), findsNothing, reason: 'the page waits');
    await tester.runAsync(() => s.library.open());
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(NewPlanScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
    // an old link: no such page, the dashboard
    router.go('/nope');
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }, skip: data == null);
}
