// Talqin's files (storage.dart): their hosts and key given to a build scrambled and read right, the key sent to them alone
// (never to the API or anyone else), a build without them taking the model from the API, and none of it written in what
// the repository ships.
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

  test('storage.json is never in git', () {
    expect(File('.gitignore').readAsLinesSync(), contains('storage.json'));
  });
}
