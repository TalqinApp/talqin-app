// How the page images look, as the reader chose (the Quran page's page look): the tajweed colours or every word in
// black, the frame and the colours' key or the text alone, and a warmer (yellower) paper.
//
// Black: each pixel takes its darkest channel, so a coloured letter is as dark as a black one and keeps its own soft
// edge (no outline, no bolder strokes). The grey letters (idgham, letters not said) are darkened too, but only away
// from black ink: the soft edge of a black letter is grey as well, and stays as it is. Outside the words (their boxes,
// and the basmala's line above a surah's first ayah) the frame and the surahs' banners turn a soft grey instead of a
// heavy black.
import 'dart:io' show File;
import 'dart:isolate';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../data/library.dart';
import '../../data/mushafs.dart';
import '../../data/settings.dart';
import '../../data/storage.dart';

/// The page images' look the reader chose (settings.dart: pageColors, pageFrame, pageWarmth); for a Mushaf drawn as
/// its ink alone, its own ([ink]: inkLook, [inkWarmth]).
@immutable
class PaperLook {
  final bool colors, frame;
  final double warmth, inkWarmth;
  final String ink;
  const PaperLook({this.colors = true, this.frame = true, this.warmth = 0, this.ink = 'app', this.inkWarmth = 0.6});

  factory PaperLook.of(Settings s) => PaperLook(
      colors: s.pageColors, frame: s.pageFrame, warmth: s.pageWarmth, ink: s.inkLook, inkWarmth: s.inkWarmth);

  /// As [m]'s pages are drawn: a Mushaf drawn as its ink alone, warmer only when its look is warm.
  PaperLook of(ImageMushaf m) => !m.ink
      ? this
      : PaperLook(colors: colors, frame: frame, warmth: ink == 'warm' ? inkWarmth : 0, ink: ink, inkWarmth: inkWarmth);

  @override
  bool operator ==(Object other) =>
      other is PaperLook &&
      other.colors == colors &&
      other.frame == frame &&
      other.warmth == warmth &&
      other.ink == ink &&
      other.inkWarmth == inkWarmth;

  @override
  int get hashCode => Object.hash(colors, frame, warmth, ink, inkWarmth);
}

/// What of the page image is shown: [frame] false, the text alone ([WordBoxes.textOf]); else the whole image, and
/// round it the frame the app draws (a Mushaf whose pages are the text alone, ImageMushaf.frame: the rectangle then
/// reaches past the image).
Rect pageShown(WordBoxes b, int page, {required bool frame}) {
  if (!frame) return b.textOf(page);
  final m = b.mushaf;
  if (!m.framed(page)) {
    // pages 1 and 2 (their own ornament): whole; or, a Mushaf that says what of them is shown, that part, as without it
    return m.shown != null ? b.textOf(page) : Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble());
  }
  final t = m.frameText;
  return Rect.fromLTWH(-t.left, -t.top, m.frameSize.width, m.frameSize.height);
}

/// [shown] is the whole of [page], as printed with its own frame (no page and juz under it): never the text alone of
/// a page cut to its text (ImageMushaf.framed), whose ink can reach its picture's edges.
bool pageWhole(WordBoxes b, int page, Rect shown) =>
    !b.mushaf.framed(page) && shown.topLeft == Offset.zero && shown.width == b.width;

/// [page] is shown with the frame the app draws round it (open at the bottom: its page and juz under it).
bool pageFramed(WordBoxes b, int page, {required bool frame}) => frame && b.mushaf.framed(page);

/// The text alone in a computer's window, as high as it: drawn a little wider than printed at most, larger so.
const textWider = 1.06;

/// The paper around the text alone, and its page and juz under it.
const textMargin = EdgeInsets.fromLTRB(2, 3, 2, 2);
const textLabel = 25.0;

/// The paper made warmer (yellower) by [warmth] (0: white, as printed; 1: the warmest): blue taken most, green a
/// little. The page image is multiplied by it (paperTint): the ink stays as dark.
Color paperColor(double warmth) => Color.fromARGB(255, (255 * (1 - 0.02 * warmth)).round(),
    (255 * (1 - 0.08 * warmth)).round(), (255 * (1 - 0.30 * warmth)).round());

