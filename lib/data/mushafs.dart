// The Mushafs to read in: the font Mushaf (the text in the King Fahd Complex's Warsh font, laid out by the app), and
// some as their scanned pages. The Warsh 6236 one (github.com/QuranHub/quran-pages-images, ayat/warsh: a Mashriqi
// Warsh Mushaf, its ayat counted the Kufan way, its publisher unknown) comes inside the app, the text alone: the app
// draws its frame round it, the hizb, the juz and the page in its cartouches. Two more are ready but not offered: the
// Shathili Mushaf (the Algerian Warsh scans of github.com/neon-x-hub/mushaf-shathili, Kufan too), only with
// --dart-define=TALQIN_SHATHILI=true, until a sound copy of it is found (its pages are not on Talqin's files yet:
// tool/make_shathili_pages.sh, then upload to [ImageMushaf.folder]); and the Dar Al-Maarifah Warsh tajweed Mushaf,
// only with --dart-define=TALQIN_MAARIFAH=true, until the publisher's written permission. Every word's box on its page
// is inside the app (boxes.bin, made by tool/make_maarifah_boxes.py and tool/make_kufan_boxes.py), keyed by the app's
// own words: a Kufan Mushaf's count only shows in the numbers printed on its pages (following, the reciters, the tafsir
// go by the words, the Madani count of the Warsh texts). The pages of those not inside the app are downloaded one by
// one from Talqin's files, kept on the phone, the pages around the one read made ready too, or all at once from the
// settings. The Mushaf being read decides the pages everywhere (QuranIndex.usePages).
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Rect, Size;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';

import '../platform/online.dart';
import 'library.dart';
import 'kfqc_ink.dart';
import 'warsh6236_ink.dart';
import 'settings.dart';
import 'storage.dart';

/// The Dar Al-Maarifah Mushaf is offered (the publisher's written permission first).
const maarifahOn = bool.fromEnvironment('TALQIN_MAARIFAH');

/// The Shathili Mushaf is offered (a sound copy of it first; its pages uploaded).
const shathiliOn = bool.fromEnvironment('TALQIN_SHATHILI');

enum MushafKind {
  font,
  maarifah,
  shathili,
  warsh6236,
  kfqc;

  /// Read as its scanned pages (not the font).
  bool get images => this != font;

  /// The reader can choose it in this build.
  bool get offered => switch (this) { maarifah => maarifahOn, shathili => shathiliOn, _ => true };

  /// Its ayat counted the Kufan way ([Library.kufan]: 6,236), as printed on its pages.
  bool get kufan => this == shathili || this == warsh6236;

  /// Its pages' Mushaf (null: the font one).
  ImageMushaf? get pages => imageMushafs[this];

  /// A plan's or a setting's name for it (an unknown one: none).
  static MushafKind? named(String? name) => values.where((k) => k.name == name).firstOrNull;
}

/// A Mushaf read as its scanned pages: where they are (page001.webp ..., [width] x [height]), how many, its word
/// boxes, the page that comes inside the app (the first-run steps and the settings show it; no download), whether
/// it is printed in tajweed colours (black ink is made from them; the other is black already), and its text inside
/// the frame (the text alone: the frame and the colours' key left out; pages 1 and 2, all ornament, [opening]: inside
/// their outer border, from the surah's title on). [cut]: its pages are the text alone, and the scans' frame is drawn
/// round them by the app ([frame], [frameText]: where the text goes in it), but on pages 1 and 2 (whole, their own
/// ornament): a frame with [cartouches] (the hizb, the juz, the page written in them), in its colours; else its ink
/// alone, open at the bottom (its page and juz there, on white). [bundled]: every page inside the app ([asset]).
/// [ink]: its pictures are the ink alone, one colour (the page drawn light on dark in the dark theme: paper.dart).
class ImageMushaf {
  final MushafKind kind;
  final String folder, dir; // on Talqin's files (under imagesOrigin), on the phone
  final int pages, inside;
  final String boxes, sample;
  final bool colors;
  final Rect textArea, opening;
  final bool cut, bundled, ink;
  final String? frame; // the frame's picture, as big as the page with it (no [cartouches]: its ink in the alpha)
  final Rect frameText; // ...the page's place in it (its pixels)
  final Size frameSize; // ...its size
  final Cartouches? cartouches; // ...where the hizb, the juz and the page are written (its pixels)
  final List<(double, double)> openingSides; // pages 1 and 2 (whole): inside their frame's inner lines, across
  final List<(int, int, int, int)>? shown; // each page's part shown without the frame (pages 1 and 2: with it too)
  const ImageMushaf(this.kind,
      {required this.folder,
      required this.dir,
      required this.pages,
      required this.inside,
      required this.boxes,
      required this.sample,
      required this.colors,
      required this.textArea,
      required this.opening,
      this.cut = false,
      this.bundled = false,
      this.ink = false,
      this.frame,
      this.frameText = Rect.zero,
      this.frameSize = Size.zero,
      this.cartouches,
      this.openingSides = const [],
      this.shown});

