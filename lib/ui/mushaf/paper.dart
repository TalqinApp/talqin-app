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
import 'package:flutter/painting.dart';

import '../../data/library.dart';
import '../../data/mushafs.dart';
import '../../data/settings.dart';

/// The page images' look the reader chose (settings.dart: pageColors, pageFrame, pageWarmth).
@immutable
class PaperLook {
  final bool colors, frame;
  final double warmth;
  const PaperLook({this.colors = true, this.frame = true, this.warmth = 0});

  factory PaperLook.of(Settings s) => PaperLook(colors: s.pageColors, frame: s.pageFrame, warmth: s.pageWarmth);

  @override
  bool operator ==(Object other) =>
      other is PaperLook && other.colors == colors && other.frame == frame && other.warmth == warmth;

  @override
  int get hashCode => Object.hash(colors, frame, warmth);
}

/// The text inside the page's frame, in the image's pixels: under the surah and hizb labels, above the colours' key,
/// inside the thin line beside the text (the same on every page).
const maarifahTextArea = Rect.fromLTRB(36, 57, 1222, 1830);

/// What of the page image is shown: [frame] false, the text alone (pages 1 and 2, all ornament, stay whole).
Rect pageShown(WordBoxes b, int page, {required bool frame}) => frame || page <= 2
    ? Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble())
    : maarifahTextArea;

/// The paper made warmer (yellower) by [warmth] (0: white, as printed; 1: the warmest): blue taken most, green a
/// little. The page image is multiplied by it (paperTint): the ink stays as dark.
Color paperColor(double warmth) => Color.fromARGB(255, (255 * (1 - 0.02 * warmth)).round(),
    (255 * (1 - 0.08 * warmth)).round(), (255 * (1 - 0.30 * warmth)).round());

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
  Int32List box(Rect r) {
    if (page > 2) r = r.intersect(maarifahTextArea);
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
    out.add(box(Rect.fromLTRB(maarifahTextArea.left, top - pitch + 8, maarifahTextArea.right, top - 4)));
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

/// A page image with its ink black (plainPixels), worked out away from the screen's thread. Kept in the images'
/// cache as any image is.
@immutable
class PlainPageImage extends ImageProvider<PlainPageImage> {
  final File file;
  final int page;
  final List<Int32List> text; // pageText: the same for the same page

  const PlainPageImage(this.file, this.page, this.text);

  @override
  Future<PlainPageImage> obtainKey(ImageConfiguration configuration) => SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(PlainPageImage key, ImageDecoderCallback decode) =>
      OneFrameImageStreamCompleter(_load(), informationCollector: () => [DiagnosticsProperty('page', page)]);

  Future<ImageInfo> _load() async {
    final codec = await ui.instantiateImageCodec(await file.readAsBytes());
    final frame = await codec.getNextFrame();
    codec.dispose();
    final image = frame.image, width = image.width, height = image.height;
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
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
    return ImageInfo(image: done.image);
  }

  @override
  bool operator ==(Object other) => other is PlainPageImage && other.file.path == file.path && other.page == page;

  @override
  int get hashCode => Object.hash(file.path, page);
}
