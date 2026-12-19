// The page images' downloads (mushafs.dart's MushafImages), from a server of the test's own: a page is downloaded once
// and kept; one that goes quiet is given up (and tried once more), never waited for forever; the whole Mushaf's
// download stops at once when asked, the page going on cut, and waits while the app is off the screen (going on once
// it is back) rather than failing; the quiet download (after the streaming model) gets every page missing, shows
// nothing, waits with no network and while reciting, and ends when the pages are let go.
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
      req.response.add([...'RIFF'.codeUnits, 0, 0, 0, 0, ...'WEBP'.codeUnits, ...List.filled(4988, 7)]); // a WebP's start (5000 in all)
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

  test('the whole Mushaf: cut while the app is off the screen, it waits, and goes on once the app is back', () async {
    stall = true; // the phone cuts a hidden app's network: its downloads go quiet
    final m = images(idle: const Duration(milliseconds: 200));
    m.appHidden();
    var ended = false;
    final all = m.downloadAll(4)..whenComplete(() => ended = true);
    await Future<void>.delayed(const Duration(seconds: 1)); // every page given up meanwhile, and waiting
    expect((ended, m.downloading.value), (false, 0));
    stall = false;
    m.appShown();
    expect(await all, isTrue);
    for (var p = 1; p <= 4; p++) {
      expect(m.kept(p), isNotNull, reason: 'page $p');
    }
  });

  test('the whole Mushaf: on the screen all along, a page that cannot be had ends it (no internet)', () async {
    stall = true;
    final m = images(idle: const Duration(milliseconds: 200));
    await expectLater(m.downloadAll(4), throwsA(isA<TimeoutException>()));
    expect(m.downloading.value, isNull);
  });

  test('the whole Mushaf: stopped while it waits for the app to come back', () async {
    stall = true;
    final m = images(idle: const Duration(milliseconds: 200));
    m.appHidden();
    final all = m.downloadAll(4);
    await Future<void>.delayed(const Duration(seconds: 1));
    m.stopAll();
    expect(await all.timeout(const Duration(seconds: 2)), isFalse);
  });

  test('quietly: every page missing, one at a time, nothing shown; it waits with no network and while reciting', () async {
    final m = images();
    await m.page(2); // there already: not asked again
    asked.clear();
    var online = false, free = true;
    final shown = <int?>[];
    m.downloading.addListener(() => shown.add(m.downloading.value));
    final done = m.fillQuietly(5, free: () => free, online: () async => online, wait: const Duration(milliseconds: 50));
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(asked, isEmpty, reason: 'no network: nothing');
    online = true;
    free = false;
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(asked, isEmpty, reason: 'a recitation going on: nothing');
    free = true;
    await done;
    expect(asked, ['/v1/page001.webp', '/v1/page003.webp', '/v1/page004.webp', '/v1/page005.webp']);
    expect([for (var p = 1; p <= 5; p++) m.kept(p) != null], everyElement(isTrue));
    expect(shown, isEmpty, reason: 'the settings show no download');
  });

  test('quietly: ended when the reader lets the pages go', () async {
    final m = images();
    var online = false;
    final done = m.fillQuietly(5, free: () => true, online: () async => online, wait: const Duration(milliseconds: 50));
    await Future<void>.delayed(const Duration(milliseconds: 200));
    m.stopQuiet();
    online = true;
    await done.timeout(const Duration(seconds: 2));
    expect(asked, isEmpty);
  });
}