  /// [page]'s picture inside the app ([bundled]).
  String asset(int page) => 'assets/mushafs/$dir/pages/page${page.toString().padLeft(3, '0')}.webp';

  /// The frame is drawn round [page] (pages 1 and 2 have their own).
  bool framed(int page) => frame != null && page > 2;

  /// [page]'s frame has its page, hizb and juz in it (none under it).
  bool labelled(int page) => framed(page) && cartouches != null;

  /// Where [page] is: on Talqin's own host (written scrambled), or its copy on Hugging Face when that one does not
  /// answer (storage.dart).
  String page(int page) => imageFiles.at(pagePath(page));

  /// [page]'s file under the hosts.
  String pagePath(int page) => '$folder/page${page.toString().padLeft(3, '0')}.webp';
}

/// Where a frame's hizb, juz and page are written.
class Cartouches {
  final Rect hizb, juz, page;
  const Cartouches({required this.hizb, required this.juz, required this.page});
}

const imageMushafs = {
  MushafKind.maarifah: ImageMushaf(MushafKind.maarifah,
      folder: 'maarifah/v1',
      dir: 'maarifah',
      pages: 604,
      inside: 604,
      boxes: 'assets/mushafs/maarifah/boxes.bin',
      sample: 'assets/mushafs/maarifah/page604.webp',
      colors: true,
      // under the surah and hizb labels, above the colours' key, inside the thin line beside the text
      textArea: Rect.fromLTRB(36, 57, 1222, 1830),
      opening: Rect.fromLTRB(233, 300, 1028, 1482)),
  // its pages: the scans' text alone (inside their lines round the page, x 48-1441 y 49-2161 of the 1488 x 2207
  // scans), 1000 px wide; pages 1 and 2 whole, white above and below to the same 1000 x 1516
  // (tool/make_shathili_pages.sh, to be uploaded to al-shazly/v2: al-shazly/v1 has the scans themselves); the frame,
  // a scan's own (page 193, its bottom side left out), drawn round the others
  MushafKind.shathili: ImageMushaf(MushafKind.shathili,
      folder: 'al-shazly/v2',
      dir: 'shathili',
      pages: 606,
      inside: 606,
      boxes: 'assets/mushafs/shathili/boxes.bin',
      sample: 'assets/mushafs/shathili/page606.webp',
      colors: false,
      textArea: Rect.fromLTRB(0, 0, 1000, 1516),
      opening: Rect.fromLTRB(67, 79, 936, 1436),
      cut: true,
      frame: 'assets/mushafs/shathili/frame.webp',
      frameText: Rect.fromLTRB(34.45, 35.17, 1034.45, 1551.17),
      frameSize: Size(1068, 1551.17),
      openingSides: [(96, 914), (96, 914)]),
  // its pages inside the app (tool/make_warsh6236_mushaf.py): pages 3-604 the text alone (inside the frame's lines),
  // 552 x 934 as on the 620 x 1005 scans, shown to their ink (warsh6236_ink.dart); pages 1 and 2 their surah's title
  // and text inside their red lines (the ornament left out), 552 wide, shown so with the frame too; the frame, the
  // scans' own (their median, the cartouches emptied), drawn round the others
  MushafKind.warsh6236: ImageMushaf(MushafKind.warsh6236,
      folder: 'warsh6236/v1',
      dir: 'warsh6236',
      pages: 604,
      inside: 604,
      boxes: 'assets/mushafs/warsh6236/boxes.bin',
      sample: 'assets/mushafs/warsh6236/pages/page604.webp',
      colors: false,
      textArea: Rect.fromLTRB(0, 0, 552, 934),
      opening: Rect.fromLTRB(0, 148, 552, 786),
      cut: true,
      bundled: true,
      frame: 'assets/mushafs/warsh6236/frame.webp',
      frameText: Rect.fromLTRB(34, 36, 586, 970),
      frameSize: Size(620, 1005),
      cartouches: Cartouches(
          hizb: Rect.fromLTRB(416, 5, 558, 33), juz: Rect.fromLTRB(63, 5, 205, 33), page: Rect.fromLTRB(278, 972, 345, 1000)),
      openingSides: [(10, 542), (10, 542)],
      shown: warsh6236Ink),
  // the King Fahd Complex's Warsh Mushaf, drawn from quran-ws's SVGs of its pages (tool/make_kfqc_mushaf.py): 1000 x
  // 1594, the ink alone (no frame); pages 1 and 2 their surah's title and text, larger; shown to their ink
  // (kfqc_ink.dart), the page and juz under it
  MushafKind.kfqc: ImageMushaf(MushafKind.kfqc,
      folder: 'kfqc-warsh/v2', // v1: pages 1 and 2 with their title far above
      dir: 'kfqc',
      pages: 604,
      inside: 604,
      boxes: 'assets/mushafs/kfqc/boxes.bin',
      sample: 'assets/mushafs/kfqc/page604.webp',
      colors: false,
      textArea: Rect.fromLTRB(0, 0, 1000, 1594),
      opening: Rect.fromLTRB(0, 96, 1000, 1505),
      ink: true,
      shown: kfqcInk),
};

