// The signed-in reader's progress, copied to the server (talqin-api's accounts.py: docs/protocol.md), so it is there
// on a new phone and goes with the account: the recitations (each sent once; another phone's brought here), and the
// plans, the daily wird, the bookmarks and their choices about their recitations (documents: the server keeps a
// version, a phone writes only over the version it read, else merges the newer one and writes again). Done when the
// reader signs in or the app comes back, and a few seconds after a change; when the server cannot be reached, quietly
// again the next time. Kept for each account in sync/<uid>.json: which recitations the server has, how far its
// recitations were read, the documents' versions. When Talqin's server cannot be reached for days, the same is copied
// to a spare too (Firestore, under the reader's own account: firestore_sync.dart; sync/<uid>.spare.json).
import 'dart:async';
import 'dart:convert';
import 'dart:io' show Directory;

import 'package:flutter/foundation.dart';

import '../platform/store.dart';
import 'account.dart';
import 'activity.dart';
import 'bookmarks.dart';
import 'challenges.dart';
import 'api.dart';
import 'plans.dart';
import 'wird.dart';

/// The reader's own choices kept with the account (recordings.dart: whether they share their recitations, publish them,
/// and what they said about themselves), as the "reader" document: the newer of this phone's and the server's is kept.
abstract class ReaderChoices {
  Listenable get changed; // a choice made on this phone
  Map<String, dynamic> toDoc();
  Future<void> applyDoc(Map<String, dynamic> doc);
  void accountRead(String uid); // the account's kept choices were read (or there were none)
}

/// The server's side of it (HttpSyncServer; the tests have their own).
abstract class SyncServer {
  /// Recitations kept (each once, by its id).
  Future<void> addSessions(String token, List<Map<String, dynamic>> sessions);

  /// The recitations kept after [after]: them, the place to ask from next time, and whether there are more.
  Future<(List<Map<String, dynamic>>, int, bool)> sessions(String token, int after);

  /// A document and its version (0 and null: none yet).
  Future<(int, Map<String, dynamic>?)> doc(String token, String kind);

  /// The next version of a document over [version]: the new version; or, written meanwhile (another phone), null and
  /// the newer one.
  Future<(int?, (int, Map<String, dynamic>?)?)> putDoc(String token, String kind, int version, Map<String, dynamic> data);

  /// Everything kept for the account.
  /// The account and all kept for it; its shared recordings too, unless [keepRecordings] (they stay, unlinked).
  Future<void> forget(String token, {bool keepRecordings = false});
}

class SyncError implements Exception {
  final String message;
  const SyncError(this.message);
  @override
  String toString() => 'SyncError: $message';
}

class HttpSyncServer implements SyncServer {
  final Api Function() api; // the API's address can change in the settings
  HttpSyncServer(this.api);

  Future<Object?> _ok(String method, String path, String token, [Object? body]) async {
    final (status, json) = await api().send(method, path, body: body, token: token);
    if (status != 200) throw SyncError('$method $path: $status');
    return json;
  }

  @override
  Future<void> addSessions(String token, List<Map<String, dynamic>> sessions) =>
      _ok('POST', '/v1/me/sessions', token, {'sessions': sessions});

  @override
  Future<(List<Map<String, dynamic>>, int, bool)> sessions(String token, int after) async {
    final j = await _ok('GET', '/v1/me/sessions?after=$after', token) as Map<String, dynamic>;
    return ((j['sessions'] as List).cast<Map<String, dynamic>>(), j['after'] as int, j['more'] as bool);
  }

  @override
  Future<(int, Map<String, dynamic>?)> doc(String token, String kind) async {
    final j = await _ok('GET', '/v1/me/docs/$kind', token) as Map<String, dynamic>;
    return (j['version'] as int, j['data'] as Map<String, dynamic>?);
  }

