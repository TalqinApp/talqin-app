// The reader's progress kept in Firebase's Firestore under their own account: the spare copy sync.dart uses when
// Talqin's server cannot be reached for days. Through Firestore's REST API with the reader's own sign-in token, the
// same on every platform (no Firestore package). Who may read and write what: firestore.rules.
//   users/<uid>/docs/<kind>      plans, wird, bookmarks, challenges, reader: the document's JSON in "json"
//   users/<uid>/sessions/<month> the recitations of a month (yyyy-mm): their JSON in "json"; "t" the time of the last
//                                write, Firestore's own (another phone's clock does not matter)
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'sync.dart';

/// The Firebase project of Talqin's sign-in (public: it is in every sign-in page's address).
const firebaseProject = 'talqin-signin';

class FirestoreSyncServer implements SyncServer {
  final http.Client Function() client;
  final String project;
  FirestoreSyncServer({this.client = http.Client.new, this.project = firebaseProject});

  static const _timeout = Duration(seconds: 20);
  static const _api = 'https://firestore.googleapis.com/v1';

  /// Months asked at once.
  static const limit = 50;

  /// The months written in the last minute are read again the next time (two writes a moment apart can show in either
  /// order).
  static const margin = 60000;

  /// A month past this is not kept (about 4,000 recitations: never one reader's).
  static const maxBytes = 900000;

  String get _root => 'projects/$project/databases/(default)/documents';
  final Map<String, String> _stamps = {}; // '<path>@<version>': the document's time, as Firestore wrote it

