// The signed-in reader's progress, copied to the server (talqin-api's accounts.py: docs/protocol.md), so it is there
// on a new phone and goes with the account: the recitations (each sent once; another phone's brought here), and the
// plans, the daily wird, the bookmarks and their choices about their recitations (documents: the server keeps a
// version, a phone writes only over the version it read, else merges the newer one and writes again). Done when the reader signs in or the app comes back, and a few seconds
// after a change; when the server cannot be reached, quietly again the next time. Kept for each account in
// sync/<uid>.json: which recitations the server has, how far its recitations were read, the documents' versions.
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
import 'device_place.dart';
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
    if (status == 403) throw const SyncLocked();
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
    if (status == 403) throw const SyncLocked();
    if (status != 200) throw SyncError('PUT /v1/me/docs/$kind: $status');
    return ((json as Map<String, dynamic>)['version'] as int, null);
  }

  @override
  Future<void> forget(String token, {bool keepRecordings = false}) =>
      _ok('DELETE', '/v1/me?recordings=${keepRecordings ? 'keep' : 'delete'}', token);
}

/// The reader's plan does not open this (403 "plan"): not copied, the rest is.
class SyncLocked implements Exception {
  const SyncLocked();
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
  final Directory? dir; // the tests' folder (else the app's own)
  late final Store _store = dir != null ? Store.at(dir!) : Store.app('sync');
  final Duration wait; // after a change, before copying (more changes come together)
  final bool enabled; // false: nothing copied (the screen tests)
  final bool Function(String feature) allowed; // the reader's plan opens it (recitations: statistics, ...)

  String? _uid;
  Set<String> _sent = {}; // recitations the server has
  int _after = 0; // the server's recitations read up to here
  Map<String, int> _versions = {}; // the documents' versions last read or written
  bool _reached = false; // the server has kept something of this account (so a deletion must reach it)
  Timer? _soon;
  Future<void>? _running;
  bool _again = false;
  bool _applying = false; // this phone's stores taking the server's: no copying back of it
  String? _deleting; // the account being deleted: nothing more copied for it (a copy after would make it again)
  DateTime? lastDone; // the last time all was copied
  VoidCallback? onDone; // ...told each time

  Sync({required this.account, required this.activity, required this.plans, required this.wird, required this.server,
      this.bookmarks, this.reader, this.challenges, this.dir, this.wait = const Duration(seconds: 5), this.enabled = true,
      bool Function(String)? allowed})
      : allowed = allowed ?? _everything {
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
    _deleting = null;
    _sent = {};
    _after = 0;
    _versions = {};
    _reached = false;
    if (uid != null) soon(Duration.zero); // signed in: what the server has comes here (a new phone)
  }

  void _changed() {
    if (!_applying && _uid != null) soon();
  }

  /// This device's place in the account (device_place.dart). A new phone while another one holds the account: the
  /// copy at signing in is refused until the reader goes on here, then it is done at once (not at the next return to
  /// the app).
  void follow(DevicePlace place) {
    var was = place.state;
    place.addListener(() {
      final now = place.state;
      if (now == PlaceState.held && was == PlaceState.asking && _uid != null) soon(Duration.zero);
      was = now;
    });
  }

  /// A copy in a moment.
  void soon([Duration? after]) {
    if (!enabled) return;
    _soon?.cancel();
    _soon = Timer(after ?? wait, () => now());
  }

  /// A copy now (after the one going on, if any): the server and this phone both have everything after it.
  Future<void> now() async {
    if (_running != null) {
      _again = true;
      return _running;
    }
    _running = _copy();
    try {
      await _running;
    } finally {
      _running = null;
    }
    if (_again) {
      _again = false;
      await now();
    }
  }

