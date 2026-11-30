// The Mushafs to read in: the font Mushaf (the text in the King Fahd Complex's Warsh font, laid out by the app: the
// default), and the Dar Al-Maarifah Warsh tajweed Mushaf as its scanned pages (only with --dart-define=TALQIN_MAARIFAH
// =true until the publisher's permission). Every word's box on its page is inside the app (boxes.bin, made by
// tool/make_maarifah_boxes.py); the pages are downloaded one by one from [maarifahImages], kept on the phone, the
// pages around the one read made ready too, or all at once from the settings. The Mushaf being read decides the pages
// everywhere (QuranIndex.usePages): its pages differ from the font Mushaf's on 58 ayat.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';

import 'library.dart';
import 'settings.dart';
import 'storage.dart';

/// The page-image Mushaf is offered (the publisher's written permission first).
const maarifahOn = bool.fromEnvironment('TALQIN_MAARIFAH');

/// Where its pages are (page001.webp ... page604.webp, 1260 x 1929).
final maarifahImages = '$imagesOrigin/maarifah/v1'; // (its host written scrambled: storage.dart)

String maarifahPage(int page) => '$maarifahImages/page${page.toString().padLeft(3, '0')}.webp';

const maarifahBoxes = 'assets/mushafs/maarifah/boxes.bin';

/// One page comes inside the app: the first-run steps show it, and it needs no download.
const maarifahInside = 604;
const maarifahSample = 'assets/mushafs/maarifah/page604.webp';

enum MushafKind { font, maarifah }

/// Every word's boxes on its page, in the page image's pixels: where a tap finds it and the marker is drawn (boxes on
/// a line meet edge to edge, the line's full height), and its ink (a mistake's tint). The basmala's words have none
/// (drawn in the image); 72:16's «وَأَن لَّوِ», one word here, has the two words' boxes joined.
class WordBoxes {
  final int width, height;
  final Uint16List _box; // 8 per word: tap x0 x1 y0 y1, ink x0 x1 y0 y1
  final Uint8List line; // the word's line on its page (0: no box)
  final PageMap pages;
  final List<List<int>> pageWords; // every page's words with a box, in order

  WordBoxes._(this.width, this.height, this._box, this.line, this.pages, this.pageWords);

  bool has(int w) => line[w] != 0;
  Rect tap(int w) => Rect.fromLTRB(_box[w * 8].toDouble(), _box[w * 8 + 2].toDouble(), _box[w * 8 + 1].toDouble(),
      _box[w * 8 + 3].toDouble());
  Rect ink(int w) => Rect.fromLTRB(_box[w * 8 + 4].toDouble(), _box[w * 8 + 6].toDouble(), _box[w * 8 + 5].toDouble(),
      _box[w * 8 + 7].toDouble());

  /// boxes.bin read for [index] (null when it was made for another text: another word count).
  static WordBoxes? parse(ByteData d, QuranIndex index) {
    if (d.lengthInBytes < 20) return null;
    if (String.fromCharCodes([for (var i = 0; i < 4; i++) d.getUint8(i)]) != 'TQBX') return null;
    final width = d.getUint16(6, Endian.little), height = d.getUint16(8, Endian.little);
    final words = d.getUint32(12, Endian.little), count = d.getUint32(16, Endian.little);
    if (d.getUint16(4, Endian.little) != 1 || words != index.length || d.lengthInBytes != 20 + count * 24) return null;
    final box = Uint16List(words * 8), line = Uint8List(words), page = Int16List(words);
    for (var i = 0, o = 20; i < count; i++, o += 24) {
      final w = d.getUint32(o, Endian.little);
      page[w] = d.getUint16(o + 4, Endian.little);
      line[w] = d.getUint8(o + 6);
      for (var k = 0; k < 8; k++) {
        box[w * 8 + k] = d.getUint16(o + 8 + 2 * k, Endian.little);
      }
    }
    // a word without a box (a basmala's) is on the page of the next word that has one (its surah's first ayah)
    for (var w = words - 1, next = page[words - 1]; w >= 0; w--) {
      if (line[w] != 0) {
        next = page[w];
      } else {
        page[w] = next;
      }
    }
    if (page.any((p) => p <= 0)) return null;
    final map = PageMap(page);
    final pageWords = [
      for (var p = 1; p <= map.pageCount; p++)
        [for (var w = map.pageFirst[p - 1]; w >= 0 && w <= map.pageLast[p - 1]; w++) if (line[w] != 0) w],
    ];
    return WordBoxes._(width, height, box, line, map, pageWords);
  }
}