/// A Mushaf whose pictures are the ink alone (ImageMushaf.ink), dark ([look]'s ink: dark, or as the app in the dark
/// theme): the page drawn as a light one, then each colour's lightness turned over, its hue kept: the white paper the
/// dark theme's page, the black ink its text, a light tint (the marker, a mistake) a dark one of the same hue. Else
/// [page] as it is.
Widget inkTheme(BuildContext context, ImageMushaf m, PaperLook look, Widget page) {
  final dark = look.ink == 'dark' || (look.ink == 'app' && Theme.of(context).brightness == Brightness.dark);
  if (!m.ink || !dark) return page;
  return ColorFiltered(colorFilter: _darkPage, child: page);
}

final _darkPage = () {
  const paper = Color(0xFF0E1110), ink = Color(0xFFE2E8E4); // near the dark theme's page and text
  const wr = 0.2126, wg = 0.7152, wb = 0.0722; // lightness: v - 2 Y + 255 turns it over, the hue kept
  final rows = <double>[];
  for (final (i, lo, hi) in [(0, paper.r, ink.r), (1, paper.g, ink.g), (2, paper.b, ink.b)]) {
    final k = hi - lo; // 0..1 of the colour: from the paper's to the ink's
    rows.addAll([k * ((i == 0 ? 1 : 0) - 2 * wr), k * ((i == 1 ? 1 : 0) - 2 * wg), k * ((i == 2 ? 1 : 0) - 2 * wb), 0,
        255 * (lo + k)]);
  }
  return ColorFilter.matrix([...rows, 0, 0, 0, 1, 0]);
}();

/// The page image's tint for [warmth] (multiplied with it), none at 0.
Color? paperTint(double warmth) => warmth <= 0 ? null : paperColor(warmth);

/// Where the words are on [page] (their ink, a little wider), and the basmala's line above each surah's first ayah
/// (it has no word boxes): there the ink is made black; elsewhere it is ornament. As [l, t, r, b] in the image's
/// pixels.
List<Int32List> pageText(WordBoxes b, QuranIndex index, int page) {
  const pad = 4.0;
  final q = index.q, words = b.pageWords[page - 1];
  final out = <Int32List>[];
  // inside the frame's thin line (some first words' boxes reach it): the line stays as the rest of the frame
  final area = b.mushaf.textArea;
  Int32List box(Rect r) {
    if (page > 2) r = r.intersect(area);
    return Int32List.fromList([r.left.floor(), r.top.floor(), r.right.ceil(), r.bottom.ceil()]);
  }
  final tops = <int, double>{};
  for (final w in words) {
    out.add(box(b.ink(w).inflate(pad)));
    final top = b.tap(w).top;
    if (top < (tops[b.line[w]] ?? double.infinity)) tops[b.line[w]] = top;
  }
  // the distance from one line to the next on this page (pages 1 and 2 have their own)
  final lines = tops.keys.toList()..sort();
  final steps = [
    for (var i = 0; i + 1 < lines.length; i++)
      if (lines[i + 1] == lines[i] + 1) tops[lines[i + 1]]! - tops[lines[i]]!
  ]..sort();
  final pitch = steps.isEmpty ? 118.0 : steps[steps.length ~/ 2];
  for (final w in words) {
    final s = q.sura[w];
    // a surah's first ayah's first word: its basmala on the line above (At-Tawbah has none)
    final first = q.ayah[w] == 1 && (w == 0 || q.sura[w - 1] != s || q.ayah[w - 1] == 0);
    if (!first || s == 9) continue;
    final top = tops[b.line[w]]!;
    out.add(box(Rect.fromLTRB(area.left, top - pitch + 8, area.right, top - 4)));
  }
  return out;
}

