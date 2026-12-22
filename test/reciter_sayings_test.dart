// Every word a reciter said (reciters.dart's sayings, the newer reciters' files): downloaded only for the reciters that
// have it, read as (ayah, word, start), and put on the Quran's words by the player (listen.dart's saidOf): a word said
// again is there each time (the marker goes back with the reciter), a word of the ayah before keeps that ayah's place,
// and anything not in the surah's text is left out.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/reciters.dart';
import 'package:talqin/recite/listen.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

void main() {
  final index = QuranIndex(QuranData.fromJson(
      jsonDecode(File('assets/riwayat/warsh/quran.json').readAsStringSync()) as Map<String, dynamic>));

  test('the newer reciters have every word said; the first four do not', () {
    expect([for (final r in reciters) if (r.sayings) r.id], ['laayoun_elkouchi', 'omar_qazabri', 'mustapha_gharbi']);
    expect(reciters.map((r) => r.id).toSet().length, reciters.length);
  });

  test('a repeat, a word of the ayah before, a word past the ayah\'s end', () {
    final f13 = index.firstWord(2, 13)!, f12 = index.firstWord(2, 12)!;
    final last12 = index.firstWord(2, 13)! - 1 - f12 + 1; // the last word of 2:12, from 1
    final said = ReciterPlayer.saidOf(index, 2, [
      (12, last12, 0.1), // the end of the ayah before, said again first
      (13, 1, 0.5),
      (13, 2, 1.0),
      (13, 1, 1.6), // back to the first word
      (13, 2, 2.0),
      (13, 99, 2.5), // no such word: left out
      (7, 1, 3.0), // another ayah of the surah: its own place
      (999, 1, 3.5), // no such ayah: left out
    ])!;
    expect(said.map((x) => x.$1).toList(), [f13 - 1, f13, f13 + 1, f13, f13 + 1, index.firstWord(2, 7)!]);
    expect(said.map((x) => x.$2).toList(), [0.1, 0.5, 1.0, 1.6, 2.0, 3.0]);
    expect(ReciterPlayer.saidOf(index, 2, null), isNull);
  });

  test('the basmala\'s words (ayah 0)', () {
    final said = ReciterPlayer.saidOf(index, 112, [(0, 1, 0.0), (0, 4, 1.5), (1, 1, 2.0)])!;
    expect(said.map((x) => x.$1).toList(), [index.firstWord(112, 0)!, index.firstWord(112, 0)! + 3, index.firstWord(112, 1)!]);
  });

  group('downloaded', () {
    late Directory dir;
    late HttpServer server;
    final asked = <String>[];
    setUp(() async {
      dir = Directory.systemTemp.createTempSync('talqin_sayings');
      asked.clear();
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((req) async {
        asked.add(req.uri.path);
        if (req.uri.path.contains('/sayings/')) {
          req.response.write('{"1": [[1, 1, 0.15, 0.46], [1, 2, 0.46, 0.9], [1, 1, 1.2, 1.5]]}');
        } else {
          req.response.statusCode = 404;
        }
        await req.response.close();
      });
    });
    tearDown(() async {
      await server.close(force: true);
      dir.deleteSync(recursive: true);
    });

    test('read once and kept; never asked for a reciter without them', () async {
      final audio = AyahAudio(dir: dir, base: 'http://127.0.0.1:${server.port}');
      expect(await audio.sayings('warsh', 'mahmoud_khalil_hussary', 112), isNull);
      expect(asked, isEmpty);
      final got = await audio.sayings('warsh', 'laayoun_elkouchi', 112);
      expect(got, {
        1: [(1, 1, 0.15), (1, 2, 0.46), (1, 1, 1.2)],
      });
      expect(asked, ['/warsh/laayoun_elkouchi/sayings/112.json']);
      expect(File('${dir.path}/warsh/laayoun_elkouchi/sayings/112.json').existsSync(), isTrue);
      // a new start reads it from the phone
      expect(await AyahAudio(dir: dir, base: 'http://127.0.0.1:${server.port}').sayings('warsh', 'laayoun_elkouchi', 112),
          got);
      expect(asked.length, 1);
    });
  });
}
