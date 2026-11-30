// The shared recordings in a browser (web.talqin.app): kept in its own storage while they cannot be sent, never past
// the cap (the oldest go), still there when the tab is closed and opened again, all sent once they can be; and a lot
// of audio (60 MB) kept and read back without trouble.
//   flutter test --platform chrome test/web/recordings_web_test.dart
@TestOn('browser')
library;

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/data/account.dart';
import 'package:talqin/data/activity.dart';
import 'package:talqin/data/recordings.dart';
import 'package:talqin/data/settings.dart';
import 'package:talqin/platform/browser_parts.dart';
import 'package:talqin/recite/audio.dart';
import 'package:talqin/recite/recitation.dart' show Tracking;
import 'package:talqin_tracker/talqin_tracker.dart';

class _Server implements RecordingsServer {
  final List<String> got = [];
  bool down = true; // no internet, at first

  @override
  Future<void> upload(String? token, String device, String id, String meta, Uint8List wav) async {
    if (down) throw StateError('no internet');
    jsonDecode(meta);
    got.add(id);
  }

  @override
  Future<int> deleteAll(String token) async => 0;
  @override
  Future<int> deleteGuest(String device) async => 0;
  @override
  Future<void> setPublish(String? token, String device, bool publish) async {
    if (down) throw StateError('no internet');
  }
}

Recording _audio(double seconds) {
  final rec = Recording();
  final block = Float32List(sr ~/ 10);
  for (var i = 0; i < block.length; i++) {
    block[i] = 0.01 * (i % 20 - 10) / 10;
  }
  for (var i = 0; i < seconds * 10; i++) {
    rec.add(block);
  }
  return rec;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('no internet for a long time: never past the cap, kept across a closed tab, all sent after', () async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    final settings = await Settings.load();
    final account = Account.off()..debugProfile = ('Reader', 'reader@example.com');
    final server = _Server();
    final who = account.uid!;
    await browserParts()!.clear(who);
    const cap = 3 * 1024 * 1024;
    var r = Recordings(settings: settings, account: account, server: server, maxBytes: cap);
    await r.setSharing(true);
    Future<int> stored() async {
      final parts = browserParts()!;
      var n = 0;
      for (final id in await parts.ids(who)) {
        n += (await parts.get(who, id)).$2.length;
      }
      return n;
    }

    final ids = <String>[];
    var most = 0, slowest = 0;
    for (var i = 0; i < 60; i++) {
      final watch = Stopwatch()..start();
      final s = Session.of(DateTime.utc(2026, 11, 7, 9), 'follow', 'warsh', 6, [1, 2, 3]);
      await r.keep(DateTime.utc(2026, 11, 7, 9), s, _audio(6), [Piece(t0: 1, t1: 5, heard: '', w0: 10, w1: 14, found: true)],
          Tracking.device);
      await r.send(); // no internet: they wait
      slowest = max(slowest, watch.elapsedMilliseconds);
      ids.add(s.id);
      if (i % 10 == 9) most = max(most, await stored());
    }
    // ignore: avoid_print
    print('browser: 60 recitations offline, at most ${most ~/ 1024} KB kept (cap ${cap ~/ 1024} KB), '
        '${(await browserParts()!.ids(who)).length} parts, the slowest keep $slowest ms');
    expect(server.got, isEmpty);
    expect(most, lessThanOrEqualTo(cap));
    final waiting = (await browserParts()!.ids(who)).length;
    expect(waiting, inInclusiveRange(10, 20));
    // the tab closed and opened again: a new app, the same storage
    r = Recordings(settings: settings, account: account, server: server, maxBytes: cap);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(r.waiting, waiting);
    server.down = false; // back online
    await r.send();
    expect(server.got, [for (final id in ids.sublist(ids.length - waiting)) '$id-0']);
    expect(await browserParts()!.ids(who), isEmpty);
  });

  test('60 MB kept and read back (near the browser cap of 100 MB)', () async {
    final parts = browserParts()!;
    await parts.clear('big');
    final watch = Stopwatch()..start();
    for (var i = 0; i < 30; i++) {
      await parts.put('big', 'p$i', Uint8List(2 * 1024 * 1024)..fillRange(0, 16, i), '{"i":$i}');
    }
    final wrote = watch.elapsedMilliseconds;
    var bytes = 0;
    for (final id in await parts.ids('big')) {
      bytes += (await parts.get('big', id)).$2.length;
    }
    await parts.trim('big', 20 * 1024 * 1024);
    final left = (await parts.ids('big')).length;
    // ignore: avoid_print
    print('browser: 60 MB written in $wrote ms, read back ${bytes ~/ (1024 * 1024)} MB, trimmed to $left parts');
    expect(bytes, 60 * 1024 * 1024);
    expect(left, 10);
    await parts.clear('big');
    expect(await parts.ids('big'), isEmpty);
  });
}