const maarifah = MushafKind.maarifah;

/// Dar Al-Maarifah's (the first page-image Mushaf: its sample shows in the settings while no other is chosen).
final maarifahSample = imageMushafs[maarifah]!.sample;

/// Every word's boxes on its page, in the page image's pixels: where a tap finds it and the marker is drawn (boxes on
/// a line meet edge to edge, the line's full height), and its ink (a mistake's tint). The basmala's words have none
/// (drawn in the image), but in a Mushaf counting the Fatiha's basmala as its first ayah (the Kufan count); 72:16's
/// «وَأَن لَّوِ», one word here, has the two words' boxes joined. A Mushaf with its own count marks the words its ayat
/// begin with: an ayah is boxed as printed on its pages ([sameAyah]).
class WordBoxes {
  final ImageMushaf mushaf;
  final int width, height;
  final Uint16List _box; // 8 per word: tap x0 x1 y0 y1, ink x0 x1 y0 y1
  final Uint8List line; // the word's line on its page (0: no box)
  final PageMap pages;
  final List<List<int>> pageWords; // every page's words with a box, in order
  final Int32List? _printedAyah; // each word's ayah as printed on these pages (null: the app's own count)

  WordBoxes._(this.mushaf, this.width, this.height, this._box, this.line, this.pages, this.pageWords, this._printedAyah);

  /// Words [a] and [b] are in the same ayah as this Mushaf counts them.
  bool sameAyah(int a, int b, QuranIndex index) {
    final p = _printedAyah;
    if (p != null) return p[a] == p[b];
    final q = index.q;
    return q.sura[a] == q.sura[b] && q.ayah[a] == q.ayah[b];
  }

  /// The Fatiha's basmala is an ayah on these pages (its words have boxes): lit and boxed as the others.
  bool get fatihaBasmala => line[0] != 0;

  bool has(int w) => line[w] != 0;

  /// The text alone on [page]: its words with a little white beside them (each page's are at their own place on its
  /// scan), never less than the surahs' titles take.
  Rect textOf(int page) => _text[page] ??= () {
        final shown = mushaf.shown;
        if (shown != null) {
          final (l, t, r, b) = shown[page - 1];
          return Rect.fromLTRB(l.toDouble(), t.toDouble(), r.toDouble(), b.toDouble());
        }
        if (page <= 2) return mushaf.opening;
        final a = mushaf.textArea;
        if (mushaf.cut) return a; // its pictures are the text alone already, cut close: all of it (an ayah's sign too)
        var l = a.right, r = a.left;
        for (final w in pageWords[page - 1]) {
          final i = ink(w);
          if (i.left < l) l = i.left;
          if (i.right > r) r = i.right;
        }
        return Rect.fromLTRB((l - 10).clamp(a.left, a.left + 16), a.top, (r + 10).clamp(a.right - 12, a.right), a.bottom);
      }();
  final Map<int, Rect> _text = {};
  Rect tap(int w) => Rect.fromLTRB(_box[w * 8].toDouble(), _box[w * 8 + 2].toDouble(), _box[w * 8 + 1].toDouble(),
      _box[w * 8 + 3].toDouble());
  Rect ink(int w) => Rect.fromLTRB(_box[w * 8 + 4].toDouble(), _box[w * 8 + 6].toDouble(), _box[w * 8 + 5].toDouble(),
      _box[w * 8 + 7].toDouble());