  /// The account of a sign-in token (its middle part says).
  static String uidOf(String token) {
    final parts = token.split('.');
    if (parts.length != 3) throw const SyncError('firestore: not a sign-in token');
    final j = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1])))) as Map<String, dynamic>;
    final uid = j['user_id'] ?? j['sub'];
    if (uid is! String || uid.isEmpty || uid.contains('/')) throw const SyncError('firestore: no account in the token');
    return uid;
  }

  /// A document's version: its time in microseconds.
  static int versionOf(String stamp) {
    final seconds = DateTime.parse(stamp).millisecondsSinceEpoch ~/ 1000;
    final fraction = RegExp(r'\.(\d+)').firstMatch(stamp)?.group(1) ?? '';
    return seconds * 1000000 + int.parse('${fraction}000000'.substring(0, 6));
  }

  Future<(int, Object?)> _send(String method, String url, String token, [Object? body]) async {
    final c = client();
    try {
      final headers = {'Authorization': 'Bearer $token', if (body != null) 'Content-Type': 'application/json'};
      final uri = Uri.parse(url);
      final r = await (method == 'GET' ? c.get(uri, headers: headers) : c.post(uri, headers: headers, body: jsonEncode(body)))
          .timeout(_timeout);
      Object? json;
      try {
        json = r.body.isEmpty ? null : jsonDecode(r.body);
      } on FormatException {
        json = null;
      }
      return (r.statusCode, json);
    } finally {
      c.close();
    }
  }

  /// A document's time and fields (null, null: none).
  Future<(String?, Map<String, dynamic>?)> _get(String token, String path) async {
    final (status, j) = await _send('GET', '$_api/$_root/$path', token);
    if (status == 404) return (null, null);
    if (status != 200 || j is! Map) throw SyncError('firestore GET $path: $status');
    return (j['updateTime'] as String, (j['fields'] as Map?)?.cast<String, dynamic>() ?? {});
  }

  static Object? _json(Map<String, dynamic>? fields) {
    final v = (fields?['json'] as Map?)?['stringValue'];
    return v is String ? jsonDecode(v) : null;
  }

  /// Written over the document as it was at [stamp] (null: only if there is none): its new time; null when it changed
  /// meanwhile.
  Future<String?> _commit(String token, String path, Object data, {String? stamp, bool time = false}) async {
    final write = {
      'update': {
        'name': '$_root/$path',
        'fields': {'json': {'stringValue': jsonEncode(data)}},
      },
      'currentDocument': stamp == null ? {'exists': false} : {'updateTime': stamp},
      if (time) 'updateTransforms': [{'fieldPath': 't', 'setToServerValue': 'REQUEST_TIME'}],
    };
    final (status, j) = await _send('POST', '$_api/$_root:commit', token, {'writes': [write]});
    if (status == 409 || status == 404) return null; // made, or deleted, meanwhile
    if (status == 400 && j is Map && (j['error'] as Map?)?['status'] == 'FAILED_PRECONDITION') return null;
    if (status != 200 || j is! Map) throw SyncError('firestore write $path: $status');
    return ((j['writeResults'] as List).first as Map)['updateTime'] as String;
  }

  @override
  Future<(int, Map<String, dynamic>?)> doc(String token, String kind) async {
    final path = 'users/${uidOf(token)}/docs/$kind';
    final (stamp, fields) = await _get(token, path);
    if (stamp == null) return (0, null);
    final v = versionOf(stamp);
    _stamps['$path@$v'] = stamp;
    return (v, (_json(fields) as Map?)?.cast<String, dynamic>());
  }

  @override
  Future<(int?, (int, Map<String, dynamic>?)?)> putDoc(
      String token, String kind, int version, Map<String, dynamic> data) async {
    final path = 'users/${uidOf(token)}/docs/$kind';
    final stamp = version == 0 ? null : _stamps['$path@$version'];
    if (version != 0 && stamp == null) return (null, await doc(token, kind)); // not read here: read now
    final written = await _commit(token, path, data, stamp: stamp);
    if (written == null) return (null, await doc(token, kind));
    final v = versionOf(written);
    _stamps['$path@$v'] = written;
    return (v, null);
  }

  @override
  Future<void> addSessions(String token, List<Map<String, dynamic>> sessions) async {
    final uid = uidOf(token);
    final months = <String, List<Map<String, dynamic>>>{};
    for (final s in sessions) {
      final day = s['day'];
      if (day is String && RegExp(r'^\d{4}-\d{2}').hasMatch(day)) (months[day.substring(0, 7)] ??= []).add(s);
    }
    for (final MapEntry(key: month, value: list) in months.entries) {
      final path = 'users/$uid/sessions/$month';
      for (var tries = 0;; tries++) {
        final (stamp, fields) = await _get(token, path);
        final have = [...?(_json(fields) as List?)?.cast<Map<String, dynamic>>()];
        final ids = {for (final s in have) s['id']};
        final fresh = [for (final s in list) if (ids.add(s['id'])) s];
        if (fresh.isEmpty) break;
        final all = [...have, ...fresh];
        if (jsonEncode(all).length > maxBytes) {
          debugPrint('sync: firestore: $month is too big, not kept there');
          break;
        }
        if (await _commit(token, path, all, stamp: stamp, time: true) != null) break;
        if (tries >= 3) throw SyncError('firestore: $path kept changing');
      }
    }
  }

  /// [after]: the time of the last month read, doubled; odd while there are more to read (read on from there exactly,
  /// that one again), even once all were (read again from a minute before, next time). A full page always reads on.
  @override
  Future<(List<Map<String, dynamic>>, int, bool)> sessions(String token, int after) async {
    final uid = uidOf(token);
    final at = after ~/ 2;
    final exact = after.isOdd;
    final from = exact ? at : (at > margin ? at - margin : 0);
    final (status, j) = await _send('POST', '$_api/$_root/users/$uid:runQuery', token, {
      'structuredQuery': {
        'from': [{'collectionId': 'sessions'}],
        'where': {
          'fieldFilter': {
            'field': {'fieldPath': 't'},
            'op': exact ? 'GREATER_THAN_OR_EQUAL' : 'GREATER_THAN',
            'value': {'timestampValue': DateTime.fromMillisecondsSinceEpoch(from, isUtc: true).toIso8601String()},
          },
        },
        'orderBy': [{'field': {'fieldPath': 't'}, 'direction': 'ASCENDING'}],
        'limit': limit,
      },
    });
    if (status != 200 || j is! List) throw SyncError('firestore sessions: $status');
    final got = <Map<String, dynamic>>[];
    int? seen; // the last month's time
    var count = 0;
    for (final r in j) {
      final d = (r as Map)['document'] as Map?;
      if (d == null) continue;
      count++;
      final fields = (d['fields'] as Map).cast<String, dynamic>();
      got.addAll([...?(_json(fields) as List?)?.cast<Map<String, dynamic>>()]);
      final t = DateTime.parse((fields['t'] as Map)['timestampValue'] as String).millisecondsSinceEpoch;
      if (seen == null || t > seen) seen = t;
    }
    if (count == limit && (!exact || seen! > at)) return (got, seen! * 2 + 1, true);
    final last = seen != null && seen > at ? seen : at;
    return (got, last * 2, false);
  }

  @override
  Future<void> forget(String token, {bool keepRecordings = false}) async {
    final uid = uidOf(token);
    for (final kind in ['docs', 'sessions']) {
      String? page;
      final names = <String>[];
      do {
        final (status, j) = await _send('GET',
            '$_api/$_root/users/$uid/$kind?pageSize=300&mask.fieldPaths=t${page == null ? '' : '&pageToken=$page'}', token);
        if (status != 200 || j is! Map) throw SyncError('firestore list $kind: $status');
        names.addAll([for (final d in j['documents'] as List? ?? []) (d as Map)['name'] as String]);
        page = j['nextPageToken'] as String?;
      } while (page != null && page.isNotEmpty);
      for (var i = 0; i < names.length; i += 400) {
        final batch = names.sublist(i, i + 400 > names.length ? names.length : i + 400);
        final (status, _) =
            await _send('POST', '$_api/$_root:commit', token, {'writes': [for (final n in batch) {'delete': n}]});
        if (status != 200) throw SyncError('firestore delete: $status');
      }
    }
  }
}
