// The bugs a review found (2026-12-26), each kept from coming back: a sync's answer after sign-out, publishing
// turned off on a new install, Stop as the microphone opens, an older recitation's timer, a voice search and the
// reading place, the words left out of a jump held back. In-memory fakes and a temporary folder only.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/data/account.dart';
import 'package:talqin/data/activity.dart';
import 'package:talqin/data/api.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/recordings.dart';
import 'package:talqin/data/settings.dart';
import 'package:talqin/recite/audio.dart';
import 'package:talqin/recite/ear.dart';
import 'package:talqin/recite/recitation.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

import 'recordings_test.dart' as uploads;
import 'sync_test.dart' as sync;

class _DelayedMic extends Mic {
  final opening = Completer<void>();
  final release = Completer<void>();

  @override
  Future<void> start(void Function(Float32List pcm) onBlock) async {
    if (!opening.isCompleted) opening.complete();
    await release.future;
  }

  @override
  Future<void> stop() async {}
}

class _Recitation extends Recitation {
  final _DelayedMic _input = _DelayedMic();

  @override
  _DelayedMic get mic => _input;

  _Recitation(super.settings, super.library, super.ear);
}

/// A microphone each opening of which waits to be let through ([opens]); how many are open.
class _SlowMic extends Mic {
  final opens = <Completer<void>>[];
  int open = 0;

  @override
  Future<void> start(void Function(Float32List pcm) onBlock) async {
    final c = Completer<void>();
    opens.add(c);
    await c.future;
    open++;
  }

  @override
  Future<void> stop() async {
    if (open > 0) open--;
  }
}

class _SlowRecitation extends Recitation {
  final _SlowMic _input = _SlowMic();

  @override
  _SlowMic get mic => _input;

  _SlowRecitation(super.settings, super.library, super.ear);
}

/// The recordings' server, each publishing change answered only when let through ([answers]).
class _SlowPublish extends uploads.FakeServer {
  final answers = <Completer<void>>[];

  @override
  Future<void> setPublish(String? token, String device, bool publish) async {
    final c = Completer<void>();
    answers.add(c);
    await c.future;
    await super.setPublish(token, device, publish);
  }
}

/// The recordings' server that takes the first publishing change but whose answer is lost.
class _LostAnswer extends uploads.FakeServer {
  bool lost = true;

  @override
  Future<void> setPublish(String? token, String device, bool publish) async {
    await super.setPublish(token, device, publish);
    if (lost) {
      lost = false;
      throw const SocketException('timed out');
    }
  }
}

class _SlowServer extends sync.FakeServer {
  final waiting = Completer<void>();
  final release = Completer<void>();