  /// [mushaf]'s boxes.bin read for [index] (null when it was made for another text: another word count).
  static WordBoxes? parse(ByteData d, QuranIndex index, [ImageMushaf? mushaf]) {
    mushaf ??= imageMushafs[maarifah]!;
    if (d.lengthInBytes < 20) return null;
    if (String.fromCharCodes([for (var i = 0; i < 4; i++) d.getUint8(i)]) != 'TQBX') return null;
    final width = d.getUint16(6, Endian.little), height = d.getUint16(8, Endian.little);
    final words = d.getUint32(12, Endian.little), count = d.getUint32(16, Endian.little);
    if (d.getUint16(4, Endian.little) != 1 || words != index.length || d.lengthInBytes != 20 + count * 24) return null;
    final box = Uint16List(words * 8), line = Uint8List(words), page = Int16List(words);
    final starts = Uint8List(words); // the words its own ayat begin with (none: the app's count)
    for (var i = 0, o = 20; i < count; i++, o += 24) {
      final w = d.getUint32(o, Endian.little);
      page[w] = d.getUint16(o + 4, Endian.little);
      line[w] = d.getUint8(o + 6);
      starts[w] = d.getUint8(o + 7) & 1;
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
    // its own count: each word's printed ayah (the words without a box, another surah's basmala, with the one before)
    Int32List? printed;
    if (starts.contains(1)) {
      printed = Int32List(words);
      for (var w = 0, n = 0; w < words; w++) {
        if (starts[w] == 1) n++;
        printed[w] = n;
      }
    }
    return WordBoxes._(mushaf, width, height, box, line, map, pageWords, printed);
  }
}

/// A page-image Mushaf's pages on the phone: each downloaded once (through a .part file: whole or not at all), and
/// kept. A download that goes quiet for [idle] is given up and tried once more (a slow or lossy network can stall one
/// without an error); [stopAll] cuts the ones going on at once. The whole Mushaf's download waits while the app is off
/// the screen (the phone cuts a hidden app's network) and goes on when it is back ([appHidden], [appShown]). Its last
/// page comes inside the app (the first-run steps show it).
class MushafImages {
  final ImageMushaf mushaf;
  final Directory? dir; // the tests' folder (else the app's own)
  final FileHost files; // where the pages are (the tests': a server of their own)
  final String _under; // the pages' folder there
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

  MushafImages({ImageMushaf? mushaf, this.dir, String? base, this.idle = const Duration(seconds: 20)})
      : mushaf = mushaf ?? imageMushafs[maarifah]!,
        files = base != null ? FileHost(base, '') : imageFiles,
        _under = base != null ? '' : '${(mushaf ?? imageMushafs[maarifah]!).folder}/';

  Future<Directory> _folder() async {
    final d = dir ?? Directory('${(await getApplicationSupportDirectory()).path}/mushafs/${mushaf.dir}');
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
    if (page == mushaf.inside) {
      final data = await rootBundle.load(mushaf.sample);
      await f.writeAsBytes(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes), flush: true);
      return f;
    }
    for (var attempt = 1;; attempt++) {
      try {
        return await files.fetch('$_under${_name(page)}', (address) => _download(address, page, f), stop: (_) => _stop);
      } on Object catch (e) {
        debugPrint('mushaf: page $page, attempt $attempt: $e');
        if (attempt >= 2 || _stop) rethrow;
      }
    }
  }

  Future<File> _download(Uri address, int page, File f) async {
    final watch = Stopwatch()..start();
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
      if (!isWebp(bytes)) throw const HttpException('not a picture');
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

  /// Some network (none: waited for, not tried and failed; not known: tried, a page that fails is tried again later).
  static Future<bool> _online() => maybeOnline();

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

  /// Every page let go (the settings): each is downloaded again when read (but the one inside the app).
  Future<void> clear() async {
    final d = await _folder();
    if (await d.exists()) await d.delete(recursive: true);
  }
}

/// The Mushaf being read: the reader's choice, a page-image one only when it is offered and its boxes fit the
/// text. The index's pages follow it. Each page-image Mushaf has its boxes (read when first needed) and its pages on
/// the phone.
class Mushafs extends ChangeNotifier {
  final Settings settings;
  final Library library;
  final Map<MushafKind, MushafImages> _images;
  final Map<MushafKind, WordBoxes?> _boxes = {};
  final Map<MushafKind, QuranIndex> _boxesOf = {}; // the text each was read for (tried: null when they did not fit)
  final Map<MushafKind, Future<void>> _loading = {}; // boxes being read: one reading, whoever asks

