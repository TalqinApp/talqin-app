// The recitations a reader shares to train Talqin (lib/data/recordings.dart), with a server that answers as
// talqin-api's recordings.py: cut into parts at long rests, kept only when the reader shares, sent on Wi-Fi only
// (unless they allow mobile data), oldest first and each once, a part the server refuses not kept, and nothing left
// here when sharing stops, when they delete what they shared, or when the account goes. Guests share too (with this
// install's id); their yes carries over when they sign in, their "not now" is asked again. Publishing in an open
// dataset only as they agree: said with each recording as it is when sent, and a change told for all they shared.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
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
import 'package:talqin/recite/recitation.dart' show RecitedAt, Tracking;
import 'package:talqin_tracker/talqin_tracker.dart';

class FakeServer implements RecordingsServer {
  final List<(String, Map<String, dynamic>, int, String)> got = []; // id, meta, audio bytes, whose (reader, guest)
  int deleted = 0, deletedGuest = 0;
  final List<(String, bool)> published = []; // whose (reader, guest), publish
  bool down = false;
  Set<String> refuse = {};

  @override
  Future<void> setPublish(String? token, String device, bool publish) async {
    if (down) throw ApiError('PUT publish', 502);
    published.add((token != null ? 'reader' : 'guest $device', publish));
  }

  @override
  Future<void> upload(String? token, String device, String id, String meta, Uint8List wav) async {
    if (down) throw ApiError('PUT recording', 502);
    if (refuse.contains(id)) throw RecordingRefused('422 not a recitation');
    got.add((id, jsonDecode(meta) as Map<String, dynamic>, wav.length, token != null ? 'reader' : 'guest $device'));
  }

  int _drop(bool Function(String whose) which) {
    final n = got.where((g) => which(g.$4)).length;
    got.removeWhere((g) => which(g.$4));
    return n;
  }

  @override
  Future<int> deleteAll(String token) async {
    deleted++;
    return _drop((whose) => whose == 'reader');
  }

