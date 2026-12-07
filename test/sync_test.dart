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
import 'package:talqin/data/device_place.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/plans.dart';
import 'package:talqin/data/recordings.dart';
import 'package:talqin/data/reminders.dart';
import 'package:talqin/data/settings.dart';
import 'package:talqin/data/sync.dart';
import 'package:talqin/data/wird.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

/// The server's rules, in memory.
class FakeServer implements SyncServer {
  final List<Map<String, dynamic>> kept = [];
  final Map<String, (int, Map<String, dynamic>)> docs = {};
  bool down = false;
  bool refused = false; // another phone holds the account's place (core: 401 "device-replaced")

  Map<String, dynamic> _copy(Map<String, dynamic> j) => jsonDecode(jsonEncode(j)) as Map<String, dynamic>;
  void _up() {
    if (down) throw const SyncError('down');
    if (refused) throw const SyncError('401');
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

  Phone(Directory dir, Settings settings, FakeServer server, {ReaderChoices Function(Account account)? reader}) {
    activity = Activity(account, dir: Directory('${dir.path}/activity'));
    plans = Plans(account, dir: Directory('${dir.path}/plans'));
    wird = Wird(settings, account, activity, Library(Api('http://localhost:9'), 'warsh', dir: dir), Reminders.off());
    bookmarks = Bookmarks(account, dir: Directory('${dir.path}/bookmarks'));
    sync = Sync(
        account: account, activity: activity, plans: plans, wird: wird, bookmarks: bookmarks, server: server,
        reader: reader?.call(account), dir: Directory('${dir.path}/sync'), wait: const Duration(days: 1)); // copied when the test says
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

  test('a new phone while the old one holds the account: copied as soon as the reader goes on here', () async {
    final a = Phone(Directory('${dir.path}/a'), settings, server);
    await a.signIn();
    await a.activity.add(recitation(1));
    final plan = (await a.plans.add(preset: 'own', parts: const [Part(112, 1, 4)], perDay: 2, reciter: 'r'))!;
    await a.plans.learned(plan, plan.lessons[0], 3, index: index);
    await a.sync.now();

    server.refused = true; // phone A still holds the account's place
    final b = Phone(Directory('${dir.path}/b'), settings, server);
    final place = DevicePlace(b.account, (method, token) async {
      if (method == 'POST') server.refused = false; // taken here (A is signed out)
      return (200, method == 'GET' ? {'slot': 'phone', 'mine': false, 'other': true} : {'mine': true});
    }, signOut: () async {}, watch: false);
    b.sync.follow(place);
    await b.signIn(); // the copy at signing in: refused
    Future<void> until(bool Function() done) async {
      for (var i = 0; i < 300 && !done(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    }

    await until(() => place.state == PlaceState.asking);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(b.activity.sessions, isEmpty);
    expect(await place.take(), isTrue); // the reader goes on here: nothing else done (no return to the app)
    await until(() => b.plans.byId(plan.id) != null && b.activity.sessions.isNotEmpty);
    expect(b.activity.sessions.map((s) => s.id), a.activity.sessions.map((s) => s.id));
    expect(b.plans.byId(plan.id)!.done.keys, [0]);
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

  test('JSON compared whatever the order of its keys (the database reorders them)', () {
    expect(jsonEquals({'a': 1, 'b': [1, {'c': 2, 'd': 3}]}, {'b': [1, {'d': 3, 'c': 2}], 'a': 1.0}), isTrue);
    expect(jsonEquals({'a': 1}, {'a': 1, 'b': null}), isFalse);
    expect(jsonEquals([1, 2], [2, 1]), isFalse);
  });
}
