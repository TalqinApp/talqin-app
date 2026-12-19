// The reader's progress copied to the server (lib/data/sync.dart), with two phones of one account and a server that
// keeps what talqin-api's accounts.py keeps (each recitation once; documents written only over the version read):
// a new phone gets everything; lessons learned on both phones, one of them offline, are all kept; a plan deleted
// stays deleted; the later wird wins; bookmarks of both phones are kept, a deleted one stays deleted; the answers about
// sharing their recitations and about them reach a new install; deleting the account empties the server, and waits
// when it cannot be reached.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/data/account.dart';
import 'package:talqin/data/activity.dart';
import 'package:talqin/data/api.dart';
import 'package:talqin/data/bookmarks.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/plans.dart';
import 'package:talqin/data/recordings.dart';
import 'package:talqin/data/reminders.dart';
import 'package:talqin/data/settings.dart';
import 'package:talqin/data/sync.dart';
import 'package:talqin/data/wird.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

import 'fake_firestore.dart';

/// The server's rules, in memory.
class FakeServer implements SyncServer {
  final List<Map<String, dynamic>> kept = [];
  final Map<String, (int, Map<String, dynamic>)> docs = {};
  bool down = false;

  Map<String, dynamic> _copy(Map<String, dynamic> j) => jsonDecode(jsonEncode(j)) as Map<String, dynamic>;
  void _up() {
    if (down) throw const SyncError('down');
  }

  @override
  Future<void> addSessions(String token, List<Map<String, dynamic>> sessions) async {
    _up();
    for (final s in sessions) {
      if (!kept.any((k) => k['id'] == s['id'])) kept.add(_copy(s));
    }
  }

  @override
  Future<(List<Map<String, dynamic>>, int, bool)> sessions(String token, int after) async {
    _up();
    return ([for (final s in kept.skip(after)) _copy(s)], kept.length, false);
  }

  @override
  Future<(int, Map<String, dynamic>?)> doc(String token, String kind) async {
    _up();
    final d = docs[kind];
    return d == null ? (0, null) : (d.$1, _copy(d.$2));
  }

  @override
  Future<(int?, (int, Map<String, dynamic>?)?)> putDoc(String token, String kind, int version, Map<String, dynamic> data) async {
    _up();
    final now = docs[kind]?.$1 ?? 0;
    if (now != version) return (null, (now, _copy(docs[kind]!.$2)));
    docs[kind] = (now + 1, _copy(data));
    return (now + 1, null);
  }

  @override
  Future<void> forget(String token, {bool keepRecordings = false}) async {
    _up();
    kept.clear();
    docs.clear();
  }
}

/// Nothing shared is sent in these tests.
class NoUploads implements RecordingsServer {
  @override
  Future<void> upload(String? token, String device, String id, String meta, Uint8List wav) async {}
  @override
  Future<int> deleteAll(String token) async => 0;
  @override
  Future<int> deleteGuest(String device) async => 0;
  @override
  Future<void> setPublish(String? token, String device, bool publish) async {}
}

class Phone {
  final Account account = Account.off();
  late final Activity activity;
  late final Plans plans;
  late final Wird wird;
  late final Bookmarks bookmarks;
  late final Sync sync;

  Phone(Directory dir, Settings settings, FakeServer server,
      {ReaderChoices Function(Account account)? reader, SyncServer? spare, DateTime Function()? clock}) {
    activity = Activity(account, dir: Directory('${dir.path}/activity'));
    plans = Plans(account, dir: Directory('${dir.path}/plans'));
    wird = Wird(settings, account, activity, Library(Api('http://localhost:9'), 'warsh', dir: dir), Reminders.off());
    bookmarks = Bookmarks(account, dir: Directory('${dir.path}/bookmarks'));
    sync = Sync(
        account: account, activity: activity, plans: plans, wird: wird, bookmarks: bookmarks, server: server,
        reader: reader?.call(account), dir: Directory('${dir.path}/sync'), wait: const Duration(days: 1), // copied when the test says
        spare: spare, clock: clock ?? DateTime.now);
  }

