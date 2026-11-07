// Link on a phone: dart:io's WebSocket, pinged so a quiet connection stays open.
import 'dart:async';
import 'dart:io';

import 'socket.dart';

Future<Link> connect(Uri uri) async => _IoLink(await WebSocket.connect(uri.toString())
  ..pingInterval = const Duration(seconds: 10));

class _IoLink implements Link {
  final WebSocket _ws;

  _IoLink(this._ws);

  @override
  bool get open => _ws.readyState == WebSocket.open;

  @override
  void add(Object data) => _ws.add(data);

  @override
  StreamSubscription<dynamic> listen(void Function(dynamic data) onData, {void Function()? onDone}) =>
      _ws.listen(onData, onDone: onDone, onError: (_) {}, cancelOnError: false);

  @override
  Future<void> close() => _ws.close();
}
