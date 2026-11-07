// A WebSocket to the server (a recitation followed or judged there): dart:io's on a phone, the browser's on the web
// (socket_io.dart, socket_web.dart).
import 'dart:async';

import 'socket_io.dart' if (dart.library.js_interop) 'socket_web.dart' as impl;

abstract class Link {
  static Future<Link> connect(Uri uri) => impl.connect(uri);

  bool get open;

  /// A text (String) or binary (bytes) message.
  void add(Object data);

  /// The server's messages (text as String, binary as bytes), then [onDone] when the connection is gone.
  StreamSubscription<dynamic> listen(void Function(dynamic data) onData, {void Function()? onDone});

  Future<void> close();
}
