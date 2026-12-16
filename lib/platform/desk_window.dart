// The app's window on a computer: the whole screen, and back; its notifications made known to Windows
// (windows/runner/flutter_window.cpp).
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'desk.dart';

const _channel = MethodChannel('talqin/window');

/// The window fills the screen now: a computer's app, or a browser showing the app alone (fullscreen_web.dart).
final windowFull = ValueNotifier<bool>(false);

Future<void> setWindowFull(bool full) async {
  if (!onDesk || full == windowFull.value) return;
  try {
    await _channel.invokeMethod<void>('fullscreen', full);
    windowFull.value = full;
  } on Object catch (e) {
    debugPrint('window: $e'); // a system whose window cannot (its own button still can)
  }
}

/// Windows: the app made known to it, so that the reminders it plans are shown and open it (windows/runner/notices.cpp).
Future<void> deskNoticesKnown() => _tell('notices');

/// Windows: the window in front (a reminder was clicked).
Future<void> deskToFront() => _tell('front');

Future<void> _tell(String what) async {
  if (!onDesk || defaultTargetPlatform != TargetPlatform.windows) return;
  try {
    await _channel.invokeMethod<void>(what);
  } on Object catch (e) {
    debugPrint('window: $e');
  }
}
