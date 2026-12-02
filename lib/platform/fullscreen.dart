// Full screen on the Quran page: on a phone only the app's own bars hide (the system's stay), in a browser its own full
// screen (Esc leaves it: onLeft is told) (fullscreen_io.dart, fullscreen_web.dart); [canFullscreen]: a browser that
// can (not an iPhone's: there, the app turns itself sideways, rotation.dart).
export 'fullscreen_io.dart' if (dart.library.js_interop) 'fullscreen_web.dart';
