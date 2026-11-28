// The Talqin API in the browser (api.dart; api_io.dart on a phone), through fetch. The browser keeps the answers in its
// own cache and asks again with their tags by itself; no file downloads here (the model comes in the ear's worker).
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'api.dart';
import 'settings.dart' show appVersion;

class Api {
  final String base; // like https://core.talqin.app
  final http.Client _http = http.Client();

  Api(this.base);

  /// The full address of an API path (/v1/...), also of one the API itself returned (the streaming model's files).
  Uri uri(String path) => Uri.parse('$base/').resolve(path.startsWith('/') ? path.substring(1) : path);

  /// The WebSocket address of an API path.
  Uri socket(String path) {
    final u = uri(path);
    return u.replace(scheme: u.scheme == 'https' ? 'wss' : 'ws');
  }

  /// GET a JSON answer as text; null when it still has [etag] (the browser asks with it itself, from its cache).
  Future<Answer?> get(String path, {String? etag, Duration timeout = const Duration(seconds: 20)}) async {
    try {
      final res = await _http.get(uri(path), headers: {appHeader: appVersion}).timeout(timeout * 3);
      if (res.statusCode != 200) throw ApiError('GET $path', res.statusCode);
      final tag = res.headers['etag'];
      if (etag != null && tag == etag) return null;
      return (body: utf8.decode(res.bodyBytes), etag: tag);
    } on ApiError {
      rethrow;
    } on Object catch (e) {
      throw ApiError('GET $path: $e');
    }
  }

  Future<Object?> getJson(String path) async => jsonDecode((await get(path))!.body);

  /// A JSON request as the signed-in reader ([token]: their Firebase ID token): the answer's status and its JSON.
  Future<(int, Object?)> send(String method, String path, {Object? body, String? token}) async {
    try {
      final req = http.Request(method, uri(path));
      req.headers[appHeader] = appVersion;
      if (token != null) {
        req.headers['Authorization'] = 'Bearer $token';
        req.headers.addAll(ThisDevice.headers);
      }
      if (body != null) {
        req.headers['Content-Type'] = 'application/json';
        req.body = jsonEncode(body);
      }
      final res = await http.Response.fromStream(await _http.send(req).timeout(const Duration(seconds: 30)));
      final text = utf8.decode(res.bodyBytes);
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
    try {
      final req = http.MultipartRequest(method, uri(path))
        ..fields.addAll(fields)
        ..files.add(http.MultipartFile.fromBytes(fileField, bytes, filename: filename));
      req.headers[appHeader] = appVersion;
      if (token != null) {
        req.headers['Authorization'] = 'Bearer $token';
        req.headers.addAll(ThisDevice.headers);
      }
      final res = await http.Response.fromStream(await _http.send(req).timeout(const Duration(minutes: 5)));
      final text = utf8.decode(res.bodyBytes);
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
      final res = await _http.get(uri(path), headers: {
        appHeader: appVersion,
        if (token != null) 'Authorization': 'Bearer $token',
        if (token != null) ...ThisDevice.headers,
      }).timeout(const Duration(seconds: 30));
      if (res.statusCode != 200) throw ApiError('GET $path', res.statusCode);
      return res.bodyBytes;
    } on ApiError {
      rethrow;
    } on Object catch (e) {
      throw ApiError('GET $path: $e');
    }
  }

  void close() => _http.close();
}
