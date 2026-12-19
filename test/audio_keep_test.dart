// The reciters' ayahs kept on the phone (reciters.dart's AyahAudio): past keepBytes, the ones heard longest ago go,
// down to 80% of it; one heard again lately stays. A reader listening all through the Quran never keeps all of it.
// The settings show how much is kept and let it all go. Surahs the reader downloads (from a server of the test's own)
// are kept for good, apart from that limit; a reciter's audio goes on its own.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/data/reciters.dart';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('talqin_audio'));
  tearDown(() => dir.deleteSync(recursive: true));

  File ayah(String name, int minutesAgo) {
    final f = File('${dir.path}/warsh/mahmoud_khalil_hussary/$name.mp3')
      ..createSync(recursive: true)
      ..writeAsBytesSync(List.filled(400, 1));
    f.setLastModifiedSync(DateTime.now().subtract(Duration(minutes: minutesAgo)));
    return f;
  }

  test('past the limit, the ones heard longest ago go; the words files stay', () async {
    final audio = AyahAudio(dir: dir, keepBytes: 1000);
    final words = File('${dir.path}/warsh/mahmoud_khalil_hussary/words/002.json')
      ..createSync(recursive: true)
      ..writeAsStringSync('{}');
    final old = ayah('002001', 50), older = ayah('002002', 60), mid = ayah('002003', 30), recent = ayah('002004', 10);
    final now = ayah('002005', 0); // just downloaded: 2000 bytes in all
    await audio.debugAdded(now);
    expect([for (final f in [older, old, mid, recent, now]) f.existsSync()], [false, false, false, true, true]);
    expect(words.existsSync(), isTrue);
  });

  test('an old ayah heard again stays (the trim keeps the ones heard last)', () async {
    final audio = AyahAudio(dir: dir, keepBytes: 1000);
    final again = ayah('003001', 90), other = ayah('003002', 40);
    await audio.file('warsh', 'mahmoud_khalil_hussary', 3, 1); // played again: on the phone, not downloaded
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final third = ayah('003003', 20);
    await audio.debugAdded(ayah('003004', 0));
    expect([again.existsSync(), other.existsSync(), third.existsSync()], [true, false, false]);
  });

  test('the settings: how much is kept, and all of it let go (the words files stay)', () async {
    final audio = AyahAudio(dir: dir, keepBytes: 10000);
    final words = File('${dir.path}/warsh/mahmoud_khalil_hussary/words/001.json')
      ..createSync(recursive: true)
      ..writeAsStringSync('{}');
    final a = ayah('001001', 10), b = ayah('001002', 0);
    expect(await audio.size(), 800);
    await audio.clear();
    expect([a.existsSync(), b.existsSync(), words.existsSync()], [false, false, true]);
    expect(await audio.size(), 0);
  });

  test('under the limit, nothing goes', () async {
    final audio = AyahAudio(dir: dir, keepBytes: 10000);
    final a = ayah('001001', 100), b = ayah('001002', 0);
    await audio.debugAdded(b);
    expect([a.existsSync(), b.existsSync()], [true, true]);
  });

  group('downloaded surahs', () {
    late HttpServer server;
    final asked = <String>[];
    var failing = false;
    var tooMany = 0; // asks answered "too many requests" first
    setUp(() async {
      asked.clear();
      failing = false;
      tooMany = 0;
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((req) async {
        final path = req.uri.path;
        asked.add(path);
        if (path.endsWith('index.json')) {
          req.response.write(jsonEncode({
            'seconds': {'1:0': 1.0, '1:1': 2.0, '1:2': 2.0, '112:0': 1.0, '112:1': 1.5, '112:2': 1.5},
          }));
        } else if (tooMany > 0 && path.endsWith('.mp3')) {
          tooMany--;
          req.response.statusCode = 429;
        } else if (failing && path.endsWith('.mp3')) {
          req.response.statusCode = 503;
        } else if (path.endsWith('.mp3')) {
          req.response.add([0x49, 0x44, 0x33, ...List.filled(597, 1)]); // 'ID3': an MP3's first bytes (600 in all)
        } else if (path.contains('/words_v2/')) {
          req.response.write('{"1": [0.0, 0.5]}');
        } else {
          req.response.statusCode = 404;
        }
        await req.response.close();
      });
    });
    tearDown(() => server.close(force: true));

    AyahAudio audio({int keepBytes = 1000}) =>
        AyahAudio(dir: dir, base: 'http://127.0.0.1:${server.port}', keepBytes: keepBytes);

    test('every ayah and the word times; kept past the limit; a file there is not asked again', () async {
      final a = audio();
      ayah('001001', 5); // heard already
      final steps = <String>[];
      a.downloading.addListener(() {
        final d = a.downloading.value;
        if (d != null) steps.add('${d.sura} ${d.filesDone}/${d.files}');
      });
      expect(await a.download('warsh', 'mahmoud_khalil_hussary', [1, 112]), isTrue);
      expect(a.downloading.value, isNull);
      expect(steps.last, '112 6/6');
      expect(asked.where((p) => p.endsWith('001001.mp3')), isEmpty);
      expect(asked.where((p) => p.contains('/words_v2/')).length, 2);
      expect(await a.downloaded('warsh', 'mahmoud_khalil_hussary'), {1, 112});
      // heard ayahs of another surah, past the limit: they go, the downloaded ones never
      final heard = [for (var i = 1; i <= 4; i++) ayah('002${i.toString().padLeft(3, '0')}', 10 - i)];
      await a.debugAdded(heard.last);
      expect(File('${dir.path}/warsh/mahmoud_khalil_hussary/112002.mp3').existsSync(), isTrue);
      expect(heard.where((f) => !f.existsSync()), isNotEmpty);
      // known again by a new start (kept on the phone)
      expect(await audio().downloaded('warsh', 'mahmoud_khalil_hussary'), {1, 112});
    });

    test('"too many requests" (Hugging Face\'s limit): it waits, then goes on', () async {
      AyahAudio.tooMany = Duration.zero;
      tooMany = 5; // more than the three tries of an error
      expect(await audio().download('warsh', 'mahmoud_khalil_hussary', [112]), isTrue);
      expect(asked.where((p) => p.endsWith('.mp3')).length, 3 + 5);
    });

    test('no internet: stopped with an error, what came stays, the surah not marked', () async {
      failing = true;
      final a = audio(keepBytes: 1 << 20);
      await expectLater(a.download('warsh', 'abdulbasit_abdulsamad', [1]), throwsA(isA<AudioUnavailable>()));
      expect(a.downloading.value, isNull);
      expect(await a.downloaded('warsh', 'abdulbasit_abdulsamad'), isEmpty);
      failing = false;
      expect(await a.download('warsh', 'abdulbasit_abdulsamad', [1]), isTrue); // again: goes on
      expect(await a.downloaded('warsh', 'abdulbasit_abdulsamad'), {1});
    });

    test('one reciter deleted: its audio and its downloads, the others stay', () async {
      final a = audio(keepBytes: 1 << 20);
      await a.download('warsh', 'mahmoud_khalil_hussary', [112]);
      await a.download('warsh', 'abdulbasit_abdulsamad', [112]);
      expect(await a.size('warsh', 'mahmoud_khalil_hussary'), 1800);
      await a.clear('warsh', 'mahmoud_khalil_hussary');
      expect(await a.size('warsh', 'mahmoud_khalil_hussary'), 0);
      expect(await a.downloaded('warsh', 'mahmoud_khalil_hussary'), isEmpty);
      expect(await a.downloaded('warsh', 'abdulbasit_abdulsamad'), {112});
      expect(await a.size(), 1800);
    });
  });
}
