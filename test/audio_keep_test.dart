// The reciters' ayahs kept on the phone (reciters.dart's AyahAudio): past keepBytes, the ones heard longest ago go,
// down to 80% of it; one heard again lately stays. A reader listening all through the Quran never keeps all of it.
// The settings show how much is kept and let it all go.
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
}
