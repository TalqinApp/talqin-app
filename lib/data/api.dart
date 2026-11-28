// The Talqin API (talqin-api: docs/protocol.md): its addresses and answers, and the signed-in reader's requests.
// api_io.dart on a phone (dart:io), api_web.dart in the browser (fetch).
export 'api_io.dart' if (dart.library.js_interop) 'api_web.dart';

class ApiError implements Exception {
  final String message;
  final int? status;
  ApiError(this.message, [this.status]);
  @override
  String toString() => status == null ? message : '$message ($status)';
}

/// Sent with every request: the app's version (the server opens what this version knows: mistake checking from 1.3.0).
const appHeader = 'X-Talqin-App';

/// The device the signed-in requests come from: core keeps one phone and one browser at a time for each account
/// (accounts.py), and answers another device 401 "device-replaced" (device_place.dart).
abstract final class ThisDevice {
  static String? id; // the install's random id (Settings.deviceId)
  static String platform = 'android'; // android, ios, web
  static void Function()? onReplaced; // another device took this one's place

  static Map<String, String> get headers => {'X-Talqin-Device': ?id, 'X-Talqin-Platform': platform};

  /// A signed-in request's answer: told when another device took this one's place.
  static void heard(int status, Object? json) {
    if (status == 401 && json is Map && json['detail'] == 'device-replaced') onReplaced?.call();
  }
}

/// A JSON answer, as text (parsed later, off the main thread when it is big), and its tag.
typedef Answer = ({String body, String? etag});
