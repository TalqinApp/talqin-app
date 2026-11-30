// The Talqin API on a phone (api.dart; api_web.dart on the web): its addresses, JSON answers (with their ETag, so what
// the phone has already is not sent again), file downloads, and the signed-in reader's requests (sync.dart).
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'api.dart';
import 'settings.dart' show appVersion;
import 'storage.dart';

class Api {
  final String base; // like http://localhost:8000
  final HttpClient _http = HttpClient()
    ..connectionTimeout = const Duration(seconds: 8)
    ..idleTimeout = const Duration(seconds: 15)
    ..autoUncompress = true;

  Api(this.base);

  /// The full address of an API path (/v1/...), also of one the API itself returned (the streaming model's files).
  Uri uri(String path) => Uri.parse('$base/').resolve(path.startsWith('/') ? path.substring(1) : path);

  /// The WebSocket address of an API path.
  Uri socket(String path) {
    final u = uri(path);
    return u.replace(scheme: u.scheme == 'https' ? 'wss' : 'ws');
  }

  /// GET a JSON answer as text; null when [etag] is still current (304: the phone has it already).
  Future<Answer?> get(String path, {String? etag, Duration timeout = const Duration(seconds: 20)}) async {
    try {
      final req = await _http.getUrl(uri(path)).timeout(timeout);
      req.headers.set(HttpHeaders.acceptEncodingHeader, 'gzip');
      req.headers.set(appHeader, appVersion);
      if (etag != null) req.headers.set(HttpHeaders.ifNoneMatchHeader, etag);
      final res = await req.close().timeout(timeout);
      if (res.statusCode == HttpStatus.notModified) {
        await res.drain<void>();
        return null;
      }
      final body = await res.transform(utf8.decoder).join().timeout(timeout * 3);
      if (res.statusCode != HttpStatus.ok) throw ApiError('GET $path', res.statusCode);
      return (body: body, etag: res.headers.value(HttpHeaders.etagHeader));
    } on ApiError {
      rethrow;
    } on Object catch (e) {
      throw ApiError('GET $path: $e');
    }
  }

  Future<Object?> getJson(String path) async => jsonDecode((await get(path))!.body);

  /// Downloads [path] into [dest] (through a .part file, so a cut download never looks finished).
  Future<void> download(String path, File dest, {void Function(int got, int total)? progress}) async {
    final part = File('${dest.path}.part');
    try {
      final address = uri(path);
      final req = await _http.getUrl(address).timeout(const Duration(seconds: 20));
      storageHeaders(address).forEach(req.headers.set); // one of Talqin's files (the model): the key Cloudflare asks
      final res = await req.close().timeout(const Duration(seconds: 20));
      if (res.statusCode != HttpStatus.ok) {
        await res.drain<void>();
        throw ApiError('GET $path', res.statusCode);
      }
      final total = res.contentLength;
      final sink = part.openWrite();
      var got = 0;
      await for (final chunk in res.timeout(const Duration(seconds: 30))) {
        sink.add(chunk);
        got += chunk.length;
        progress?.call(got, total);
      }
      await sink.close();
      await part.rename(dest.path);
    } on ApiError {
      rethrow;
    } on Object catch (e) {
      if (await part.exists()) await part.delete();
      throw ApiError('GET $path: $e');
    }
  }

  /// A JSON request as the signed-in reader ([token]: their Firebase ID token): the answer's status and its JSON.
  Future<(int, Object?)> send(String method, String path, {Object? body, String? token}) async {
    try {
      final req = await _http.openUrl(method, uri(path)).timeout(const Duration(seconds: 15));
      req.headers.set(HttpHeaders.acceptEncodingHeader, 'gzip');
      req.headers.set(appHeader, appVersion);
      if (token != null) {
        req.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
        ThisDevice.headers.forEach(req.headers.set);
      }
      if (body != null) {
        req.headers.contentType = ContentType.json;
        req.add(utf8.encode(jsonEncode(body)));
      }
      final res = await req.close().timeout(const Duration(seconds: 30));
      final text = await res.transform(utf8.decoder).join().timeout(const Duration(seconds: 60));
      final json = text.isEmpty ? null : jsonDecode(text);
      if (token != null) ThisDevice.heard(res.statusCode, json);
      return (res.statusCode, json);
    } on Object catch (e) {
      throw ApiError('$method $path: $e');
    }
  }

  /// A form with one file (multipart/form-data), as the signed-in reader: the answer's status and its JSON (or text).
  Future<(int, Object?)> upload(String method, String path,
      {required Map<String, String> fields,
      required String fileField,
      required Uint8List bytes,
      String filename = 'audio.wav',
      String? token}) async {
    final boundary = 'talqin-${DateTime.now().microsecondsSinceEpoch}';
    try {
      final req = await _http.openUrl(method, uri(path)).timeout(const Duration(seconds: 15));
      req.headers.set(appHeader, appVersion);
      if (token != null) {
        req.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
        ThisDevice.headers.forEach(req.headers.set);
      }
      req.headers.contentType = ContentType('multipart', 'form-data', parameters: {'boundary': boundary});
      final head = StringBuffer();
      for (final e in fields.entries) {
        head.write('--$boundary\r\nContent-Disposition: form-data; name="${e.key}"\r\n\r\n${e.value}\r\n');
      }
      head.write('--$boundary\r\nContent-Disposition: form-data; name="$fileField"; '
          'filename="$filename"\r\nContent-Type: application/octet-stream\r\n\r\n');
      final top = utf8.encode(head.toString()), end = utf8.encode('\r\n--$boundary--\r\n');
      req.contentLength = top.length + bytes.length + end.length;
      req.add(top);
      req.add(bytes);
      req.add(end);
      final res = await req.close().timeout(const Duration(minutes: 5));
      final text = await res.transform(utf8.decoder).join().timeout(const Duration(seconds: 60));
      Object? body = text;
      try {
        body = text.isEmpty ? null : jsonDecode(text);
      } on FormatException {
        // not JSON (a proxy's page): kept as text
      }
      if (token != null) ThisDevice.heard(res.statusCode, body);
      return (res.statusCode, body);
    } on Object catch (e) {
      throw ApiError('$method $path: $e');
    }
  }

  /// GET a file as the signed-in reader (a saved mistake's clip): its bytes.
  Future<Uint8List> bytes(String path, {String? token}) async {
    try {
      final req = await _http.getUrl(uri(path)).timeout(const Duration(seconds: 15));
      req.headers.set(appHeader, appVersion);
      if (token != null) {
        req.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
        ThisDevice.headers.forEach(req.headers.set);
      }
      final res = await req.close().timeout(const Duration(seconds: 30));
      final b = BytesBuilder(copy: false);
      await for (final chunk in res.timeout(const Duration(seconds: 30))) {
        b.add(chunk);
      }
      if (res.statusCode != HttpStatus.ok) throw ApiError('GET $path', res.statusCode);
      return b.takeBytes();
    } on ApiError {
      rethrow;
    } on Object catch (e) {
      throw ApiError('GET $path: $e');
    }
  }

  void close() => _http.close(force: true);
}
