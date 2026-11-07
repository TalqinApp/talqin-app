// The recitations a reader shares to train Talqin (lib/data/recordings.dart), with a server that answers as
// talqin-api's recordings.py: cut into parts at long rests, kept only when the reader shares, sent on Wi-Fi only
// (unless they allow mobile data), oldest first and each once, a part the server refuses not kept, and nothing left
// here when sharing stops, when they delete what they shared, or when the account goes.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/data/account.dart';
import 'package:talqin/data/activity.dart';
import 'package:talqin/data/api.dart';
import 'package:talqin/data/recordings.dart';
import 'package:talqin/data/settings.dart';
import 'package:talqin/recite/audio.dart';
import 'package:talqin/recite/recitation.dart' show Tracking;
import 'package:talqin_tracker/talqin_tracker.dart';

class FakeServer implements RecordingsServer {
  final List<(String, Map<String, dynamic>, int)> got = []; // id, meta, audio bytes
  int deleted = 0;
  bool down = false;
  Set<String> refuse = {};

  @override
  Future<void> upload(String token, String id, String meta, File audio) async {
    if (down) throw ApiError('PUT recording', 502);
    if (refuse.contains(id)) throw RecordingRefused('422 not a recitation');
    got.add((id, jsonDecode(meta) as Map<String, dynamic>, await audio.length()));
  }

  @override
  Future<int> deleteAll(String token) async {
    deleted++;
    final n = got.length;
    got.clear();
    return n;
  }
}

Piece phrase(double t0, double t1, int w0, int w1) => Piece(t0: t0, t1: t1, heard: '', w0: w0, w1: w1, found: true);

/// [seconds] of a quiet tone, as the microphone gives it.
Recording audioOf(double seconds) {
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
  test('a recitation in parts: a long rest or ten minutes end one, never into the next', () {
    final ps = [phrase(2, 6, 0, 5), phrase(7, 12, 6, 9), phrase(60, 64, 10, 12), for (var t = 100.0; t < 760; t += 20) phrase(t, t + 15, 20, 25)];
    final parts = partsOf(ps, 0, 800);
    expect(parts.first.$3.length, 2); // the rest of 48 s ended it
    expect((parts[0].$1, parts[0].$2), (1.0, 13.5));
    expect(parts[1].$3.single.t0, 60);
    expect(parts.length, 4); // the rest of the recitation in two parts of at most ten minutes
    for (final (a, b, phrases) in parts) {
      expect(b - a, lessThanOrEqualTo(maxPartS));
      expect(a, lessThanOrEqualTo(phrases.first.t0 - 0.5));
      expect(b, greaterThanOrEqualTo(phrases.last.t1 + 0.5));
    }
    for (var i = 0; i + 1 < parts.length; i++) {
      expect(parts[i].$2, lessThanOrEqualTo(parts[i + 1].$1));
    }
    expect(partsOf(ps, 50, 800).first.$3.first.t0, 60); // the start no longer kept (after 30 minutes): not sent
  });

  group('shared recitations', () {
    late Directory dir;
    late Settings settings;
    late Account account;
    late FakeServer server;
    late Recordings r;
    var wifi = true;

    setUp(() async {
      dir = Directory.systemTemp.createTempSync('talqin_recordings');
      SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
      settings = await Settings.load();
      account = Account.off()..debugProfile = ('Reader', 'reader@example.com');
      server = FakeServer();
      wifi = true;
      r = Recordings(settings: settings, account: account, server: server, dir: dir, onWifi: () async => wifi);
    });
    tearDown(() => dir.deleteSync(recursive: true));

    Future<Session> recite(List<Piece> pieces, double seconds) async {
      final s = Session.of(DateTime.utc(2026, 11, 7, 9), 'follow', 'warsh', seconds, [1, 2, 3]);
      await r.keep(DateTime.utc(2026, 11, 7, 9), s, audioOf(seconds), pieces, Tracking.device);
      return s;
    }

    test('kept only when the reader shares', () async {
      await recite([phrase(1, 5, 10, 14)], 8);
      expect(r.waiting, 0); // not asked yet: nothing kept
      await r.setSharing(false);
      await recite([phrase(1, 5, 10, 14)], 8);
      expect(r.waiting, 0);
    });

    test('sent on Wi-Fi, oldest first, each once; what it is goes with it', () async {
      await r.setSharing(true);
      r.setDetail('sex', 'F');
      r.setDetail('age', '26_35');
      wifi = false;
      final s1 = await recite([phrase(2, 6, 10, 14), phrase(7.5, 11, 15, 18), Piece(t0: 0.5, t1: 1.5, heard: 'x')], 14);
      await Future<void>.delayed(const Duration(milliseconds: 5));
      final s2 = await recite([phrase(1, 4, 19, 21), phrase(70, 74, 22, 25)], 80); // a rest of 66 s: two parts
      expect(r.waiting, 3);
      await r.send();
      expect(server.got, isEmpty); // mobile data: waits for Wi-Fi
      settings.wifiOnly = false;
      await r.send();
      expect(server.got.map((g) => g.$1), ['${s1.id}-0', '${s2.id}-0', '${s2.id}-1']);
      expect(r.waiting, 0);
      expect(r.sharedAny, isTrue);
      final (_, meta, bytes) = server.got.first;
      expect(meta['riwayah'], 'warsh');
      expect(meta['mode'], 'follow');
      expect(meta['tracking'], 'device');
      expect(meta['app'], appVersion);
      expect(meta['reader'], {'sex': 'F', 'age': '26_35'});
      expect([for (final p in meta['pieces'] as List) (p['t0'], p['w0'], p['w1'])], [(1.0, 10, 14), (6.5, 15, 18)]); // from the part's start
      expect(bytes, 44 + (12.5 - 1) * sr * 2); // 1 s before the first phrase to 1.5 s after the last
      expect(server.got[2].$2['pieces'][0]['t0'], 1.0);
      await r.send();
      expect(server.got.length, 3); // each once
    });

    test('a part the server refuses goes; when it is away, they wait', () async {
      await r.setSharing(true);
      final s = await recite([phrase(1, 4, 1, 3)], 6);
      server.down = true;
      await r.send();
      expect(r.waiting, 1);
      server
        ..down = false
        ..refuse = {'${s.id}-0'};
      await r.send();
      expect(server.got, isEmpty);
      expect(r.waiting, 0);
    });

    test('nothing left here when sharing stops, what was shared is deleted, or the account goes', () async {
      await r.setSharing(true);
      wifi = false;
      await recite([phrase(1, 4, 1, 3)], 6);
      expect(r.waiting, 1);
      await r.setSharing(false); // not sent: deleted
      expect(r.waiting, 0);

      await r.setSharing(true);
      wifi = true;
      await recite([phrase(1, 4, 1, 3)], 6);
      await r.send();
      expect(server.got.length, 1);
      expect(await r.deleteShared(), 1);
      expect(server.deleted, 1);
      expect(r.sharedAny, isFalse);

      r.setDetail('tajweed', 'knows');
      await r.forget('debug');
      expect(r.sharing, isNull);
      expect(r.details, isEmpty);
      expect(Directory('${dir.path}/debug').existsSync(), isFalse);
    });
  });
}