/// The page images on the phone: each downloaded once (through a .part file: whole or not at all), and kept. A
/// download that goes quiet for [idle] is given up and tried once more (a slow or lossy network can stall one
/// without an error); [stopAll] cuts the ones going on at once. The whole Mushaf's download waits while the app is
/// off the screen (the phone cuts a hidden app's network) and goes on when it is back ([appHidden], [appShown]). Page
/// 604 comes inside the app (the first-run steps show it).
class MushafImages {
  final Directory? dir; // the tests' folder (else the app's own)
  final String base; // where the pages are (the tests': a server of their own)
  final Duration idle; // a download quiet this long is given up
  late final HttpClient _http = HttpClient()
    ..connectionTimeout = const Duration(seconds: 15)
    ..idleTimeout = const Duration(seconds: 20);
  final Map<int, Future<File>> _getting = {};
  final Set<HttpClientRequest> _requests = {}; // asked now: cut by [stopAll]
  final Set<void Function(Object)> _cuts = {}; // ...and their answers coming
  String? _path; // the folder, once known: a page already there shows at once
  final ValueNotifier<int?> downloading = ValueNotifier(null); // the whole Mushaf: pages there so far (null: not)
  bool _stop = false;
  bool _shown = true; // the app on the screen
  int _hidings = 0; // times it left the screen
  Completer<void>? _back; // ...waited for
  int _quiet = 0; // the quiet download's run (a new one, or [stopQuiet], ends the one before)

  /// The app left the screen (another app, the screen turned off).
  void appHidden() {
    _shown = false;
    _hidings++;
  }

  /// The app is on the screen again: the whole Mushaf's download goes on.
  void appShown() {
    _shown = true;
    _back?.complete();
    _back = null;
  }

  Future<void> _untilShown() => _shown ? Future.value() : (_back ??= Completer<void>()).future;

  MushafImages({this.dir, String? base, this.idle = const Duration(seconds: 20)}) : base = base ?? maarifahImages;

  Future<Directory> _folder() async {
    final d = dir ?? Directory('${(await getApplicationSupportDirectory()).path}/mushafs/maarifah');
    _path = d.path;
    return d;
  }

  static String _name(int page) => 'page${page.toString().padLeft(3, '0')}.webp';

  /// The page's file when it is on the phone already (known without waiting), else null.
  File? kept(int page) {
    final path = _path;
    if (path == null) return null;
    final f = File('$path/${_name(page)}');
    return f.existsSync() ? f : null;
  }

  /// The page's file, downloaded the first time (asked again meanwhile: the same download).
  Future<File> page(int page) => _getting[page] ??= _get(page).whenComplete(() {
        _getting.remove(page); // not returned: whenComplete would wait for this very future
      });

