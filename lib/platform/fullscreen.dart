// Full screen on the Quran page: a phone's status and navigation bars hidden (a swipe shows them for a moment), or the
// browser's own full screen (Esc leaves it: onLeft is told) (fullscreen_io.dart, fullscreen_web.dart).
export 'fullscreen_io.dart' if (dart.library.js_interop) 'fullscreen_web.dart';