  @override
  Future<(int?, (int, Map<String, dynamic>?)?)> putDoc(
      String token, String kind, int version, Map<String, dynamic> data) async {
    final (status, json) = await api().send('PUT', '/v1/me/docs/$kind', body: {'version': version, 'data': data}, token: token);
    if (status == 409) {
      final d = (json as Map<String, dynamic>)['detail'] as Map<String, dynamic>;
      return (null, (d['version'] as int, d['data'] as Map<String, dynamic>?));
    }
    if (status != 200) throw SyncError('PUT /v1/me/docs/$kind: $status');
    return ((json as Map<String, dynamic>)['version'] as int, null);
  }

  @override
  Future<void> forget(String token, {bool keepRecordings = false}) =>
      _ok('DELETE', '/v1/me?recordings=${keepRecordings ? 'keep' : 'delete'}', token);
}

/// What this phone knows of one server's copy of an account (kept in `sync/<uid><suffix>.json`).
class _Kept {
  final String suffix;
  _Kept(this.suffix);
  String? of; // whose
  Set<String> sent = {}; // recitations the server has
  int after = 0; // the server's recitations read up to here
  Map<String, int> versions = {}; // the documents' versions last read or written
  bool reached = false; // the server has kept something of this account (so a deletion must reach it)
  bool done = false; // a copy there was finished once

  void clear() {
    sent = {};
    after = 0;
    versions = {};
    reached = false;
    done = false;
  }
}

class Sync {
  final Account account;
  final Activity activity;
  final Plans plans;
  final Wird wird;
  final Bookmarks? bookmarks; // copied too, when given (the tests of the other documents go without)
  final ReaderChoices? reader; // ...and the reader's choices about their recitations
  final Challenges? challenges; // ...and their challenges (records, weak spots, badges, streak)
  final SyncServer server;
  final SyncServer? spare; // used when [server] cannot be reached for [spareAfter] (Firestore: firestore_sync.dart)
  final Directory? dir; // the tests' folder (else the app's own)
  late final Store _store = dir != null ? Store.at(dir!) : Store.app('sync');
  final Duration wait; // after a change, before copying (more changes come together)
  final bool enabled; // false: nothing copied (the screen tests)
  final DateTime Function() clock; // the tests' time

  /// Talqin's server failing this long: the spare is used too (a phone that never reached it: at once).
  static const spareAfter = Duration(days: 3);

  /// The spare, at most once in this time (its free use is shared by all readers).
  static const spareEvery = Duration(minutes: 10);

  /// Talqin's server failing this long: taken as gone (deleting an account no longer waits for it).
  static const goneAfter = Duration(days: 30);

  String? _uid;
  int _gen = 0; // changes at each sign-in, sign-out or account switch: a copy begun before stops at its next step
  final _main = _Kept('');
  final _second = _Kept('.spare');
  int? _awaySince; // Talqin's server failing since (ms; kept in away.json)
  int? _spareAt; // the spare last used (ms)
  bool _awayRead = false;
  Timer? _soon;
  Completer<void>? _running; // the copies going on (one, and one more if asked meanwhile)
  bool _again = false;
  bool _applying = false; // this phone's stores taking the server's: no copying back of it
  String? _deleting; // the account being deleted: nothing more copied for it (a copy after would make it again)
  DateTime? lastDone; // the last time all was copied
  VoidCallback? onDone; // ...told each time

  Sync({required this.account, required this.activity, required this.plans, required this.wird, required this.server,
      this.spare, this.bookmarks, this.reader, this.challenges, this.dir, this.wait = const Duration(seconds: 5),
      this.enabled = true, this.clock = DateTime.now}) {
    account.addListener(_follow);
    activity.addListener(_changed);
    plans.addListener(_changed);
    wird.addListener(_changed);
    bookmarks?.addListener(_changed);
    reader?.changed.addListener(_changed);
    challenges?.addListener(_changed);
    _follow();
  }

