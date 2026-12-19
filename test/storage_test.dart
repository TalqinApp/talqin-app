// Talqin's files (storage.dart): their hosts and key given to a build scrambled and read right, the key sent to them alone
// (never to the API or anyone else), a build without them taking the model from the API, and none of it written in what
// the repository ships. When Talqin's own host does not answer, or answers with something that is not the file, the
// copy on Hugging Face, and its own host rests a while.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/storage.dart';

void main() {
  test('the scrambled settings read (as tool/hide_storage.py writes them); none: an empty map', () {
    const of = {'images': 'https://images.example', 'audio': 'https://audio.example', 'header': 'X-Key', 'key': 'abc'};
    final mask = [for (var i = 0; i < 61; i++) (i * 37 + 11) % 256];
    final data = utf8.encode(jsonEncode(of));
    final packed = base64.encode([...mask, for (var i = 0; i < data.length; i++) data[i] ^ mask[i % 61]]);
    expect(revealStorage(packed), of);
    expect(revealStorage(''), isEmpty);
  });

  test('the key goes to the two file hosts alone', () {
    for (final other in ['https://core.talqin.app/v1/riwayat/warsh', 'https://talqin.app/terms', 'http://localhost:8080/x', '/x']) {
      expect(storageHeaders(Uri.parse(other)), isEmpty, reason: other);
    }
    if (storageOn) {
      expect(storageHeaders(Uri.parse('$imagesOrigin/x')), hasLength(1));
      expect(storageHeaders(Uri.parse('$audioOrigin/x')), hasLength(1));
    }
  });

  test("model.json: the model on Hugging Face at a fixed version, asked for with no key; the API's copy after it", () {
    final j = jsonDecode(File('assets/riwayat/warsh/model.json').readAsStringSync()) as Map<String, dynamic>;
    final model = ModelSource.fromJson(j);
    for (final address in [model.model, model.tokens]) {
      expect(address, matches(r'^https://huggingface\.co/TalqinApp/[\w-]+/resolve/v[\d.]+/'));
      expect(storageHeaders(Uri.parse(address)), isEmpty);
    }
    // the same files on Talqin's own: after it, when the build knows them
    final ours = model.on('https://images.example')!;
    expect(ours.model, 'https://images.example/model/v1.1-opt/model.int8.onnx');
    expect((ours.version, ours.size, ours.sha256), (model.version, model.size, model.sha256));
    expect(model.on(''), isNull);
    final info = jsonDecode(File('assets/riwayat/warsh/info.json').readAsStringSync()) as Map<String, dynamic>;
    expect((info['stream'] as Map)['model'], startsWith('/v1/files/stream/'));
  });

  test('its own host first; failing (or not the file), the mirror, and its own host rests', () async {
    final files = FileHost('https://own.example', 'https://mirror.example');
    expect(files.bases, ['https://own.example', 'https://mirror.example']);
    final asked = <String>[];
    Future<List<int>> get(Uri u) async {
      asked.add(u.host);
      final bytes = u.host == 'own.example' ? utf8.encode('<html>parked</html>') : [0x49, 0x44, 0x33, 1, 2];
      if (!isMp3(bytes)) throw StateError('not the file');
      return bytes;
    }

    expect(await files.fetch('warsh/r/001001.mp3', get), [0x49, 0x44, 0x33, 1, 2]);
    expect(asked, ['own.example', 'mirror.example']);
    expect(files.base, 'https://mirror.example'); // its own host rests
    expect(files.at('a/b.webp'), 'https://mirror.example/a/b.webp');
    // stopped by the reader: no other is tried
    await expectLater(files.fetch('x', (u) async => throw StateError('stopped'), stop: (e) => true), throwsStateError);
    // both away: the last one's error
    await expectLater(FileHost('https://a.example', 'https://b.example').fetch('x', (u) async => throw StateError(u.host)),
        throwsA(predicate((e) => '$e'.contains('b.example'))));
    // a build without Talqin's storage: the mirror alone
    expect(FileHost('', 'https://mirror.example').bases, ['https://mirror.example']);
    expect(isWebp([...'RIFF'.codeUnits, 0, 0, 0, 0, ...'WEBP'.codeUnits, 0]), isTrue);
    expect(isWebp(utf8.encode('<!DOCTYPE html><html>')), isFalse);
  });

  test('storage.json is never in git', () {
    expect(File('.gitignore').readAsLinesSync(), contains('storage.json'));
  });
}