  @override
  Future<(List<Map<String, dynamic>>, int, bool)> sessions(
    String token,
    int after,
  ) async {
    if (!waiting.isCompleted) waiting.complete();
    await release.future;
    return super.sessions(token, after);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Settings settings;
  late Directory dir;

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('talqin_review');
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    settings = await Settings.load()
      ..haptics = false
      ..sounds = false;
  });
  tearDown(() => dir.deleteSync(recursive: true));

  _Recitation recitation() {
    final r = _Recitation(
      settings,
      Library(Api('http://localhost:9'), 'warsh', dir: dir),
      Ear()..debugSet(const EarStatus(EarKind.ready, speed: 3)),
    );
    addTearDown(r.dispose);
    return r;
  }

  test(
    'A response received after sign-out cannot add a session to guest history',
    () async {
      final server = _SlowServer();
      final phone = sync.Phone(dir, settings, server);
      addTearDown(phone.sync.dispose);
      final session = Session.of(
        DateTime(2026, 1, 1, 10),
        'follow',
        'warsh',
        60,
        [150, 151],
      );
      server.kept.add(session.toJson());
      await phone.signIn();
      final running = phone.sync.now();
      await server.waiting.future;
      phone.account.debugProfile = null;
      await phone.activity.ready;
      expect(phone.activity.sessions, isEmpty);
      server.release.complete();
      await running;
      expect(
        phone.activity.sessions.map((e) => e.id),
        isNot(contains(session.id)),
      );
    },
  );

  test(
    'A new install can withdraw publication permission for earlier uploads',
    () async {
      final server = uploads.FakeServer();
      final account = Account.off()
        ..debugProfile = ('Reader', 'test@example.invalid');
      final recordings = Recordings(
        settings: settings,
        account: account,
        dir: dir,
        server: server,
        online: () async => true,
      );
      addTearDown(recordings.dispose);
      await recordings.applyDoc({
        'share': true,
        'asked': true,
        'publish': true,
        'updated': 1,
      });
      await recordings.setPublishing(false);
      await recordings.send();
      expect(recordings.publishing, isFalse);
      expect(server.published, contains(('reader', false)));
    },
  );

  test('A choice not read yet is never told as a no', () async {
    final server = uploads.FakeServer();
    final account = Account.off()..debugProfile = ('Reader', 'test@example.invalid');
    final recordings = Recordings(
      settings: settings,
      account: account,
      dir: dir,
      server: server,
      online: () async => true,
    );
    addTearDown(recordings.dispose);
    await recordings.send(); // a new install, before the account's choices came
    expect(server.published, isEmpty);
    await recordings.applyDoc({'share': true, 'asked': true, 'publish': true, 'updated': 1});
    await recordings.send();
    expect(server.published, isNot(contains(('reader', false))));
  });

  test('A choice changed while the last one is on its way is told right after it', () async {
    final server = _SlowPublish();
    final account = Account.off()..debugProfile = ('Reader', 'test@example.invalid');
    final recordings = Recordings(
      settings: settings,
      account: account,
      dir: dir,
      server: server,
      online: () async => true,
    );
    addTearDown(recordings.dispose);
    final on = recordings.setPublishing(true);
    await Future<void>.delayed(Duration.zero);
    expect(server.answers.length, 1); // on, waiting for the server
    final off = recordings.setPublishing(false);
    expect(recordings.publishing, isFalse);
    server.answers[0].complete();
    for (var i = 0; i < 20 && server.answers.length < 2; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    expect(server.answers.length, 2); // off, as soon as the on was answered
    server.answers[1].complete();
    await Future.wait([on, off]);
    expect(server.published, [('reader', true), ('reader', false)]);
  });

  test('A change whose answer was lost: going back to the earlier choice is told too', () async {
    final server = _LostAnswer()..lost = false;
    final account = Account.off()..debugProfile = ('Reader', 'test@example.invalid');
    final recordings = Recordings(
      settings: settings,
      account: account,
      dir: dir,
      server: server,
      online: () async => true,
    );
    addTearDown(recordings.dispose);
    await recordings.setPublishing(false); // told
    server.lost = true;
    await recordings.setPublishing(true); // taken there, its answer lost
    await recordings.setPublishing(false); // back: told again
    expect(server.published, [('reader', false), ('reader', true), ('reader', false)]);
  });

  test('Stop cancels a pending microphone start', () async {
    final r = recitation();
    final starting = r.start(null, Mode.find);
    await r.mic.opening.future;
    final stopping = r.stop();
    r.mic.release.complete();
    await Future.wait([starting, stopping]);
    expect(r.status, Status.idle);
  });

  test('A start stopped as its microphone opens leaves the next recitation alone', () async {
    final r = _SlowRecitation(
      settings,
      Library(Api('http://localhost:9'), 'warsh', dir: dir),
      Ear()..debugSet(const EarStatus(EarKind.ready, speed: 3)),
    );
    addTearDown(r.dispose);
    Future<void> until(bool Function() ok) async {
      for (var i = 0; i < 100 && !ok(); i++) {
        await Future<void>.delayed(Duration.zero);
      }
      expect(ok(), isTrue);
    }

    final first = r.start(null, Mode.follow);
    await until(() => r.mic.opens.length == 1);
    expect(r.status, Status.connecting);
    await r.stop(); // tapped as it opens
    expect(r.status, Status.idle);
    final second = r.start(null, Mode.follow);
    await Future<void>.delayed(Duration.zero);
    expect(r.mic.opens.length, 1); // waits for the first one's microphone
    r.mic.opens[0].complete(); // the first opens late: closed again
    await first;
    await until(() => r.mic.opens.length == 2);
    expect((r.status, r.mic.open), (Status.connecting, 0));
    r.mic.opens[1].complete();
    await second;
    expect((r.status, r.mic.open), (Status.mic, 1));
    await r.stop();
  });

  testWidgets('An old timeout cannot finish a later recitation', (
    tester,
  ) async {
    final r = recitation();
    r.mic.release.complete();
    await r.start(null, Mode.follow);
    await r.stop();
    r.debugTake(const Done(), fromServer: false);
    await tester.pump(const Duration(seconds: 10));
    await r.start(null, Mode.follow);
    await r.stop();
    expect(r.status, Status.finishing);
    await tester.pump(const Duration(seconds: 2));
    final observed = r.status;
    r.debugTake(const Done(), fromServer: false);
    await tester.pump(const Duration(seconds: 12));
    expect(observed, Status.finishing);
  });

  test('Finishing a voice search preserves the reading position until a result is opened', () {
    final r = recitation();
    final index = QuranIndex(
      QuranData.fromJson(
        jsonDecode(File('assets/riwayat/warsh/quran.json').readAsStringSync())
            as Map<String, dynamic>,
      ),
    );
    r.library.index = index;
    final saved = index.ayahStart(150);
    settings.setLastWord(saved);
    r.mode = Mode.find;
    r.debugState(Status.mic, Tracking.device);
    r.debugTake(
      const Interim(word: 3000, hasSaid: true, said: (2998, 3000), found: true),
      fromServer: false,
    );
    r.debugTake(const Done(), fromServer: false);
    expect(settings.lastWord, saved);
  });

  test('Confirming a jump preserves skipped words from the first update', () {
    final r = recitation();
    r.mode = Mode.follow;
    r.debugTake(
      const Interim(word: 100, hasSaid: true, said: (98, 100)),
      fromServer: false,
    );
    r.debugTake(
      const Interim(word: 110, hasSaid: true, said: (106, 110), skipped: [108]),
      fromServer: false,
    );
    r.debugTake(
      const Interim(word: 111, hasSaid: true, said: (110, 111)),
      fromServer: false,
    );
    expect(r.said, containsAll([106, 107, 109, 110, 111]));
    expect(r.said, isNot(contains(108)));
  });
}