  void _follow() {
    final uid = account.uid;
    if (uid == _uid) return;
    _uid = uid;
    _gen++;
    _deleting = null;
    _main.clear();
    _second.clear();
    if (uid != null) soon(Duration.zero); // signed in: what the server has comes here (a new phone)
  }

  void _changed() {
    if (!_applying && _uid != null) soon();
  }

  /// A copy in a moment.
  void soon([Duration? after]) {
    if (!enabled) return;
    _soon?.cancel();
    _soon = Timer(after ?? wait, () => now());
  }

  /// A copy now (after the one going on, if any): the server and this phone both have everything after it.
  Future<void> now() {
    final going = _running;
    if (going != null) {
      _again = true;
      return going.future;
    }
    final done = _running = Completer<void>();
    () async {
      try {
        do {
          _again = false;
          await _copy();
        } while (_again);
      } on Object catch (e) {
        debugPrint('sync: $e');
      } finally {
        _running = null;
        done.complete();
      }
    }();
    return done.future;
  }

  /// Talqin's server has failed for [goneAfter].
  bool get serverGone => _awaySince != null && clock().millisecondsSinceEpoch - _awaySince! >= goneAfter.inMilliseconds;

  Future<void> _copy() async {
    final uid = _uid;
    if (uid == null || uid == _deleting) return;
    await Future.wait([activity.ready, plans.ready, ?bookmarks?.ready]);
    await _readState(_main, uid);
    await _readAway();
    final token = await account.token();
    if (token == null || _uid != uid || uid == _deleting) return;
    final ok = await _copyTo(server, _main, uid, token);
    if (_uid != uid) return;
    final now = clock().millisecondsSinceEpoch;
    if (ok) {
      if (_awaySince != null) await _writeAway(null, _spareAt);
      return;
    }
    if (_awaySince == null) await _writeAway(now, _spareAt);
    final second = spare;
    if (second == null || uid == _deleting) return;
    if (_main.done && now - _awaySince! < spareAfter.inMilliseconds) return; // away a short while: it comes back
    final last = _spareAt;
    if (last != null && now - last < spareEvery.inMilliseconds) {
      soon(Duration(milliseconds: spareEvery.inMilliseconds - (now - last))); // then
      return;
    }
    await _writeAway(_awaySince, now);
    await _readState(_second, uid);
    await _copyTo(second, _second, uid, token);
  }

