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

/// A JSON answer, as text (parsed later, off the main thread when it is big), and its tag.
typedef Answer = ({String body, String? etag});
