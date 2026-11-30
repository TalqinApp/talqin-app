// The shared recordings' parts in a browser: its Cache Storage (browser_parts_web.dart), kept when the tab closes; none
// on a phone (files there: recordings.dart).
export 'browser_parts_io.dart' if (dart.library.js_interop) 'browser_parts_web.dart';