  @override
  Future<int> deleteGuest(String device) async {
    deletedGuest++;
    return _drop((whose) => whose == 'guest $device');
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

    setUp(() async {
      dir = Directory.systemTemp.createTempSync('talqin_recordings');
      SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
      settings = await Settings.load();
      account = Account.off()..debugProfile = ('Reader', 'reader@example.com');
      server = FakeServer();
      r = Recordings(settings: settings, account: account, server: server, dir: dir);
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

    test('a yes an older version set by itself does not count: nothing kept until they answer the question', () async {
      settings.setShareOf(account.uid!, true); // versions before 1.4: on without asking
      expect((r.on, r.asks), (false, false)); // not asked before the account's own answer is read
      r.accountRead(account.uid!); // nothing kept with the account
      expect((r.on, r.asks), (false, true));
      await recite([phrase(1, 5, 10, 14)], 8);
      expect(r.waiting, 0);
      await r.setSharing(true); // OK to the question (or the switch on the sharing page)
      expect((r.on, r.asks), (true, false));
      await recite([phrase(1, 5, 10, 14)], 8);
      expect(r.waiting, 1);
    });

    test('with no internet they wait (across restarts); back online (Wi-Fi or mobile data) they go', () async {
      var connected = false; // a network now (Wi-Fi or mobile data)
      r = Recordings(settings: settings, account: account, server: server, dir: dir, online: () async => connected);
      await r.setSharing(true);
      await recite([phrase(1, 5, 10, 14)], 8);
      await r.send();
      expect(server.got, isEmpty);
      expect(r.waiting, 1);
      // the app closed and opened again, still offline: still waiting, on the phone
      r = Recordings(settings: settings, account: account, server: server, dir: dir, online: () async => connected);
      await r.send();
      expect(server.got, isEmpty);
      connected = true; // a network again
      await r.send();
      expect((server.got.length, r.waiting), (1, 0));
    });

    test('weeks offline: what waits never passes the cap (the oldest go), keeping stays quick, all sent once online',
        () async {
      var connected = false; // a network now (Wi-Fi or mobile data)
      const cap = 3 * 1024 * 1024; // 3 MB here (300 MB in the app, 100 MB in a browser)
      r = Recordings(
          settings: settings, account: account, server: server, dir: dir, online: () async => connected, maxBytes: cap);
      await r.setSharing(true);
      final folder = Directory('${dir.path}/${account.uid}');
      int onDisk() => folder
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.wav'))
          .fold(0, (n, f) => n + f.lengthSync());
      final ids = <String>[];
      var slowest = 0, most = 0;
      for (var i = 0; i < 120; i++) {
        // 120 recitations of 6 s (about 24 MB of audio: eight times the cap)
        final watch = Stopwatch()..start();
        ids.add((await recite([phrase(1, 5, 10, 14)], 6)).id);
        await r.send(); // after each one, as the app does: no network, nothing goes
        slowest = max(slowest, watch.elapsedMilliseconds);
        most = max(most, onDisk());
      }
      expect(server.got, isEmpty);
      // ignore: avoid_print
      print('120 recitations offline: at most ${most ~/ 1024} KB waiting (cap ${cap ~/ 1024} KB), '
          '${r.waiting} parts kept, the slowest keep $slowest ms');
      expect(most, lessThanOrEqualTo(cap), reason: 'never more than the cap on the phone');
      final waiting = r.waiting;
      expect(waiting, inInclusiveRange(10, 20));
      expect(folder.listSync().whereType<File>().where((f) => f.path.endsWith('.json')).length, waiting);
      expect(slowest, lessThan(1000), reason: 'a recitation kept and checked quickly, even with the queue full');
      // the restart of the app, still offline: the same waiting
      r = Recordings(
          settings: settings, account: account, server: server, dir: dir, online: () async => connected, maxBytes: cap);
      await Future<void>.delayed(const Duration(milliseconds: 200)); // it counts what waits on the phone
      await r.send();
      expect((server.got.length, r.waiting), (0, waiting));
      connected = true; // online again
      await r.send();
      // the newest ones, oldest first; the queue empty, nothing left on the phone
      expect(server.got.map((g) => g.$1), [for (final id in ids.sublist(ids.length - waiting)) '$id-0']);
      expect((r.waiting, onDisk()), (0, 0));
    });

    test('a damaged part (its audio gone) is dropped: it never holds up the others', () async {
      await r.setSharing(true);
      final s1 = await recite([phrase(1, 5, 10, 14)], 8);
      await Future<void>.delayed(const Duration(milliseconds: 5));
      final s2 = await recite([phrase(1, 5, 15, 18)], 8);
      File('${dir.path}/${account.uid}/${s1.id}-0.wav').deleteSync(); // the oldest: half gone
      await r.send();
      expect(server.got.map((g) => g.$1), ['${s2.id}-0']);
      expect(r.waiting, 0);
      expect(Directory('${dir.path}/${account.uid}').listSync(), isEmpty, reason: 'the damaged one gone too');
    });

    test('where it was recited goes with it: a lesson, a challenge (its game and level), finding an ayah', () async {
      await r.setSharing(true);
      final s = Session.of(DateTime.utc(2026, 11, 7, 9), 'follow', 'warsh', 8, [1, 2, 3]);
      await r.keep(DateTime.utc(2026, 11, 7, 9), s, audioOf(8), [phrase(1, 5, 10, 14)], Tracking.device,
          const RecitedAt('challenge', {'game': 'hidden', 'level': 'hard'}));
      await recite([phrase(1, 5, 15, 18)], 8); // the Quran page (as said nothing)
      await r.send();
      final metas = [for (final g in server.got) g.$2];
      expect(metas[0]['screen'], 'challenge');
      expect(metas[0]['context'], {'game': 'hidden', 'level': 'hard'});
      expect(metas[1]['screen'], 'quran');
      expect(metas[1].containsKey('context'), isFalse);
    });

    test('a "no thanks" is asked again a day later, then three days after, then never; "don\'t ask me again" stops it',
        () async {
      final uid = account.uid!;
      int ago(Duration d) => DateTime.now().subtract(d).millisecondsSinceEpoch;
      r.accountRead(uid);
      expect((r.asks, r.reminding), (true, false)); // never asked
      await r.notNow();
      expect((r.on, r.asks, r.reminding, r.lastReminder), (false, false, true, false)); // not again at once
      settings.setShareNoOf(uid, 1, ago(const Duration(hours: 25)));
      expect(r.asks, isTrue); // the first reminder
      await r.notNow();
      expect((r.asks, r.lastReminder), (false, true));
      settings.setShareNoOf(uid, 2, ago(const Duration(days: 2)));
      expect(r.asks, isFalse); // not yet: three days
      settings.setShareNoOf(uid, 2, ago(const Duration(days: 3, hours: 1)));
      expect(r.asks, isTrue); // the last one
      await r.notNow();
      settings.setShareNoOf(uid, 3, ago(const Duration(days: 60)));
      expect(r.asks, isFalse); // never again
      // "don't ask me again" at the first reminder (as off in the settings): never asked
      settings.setShareNoOf(uid, 1, ago(const Duration(days: 2)));
      expect(r.asks, isTrue);
      await r.setSharing(false);
      expect(r.asks, isFalse);
    });

    test('a "not now" may be asked again, sharing turned off by the reader never', () async {
      await r.setSharing(false, notNow: true);
      expect((r.sharing, settings.shareOffOf(account.uid!)), (false, false));
      await r.setSharing(true);
      await r.setSharing(false); // the switch in the account page
      expect((r.sharing, settings.shareOffOf(account.uid!)), (false, true));
      await r.setSharing(true);
      expect(settings.shareOffOf(account.uid!), isFalse);
    });

    test('sent on any network, oldest first, each once; what it is goes with it', () async {
      await r.setSharing(true);
      r.setDetail('sex', 'F');
      r.setDetail('age', '26_35');
      server.down = true; // no internet now: they wait
      final s1 = await recite([phrase(2, 6, 10, 14), phrase(7.5, 11, 15, 18), Piece(t0: 0.5, t1: 1.5, heard: 'x')], 14);
      await Future<void>.delayed(const Duration(milliseconds: 5));
      final s2 = await recite([phrase(1, 4, 19, 21), phrase(70, 74, 22, 25)], 80); // a rest of 66 s: two parts
      expect(r.waiting, 3);
      await r.send();
      expect(server.got, isEmpty);
      server.down = false;
      await r.send();
      expect(server.got.map((g) => g.$1), ['${s1.id}-0', '${s2.id}-0', '${s2.id}-1']);
      expect(r.waiting, 0);
      expect(r.sharedAny, isTrue);
      final (_, meta, bytes, whose) = server.got.first;
      expect(whose, 'reader');
      expect(meta['device'], settings.deviceId);
      expect(meta['riwayah'], 'warsh');
      expect(meta['mode'], 'follow');
      expect(meta['tracking'], 'device');
      expect(meta['app'], appVersion);
      expect(meta['reader'], {'sex': 'F', 'age': '26_35'}); // only what they chose
      expect([for (final p in meta['pieces'] as List) (p['t0'], p['w0'], p['w1'])], [(1.0, 10, 14), (6.5, 15, 18)]); // from the part's start
      expect(bytes, 44 + (12.5 - 1) * sr * 2); // 1 s before the first phrase to 1.5 s after the last
      expect(server.got[2].$2['pieces'][0]['t0'], 1.0);
      await r.send();
      expect(server.got.length, 3); // each once
    });

    test('the country: none until they choose one (never Algeria for them), and not said again', () async {
      expect(r.details.containsKey('country'), isFalse);
      r.setDetail('country', 'MA');
      expect(r.details['country'], 'MA');
      r.setDetail('country', null);
      expect(r.details.containsKey('country'), isFalse);
    });

    test('the server away for two weeks (gone, perhaps): only the newest wait; back, the cap as before', () async {
      const cap = 3 * 1024 * 1024, away = 300 * 1024;
      r = Recordings(settings: settings, account: account, server: server, dir: dir, maxBytes: cap, awayMax: away);
      await r.setSharing(true);
      final folder = Directory('${dir.path}/${account.uid}');
      int onDisk() =>
          folder.listSync().whereType<File>().where((f) => f.path.endsWith('.wav')).fold(0, (n, f) => n + f.lengthSync());
      server.down = true;
      for (var i = 0; i < 10; i++) {
        await recite([phrase(1, 5, 10, 14)], 6);
      }
      await r.send();
      expect(settings.shareFailingSince, isNotNull);
      expect(r.serverAway, isFalse); // not yet two weeks
      expect(onDisk(), greaterThan(away));
      settings.shareFailingSince = DateTime.now().subtract(const Duration(days: 15)).millisecondsSinceEpoch;
      await r.send();
      expect(r.serverAway, isTrue);
      expect(onDisk(), inInclusiveRange(1, away)); // the newest wait still: one may go when it is back
      await recite([phrase(1, 5, 10, 14)], 6);
      expect(onDisk(), lessThanOrEqualTo(away));
      server.down = false; // back
      await r.send();
      expect((r.serverAway, settings.shareFailingSince, r.waiting), (false, null, 0));
      expect(server.got, isNotEmpty);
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
      server.down = true;
      await recite([phrase(1, 4, 1, 3)], 6);
      expect(r.waiting, 1);
      await r.setSharing(false); // not sent: deleted
      expect(r.waiting, 0);

      await r.setSharing(true);
      server.down = false;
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

  group('guests', () {
    late Directory dir;
    late Settings settings;
    late Account account;
    late FakeServer server;
    late Recordings r;

    setUp(() async {
      dir = Directory.systemTemp.createTempSync('talqin_recordings');
      SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
      settings = await Settings.load();
      account = Account.off(); // not signed in
      server = FakeServer();
      r = Recordings(settings: settings, account: account, server: server, dir: dir);
    });
    tearDown(() => dir.deleteSync(recursive: true));

    Future<void> recite() async {
      final s = Session.of(DateTime.utc(2026, 11, 7, 9), 'follow', 'warsh', 6, [1, 2, 3]);
      await r.keep(DateTime.utc(2026, 11, 7, 9), s, audioOf(6), [phrase(1, 4, 1, 3)], Tracking.device);
      await Future<void>.delayed(const Duration(milliseconds: 5)); // the next one has another id
    }

    void signIn() => account.debugProfile = ('Reader', 'reader@example.com');

    test('a guest shares with this install\'s id; their yes stays a yes when they sign in', () async {
      expect(r.sharing, isNull); // asked first
      await recite();
      expect(r.waiting, 0);
      await r.setSharing(true);
      r.setDetail('sex', 'M');
      await recite();
      await r.send();
      final (_, meta, _, whose) = server.got.single;
      expect(whose, 'guest ${settings.deviceId}');
      expect(meta['device'], settings.deviceId);
      expect(meta['reader'], {'sex': 'M'});
      expect(r.sharedAny, isTrue);

      signIn();
      expect(r.sharing, isTrue); // not asked again
      expect(r.details, {'sex': 'M'});
      await recite();
      await r.send();
      expect(server.got.map((g) => g.$4), ['guest ${settings.deviceId}', 'reader']);
    });

    test('a guest\'s "not now" is asked again when they sign in', () async {
      await r.setSharing(false);
      await recite();
      expect(r.waiting, 0);
      signIn();
      expect(r.sharing, isNull);
      account.debugProfile = null;
      expect(r.sharing, isFalse); // the guest's own choice, as it was
    });

    test('a reader turning sharing off: what the guest left waiting goes too', () async {
      await r.setSharing(true);
      server.down = true;
      await recite();
      signIn();
      await r.setSharing(true);
      await recite();
      expect(r.waiting, 2); // the guest's and theirs
      await r.setSharing(false);
      expect(r.waiting, 0);
      server.down = false;
      await r.send();
      expect(server.got, isEmpty);
    });

    test('deleting: a guest deletes what this install shared; a reader, theirs and this install\'s', () async {
      await r.setSharing(true);
      await recite();
      await r.send();
      expect(await r.deleteShared(), 1);
      expect((server.deletedGuest, server.deleted, server.got.length, r.sharedAny), (1, 0, 0, false));

      await recite();
      await r.send();
      signIn();
      await recite();
      await r.send();
      expect(server.got, hasLength(2));
      expect(r.sharedAny, isTrue);
      expect(await r.deleteShared(), 2);
      expect((server.deletedGuest, server.deleted, server.got.length, r.sharedAny), (2, 1, 0, false));
    });

    test('deleting the account with what it shared: this install\'s go too, and the guest shares no more', () async {
      await r.setSharing(true);
      await recite();
      await r.send();
      signIn();
      r.keepOnDelete = false;
      expect(await r.deleteGuestOnServer(), isTrue);
      expect(server.got, isEmpty);
      await r.forget('debug');
      account.debugProfile = null;
      expect(r.sharing, isFalse);
    });

    test('an account deleted, its recordings kept: a guest never asked is not asked right after', () async {
      signIn();
      await r.setSharing(true);
      await r.forget('debug');
      account.debugProfile = null;
      expect(r.sharing, isFalse);
    });

    test('published only as they agree: the choice when each recording is sent goes with it', () async {
      await r.setSharing(true);
      server.down = true;
      await recite(); // kept before they agreed
      expect(r.publishing, isFalse);
      await r.setPublishing(true);
      server.down = false;
      await r.send();
      expect(server.got.single.$2['publish'], isTrue);
      expect(server.published, isEmpty); // nothing there before: the recording said it
    });

    test('a change of mind reaches the server for all they shared, now or at the next send', () async {
      await r.setSharing(true);
      await recite();
      await r.send();
      await r.setPublishing(true);
      expect(server.published, [('guest ${settings.deviceId}', true)]);
      server.down = true;
      await r.setPublishing(false);
      expect(server.published, hasLength(1)); // the server away: told later
      server.down = false;
      await r.send();
      expect(server.published.last, ('guest ${settings.deviceId}', false));
      await r.send();
      expect(server.published, hasLength(2)); // told once
    });

    test('a guest who agreed to publish still agrees once signed in; a reader\'s no is this install\'s no', () async {
      await r.setSharing(true);
      await r.setPublishing(true);
      await recite();
      await r.send();
      signIn();
      expect(r.publishing, isTrue);
      await recite();
      await r.send();
      expect(server.got.last.$2['publish'], isTrue);
      await r.setPublishing(false);
      // the reader's yes told once signed in (the server keeps it for what they send later), then their no
      expect(server.published,
          unorderedEquals([('reader', true), ('guest ${settings.deviceId}', false), ('reader', false)]));
      account.debugProfile = null;
      expect(r.publishing, isFalse);
    });
  });
}
