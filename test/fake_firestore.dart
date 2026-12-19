// Firestore's REST API in memory, as lib/data/firestore_sync.dart uses it: documents read and written over the time
// they were read (else 409 or 400 FAILED_PRECONDITION), the write's time set by the server, a query on it, lists and
// deletions; and the rules' "only your own" (403 for another account's).
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:talqin/data/firestore_sync.dart';

/// A sign-in token of [uid] (only its middle part is read).
String tokenOf(String uid) => 'h.${base64Url.encode(utf8.encode(jsonEncode({'user_id': uid})))}.s';

class FakeFirestore {
  final docs = <String, (String, Map<String, dynamic>)>{}; // the path under documents/: its time and fields
  var time = DateTime.utc(2026, 12, 19, 10);
  bool down = false;
  int writes = 0;
  int reads = 0;

  static const root = 'projects/$firebaseProject/databases/(default)/documents';

  String _tick() {
    time = time.add(const Duration(microseconds: 1001));
    return time.toIso8601String();
  }

  String _ms(String stamp) =>
      DateTime.fromMillisecondsSinceEpoch(DateTime.parse(stamp).millisecondsSinceEpoch, isUtc: true).toIso8601String();

  http.Response _json(Object body, [int status = 200]) => http.Response(jsonEncode(body), status);
  http.Response _error(int status, String what) => _json({'error': {'code': status, 'status': what}}, status);

  late final http.Client client = MockClient((r) async {
    if (down) throw http.ClientException('no internet');
    final uid = FirestoreSyncServer.uidOf(r.headers['Authorization']!.substring('Bearer '.length));
    final url = r.url.toString();
    final at = url.indexOf(root);
    if (!url.startsWith('https://firestore.googleapis.com/v1/') || at < 0) return _error(404, 'NOT_FOUND');
    final rest = Uri.decodeFull(url.substring(at + root.length));
    bool own(String path) => path.startsWith('users/$uid/');

    if (r.method == 'GET') {
      final path = rest.substring(1).split('?').first;
      if (!own(path)) return _error(403, 'PERMISSION_DENIED');
      if (path.split('/').length == 4) {
        reads++;
        final d = docs[path];
        if (d == null) return _error(404, 'NOT_FOUND');
        return _json({'name': '$root/$path', 'fields': d.$2, 'updateTime': d.$1});
      }
      final names = [for (final p in docs.keys) if (p.startsWith('$path/')) '$root/$p']..sort();
      final from = int.tryParse(r.url.queryParameters['pageToken'] ?? '') ?? 0;
      final size = int.parse(r.url.queryParameters['pageSize'] ?? '300');
      final page = names.skip(from).take(size).toList();
      reads += page.length;
      return _json({
        'documents': [for (final n in page) {'name': n}],
        if (from + size < names.length) 'nextPageToken': '${from + size}',
      });
    }

    final body = jsonDecode(r.body) as Map<String, dynamic>;
    if (rest == ':commit') {
      final stamp = _tick();
      for (final w in (body['writes'] as List).cast<Map<String, dynamic>>()) {
        final name = (w['delete'] ?? (w['update'] as Map)['name']) as String;
        final path = name.substring(root.length + 1);
        if (!own(path)) return _error(403, 'PERMISSION_DENIED');
        if (w['delete'] != null) {
          docs.remove(path);
          continue;
        }
        final pre = w['currentDocument'] as Map?;
        final have = docs[path];
        if (pre?['exists'] == false && have != null) return _error(409, 'ALREADY_EXISTS');
        if (pre?['updateTime'] != null) {
          if (have == null) return _error(404, 'NOT_FOUND');
          if (have.$1 != pre!['updateTime']) return _error(400, 'FAILED_PRECONDITION');
        }
        final fields = Map<String, dynamic>.of((w['update'] as Map)['fields'] as Map<String, dynamic>);
        for (final t in (w['updateTransforms'] as List? ?? []).cast<Map<String, dynamic>>()) {
          fields[t['fieldPath'] as String] = {'timestampValue': _ms(stamp)};
        }
        docs[path] = (stamp, fields);
        writes++;
      }
      return _json({
        'writeResults': [for (final _ in body['writes'] as List) {'updateTime': stamp}],
        'commitTime': stamp,
      });
    }
    if (rest.endsWith(':runQuery')) {
      final parent = rest.substring(1, rest.length - ':runQuery'.length);
      if (parent != 'users/$uid') return _error(403, 'PERMISSION_DENIED');
      final q = body['structuredQuery'] as Map<String, dynamic>;
      final kind = ((q['from'] as List).first as Map)['collectionId'];
      final f = (q['where'] as Map)['fieldFilter'] as Map;
      final from = DateTime.parse((f['value'] as Map)['timestampValue'] as String);
      DateTime t(Map<String, dynamic> fields) => DateTime.parse((fields['t'] as Map)['timestampValue'] as String);
      final found = [
        for (final MapEntry(key: p, value: d) in docs.entries)
          if (p.startsWith('$parent/$kind/') && d.$2['t'] != null)
            if (f['op'] == 'GREATER_THAN' ? t(d.$2).isAfter(from) : !t(d.$2).isBefore(from)) (p, d),
      ]..sort((a, b) => t(a.$2.$2).compareTo(t(b.$2.$2)));
      final page = found.take(q['limit'] as int).toList();
      reads += page.isEmpty ? 1 : page.length;
      if (page.isEmpty) return _json([{'readTime': time.toIso8601String()}]);
      return _json([
        for (final (p, d) in page) {'document': {'name': '$root/$p', 'fields': d.$2, 'updateTime': d.$1}},
      ]);
    }
    return _error(404, 'NOT_FOUND');
  });

  /// A phone's way to it.
  FirestoreSyncServer server() => FirestoreSyncServer(client: () => _Kept(client));
}

/// The fake's client, not closed by each request (the app closes its own).
class _Kept extends http.BaseClient {
  final http.Client inner;
  _Kept(this.inner);
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) => inner.send(request);
  @override
  void close() {}
}
