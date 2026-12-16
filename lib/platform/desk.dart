// A computer's app (Windows; later Linux), installed on it: not a phone's, not a browser's.
import 'package:flutter/foundation.dart';

bool get onDesk =>
    !kIsWeb && (defaultTargetPlatform == TargetPlatform.windows || defaultTargetPlatform == TargetPlatform.linux);

/// Whether the app can remind at a set time here: not in a browser, nor on Linux (nothing there waits while it is closed).
bool get canRemind => !kIsWeb && defaultTargetPlatform != TargetPlatform.linux;

/// Its name for the servers (updates, devices): windows, linux.
String get deskName => defaultTargetPlatform == TargetPlatform.windows ? 'windows' : 'linux';