  Future<File> _get(int page) async {
    final d = await _folder();
    final f = File('${d.path}/${_name(page)}');
    if (await f.exists()) return f;
    await d.create(recursive: true);
    if (page == maarifahInside) {
      final data = await rootBundle.load(maarifahSample);
      await f.writeAsBytes(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes), flush: true);
      return f;
    }
    for (var attempt = 1;; attempt++) {
      try {
        return await _download(page, f);
      } on Object catch (e) {
        debugPrint('mushaf: page $page, attempt $attempt: $e');
        if (attempt >= 2 || _stop) rethrow;
      }
    }
  }

  Future<File> _download(int page, File f) async {
    final watch = Stopwatch()..start();
    final address = Uri.parse('$base/${_name(page)}');
    final req = await _http.getUrl(address);
    storageHeaders(address).forEach(req.headers.set); // the key Cloudflare asks of Talqin's files
    _requests.add(req);
    try {
      final res = await req.close().timeout(idle);
      if (res.statusCode != 200) {
        await res.drain<void>();
        throw HttpException('${res.statusCode}');
      }
      final bytes = await _body(res);
      if (bytes.length < 1024) throw const HttpException('too small');
      final tmp = File('${f.path}.part');
      await tmp.writeAsBytes(bytes, flush: true);
      final done = await tmp.rename(f.path);
      debugPrint('mushaf: page $page in ${watch.elapsedMilliseconds} ms');
      return done;
    } on Object {
      req.abort();
      rethrow;
    } finally {
      _requests.remove(req);
    }
  }

  /// The answer's bytes (a page is a few hundred KB): given up when nothing comes for [idle], or cut by [stopAll].
  Future<Uint8List> _body(HttpClientResponse res) {
    final done = Completer<Uint8List>();
    final bytes = BytesBuilder(copy: false);
    late final StreamSubscription<List<int>> sub;
    Timer? quiet;
    late final void Function(Object) fail;
    void end() {
      quiet?.cancel();
      _cuts.remove(fail);
    }

    fail = (e) {
      end();
      sub.cancel();
      if (!done.isCompleted) done.completeError(e);
    };
    void wait() {
      quiet?.cancel();
      quiet = Timer(idle, () => fail(TimeoutException('nothing came', idle)));
    }

    sub = res.listen((chunk) {
      bytes.add(chunk);
      wait();
    }, onError: fail, onDone: () {
      end();
      if (!done.isCompleted) done.complete(bytes.takeBytes());
    }, cancelOnError: true);
    _cuts.add(fail);
    wait();
    return done.future;
  }

  /// The page downloaded now if it is not there (the pages around the one read), quietly.
  void warm(int page, int pages) {
    if (page < 1 || page > pages || kIsWeb) return;
    this.page(page).catchError((Object e) {
      debugPrint('mushaf: page $page: $e');
      return File('');
    });
  }

  /// Where they are kept, found (a page already there then shows at once).
  Future<void> ready() => _folder();

  /// How many pages are on the phone, and their bytes.
  Future<(int, int)> onPhone() async {
    final d = await _folder();
    if (!await d.exists()) return (0, 0);
    var n = 0, bytes = 0;
    await for (final e in d.list()) {
      if (e is File && e.path.endsWith('.webp')) {
        n++;
        bytes += await e.length();
      }
    }
    return (n, bytes);
  }

  /// Every page, three at a time ([downloading] counts them); stopped by [stopAll] (false), or a page that could
  /// not be had while the app was on the screen all along (thrown: no internet). A page cut while the app was off the
  /// screen is asked again once it is back.
  Future<bool> downloadAll(int pages) async {
    if (downloading.value != null) return false;
    _stop = false;
    var next = 1, done = 0;
    downloading.value = 0;
    Future<void> worker() async {
      while (!_stop && next <= pages) {
        final p = next++;
        for (;;) {
          final hidings = _hidings;
          try {
            await page(p);
            break;
          } on Object {
            if (_stop || (_shown && hidings == _hidings)) rethrow;
            await _untilShown(); // off the screen meanwhile: that page again once the app is back
            if (_stop) rethrow;
          }
        }
        if (!_stop) downloading.value = ++done;
      }
    }

    try {
      await Future.wait([worker(), worker(), worker()], eagerError: true);
      return !_stop;
    } on Object {
      final stopped = _stop;
      stopAll(); // a page could not be had: the others stop too
      if (stopped) return false; // stopped by the reader: the downloads cut
      rethrow;
    } finally {
      downloading.value = null;
    }
  }

  /// Every page not on the phone yet, one at a time and quietly (nothing shown, [downloading] stays null): on any
  /// network (mobile data too), with the app on the screen and [free] (no recitation going on, its sound first); else
  /// it waits, and goes on by itself. A page that fails three times is left (read, it
  /// is asked for then). Ended by [stopQuiet] and [stopAll]. Not in a browser (its pages are not kept).
  /// [online], [wait]: the tests' own network and pace.
  Future<void> fillQuietly(int pages,
      {required bool Function() free, Future<bool> Function()? online, Duration wait = const Duration(seconds: 20)}) async {
    if (kIsWeb) return;
    final run = ++_quiet;
    await _folder();
    final failed = <int, int>{};
    for (var p = 1; p <= pages && run == _quiet;) {
      if (kept(p) != null) {
        p++;
        continue;
      }
      if (!_shown || !free() || !await (online ?? _online)()) {
        await Future<void>.delayed(wait);
        continue;
      }
      try {
        await page(p);
        p++;
        await Future<void>.delayed(const Duration(milliseconds: 200)); // gently: the app's own requests first
      } on Object catch (e) {
        debugPrint('mushaf: quietly, page $p: $e');
        failed[p] = (failed[p] ?? 0) + 1;
        if (failed[p]! >= 3) {
          p++;
        } else {
          await Future<void>.delayed(wait * 3);
        }
      }
    }
    if (run == _quiet) debugPrint('mushaf: quietly, all the pages there');
  }

  /// The quiet download ended (the reader let the pages go).
  void stopQuiet() => _quiet++;

  /// Some network (none: waited for, not tried and failed).
  static Future<bool> _online() async {
    try {
      return !(await Connectivity().checkConnectivity()).every((c) => c == ConnectivityResult.none);
    } on Object {
      return true; // not known: tried (a page that fails is tried again later)
    }
  }

  /// The whole Mushaf's download stopped now: what is going on is cut (the pages already there stay).
  void stopAll() {
    _stop = true;
    _quiet++;
    _back?.complete(); // a download waiting for the app to come back: stopped too
    _back = null;
    for (final cut in _cuts.toList()) {
      cut(const HttpException('stopped'));
    }
    for (final r in _requests.toList()) {
      r.abort();
    }
  }

  /// Every page let go (the settings): each is downloaded again when read (but page 604, inside the app).
  Future<void> clear() async {
    final d = await _folder();
    if (await d.exists()) await d.delete(recursive: true);
  }
}

