// Talqin's files (storage.dart): their hosts unscrambled right, the key sent to them alone (never to the API or anyone
// else), model.json's storage: addresses, and none of the hosts written in clear in what the app ships.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/mushafs.dart';
import 'package:talqin/data/reciters.dart';
import 'package:talqin/data/storage.dart';

void main() {
  // the hosts as they should come out (written here, in a test the app does not ship)
  const images = 'https://quran-images.talqin.app', audio = 'https://reciters.talqin.app';

  test('the hosts unscrambled; the pages, the model and the audio under them', () {
    expect((imagesOrigin, audioOrigin), (images, audio));
    expect(imageMushafs[maarifah]!.page(3), '$images/maarifah/v1/page003.webp');
    expect(imageMushafs[MushafKind.shathili]!.page(606), '$images/al-shazly/v1/page606.webp');
    expect(audioBase, audio, reason: 'no TALQIN_AUDIO in the tests');
    expect(storageAddress('storage:model/v1.1/tokens.txt'), '$images/model/v1.1/tokens.txt');
    expect(storageAddress('/v1/files/stream/x/tokens.txt'), '/v1/files/stream/x/tokens.txt', reason: "the server's copy");
  });

  test('the key goes to the two file hosts alone', () {
    final key = storageHeaders(Uri.parse('$images/maarifah/v1/page001.webp'));
    expect(key.keys, ['X-Talqin-Key']);
    expect(key.values.single, hasLength(40));
    expect(storageHeaders(Uri.parse('$audio/warsh/x/001001.mp3')), key);
    for (final other in ['https://core.talqin.app/v1/riwayat/warsh', 'https://talqin.app/terms', 'http://localhost:8080/x']) {
      expect(storageHeaders(Uri.parse(other)), isEmpty, reason: other);
    }
  });

  test("model.json: the model under Talqin's files; the bundled info: the server's copy", () {
    final model = ModelSource.fromJson(
        jsonDecode(File('assets/riwayat/warsh/model.json').readAsStringSync()) as Map<String, dynamic>);
    expect(model.model, startsWith('$images/model/'));
    expect(model.tokens, startsWith('$images/model/'));
    final info = jsonDecode(File('assets/riwayat/warsh/info.json').readAsStringSync()) as Map<String, dynamic>;
    expect((info['stream'] as Map)['model'], startsWith('/v1/files/stream/'));
  });

  test('no file host written in clear in what the app ships (its code, its files, the web ear)', () {
    final shipped = [
      ...Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart')),
      ...Directory('assets').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.json')),
      File('web/ear/worker.js'),
      File('web/index.html'),
    ];
    for (final f in shipped) {
      final text = f.readAsStringSync();
      for (final host in ['quran-images.talqin.app', 'reciters.talqin.app']) {
        expect(text.contains(host), isFalse, reason: '${f.path} names $host');
      }
    }
  });
}