  /// Everything copied with [to]: false when something failed (no server, no internet: next time).
  Future<bool> _copyTo(SyncServer to, _Kept k, String uid, String token) async {
    var ok = true;
    final gen = _gen;
    // the account changed meanwhile (signed out, another one in, deleting it): nothing more taken or sent for it
    void still() {
      if (gen != _gen || _uid != uid || uid == _deleting) throw const _Left();
    }
    // first, alone: the reader's choices (a new install asks nothing they answered on another one)
    final choices = reader;
    if (choices != null) {
      try {
        await _doc(to, k, token, still, 'reader', choices.toDoc, (server, mine) {
          final s = server == null ? 0 : server['updated'] as int? ?? 0;
          return s > (mine['updated'] as int? ?? 0) ? server! : mine;
        }, choices.applyDoc, empty: (d) => (d['updated'] as int? ?? 0) == 0);
        if (_uid == uid) choices.accountRead(uid);
      } on _Left {
        return false;
      } on Object catch (e) {
        ok = false;
        debugPrint('sync: reader: $e'); // asked here meanwhile, after a wait
      }
    }
    try {
      // this phone's recitations the server has not, then the server's this phone has not
      final mine = [for (final s in activity.sessions) if (!k.sent.contains(s.id)) s];
      for (var i = 0; i < mine.length; i += 500) {
        final batch = mine.sublist(i, i + 500 > mine.length ? mine.length : i + 500);
        await to.addSessions(token, [for (final s in batch) s.toJson()]);
        still();
        k.sent.addAll(batch.map((s) => s.id));
        k.reached = true;
      }
      var more = true;
      while (more && _uid == uid) {
        final (list, after, more_) = await to.sessions(token, k.after);
        still();
        more = more_;
        final got = [for (final j in list) Session.fromJson(j)].whereType<Session>().toList();
        k.sent.addAll(got.map((s) => s.id));
        _applying = true;
        try {
          await activity.addAll(got, forUid: uid);
        } finally {
          _applying = false;
        }
        still();
        k.after = after;
      }
      // the documents: each merged with the server's when it changed there, and written when this phone's differs
      await _doc(to, k, token, still, 'plans', () => plans.toDoc(), (server, mine) => mergePlanDocs(mine, server),
          (d) => plans.applyDoc(d),
          empty: (d) => (d['plans'] as List).isEmpty && (d['badges'] as Map).isEmpty && (d['deleted'] as Map).isEmpty);
      await _doc(to, k, token, still, 'wird', () => wird.toDoc(), (server, mine) {
        final s = server == null ? 0 : server['updated'] as int? ?? 0;
        return s > (mine['updated'] as int? ?? 0) ? server! : mine;
      }, (d) async => wird.applyDoc(d), empty: (d) => (d['updated'] as int? ?? 0) == 0);
      final marks = bookmarks;
      if (marks != null) {
        await _doc(to, k, token, still, 'bookmarks', marks.toDoc, (server, mine) => mergeBookmarkDocs(mine, server),
            marks.applyDoc, empty: (d) => (d['marks'] as List).isEmpty && (d['deleted'] as Map).isEmpty);
      }
      final games = challenges;
      if (games != null) {
        await _doc(to, k, token, still, 'challenges', games.toDoc,
            (server, mine) => mergeChallengeDocs(mine, server), (d) async => games.applyDoc(d),
            empty: (d) => (d['updated'] as int? ?? 0) == 0);
      }
      if (ok) k.done = true;
      lastDone = DateTime.now();
      onDone?.call();
    } on _Left {
      return false; // what was kept for it stays as it was (its next copy goes on from there)
    } on Object catch (e) {
      ok = false;
      debugPrint('sync: $e'); // no server, no internet: next time
    } finally {
      if (gen == _gen && _uid == uid) await _writeState(k, uid);
    }
    return ok;
  }

  Future<void> _doc(
    SyncServer to,
    _Kept k,
    String token,
    void Function() still,
    String kind,
    Map<String, dynamic> Function() mine,
    Map<String, dynamic> Function(Map<String, dynamic>? server, Map<String, dynamic> mine) merge,
    Future<void> Function(Map<String, dynamic>) apply, {
    required bool Function(Map<String, dynamic>) empty, // nothing to keep yet
  }) async {
    var (version, data) = await to.doc(token, kind);
    for (var tries = 0; tries < 4; tries++) {
      still();
      final merged = merge(data, mine());
      if (data == null && empty(merged)) return; // nothing here, nothing there
      if (!jsonEquals(merged, mine())) {
        _applying = true;
        try {
          await apply(merged);
        } finally {
          _applying = false;
        }
      }
      if (data != null && jsonEquals(merged, data)) {
        k.versions[kind] = version; // the same on both
        if (data.isNotEmpty) k.reached = true;
        return;
      }
      final (written, newer) = await to.putDoc(token, kind, version, merged);
      still();
      if (written != null) {
        k.versions[kind] = written;
        k.reached = true;
        return;
      }
      (version, data) = newer!; // another phone wrote meanwhile: merged with it, and again
    }
    throw StateError('$kind: changed on the server at each try'); // not copied: the next copy tries again
  }