/// The Mushaf being read: the reader's choice, the page-image one only when it is offered and its boxes fit the
/// text. The index's pages follow it.
class Mushafs extends ChangeNotifier {
  final Settings settings;
  final Library library;
  final MushafImages images;
  WordBoxes? _boxes;
  QuranIndex? _boxesOf; // the text they were read for (null when they did not fit it)
  bool _loading = false;

  Mushafs(this.settings, this.library, {MushafImages? images}) : images = images ?? MushafImages() {
    settings.addListener(_apply);
    library.addListener(_apply);
    _apply();
  }

  /// The reader's choice: the page-image Mushaf when it is offered, unless they chose the font one.
  MushafKind get chosen =>
      maarifahOn && settings.mushaf != MushafKind.font.name ? MushafKind.maarifah : MushafKind.font;

  /// The Mushaf being read now: the page-image one once its boxes are read.
  MushafKind get current => chosen == MushafKind.maarifah && boxes != null ? MushafKind.maarifah : MushafKind.font;

  /// The page-image Mushaf's boxes, for the text being read (null until read, or when they do not fit it).
  WordBoxes? get boxes => _boxesOf == library.index ? _boxes : null;

  /// For the tests: boxes read already.
  @visibleForTesting
  void debugUse(WordBoxes b, QuranIndex index) {
    _boxes = b;
    _boxesOf = index;
    _apply();
  }

  /// The page-image Mushaf's boxes, read now if they were not (a plan's lessons learned in it, whatever Mushaf the
  /// Quran page shows); null when it is not offered, or they do not fit the text.
  Future<WordBoxes?> loadBoxes() async {
    final index = library.index;
    if (!maarifahOn || index == null) return null;
    await _read(index);
    return boxes;
  }

  Future<void> _read(QuranIndex index) async {
    while (_loading) {
      await Future<void>.delayed(const Duration(milliseconds: 50)); // read once, by whoever asked first
    }
    if (_boxesOf == index) return;
    _loading = true;
    try {
      if (!kIsWeb) await images.ready();
      final b = WordBoxes.parse(await rootBundle.load(maarifahBoxes), index);
      if (b == null) debugPrint('mushaf: the page-image Mushaf\'s boxes do not fit this text');
      _boxes = b;
    } on Object catch (e) {
      debugPrint('mushaf: $e');
      _boxes = null;
    } finally {
      _boxesOf = index; // tried for this text (not again at every change of a setting)
      _loading = false;
    }
  }

  Future<void> _apply() async {
    final index = library.index;
    if (index == null) return;
    if (chosen == MushafKind.maarifah) await _read(index);
    final pages = current == MushafKind.maarifah ? boxes!.pages : null;
    if (index.pages != (pages ?? index.fontPages)) {
      index.usePages(pages);
      notifyListeners();
    }
  }

  @override
  void dispose() {
    settings.removeListener(_apply);
    library.removeListener(_apply);
    super.dispose();
  }
}
