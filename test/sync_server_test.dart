// The app's copying (lib/data/sync.dart, HttpSyncServer) against the real server's accounts API and PostgreSQL:
// two phones of one account, as in sync_test.dart, but through HTTP. Needs the API running with a test key:
//
//   TALQIN_DATABASE=postgresql://... python -m talqin.core.accounts_try      (talqin-api; prints TOKEN ...)
//   TALQIN_SYNC_TOKEN=<that token> flutter test test/sync_server_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/data/account.dart';
import 'package:talqin/data/activity.dart';
import 'package:talqin/data/api.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/plans.dart';
import 'package:talqin/data/reminders.dart';
import 'package:talqin/data/settings.dart';
import 'package:talqin/data/sync.dart';
import 'package:talqin/data/wird.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

final token = Platform.environment['TALQIN_SYNC_TOKEN'];
const address = 'http://127.0.0.1:8765';

/// Signed in, with the test server's token.
class TryAccount extends Account {
  TryAccount() : super.off();
  @override
  Future<String?> token() async => Platform.environment['TALQIN_SYNC_TOKEN'];
}

void main() {
  test('two phones through the real server', () async {
    final index = QuranIndex(QuranData.fromJson(
        jsonDecode(File('assets/riwayat/warsh/quran.json').readAsStringSync()) as Map<String, dynamic>));
    final dir = Directory.systemTemp.createTempSync('talqin_sync_server');
    addTearDown(() => dir.deleteSync(recursive: true));
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    final settings = await Settings.load()
      ..locale = const Locale('ar');
    final server = HttpSyncServer(() => Api(address));

    Future<(Account, Activity, Plans, Sync)> phone(String name) async {
      final account = TryAccount()..debugProfile = ('Reader', 'reader@example.com');
      final d = Directory('${dir.path}/$name');
      final activity = Activity(account, dir: Directory('${d.path}/activity'));
      final plans = Plans(account, dir: Directory('${d.path}/plans'));
      final wird = Wird(settings, account, activity, Library(Api('http://localhost:9'), 'warsh', dir: d), Reminders.off());
      final sync = Sync(
          account: account, activity: activity, plans: plans, wird: wird, server: server,
          dir: Directory('${d.path}/sync'), wait: const Duration(days: 1));
      await activity.ready;
      await plans.ready;
      return (account, activity, plans, sync);
    }

    final (_, actA, plansA, syncA) = await phone('a');
    await actA.add(Session.of(DateTime(2026, 11, 6, 9), 'follow', 'warsh', 60, [10, 11, 12]));
    final plan = (await plansA.add(preset: 'own', parts: const [Part(112, 1, 4)], perDay: 2, reciter: 'r'))!;
    await plansA.learned(plan, plan.lessons[0], 3, index: index);
    await syncA.now();
    expect(syncA.lastDone, isNotNull, reason: 'the server answered');

    final (_, actB, plansB, syncB) = await phone('b');
    await syncB.now();
    expect(actB.sessions.map((s) => s.id), actA.sessions.map((s) => s.id));
    expect(plansB.byId(plan.id)!.done.keys, [0]);

    // both change; A copies first, B's write then meets A's newer version (409), merges it and writes again
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await plansA.learned(plan, plan.lessons[1], 2, index: index);
    await plansB.add(preset: 'own', parts: const [Part(108, 1, 3)], perDay: 5, reciter: 'r');
    await syncA.now();
    await syncB.now();
    await syncA.now();
    for (final p in [plansA, plansB]) {
      expect(p.plans.length, 2);
      expect(p.byId(plan.id)!.done.keys.toSet(), {0, 1});
    }

    expect(await syncA.forgetOnServer(), isTrue);
    final (version, data) = await server.doc((await TryAccount().token())!, 'plans');
    expect((version, data), (0, null)); // nothing left
  }, skip: token == null ? 'needs TALQIN_SYNC_TOKEN (see the top of this file)' : false);
}
