// The spare copy in Firestore (lib/data/firestore_sync.dart), against Firestore's REST rules in memory
// (fake_firestore.dart): a document written only over the version read, a write meanwhile said with the newer one;
// recitations kept by month, each once, read by another phone page by page and again when written later; the
// account's all deleted, another account's left; no sign-in token, nothing asked.
import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/data/firestore_sync.dart';
import 'package:talqin/data/sync.dart';

import 'fake_firestore.dart';

Map<String, dynamic> recitation(int i, String day) =>
    {'id': 'r$i', 'day': day, 'at': i, 'r': 'warsh', 'm': 'follow', 's': 60.0, 'w': [[i, i + 1]]};

Future<List<Map<String, dynamic>>> readAll(FirestoreSyncServer s, String token, List<int> after) async {
  final got = <Map<String, dynamic>>[];
  var more = true;
  while (more) {
    final (list, next, more_) = await s.sessions(token, after[0]);
    got.addAll(list);
    after[0] = next;
    more = more_;
  }
  return got;
}

void main() {
  final token = tokenOf('reader1');

  test('a document: written over the version read; a write meanwhile is said, with the newer one', () async {
    final f = FakeFirestore();
    final a = f.server();
    final b = f.server();
    expect(await a.doc(token, 'plans'), (0, null));
    final (v1, _) = await a.putDoc(token, 'plans', 0, {'x': 1});
    expect(v1, isNotNull);
    final (bv, bd) = await b.doc(token, 'plans');
    expect(bv, v1);
    expect(bd, {'x': 1});
    final (v2, _) = await a.putDoc(token, 'plans', v1!, {'x': 2});
    expect(v2, greaterThan(v1));
    final (no, newer) = await b.putDoc(token, 'plans', bv, {'x': 3}); // B read before A's second write
    expect(no, isNull);
    expect(newer!.$1, v2);
    expect(newer.$2, {'x': 2});
    final (v3, _) = await b.putDoc(token, 'plans', v2!, {'x': 3});
    expect(v3, isNotNull);
    expect((await a.doc(token, 'plans')).$2, {'x': 3});
    final (none, made) = await f.server().putDoc(token, 'wird', 0, {'y': 1}); // "there is none" holds
    expect(none, isNotNull);
    expect(made, isNull);
    final (again, there) = await f.server().putDoc(token, 'wird', 0, {'y': 2}); // ...but it is there now
    expect(again, isNull);
    expect(there!.$2, {'y': 1});
  });

  test('recitations: by month, each once; another phone reads them all, page by page, and later ones', () async {
    final f = FakeFirestore();
    final a = f.server();
    final all = [
      for (var i = 0; i < 60; i++)
        recitation(i, '${2026 + i ~/ 12}-${(i % 12 + 1).toString().padLeft(2, '0')}-05'),
    ];
    await a.addSessions(token, all.take(40).toList());
    await a.addSessions(token, all.skip(30).toList()); // ten of them again
    expect(f.docs.keys.where((p) => p.contains('/sessions/')), hasLength(60));

    final b = f.server();
    final after = [0];
    final got = await readAll(b, token, after);
    expect(got.map((s) => s['id']).toSet(), {for (final s in all) s['id']});
    expect(got, hasLength(61)); // in pages of 50: the last of a page is read again with the next (merged by id)

    // later: one more in a month already there, and one in a new month
    f.time = f.time.add(const Duration(minutes: 5));
    await a.addSessions(token, [recitation(100, '2026-03-20'), recitation(101, '2031-01-01')]);
    final later = await readAll(b, token, after); // with those written in the minute before the last read
    expect(later.map((s) => s['id']).toSet(), containsAll(['r100', 'r101']));
    f.time = f.time.add(const Duration(minutes: 5));
    await a.addSessions(token, [recitation(102, '2031-02-01')]);
    final last = await readAll(b, token, after);
    expect(last.map((s) => s['id']).toSet(), {'r2', 'r100', 'r101', 'r102'}); // only the three months written lately
    final month = f.docs['users/reader1/sessions/2026-03']!;
    expect(month.$2['json']['stringValue'], contains('"r2"'));
    expect(month.$2['json']['stringValue'], contains('"r100"'));
  });

  test('two phones writing the same month at once: both kept', () async {
    final f = FakeFirestore();
    await Future.wait([
      f.server().addSessions(token, [recitation(1, '2026-12-01')]),
      f.server().addSessions(token, [recitation(2, '2026-12-02')]),
    ]);
    final got = await readAll(f.server(), token, [0]);
    expect(got.map((s) => s['id']).toSet(), {'r1', 'r2'});
  });

  test('deleting: everything of the account goes, another account\'s stays', () async {
    final f = FakeFirestore();
    final s = f.server();
    await s.putDoc(token, 'plans', 0, {'x': 1});
    await s.putDoc(token, 'wird', 0, {'x': 1});
    await s.addSessions(token, [for (var i = 0; i < 12; i++) recitation(i, '2026-${(i + 1).toString().padLeft(2, '0')}-01')]);
    final other = tokenOf('reader2');
    await s.putDoc(other, 'plans', 0, {'x': 2});
    await s.forget(token);
    expect(f.docs.keys, ['users/reader2/docs/plans']);
  });

  test('no sign-in token (or no internet): a SyncError, nothing asked', () async {
    final f = FakeFirestore();
    expect(() => f.server().doc('debug', 'plans'), throwsA(isA<SyncError>()));
    expect(f.reads, 0);
    f.down = true;
    expect(() => f.server().doc(token, 'plans'), throwsA(anything));
  });
}