/// [rgba] (a page image's pixels, [width] by [height]) with its ink black (see the top of this file), [text] where
/// the words are (pageText). A new list; the alpha kept.
Uint8List plainPixels(Uint8List rgba, int width, int height, List<Int32List> text) {
  final n = width * height;
  final dark = Uint8List(n); // each pixel's darkest channel
  for (var i = 0, j = 0; i < n; i++, j += 4) {
    var v = rgba[j];
    if (rgba[j + 1] < v) v = rgba[j + 1];
    if (rgba[j + 2] < v) v = rgba[j + 2];
    dark[i] = v;
  }
  // the darkest within 2 pixels (5 by 5): black ink near, or not
  final across = Uint8List(n), near = Uint8List(n);
  for (var y = 0; y < height; y++) {
    final row = y * width;
    for (var x = 0; x < width; x++) {
      var v = 255;
      for (var k = x - 2; k <= x + 2; k++) {
        if (k >= 0 && k < width && dark[row + k] < v) v = dark[row + k];
      }
      across[row + x] = v;
    }
  }
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      var v = 255;
      for (var k = y - 2; k <= y + 2; k++) {
        if (k >= 0 && k < height && across[k * width + x] < v) v = across[k * width + x];
      }
      near[y * width + x] = v;
    }
  }
  final words = Uint8List(n);
  for (final r in text) {
    final x0 = r[0].clamp(0, width), x1 = r[2].clamp(0, width), y0 = r[1].clamp(0, height), y1 = r[3].clamp(0, height);
    for (var y = y0; y < y1; y++) {
      words.fillRange(y * width + x0, y * width + x1, 1);
    }
  }
  // grey ink (about 165) made black, its edge with it; how far from black ink a pixel is, 0 (beside it) to 256
  final grey = Uint8List(256), away = Int32List(256);
  for (var v = 0; v < 256; v++) {
    grey[v] = ((v - 158) * 255 / (242 - 158)).round().clamp(0, 255);
    final t = ((v - 64) / 64).clamp(0.0, 1.0);
    away[v] = (t * t * (3 - 2 * t) * 256).round();
  }
  final out = Uint8List(rgba.length);
  for (var i = 0, j = 0; i < n; i++, j += 4) {
    final r = rgba[j], g = rgba[j + 1], b = rgba[j + 2];
    int v;
    if (words[i] == 1) {
      final m = dark[i], w = away[near[i]];
      v = (m * (256 - w) + grey[m] * w) >> 8;
    } else {
      // ornament: its brightness, lighter the more coloured it is
      final hi = r > g ? (r > b ? r : b) : (g > b ? g : b);
      v = ((77 * r + 150 * g + 29 * b) >> 8) + ((hi - dark[i]) * 7 ~/ 10);
      if (v > 255) v = 255;
    }
    out[j] = v;
    out[j + 1] = v;
    out[j + 2] = v;
    out[j + 3] = rgba[j + 3];
  }
  return out;
}

/// A page image with its ink black: drawn by the GPU (shaders/plain_ink.frag, a few milliseconds), else (no shader
/// there) worked out by plainPixels away from the screen's thread (much longer; a phone's only). From the page's file
/// on the phone, or (a browser) its file on Talqin's hosts. Kept in the images' cache as any image is.
@immutable
class PlainPageImage extends ImageProvider<PlainPageImage> {
  final File? file;
  final String? url; // a browser: the page's file under Talqin's hosts (webPageBytes)
  final int page;
  final List<Int32List> text; // pageText: the same for the same page

  const PlainPageImage(File this.file, this.page, this.text) : url = null;
  const PlainPageImage.network(String path, this.page, this.text)
      : url = path,
        file = null;

  String get _source => file?.path ?? url!;

  static Future<ui.FragmentProgram?>? _program;

  /// The shader, read once (null where it cannot be had).
  static Future<ui.FragmentProgram?> program() => _program ??= ui.FragmentProgram.fromAsset('shaders/plain_ink.frag')
      .then<ui.FragmentProgram?>((p) => p)
      .catchError((Object e) {
    debugPrint('mushaf: no shader for black ink ($e)');
    return null;
  });

  @override
  Future<PlainPageImage> obtainKey(ImageConfiguration configuration) => SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(PlainPageImage key, ImageDecoderCallback decode) =>
      OneFrameImageStreamCompleter(_load(), informationCollector: () => [DiagnosticsProperty('page', page)]);

  Future<Uint8List> _bytes() async {
    final f = file;
    if (f != null) return f.readAsBytes();
    return webPageBytes(url!);
  }