  /// Before the account is deleted: what the servers keep for it goes. False when one kept something and cannot be
  /// reached (the account then stays, to be deleted again later); Talqin's server gone for [goneAfter] is not waited
  /// for.
  Future<bool> forgetOnServer({bool keepRecordings = false}) async {
    final uid = _uid;
    final token = await account.token();
    if (uid == null || token == null) return false;
    _deleting = uid; // no copy from now on, and the one going on ends first
    _soon?.cancel();
    await _running?.future;
    await _readState(_main, uid);
    await _readState(_second, uid);
    await _readAway();
    var ok = true;
    try {
      await server.forget(token, keepRecordings: keepRecordings);
    } on Object catch (e) {
      debugPrint('sync: forget: $e');
      if (_main.reached && !serverGone) ok = false; // nothing ever kept there, or gone: nothing to wait for
    }
    final second = spare;
    if (ok && second != null) { // (the account staying, the spare stays too)
      try {
        await second.forget(token, keepRecordings: keepRecordings);
      } on Object catch (e) {
        debugPrint('sync: forget the spare: $e');
        if (_second.reached) ok = false;
      }
    }
    if (!ok) _deleting = null; // the account stays (to be deleted again later): copied as before
    return ok;
  }

  /// The account [uid] was deleted: what this phone knew of its copies goes too.
  Future<void> forget(String uid) async {
    for (final k in [_main, _second]) {
      try {
        await _store.remove(_name(k, uid));
      } on Object catch (e) {
        debugPrint('sync: $e');
      }
    }
  }

  Future<void> _readState(_Kept k, String uid) async {
    if (k.of == uid) return;
    k.of = uid;
    k.clear();
    try {
      final text = await _store.read(_name(k, uid));
      if (text == null) return;
      final j = jsonDecode(text) as Map<String, dynamic>;
      k.sent = {...(j['sent'] as List).cast<String>()};
      k.after = j['after'] as int? ?? 0;
      k.versions = (j['versions'] as Map? ?? {}).cast<String, int>();
      k.reached = j['reached'] as bool? ?? false;
      k.done = j['done'] as bool? ?? (k.reached || k.after > 0); // kept before "done" was: copied there if it had any
    } on Object catch (e) {
      debugPrint('sync: could not read: $e');
    }
  }

  Future<void> _writeState(_Kept k, String uid) async {
    try {
      await _store.write(_name(k, uid), jsonEncode(
          {'sent': k.sent.toList(), 'after': k.after, 'versions': k.versions, 'reached': k.reached, 'done': k.done}));
    } on Object catch (e) {
      debugPrint('sync: could not keep: $e');
    }
  }

  Future<void> _readAway() async {
    if (_awayRead) return;
    _awayRead = true;
    try {
      final text = await _store.read('away.json');
      if (text == null) return;
      final j = jsonDecode(text) as Map<String, dynamic>;
      _awaySince = j['since'] as int?;
      _spareAt = j['spare'] as int?;
    } on Object catch (e) {
      debugPrint('sync: could not read: $e');
    }
  }

  Future<void> _writeAway(int? since, int? spareAt) async {
    _awaySince = since;
    _spareAt = spareAt;
    try {
      await _store.write('away.json', jsonEncode({'since': since, 'spare': spareAt}));
    } on Object catch (e) {
      debugPrint('sync: could not keep: $e');
    }
  }

  String _name(_Kept k, String uid) => '${safeName(uid)}${k.suffix}.json';

  void dispose() {
    _soon?.cancel();
    account.removeListener(_follow);
    activity.removeListener(_changed);
    plans.removeListener(_changed);
    wird.removeListener(_changed);
    challenges?.removeListener(_changed);
  }
}

/// The same JSON (maps in any key order: the server's database reorders them).
bool jsonEquals(Object? a, Object? b) {
  if (a is Map && b is Map) {
    return a.length == b.length && a.keys.every((k) => b.containsKey(k) && jsonEquals(a[k], b[k]));
  }
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!jsonEquals(a[i], b[i])) return false;
    }
    return true;
  }
  if (a is num && b is num) return a == b;
  return a == b;
}

/// The account a copy was for is no longer the one here (Sync._copyTo).
class _Left implements Exception {
  const _Left();
}
