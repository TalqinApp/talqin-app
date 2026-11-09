// The reader's bookmarks (lib/data/bookmarks.dart): an ayah or a page marked and unmarked, kept on the device for each
// account (and a guest's apart), a guest's joining the account's at sign-in unless deleted there since, and two
// copies merged as sync.dart does (a deleted one stays deleted unless marked again after; one changed in both, as it
// was last changed). A bookmark named, and a page's moved to another page and back (undo).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/data/account.dart';
import 'package:talqin/data/bookmarks.dart';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('talqin_bookmarks'));
  tearDown(() => dir.deleteSync(recursive: true));

  Future<void> tick() => Future<void>.delayed(const Duration(milliseconds: 3));

  test('marked and unmarked, kept for each account and for a guest', () async {
    final account = Account.off();
    final marks = Bookmarks(account, dir: dir);
    await marks.ready;
    await marks.toggle(10, page: false);
    await tick();
    await marks.toggle(500, page: true);
    expect(marks.all.map((m) => (m.word, m.page)), [(500, true), (10, false)]); // the newest first
    expect(marks.ofAyah(10), isNotNull);
    expect(marks.ofPage(10), isNull);
    await marks.toggle(10, page: false);
    expect(marks.ofAyah(10), isNull);

    final again = Bookmarks(account, dir: dir); // the app opened again
    await again.ready;
    expect(again.all.map((m) => m.word), [500]);
  });

  test('a guest\'s join the account at sign-in, unless deleted there; still the guest\'s when signed out', () async {
    final account = Account.off();
    final marks = Bookmarks(account, dir: dir);
    await marks.ready;
    await marks.toggle(10, page: false);
    account.debugProfile = ('Reader', 'reader@example.com');
    await marks.ready;
    expect(marks.all.map((m) => m.word), [10]);
    await tick();
    await marks.remove(marks.ofAyah(10)!.id);
    await marks.toggle(20, page: false);

    final later = Bookmarks(account, dir: dir); // signed in, the app opened again: 10 does not come back
    await later.ready;
    expect(later.all.map((m) => m.word), [20]);
    account.debugProfile = null;
    await later.ready;
    expect(later.all.map((m) => m.word), [10]);
  });

  test('named, and a page\'s moved to another page and back, kept', () async {
    final marks = Bookmarks(Account.off(), dir: dir);
    await marks.ready;
    await marks.toggle(500, page: true);
    final id = marks.ofPage(500)!.id;
    await marks.rename(id, '  wird ');
    expect(marks.all.single.name, 'wird');
    final was = await marks.moveTo(id, 520);
    expect(was, 500);
    expect((marks.all.single.word, marks.all.single.name), (520, 'wird'));
    expect(marks.ofPage(500), isNull);
    final again = Bookmarks(Account.off(), dir: dir);
    await again.ready;
    expect((again.all.single.word, again.all.single.name), (520, 'wird'));
    await again.moveTo(id, was!); // undone
    await again.rename(id, '');
    expect((again.all.single.word, again.all.single.name), (500, null));
  });

  test('two copies as one: those of both, a deleted one stays deleted unless marked again after', () {
    Map<String, dynamic> doc(List<Bookmark> marks, [Map<String, int> deleted = const {}]) =>
        {'marks': [for (final m in marks) m.toJson()], 'deleted': deleted};
    const a = Bookmark('a', 10, page: false, at: 100), b = Bookmark('b', 20, page: true, at: 200);
    const c = Bookmark('c', 30, page: false, at: 300);
    final merged = mergeBookmarkDocs(doc([a, b]), doc([b, c], {'a': 150}));
    expect([for (final m in merged['marks'] as List) m['id']], ['b', 'c']);
    expect(merged['deleted'], {'a': 150});
    expect(mergeBookmarkDocs(doc([a]), null)['marks'], hasLength(1));
    // changed on both phones: the later change, whichever copy has it
    const old = Bookmark('b', 20, page: true, at: 200, name: 'wird', up: 400);
    const newer = Bookmark('b', 24, page: true, at: 200, name: 'wird', up: 500);
    for (final (x, y) in [(old, newer), (newer, old)]) {
      final m = (mergeBookmarkDocs(doc([x]), doc([y]))['marks'] as List).single as Map;
      expect((m['w'], m['up']), (24, 500));
    }
  });
}