  Future<ImageInfo> _load() async {
    final codec = await ui.instantiateImageCodec(await _bytes());
    final frame = await codec.getNextFrame();
    codec.dispose();
    final image = frame.image;
    try {
      final shader = await program();
      if (shader != null) {
        try {
          return ImageInfo(image: await plainOnGpu(shader, image, text));
        } on Object catch (e) {
          debugPrint('mushaf: page $page in black on the GPU: $e');
        }
      }
      if (kIsWeb) throw StateError('page $page: no black ink here'); // a browser: as printed (Image's errorBuilder)
      return ImageInfo(image: await _onCpu(image));
    } finally {
      image.dispose();
    }
  }

  Future<ui.Image> _onCpu(ui.Image image) async {
    final width = image.width, height = image.height;
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (data == null) throw StateError('page $page: no pixels');
    final pixels = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes), text = this.text;
    final out = await Isolate.run(() => plainPixels(pixels, width, height, text));
    final buffer = await ui.ImmutableBuffer.fromUint8List(out);
    final descriptor = ui.ImageDescriptor.raw(buffer, width: width, height: height, pixelFormat: ui.PixelFormat.rgba8888);
    final plain = await descriptor.instantiateCodec();
    final done = await plain.getNextFrame();
    plain.dispose();
    descriptor.dispose();
    buffer.dispose();
    return done.image;
  }

  @override
  bool operator ==(Object other) => other is PlainPageImage && other._source == _source && other.page == page;

  @override
  int get hashCode => Object.hash(_source, page);
}

/// [image] with its ink black, drawn by [program] (shaders/plain_ink.frag) at its own size: the ornament everywhere,
/// then the words inside their boxes ([text], pageText).
Future<ui.Image> plainOnGpu(ui.FragmentProgram program, ui.Image image, List<Int32List> text) async {
  final w = image.width.toDouble(), h = image.height.toDouble();
  ui.FragmentShader shader(double words) => program.fragmentShader()
    ..setFloat(0, w)
    ..setFloat(1, h)
    ..setFloat(2, words)
    ..setImageSampler(0, image); // a pixel to a pixel: no smoothing
  final all = Rect.fromLTWH(0, 0, w, h);
  final words = Path();
  for (final r in text) {
    final box = Rect.fromLTRB(r[0].toDouble(), r[1].toDouble(), r[2].toDouble(), r[3].toDouble()).intersect(all);
    if (!box.isEmpty) words.addRect(box);
  }
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(all, Paint()..shader = shader(0));
  canvas
    ..save()
    ..clipPath(words, doAntiAlias: false)
    ..drawRect(all, Paint()..shader = shader(1))
    ..restore();
  final picture = recorder.endRecording();
  try {
    return await picture.toImage(image.width, image.height);
  } finally {
    picture.dispose();
  }
}

/// A browser: a Mushaf page's picture, [path] under Talqin's hosts, from the first that has it (storage.dart: its own
/// host with the key Cloudflare asks, else the copy on Hugging Face). Their servers let the app read its pixels (CORS).
Future<Uint8List> webPageBytes(String path) => imageFiles.fetch(path, (address) async {
      final got = await http.get(address, headers: storageHeaders(address)).timeout(const Duration(seconds: 30));
      if (got.statusCode != 200 || !isWebp(got.bodyBytes)) throw StateError('$path: ${got.statusCode}');
      return got.bodyBytes;
    });

/// A browser: a Mushaf page's picture as printed ([webPageBytes]).
@immutable
class WebPageImage extends ImageProvider<WebPageImage> {
  final String path;
  const WebPageImage(this.path);

  @override
  Future<WebPageImage> obtainKey(ImageConfiguration configuration) => SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(WebPageImage key, ImageDecoderCallback decode) => MultiFrameImageStreamCompleter(
      codec: webPageBytes(path).then(ui.ImmutableBuffer.fromUint8List).then(decode),
      scale: 1,
      informationCollector: () => [DiagnosticsProperty('page', path)]);

  @override
  bool operator ==(Object other) => other is WebPageImage && other.path == path;

  @override
  int get hashCode => path.hashCode;
}