  Future<void> _copy() async {
    final uid = _uid;
    if (uid == null || uid == _deleting) return;
    await Future.wait([activity.ready, plans.ready, ?bookmarks?.ready]);
    await _readState(uid);
    final token = await account.token();
    if (token == null || _uid != uid || uid == _deleting) return;
    // first, alone: the reader's choices (a new install asks nothing they answered on another one)
    final choices = reader;
    if (choices != null) {
      try {
        await _doc(token, 'reader', choices.toDoc, (server, mine) {
          final s = server == null ? 0 : server['updated'] as int? ?? 0;
          return s > (mine['updated'] as int? ?? 0) ? server! : mine;
        }, choices.applyDoc, empty: (d) => (d['updated'] as int? ?? 0) == 0);
        if (_uid == uid) choices.accountRead(uid);
      } on Object catch (e) {
        debugPrint('sync: reader: $e'); // no server, no internet: next time (asked here meanwhile, after a wait)
      }
    }
    try {
      // this phone's recitations the server has not, then the server's this phone has not
      await _part('statistics', () async {
        final mine = [for (final s in activity.sessions) if (!_sent.contains(s.id)) s];
        for (var i = 0; i < mine.length; i += 500) {
          final batch = mine.sublist(i, i + 500 > mine.length ? mine.length : i + 500);
          await server.addSessions(token, [for (final s in batch) s.toJson()]);
          _sent.addAll(batch.map((s) => s.id));
          _reached = true;
        }
        var more = true;
        while (more && _uid == uid) {
          final (list, after, more_) = await server.sessions(token, _after);
          more = more_;
          final got = [for (final j in list) Session.fromJson(j)].whereType<Session>().toList();
          _sent.addAll(got.map((s) => s.id));
          _applying = true;
          try {
            await activity.addAll(got);
          } finally {
            _applying = false;
          }
          _after = after;
        }
      });
      // the documents: each merged with the server's when it changed there, and written when this phone's differs
      await _part('memorization', () => _doc(token, 'plans', () => plans.toDoc(), (server, mine) => mergePlanDocs(mine, server),
          (d) => plans.applyDoc(d),
          empty: (d) => (d['plans'] as List).isEmpty && (d['badges'] as Map).isEmpty && (d['deleted'] as Map).isEmpty));
      await _part('wird', () => _doc(token, 'wird', () => wird.toDoc(), (server, mine) {
        final s = server == null ? 0 : server['updated'] as int? ?? 0;
        return s > (mine['updated'] as int? ?? 0) ? server! : mine;
      }, (d) async => wird.applyDoc(d), empty: (d) => (d['updated'] as int? ?? 0) == 0));
      final marks = bookmarks;
      if (marks != null) {
        await _doc(token, 'bookmarks', marks.toDoc, (server, mine) => mergeBookmarkDocs(mine, server), marks.applyDoc,
            empty: (d) => (d['marks'] as List).isEmpty && (d['deleted'] as Map).isEmpty);
      }
      final games = challenges;
      if (games != null) {
        await _part('challenges', () => _doc(token, 'challenges', games.toDoc,
            (server, mine) => mergeChallengeDocs(mine, server), (d) async => games.applyDoc(d),
            empty: (d) => (d['updated'] as int? ?? 0) == 0));
      }
      lastDone = DateTime.now();
      onDone?.call();
    } on Object catch (e) {
      debugPrint('sync: $e'); // no server, no internet: next time
    } finally {
      if (_uid == uid) await _writeState(uid);
    }
  }

  /// One part of the copy, when the reader's plan opens it (else, or when the server says so, it waits).
  Future<void> _part(String feature, Future<void> Function() copy) async {
    if (!allowed(feature)) return;
    try {
      await copy();
    } on SyncLocked {
      // not in this plan (the server says): the rest is copied
    }
  }

  static bool _everything(String feature) => true;

  Future<void> _doc(
    String token,
    String kind,
    Map<String, dynamic> Function() mine,
    Map<String, dynamic> Function(Map<String, dynamic>? server, Map<String, dynamic> mine) merge,
    Future<void> Function(Map<String, dynamic>) apply, {
    required bool Function(Map<String, dynamic>) empty, // nothing to keep yet
  }) async {
    var (version, data) = await server.doc(token, kind);
    for (var tries = 0; tries < 4; tries++) {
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
        _versions[kind] = version; // the same on both
        if (data.isNotEmpty) _reached = true;
        return;
      }
      final (written, newer) = await server.putDoc(token, kind, version, merged);
      if (written != null) {
        _versions[kind] = written;
        _reached = true;
        return;
      }
      (version, data) = newer!; // another phone wrote meanwhile: merged with it, and again
    }
  }

  /// Before the account is deleted: what the server keeps for it goes. False when the server kept something and
  /// cannot be reached (the account then stays, to be deleted again later).
  Future<bool> forgetOnServer({bool keepRecordings = false}) async {
    final uid = _uid;
    final token = await account.token();
    if (uid == null || token == null) return false;
    _deleting = uid; // no copy from now on, and the one going on ends first
    _soon?.cancel();
    await _running;
    await _readState(uid);
    try {
      await server.forget(token, keepRecordings: keepRecordings);
      return true;
    } on Object catch (e) {
      debugPrint('sync: forget: $e');
      if (_reached) _deleting = null; // the account stays (to be deleted again later): copied as before
      return !_reached; // nothing ever kept there: nothing to delete
    }
  }

  /// The account [uid] was deleted: what this phone knew of its copies goes too.
  Future<void> forget(String uid) async {
    try {
      await _store.remove(_name(uid));
    } on Object catch (e) {
      debugPrint('sync: $e');
    }
  }

  String? _stateOf; // whose state is read

  Future<void> _readState(String uid) async {
    if (_stateOf == uid) return;
    _stateOf = uid;
    try {
      final text = await _store.read(_name(uid));
      if (text == null) return;
      final j = jsonDecode(text) as Map<String, dynamic>;
      _sent = {...(j['sent'] as List).cast<String>()};
      _after = j['after'] as int? ?? 0;
      _versions = (j['versions'] as Map? ?? {}).cast<String, int>();
      _reached = j['reached'] as bool? ?? false;
    } on Object catch (e) {
      debugPrint('sync: could not read: $e');
    }
  }

  Future<void> _writeState(String uid) async {
    try {
      await _store.write(
          _name(uid), jsonEncode({'sent': _sent.toList(), 'after': _after, 'versions': _versions, 'reached': _reached}));
    } on Object catch (e) {
      debugPrint('sync: could not keep: $e');
    }
  }

  String _name(String uid) => '${safeName(uid)}.json';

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