  Future<void> signIn() async {
    account.debugProfile = ('Reader', 'reader@example.com');
    await activity.ready;
    await plans.ready;
    await bookmarks.ready;
  }
}

Future<void> tick() => Future<void>.delayed(const Duration(milliseconds: 3)); // a change later than the one before

void main() {
  final index = QuranIndex(QuranData.fromJson(
      jsonDecode(File('assets/riwayat/warsh/quran.json').readAsStringSync()) as Map<String, dynamic>));
  late Directory dir;
  late Settings settings;
  late FakeServer server;

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('talqin_sync');
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    settings = await Settings.load();
    settings.locale = const Locale('ar');
    server = FakeServer();
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Session recitation(int i) => Session.of(DateTime(2026, 11, 6, 9, i), 'follow', 'warsh', 60, [i * 10, i * 10 + 5]);

  test('a new phone gets everything; lessons learned on both phones, one offline, are all kept', () async {
    final a = Phone(Directory('${dir.path}/a'), settings, server);
    await a.signIn();
    await a.activity.add(recitation(1));
    await a.activity.add(recitation(2));
    final plan = (await a.plans.add(preset: 'own', parts: const [Part(112, 1, 4), Part(113, 1, 5)], perDay: 2, reciter: 'r'))!;
    await a.plans.learned(plan, plan.lessons[0], 3, index: index);
    await a.sync.now();
    expect(server.kept.length, 2);
    expect(server.docs['plans']!.$1, 1);

    final b = Phone(Directory('${dir.path}/b'), settings, server); // a new phone
    await b.signIn();
    await b.sync.now();
    expect(b.activity.sessions.map((s) => s.id).toSet(), a.activity.sessions.map((s) => s.id).toSet());
    final pb = b.plans.byId(plan.id)!;
    expect(pb.done.keys, [0]);
    await b.sync.now(); // nothing new: nothing written
    expect(server.docs['plans']!.$1, 1);

    // phone A offline learns lesson 1; phone B learns lesson 2 (as it would on another day) and copies first
    server.down = true;
    await tick();
    await a.plans.learned(plan, plan.lessons[1], 2, index: index);
    await a.activity.add(recitation(3));
    await a.sync.now(); // fails quietly
    server.down = false;
    await tick();
    await b.plans.learned(pb, pb.lessons[2], 1, index: index);
    await b.sync.now();
    await a.sync.now(); // the server's (B's) changed meanwhile: merged, then written
    await b.sync.now();
    for (final phone in [a, b]) {
      final p = phone.plans.byId(plan.id)!;
      expect(p.done.keys.toSet(), {0, 1, 2});
      expect(p.done[1]!.$2, 2);
      expect(p.reviews.keys.toSet(), {0, 1, 2});
      expect(phone.activity.sessions.length, 3);
    }
    expect(a.plans.points(null), b.plans.points(null));
    expect(server.kept.length, 3);
  });

  test('two phones open at once on the same account: what each does reaches the other, nothing lost', () async {
    final a = Phone(Directory('${dir.path}/a'), settings, server);
    final b = Phone(Directory('${dir.path}/b'), settings, server);
    await a.signIn();
    await b.signIn();
    final plan = (await a.plans.add(preset: 'own', parts: const [Part(112, 1, 4)], perDay: 2, reciter: 'r'))!;
    await a.sync.now();
    await b.sync.now();
    // a lesson learned on each, and a recitation, before either copies
    await a.activity.add(recitation(1));
    await b.activity.add(recitation(2));
    await a.plans.learned(a.plans.byId(plan.id)!, plan.lessons[0], 3, index: index);
    await b.plans.learned(b.plans.byId(plan.id)!, plan.lessons[1], 2, index: index);
    for (final p in [a, b, a]) {
      await p.sync.now();
    }
    for (final p in [a, b]) {
      expect(p.plans.byId(plan.id)!.done.keys.toSet(), {0, 1});
      expect(p.activity.sessions.length, 2);
    }
  });

  test('a plan deleted on one phone stays deleted; a review finished there stays finished', () async {
    final a = Phone(Directory('${dir.path}/a'), settings, server);
    await a.signIn();
    final keep = (await a.plans.add(preset: 'own', parts: const [Part(112, 1, 4)], perDay: 5, reciter: 'r'))!;
    final gone = (await a.plans.add(preset: 'own', parts: const [Part(108, 1, 3)], perDay: 5, reciter: 'r'))!;
    await a.plans.learned(keep, keep.lessons[0], 3, index: index);
    await a.sync.now();
    final b = Phone(Directory('${dir.path}/b'), settings, server);
    await b.signIn();
    await b.sync.now();
    expect(b.plans.plans.length, 2);

    await tick();
    await b.plans.remove(gone.id);
    for (var i = 0; i < reviewDays.length; i++) {
      await b.plans.reviewed(b.plans.byId(keep.id)!, keep.lessons[0], 3, index: index);
    }
    expect(b.plans.byId(keep.id)!.reviews[0]!.$1, reviewDays.length - 1); // every 90 days now, for good
    await b.sync.now();
    await a.sync.now();
    expect(a.plans.plans.map((p) => p.id), [keep.id]);
    expect(a.plans.byId(keep.id)!.reviews[0]!.$1, reviewDays.length - 1); // as it was last reviewed (on the other)
  });

  test('the wird: the later one wins', () async {
    final a = Phone(Directory('${dir.path}/a'), settings, server);
    await a.signIn();
    a.wird.goal = const WirdGoal(WirdKind.minutes, 10);
    await a.sync.now();
    expect(server.docs['wird']!.$2['amount'], 10);
    // another phone set 20 later
    server.docs['wird'] = (2, {...server.docs['wird']!.$2, 'amount': 20, 'updated': DateTime.now().millisecondsSinceEpoch + 1000});
    await a.sync.now();
    expect(a.wird.goal, const WirdGoal(WirdKind.minutes, 20));
    // an older one is not taken
    server.docs['wird'] = (3, {...server.docs['wird']!.$2, 'amount': 5, 'updated': 1});
    await a.sync.now();
    expect(a.wird.goal!.amount, 20);
    expect(server.docs['wird']!.$2['amount'], 20); // and this phone's, the later, written back
  });

  test('the answers about sharing and about them reach a new install of the account (not asked again)', () async {
    late Recordings mine;
    final a = Phone(Directory('${dir.path}/a'), settings, server,
        reader: (account) => mine = Recordings(
            settings: settings, account: account, server: NoUploads(), dir: Directory('${dir.path}/a/rec')));
    await a.signIn();
    await mine.setSharing(true);
    mine.setDetail('sex', 'M');
    mine.setDetail('country', 'DZ');
    await mine.setPublishing(true);
    await a.sync.now();
    expect(server.docs['reader']!.$2['share'], true);
    expect(server.docs['reader']!.$2['asked'], true); // answered after being told what is sent
    // the app deleted and installed again: nothing on the phone, the same account
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    final fresh = await Settings.load();
    late Recordings again;
    final b = Phone(Directory('${dir.path}/b'), fresh, server,
        reader: (account) => again = Recordings(
            settings: fresh, account: account, server: NoUploads(), dir: Directory('${dir.path}/b/rec')));
    await b.signIn();
    await b.sync.now();
    expect(again.choicesKnown, isTrue);
    expect((again.sharing, again.publishing, again.on, again.asks), (true, true, true, false));
    expect(again.details, {'sex': 'M', 'country': 'DZ'});
    // a change there is the newer one: kept with the account
    await tick();
    again.setDetail('age', '18_25');
    await b.sync.now();
    expect(server.docs['reader']!.$2['details'], {'sex': 'M', 'country': 'DZ', 'age': '18_25'});
    // an account with nothing kept: read, nothing to take (then asked)
    server.docs.remove('reader');
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    final empty = await Settings.load();
    late Recordings none;
    final c = Phone(Directory('${dir.path}/c'), empty, server,
        reader: (account) => none = Recordings(
            settings: empty, account: account, server: NoUploads(), dir: Directory('${dir.path}/c/rec')));
    await c.signIn();
    await c.sync.now();
    expect((none.choicesKnown, none.sharing), (true, null));
  });

  test('bookmarks: those of both phones kept, one deleted on either stays deleted', () async {
    final a = Phone(Directory('${dir.path}/a'), settings, server), b = Phone(Directory('${dir.path}/b'), settings, server);
    await a.signIn();
    await b.signIn();
    await a.bookmarks.toggle(100, page: false);
    await a.bookmarks.toggle(200, page: true);
    await a.sync.now();
    await tick();
    await b.bookmarks.toggle(300, page: false); // on the other phone, before it copied
    await b.sync.now();
    expect(b.bookmarks.all.map((m) => m.word).toSet(), {100, 200, 300});
    await a.sync.now();
    expect(a.bookmarks.all.map((m) => m.word).toSet(), {100, 200, 300});

    await tick();
    await a.bookmarks.remove(a.bookmarks.ofAyah(100)!.id);
    await a.sync.now();
    await b.sync.now();
    expect(b.bookmarks.ofAyah(100), isNull); // not brought back by B's copy
    expect(server.docs['bookmarks']!.$2['marks'], hasLength(2));
  });

  test('deleting the account: the server emptied first, or nothing deleted when it cannot be reached', () async {
    final a = Phone(Directory('${dir.path}/a'), settings, server);
    await a.signIn();
    expect(await a.sync.forgetOnServer(), isTrue); // nothing ever kept there
    await a.activity.add(recitation(1));
    await a.sync.now();
    expect(server.kept, isEmpty); // nothing copied once the deletion began (it would make the account again)

    final c = Phone(Directory('${dir.path}/c'), settings, server);
    await c.signIn();
    await c.activity.add(recitation(1));
    await c.sync.now();
    server.down = true;
    expect(await c.sync.forgetOnServer(), isFalse); // kept there, and cannot be reached: the account must stay
    server.down = false;
    await c.activity.add(recitation(2));
    await c.sync.now();
    expect(server.kept, hasLength(2)); // ...and copied as before
    expect(await c.sync.forgetOnServer(), isTrue);
    expect(server.kept, isEmpty);

    final b = Phone(Directory('${dir.path}/b'), settings, server); // signed in with nothing anywhere: nothing written
    await b.signIn();
    await b.sync.now();
    expect(server.docs, isEmpty);
  });

  test('the server away for days: the spare is used (at most every 10 minutes), a new phone takes it at once; '
      'the server back: the spare left', () async {
    var t = DateTime(2026, 12, 1);
    final spare = FakeServer();
    final a = Phone(Directory('${dir.path}/a'), settings, server, spare: spare, clock: () => t);
    await a.signIn();
    await a.activity.add(recitation(1));
    final plan = (await a.plans.add(preset: 'own', parts: const [Part(112, 1, 4)], perDay: 2, reciter: 'r'))!;
    await a.sync.now();
    expect(server.kept, hasLength(1));
    expect(spare.kept, isEmpty); // the server answered: the spare not asked

    server.down = true;
    await a.activity.add(recitation(2));
    await a.sync.now();
    t = t.add(const Duration(days: 2));
    await a.sync.now();
    expect(spare.kept, isEmpty); // away a while: it comes back
    t = t.add(const Duration(days: 1));
    await a.sync.now();
    expect(spare.kept, hasLength(2)); // three days: everything there
    expect(spare.docs['plans'], isNotNull);

    final b = Phone(Directory('${dir.path}/b'), settings, server, spare: spare, clock: () => t); // a new phone
    await b.signIn();
    await b.sync.now();
    expect(b.activity.sessions, hasLength(2));
    expect(b.plans.byId(plan.id), isNotNull);
    await b.activity.add(recitation(3));
    await b.sync.now();
    expect(spare.kept, hasLength(2)); // not again within ten minutes
    t = t.add(const Duration(minutes: 10));
    await b.sync.now();
    expect(spare.kept, hasLength(3));

    server.down = false; // back
    t = t.add(const Duration(minutes: 20));
    await a.activity.add(recitation(4));
    await a.sync.now();
    expect(server.kept, hasLength(3)); // 1, 2 and 4 (3 is in the spare, B sends it to the server)
    expect(spare.kept, hasLength(3));
    server.down = true;
    t = t.add(const Duration(hours: 1));
    await a.activity.add(recitation(5));
    await a.sync.now();
    expect(spare.kept, hasLength(3)); // away again, but only just: the spare waits again
  });

  test('deleting the account: the spare emptied too; a server gone for a month is not waited for', () async {
    var t = DateTime(2026, 12, 1);
    final spare = FakeServer();
    final a = Phone(Directory('${dir.path}/a'), settings, server, spare: spare, clock: () => t);
    await a.signIn();
    await a.activity.add(recitation(1));
    await a.sync.now();
    server.down = true;
    await a.sync.now();
    t = t.add(const Duration(days: 3));
    await a.sync.now();
    expect(spare.kept, hasLength(1));
    expect(await a.sync.forgetOnServer(), isFalse); // away three days: it may come back with the account's
    expect(spare.kept, hasLength(1)); // nothing deleted
    t = t.add(const Duration(days: 30));
    await a.sync.now();
    expect(a.sync.serverGone, isTrue);
    expect(await a.sync.forgetOnServer(), isTrue);
    expect(spare.kept, isEmpty);
    expect(spare.docs, isEmpty);
  });

  test('the spare in Firestore (its REST rules in memory): a new phone gets everything from it', () async {
    var t = DateTime(2026, 12, 1);
    final firestore = FakeFirestore();
    server.down = true; // never reached by either phone
    final a = Phone(Directory('${dir.path}/a'), settings, server, spare: firestore.server(), clock: () => t);
    a.account.debugToken = tokenOf('debug'); // the fake account's
    await a.signIn();
    await a.activity.add(recitation(1));
    await a.activity.add(recitation(2));
    final plan = (await a.plans.add(preset: 'own', parts: const [Part(112, 1, 4), Part(113, 1, 5)], perDay: 2, reciter: 'r'))!;
    await a.plans.learned(plan, plan.lessons[0], 3, index: index);
    await a.bookmarks.toggle(100, page: false);
    t = t.add(const Duration(minutes: 10)); // (the copy at signing in was the last within ten minutes)
    await a.sync.now();
    expect(firestore.docs.keys.toSet(),
        {for (final k in ['sessions/2026-11', 'docs/plans', 'docs/bookmarks']) 'users/${a.account.uid}/$k'});

    final b = Phone(Directory('${dir.path}/b'), settings, server, spare: firestore.server(), clock: () => t);
    b.account.debugToken = tokenOf('debug');
    await b.signIn();
    await b.sync.now();
    expect(b.activity.sessions.map((s) => s.id).toSet(), a.activity.sessions.map((s) => s.id).toSet());
    expect(b.plans.byId(plan.id)!.done.keys, [0]);
    expect(b.bookmarks.ofAyah(100), isNotNull);
    final writes = firestore.writes;
    t = t.add(const Duration(minutes: 10));
    await b.sync.now();
    expect(firestore.writes, writes); // nothing new: nothing written
  });

  test('JSON compared whatever the order of its keys (the database reorders them)', () {
    expect(jsonEquals({'a': 1, 'b': [1, {'c': 2, 'd': 3}]}, {'b': [1, {'d': 3, 'c': 2}], 'a': 1.0}), isTrue);
    expect(jsonEquals({'a': 1}, {'a': 1, 'b': null}), isFalse);
    expect(jsonEquals([1, 2], [2, 1]), isFalse);
  });
}
