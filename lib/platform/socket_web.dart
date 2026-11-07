// Link on the web: the browser's WebSocket (its binary messages as bytes).
import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'socket.dart';

Future<Link> connect(Uri uri) {
  final ws = web.WebSocket(uri.toString())..binaryType = 'arraybuffer';
  final link = _WebLink(ws);
  final opened = Completer<Link>();
  ws.onopen = ((web.Event _) {
    if (!opened.isCompleted) opened.complete(link);
  }).toJS;
  ws.onerror = ((web.Event _) {
    if (!opened.isCompleted) opened.completeError(StateError('the connection could not be opened'));
  }).toJS;
  ws.onmessage = ((web.MessageEvent e) {
    final d = e.data;
    link._messages.add(d.isA<JSString>() ? (d as JSString).toDart : (d as JSArrayBuffer).toDart.asUint8List());
  }).toJS;
  ws.onclose = ((web.CloseEvent _) {
    if (!opened.isCompleted) opened.completeError(StateError('the connection closed'));
    link._messages.close();
  }).toJS;
  return opened.future;
}

class _WebLink implements Link {
  final web.WebSocket _ws;
  final _messages = StreamController<dynamic>();

  _WebLink(this._ws);

  @override
  bool get open => _ws.readyState == web.WebSocket.OPEN;

  @override
  void add(Object data) {
    if (data is String) {
      _ws.send(data.toJS);
    } else if (data is Uint8List) {
      _ws.send(data.toJS);
    } else if (data is List<int>) {
      _ws.send(Uint8List.fromList(data).toJS);
    }
  }

  @override
  StreamSubscription<dynamic> listen(void Function(dynamic data) onData, {void Function()? onDone}) =>
      _messages.stream.listen(onData, onDone: onDone, onError: (_) {}, cancelOnError: false);

  @override
  Future<void> close() async => _ws.close();
}
