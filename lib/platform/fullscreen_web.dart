import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

import 'desk_window.dart' show windowFull;

JSFunction? _onChange;

/// This browser can show a page in full screen (a computer's, an iPad's; not an iPhone's, which has it for videos only:
/// its document has no fullscreenEnabled at all).
bool get canFullscreen {
  try {
    final v = (web.document as JSObject).getProperty<JSAny?>('fullscreenEnabled'.toJS);
    return v != null && v.isA<JSBoolean>() && (v as JSBoolean).toDart;
  } on Object {
    return false;
  }
}

void enterFullscreen(void Function() onLeft) {
  _forget();
  final change = _onChange = ((web.Event _) {
    windowFull.value = web.document.fullscreenElement != null;
    if (!windowFull.value) onLeft(); // Esc, or the browser's own button
  }).toJS;
  web.document.addEventListener('fullscreenchange', change);
  if (web.document.fullscreenElement != null) return; // already
  web.document.documentElement?.requestFullscreen().toDart.catchError((Object e) {
    debugPrint('fullscreen: $e'); // not allowed here: the app's own full screen only
    return null;
  });
}

void _forget() {
  final change = _onChange;
  if (change != null) web.document.removeEventListener('fullscreenchange', change);
  _onChange = null;
}

void leaveFullscreen() {
  _forget();
  if (web.document.fullscreenElement != null) {
    web.document.exitFullscreen().toDart.catchError((Object _) => null);
  }
  windowFull.value = false;
}