  Mushafs(this.settings, this.library, {MushafImages? images, Map<MushafKind, MushafImages>? imagesOf})
      : _images = {
          for (final m in imageMushafs.values) m.kind: MushafImages(mushaf: m),
          ...?imagesOf,
        } {
    if (images != null) _images[images.mushaf.kind] = images; // the tests' own
    // pages kept by an earlier version for a Mushaf not offered now, or one whose pages are inside the app now: they
    // only take the phone's room
    if (!kIsWeb) {
      for (final m in imageMushafs.values) {
        if (m.bundled || !m.kind.offered) _images[m.kind]!.clear().catchError((Object _) {});
      }
    }
    settings.addListener(_apply);
    library.addListener(_apply);
    _apply();
  }

  /// The reader's choice (never chosen: the Warsh 6236 Mushaf); one not offered in this build: the Warsh 6236 one, their
  /// choice kept for when it is.
  MushafKind get chosen {
    final kind = MushafKind.named(settings.mushaf) ?? MushafKind.warsh6236;
    return kind.offered ? kind : MushafKind.warsh6236;
  }

  /// The Mushaf being read now: a page-image one once its boxes are read.
  MushafKind get current => chosen.images && boxesOf(chosen) != null ? chosen : MushafKind.font;

  /// The page-image Mushaf being read's boxes, for the text being read (null: the font one, not read yet, or they do
  /// not fit it).
  WordBoxes? get boxes => current.images ? boxesOf(current) : null;

  /// [kind]'s boxes, once read for the text being read.
  WordBoxes? boxesOf(MushafKind kind) => _boxesOf[kind] == library.index ? _boxes[kind] : null;

  /// The text as [kind] counts its ayat (a Kufan Mushaf: [Library.kufan], its pages that Mushaf's once its boxes are
  /// read); else the text itself (the Madani count of the Warsh text: the King Fahd text and Dar Al-Maarifah's).
  QuranIndex? indexOf(MushafKind kind) {
    final index = library.index;
    if (!kind.kufan) return index;
    final kufan = library.kufan;
    if (kufan == null) return index;
    final b = boxesOf(kind);
    if (b != null && kufan.pages != b.pages) kufan.usePages(b.pages);
    return kufan;
  }

  /// The text as the Mushaf being read counts it: what is done by ayah follows the numbers on its pages.
  QuranIndex? get reading => indexOf(current);

  /// The pages on the phone of the page-image Mushaf being read (Dar Al-Maarifah's while the font one is).
  MushafImages get images => imagesOf(current.images ? current : maarifah);

  MushafImages imagesOf(MushafKind kind) => _images[kind.images ? kind : maarifah]!;

  /// For the tests: boxes read already.
  @visibleForTesting
  void debugUse(WordBoxes b, QuranIndex index) {
    _boxes[b.mushaf.kind] = b;
    _boxesOf[b.mushaf.kind] = index;
    _apply();
  }

  /// [kind]'s boxes (Dar Al-Maarifah's when not given), read now if they were not (a plan's lessons learned in it,
  /// whatever Mushaf the Quran page shows); null when they are not offered, or do not fit the text.
  Future<WordBoxes?> loadBoxes([MushafKind kind = maarifah]) async {
    final index = library.index;
    if (!kind.offered || index == null || !kind.images) return null;
    await _read(kind, index);
    return boxesOf(kind);
  }

  Future<void> _read(MushafKind kind, QuranIndex index) async {
    for (var reading = _loading[kind]; reading != null; reading = _loading[kind]) {
      await reading; // read once, by whoever asked first
    }
    if (_boxesOf[kind] == index) return;
    final done = Completer<void>();
    _loading[kind] = done.future;
    final m = kind.pages!;
    try {
      if (!kIsWeb && !m.bundled) await imagesOf(kind).ready();
      final b = WordBoxes.parse(await rootBundle.load(m.boxes), index, m);
      if (b == null) debugPrint('mushaf: ${kind.name}\'s boxes do not fit this text');
      _boxes[kind] = b;
    } on Object catch (e) {
      debugPrint('mushaf: $e');
      _boxes[kind] = null;
    } finally {
      _boxesOf[kind] = index; // tried for this text (not again at every change of a setting)
      _loading.remove(kind);
      done.complete();
    }
  }

  Future<void> _apply() async {
    final index = library.index;
    if (index == null) return;
    if (chosen.images) await _read(chosen, index);
    final pages = boxes?.pages;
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
