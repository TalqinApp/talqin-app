// The page images' downloads (mushafs.dart's MushafImages), from a server of the test's own: a page is downloaded once
// and kept; one that goes quiet is given up (and tried once more), never waited for forever; the whole Mushaf's
// download stops at once when asked, the page going on cut.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/data/mushafs.dart';

void main() {
  late HttpServer server;
  late Directory dir;
  final asked = <String>[];
  var stall = false;

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('talqin_pages');
    asked.clear();
    stall = false;
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((req) async {
      asked.add(req.uri.path);
      req.response.headers.contentType = ContentType('image', 'webp');
      if (stall) {
        req.response.contentLength = 5000;
        req.response.add(List.filled(100, 1)); // a little, then nothing more
        await req.response.flush();
        return; // never closed
      }
      req.response.add(List.filled(5000, 7));
      await req.response.close();
    });
  });
  tearDown(() async {
    await server.close(force: true);
    dir.deleteSync(recursive: true);
  });

  MushafImages images({Duration idle = const Duration(seconds: 20)}) =>
      MushafImages(dir: dir, base: 'http://127.0.0.1:${server.port}/v1', idle: idle);

  test('a page is downloaded once, then kept', () async {
    final m = images();
    final f = await m.page(12);
    expect(f.path.endsWith('page012.webp'), isTrue);
    expect(await f.length(), 5000);
    expect(m.kept(12)?.path, f.path);
    await m.page(12);
    expect(asked, ['/v1/page012.webp']);
  });

  test('a download that goes quiet is given up, after one more try', () async {
    stall = true;
    final m = images(idle: const Duration(milliseconds: 300));
    await expectLater(m.page(3), throwsA(isA<TimeoutException>()));
    expect(asked, ['/v1/page003.webp', '/v1/page003.webp']);
    expect(m.kept(3), isNull);
    expect(dir.listSync(recursive: true).whereType<File>(), isEmpty); // no part left
  });

  test('the whole Mushaf: stopped at once, the pages going on cut', () async {
    stall = true;
    final m = images();
    final all = m.downloadAll(604);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(m.downloading.value, 0);
    final watch = Stopwatch()..start();
    m.stopAll();
    expect(await all, isFalse);
    expect(watch.elapsed, lessThan(const Duration(seconds: 2)));
    expect(m.downloading.value, isNull);
  });
}
