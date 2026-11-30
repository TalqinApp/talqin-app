// The shared recordings' parts in a browser (browser_parts_web.dart): kept in its Cache Storage, in order, whole, and
// found again by a new page (a tab closed and opened again), dropped and trimmed as on a phone.
//   flutter test --platform chrome test/web/browser_parts_test.dart
@TestOn('browser')
library;

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/platform/browser_parts.dart';

void main() {
  test('kept in order, found again after the tab closed, dropped, trimmed, cleared', () async {
    final parts = browserParts()!;
    await parts.clear('guest');
    Uint8List wav(int n, int v) => Uint8List(n)..fillRange(0, n, v);
    await parts.put('guest', 'aaa-0', wav(1000, 1), '{"n":0}');
    await parts.put('guest', 'aaa-1', wav(2000, 2), '{"n":1}');
    await parts.put('guest', 'bbb-0', wav(3000, 3), '{"n":2}');
    await parts.put('u1', 'ccc-0', wav(10, 4), '{"n":3}'); // another reader's: apart
    expect(await parts.ids('guest'), ['aaa-0', 'aaa-1', 'bbb-0']);
    // a new page (the tab closed and opened again): the same parts there
    final again = browserParts()!;
    expect(await again.ids('guest'), ['aaa-0', 'aaa-1', 'bbb-0']);
    final (meta, audio) = await again.get('guest', 'aaa-1');
    expect((meta, audio.length, audio.first), ('{"n":1}', 2000, 2));
    await again.drop('guest', 'aaa-0');
    expect(await again.ids('guest'), ['aaa-1', 'bbb-0']);
    await again.trim('guest', 3500); // 5000 bytes waiting: the oldest goes
    expect(await again.ids('guest'), ['bbb-0']);
    await again.clear('guest');
    expect(await again.ids('guest'), isEmpty);
    expect(await again.ids('u1'), ['ccc-0']);
    await again.clear('u1');
  });
}
