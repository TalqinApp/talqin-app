// The streaming model on this device, following one recitation at a time: in an isolate on a phone (ear_io.dart), in
// a Web Worker in the browser (ear_web.dart). When it cannot run here, or falls behind, the server follows the reciter
// instead.
import 'package:flutter/foundation.dart';

export 'ear_io.dart' if (dart.library.js_interop) 'ear_web.dart';

enum EarKind {
  off, // no streaming model on the server, or turned off in the settings
  loading, // downloading the model (the first time), then starting it
  starting, // the model is on the device: it loads in a few seconds (every time the app opens)
  ready,
  slow, // too slow on this device: the server follows
  error,
}

@immutable
class EarStatus {
  final EarKind kind;
  final int loaded, total; // loading: bytes of the model downloaded so far
  final double speed; // times faster than real time
  final String why;

  const EarStatus(this.kind, {this.loaded = 0, this.total = 0, this.speed = 0, this.why = ''});

  static const off = EarStatus(EarKind.off);
}

const minEarSpeed = 1.5; // times real time: below it the device could not keep up with a reciter
// seconds the device may fall behind the microphone before the server takes over (--dart-define=TALQIN_LAG=0.01 tries it)
final maxEarLagS = double.tryParse(const String.fromEnvironment('TALQIN_LAG')) ?? 1.5;
// trying the server's following while the model loads: --dart-define=TALQIN_EAR_WAIT=15 holds "ready" back 15 s
final earWaitS = int.tryParse(const String.fromEnvironment('TALQIN_EAR_WAIT')) ?? 0;
