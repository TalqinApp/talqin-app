// A short vibration for an event (start, stop, place found, a mistake), as strong as the event. On Android the
// vibrator itself (MainActivity.kt): many phones play nothing for the system's haptic effects. Elsewhere Flutter's
// (nothing in a browser or on a computer).
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../platform/desk.dart';

enum Buzz { tick, light, medium, heavy }

const _channel = MethodChannel('talqin/vibrate');

Future<void> buzz(Buzz b) async {
  try {
    if (kIsWeb || onDesk) return;
    if (Platform.isAndroid) {
      final (ms, amplitude) = switch (b) {
        Buzz.tick => (12, 70),
        Buzz.light => (20, 110),
        Buzz.medium => (35, 170),
        Buzz.heavy => (60, 255),
      };
      await _channel.invokeMethod<void>('vibrate', {'ms': ms, 'amplitude': amplitude});
    } else {
      await switch (b) {
        Buzz.tick => HapticFeedback.selectionClick(),
        Buzz.light => HapticFeedback.lightImpact(),
        Buzz.medium => HapticFeedback.mediumImpact(),
        Buzz.heavy => HapticFeedback.heavyImpact(),
      };
    }
  } on Object {
    // no vibrator: nothing to feel
  }
}
