// This device and how it follows recitations, for the statistics (lib/data/devices.dart): what is sent (the platform
// and model, the ear and its speed, the recitations each follower followed, the time recited), with the reader's
// token only when signed in, nothing again when nothing changed, again after the server was away; and each
// recitation keeps who followed it.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/data/account.dart';
import 'package:talqin/data/activity.dart';
import 'package:talqin/data/devices.dart';
import 'package:talqin/data/settings.dart';
import 'package:talqin/recite/ear.dart';

Session recitation(String? followed) =>
    Session.of(DateTime(2026, 11, 7, 9), 'follow', 'warsh', 30, [1, 2, 3], followed: followed);

void main() {
  late Settings settings;
  late Account account;
  late Ear ear;
  late List<(String, Map<String, Object?>, String?)> sent;
  late bool down;

  setUp(() async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    settings = await Settings.load();
    account = Account.off();
    ear = Ear();
    sent = [];
    down = false;
  });

  DeviceReport report() => DeviceReport(
        settings: settings,
        account: account,
        ear: ear,
        api: () => throw UnimplementedError(),
        send: (path, body, token) async {
          if (down) throw StateError('no network');
          sent.add((path, body, token));
          return (200, null);
        },
        describe: () async => {'platform': 'android', 'model': 'samsung SM-A515F', 'os': 'Android 14 (SDK 34)'},
      );

  test('what is sent, with the reader only when signed in, and only when something changed', () async {
    final r = report();
    ear.debugSet(const EarStatus(EarKind.ready, speed: 9.04));
    for (final by in ['device', 'server', 'device', null]) {
      r.recited(recitation(by)); // the last one says nothing (an older way): its time counted, not its follower
    }
    await r.sendNow();
    final (path, body, token) = sent.single;
    expect(path, '/v1/devices/${settings.deviceId}');
    expect(body, {
      'platform': 'android',
      'model': 'samsung SM-A515F',
      'os': 'Android 14 (SDK 34)',
      'app': appVersion,
      'ear': 'ready',
      'speed': 9.0,
      'on_device': 2,
      'on_server': 1,
      'seconds': 120,
    });
    expect(token, isNull); // a guest
    await r.sendNow();
    expect(sent, hasLength(1)); // nothing new

    account.debugProfile = ('Reader', 'reader@example.com');
    await r.sendNow();
    expect(sent.last.$3, 'debug'); // signed in: linked to them
    ear.debugSet(const EarStatus(EarKind.slow, speed: 1.2));
    await r.sendNow();
    expect((sent.last.$2['ear'], sent.last.$2['speed']), ('slow', 1.2));
  });

  test('the same id for this install, and sent again after the server was away', () async {
    final id = settings.deviceId;
    expect(id, matches(RegExp(r'^[0-9a-f]{32}$')));
    expect(settings.deviceId, id);
    final r = report();
    down = true;
    await r.sendNow();
    expect(sent, isEmpty);
    down = false;
    await r.sendNow();
    expect(sent, hasLength(1));
  });

  test('a recitation keeps who followed it; older ones say nothing', () {
    final s = recitation('server');
    expect(Session.fromJson(s.toJson())!.followed, 'server');
    final older = {...s.toJson()}..remove('f');
    expect(Session.fromJson(older)!.followed, isNull);
  });
}
