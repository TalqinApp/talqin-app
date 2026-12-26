// One page of the page-image Mushaf (mushafs.dart), in the Quran page's list as the font Mushaf's pages are: the
// scanned page (scaled to the width in the list, or filling the screen when the pages turn sideways, stretched down
// to it as a printed page on a phone, never sideways), and one painter over it for what the font page colours, from
// every word's box (WordBoxes, in the image's pixels): the marker on the word's box (at once, no glide), the light box
// behind its ayah line by line, a mistake's tint over the word's ink, a hidden word covered with the paper's white (a
// line where it is), an extra word's "+". Tints multiply with the page, so the ink and the tajweed colours stay as
// printed. The page stays white in the dark theme (its colours are the light theme's). Taps find the word under the
// finger by its box; the marker is kept in view as on the font page.
import 'dart:async' show Timer;
import 'dart:io' show File;
import 'dart:math' show cos, min, pi, sin;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';
import 'package:path_drawing/path_drawing.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

import '../../data/library.dart';
import '../../data/mushafs.dart';
import '../../data/settings.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../frame.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/lesson_text.dart' show WordLook;
import 'mushaf_page.dart';
import 'paper.dart';

/// The page's image: from the phone (downloaded the first time), or for the tests anything of its size.
typedef PageImageBuilder = Widget Function(BuildContext context, int page);

/// Where the words are on a page (paper.dart's pageText), for its ink made black; null: the tajweed colours.
typedef PlainText = List<Int32List> Function(int page);

/// The page's image from its file: as printed, or its ink black ([plain]; as printed if that fails); [tint]
/// multiplied with it (a warmer paper).
Widget _fromFile(File f, int page, PlainText? plain, {bool gapless = true, Color? tint}) {
  final blend = tint == null ? null : BlendMode.multiply;
  final printed = Image.file(f, fit: BoxFit.fill, gaplessPlayback: gapless, color: tint, colorBlendMode: blend);
  if (plain == null) return printed;
  return Image(
      image: PlainPageImage(f, page, plain(page)),
      fit: BoxFit.fill,
      gaplessPlayback: gapless,
      color: tint,
      colorBlendMode: blend,
      errorBuilder: (context, e, _) {
        debugPrint('mushaf: page $page in black: $e');
        return printed;
      });
}

/// The page's image in a browser, from its address: as printed, or its ink black ([plain]; as printed if that fails);
/// [tint] multiplied with it (a warmer paper). [waiting]: what shows while it comes.
Widget _fromNetwork(ImageMushaf m, int page, PlainText? plain, {Color? tint, Widget? waiting, Widget? failed}) {
  final blend = tint == null ? null : BlendMode.multiply;
  final ImageFrameBuilder? wait = waiting == null ? null : (context, child, frame, _) => frame == null ? waiting : child;
  Widget printed() => Image(
      image: WebPageImage(m.pagePath(page)),
      fit: BoxFit.fill,
      color: tint,
      colorBlendMode: blend,
      frameBuilder: wait,
      errorBuilder: failed == null ? null : (context, e, _) => failed);
  if (plain == null) return printed();
  return Image(
      image: PlainPageImage.network(m.pagePath(page), page, plain(page)),
      fit: BoxFit.fill,
      color: tint,
      colorBlendMode: blend,
      frameBuilder: wait,
      errorBuilder: (context, e, _) {
        debugPrint('mushaf: page $page in black: $e');
        return printed();
      });
}

/// The page's picture inside the app (ImageMushaf.bundled); [tint] multiplied with it (a warmer paper).
Widget _fromAsset(ImageMushaf m, int page, {bool gapless = true, Color? tint}) => Image.asset(m.asset(page),
    fit: BoxFit.fill, gaplessPlayback: gapless, color: tint, colorBlendMode: tint == null ? null : BlendMode.multiply);

/// The frame the app draws round [page], its text alone (ImageMushaf.frame): its ink over the paper; or, a frame with
/// cartouches, in its colours on the [paper] (multiplied: a warmer one warms it too), [page]'s hizb, juz and number
/// written in them (the words in the Complex's Hafs font, the numbers in the app's). [index]: the text as the Mushaf
/// counts it.
Widget pageFrame(ImageMushaf m, {required int page, required QuranIndex index, required WordBoxes boxes, Color? paper}) {
  final c = m.cartouches;
  if (c == null) return Image.asset(m.frame!, fit: BoxFit.fill, color: const Color(0xFF1C1C1C));
  final tint = paper == null || paper == const Color(0xFFFFFFFF) ? null : paper;
  final frame = Image.asset(m.frame!,
      fit: BoxFit.fill, gaplessPlayback: true, color: tint, colorBlendMode: tint == null ? null : BlendMode.multiply);
  return Builder(builder: (context) {
    final t = AppLocalizations.of(context);
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final first = boxes.pages.pageFirst[page - 1];
    final texts = [
      (c.hizb, t.hizbN(index.hizbOf(first))),
      (c.juz, t.juzN(index.juzOf(first))),
      (c.page, '$page'),
    ];
    return LayoutBuilder(builder: (context, box) {
      final sx = box.maxWidth / m.frameSize.width, sy = box.maxHeight / m.frameSize.height;
      double size(Rect r) => r.height * sy * 0.86;
      return Stack(fit: StackFit.expand, children: [
        frame,
        for (final (r, text) in texts)
          Positioned(
            left: r.left * sx,
            top: r.top * sy,
            width: r.width * sx,
            height: r.height * sy,
            // inside the cartouche's rounded ends, never past them
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: r.height * sx * 0.45, vertical: r.height * sy * 0.08),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text.rich(
                    TextSpan(children: [
                      // the words in the Complex's Hafs font (its digits are ayah signs): the numbers in the app's
                      for (final part in RegExp(r'[0-9]+|[^0-9]+').allMatches(text).map((m) => m[0]!))
                        RegExp('[0-9]').hasMatch(part)
                            ? TextSpan(text: part, style: TextStyle(fontFamily: uiFont, fontSize: size(r) * 0.8))
                            : TextSpan(text: part),
                    ]),
                    textDirection: arabic ? TextDirection.rtl : TextDirection.ltr,
                    maxLines: 1,
                    textScaler: TextScaler.noScaling, // printed on the page: as large as its cartouche
                    style: TextStyle(
                        fontFamily: arabic ? hafsFont : uiFont,
                        fontSize: size(r) * (arabic ? 1 : 0.8),
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                        color: const Color(0xFF3A1A10))),
              ),
            ),
          ),
      ]);
    });
  });
}

/// [page] (in its frame, or whole), [label] (its page and juz) under it, between two lines.
Widget _withPill(Widget page, String? label, Color paper, {bool small = false}) {
  if (label == null) return page;
  return Stack(children: [
    Padding(padding: EdgeInsets.only(bottom: pillRoom(small: small)), child: page),
    Positioned(
        left: 0, right: 0, bottom: 2, child: PageEnd(label, paper: paper, small: small, padding: EdgeInsets.zero)),
  ]);
}

/// The room [_withPill] keeps under the page for its label.
double pillRoom({bool small = false}) => PagePill.heightOf(small: small) + 2;

/// [child] (the whole page, [width] by [height] image pixels) showing [shown] of it alone, stretched to the space.
class _ShownPart extends StatelessWidget {
  final Rect shown;
  final int width, height;
  final Widget child;
  const _ShownPart({required this.shown, required this.width, required this.height, required this.child});

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final sx = box.maxWidth / shown.width, sy = box.maxHeight / shown.height;
        return Stack(clipBehavior: Clip.hardEdge, children: [
          Positioned(
            left: -shown.left * sx,
            top: -shown.top * sy,
            width: width * sx,
            height: height * sy,
            child: child,
          ),
        ]);
      });
}

class ImageMushafPage extends StatefulWidget {
  final QuranIndex index;
  final WordBoxes boxes;
  final int page;
  final PageLook look;
  final ValueListenable<Marker> marker;
  final bool waiting; // before anything is heard: the word to say lit (a reciter reads), else its ayah boxed only
  final bool follows; // the page the reciter is on: the marker is kept in view
  final bool Function()? mayScroll; // ...unless the reader is moving the list by hand (or just did)
  final void Function(int word) onWord; // a word tapped
  final void Function(Extra extra) onExtra;
  final void Function(int word, bool number)? onHold; // a word held ([number]: an ayah's number, its last word)
  final VoidCallback? onTap; // a tap beside the words
  final PageImageBuilder? image; // null: the downloaded page
  final bool fill; // the page fills the space it is given, stretched to it (turned sideways), else a card in the list
  final PaperLook _paper; // black ink, the text alone, a warmer paper
  PaperLook get paper => _paper.of(boxes.mushaf); // ...as this Mushaf's pages are drawn
  final String? pageLabel; // the text alone: its page and juz under it (the frame had them)

  const ImageMushafPage({
    super.key,
    required this.index,
    required this.boxes,
    required this.page,
    required this.look,
    required this.marker,
    this.waiting = true,
    required this.follows,
    this.mayScroll,
    required this.onWord,
    required this.onExtra,
    this.onHold,
    this.onTap,
    this.image,
    this.fill = false,
    PaperLook paper = const PaperLook(),
    this.pageLabel,
  }) : _paper = paper; // ignore: prefer_initializing_formals

  @override
  State<ImageMushafPage> createState() => _ImageMushafPageState();
}

class _ImageMushafPageState extends State<ImageMushafPage> {
  final _pageKey = GlobalKey();
  Rect? _aimed; // where the list was last kept in view for

  // scrolled down: as wide as the screen (as big as can be), a thin line between one page and the next
  static const _pad = EdgeInsets.only(bottom: 3);

  /// The part of the image shown: all of it, or the text alone.
  Rect get _shown => pageShown(widget.boxes, widget.page, frame: widget.paper.frame);

  @override
  void initState() {
    super.initState();
    widget.marker.addListener(_onMarker);
  }

  @override
  void didUpdateWidget(ImageMushafPage old) {
    super.didUpdateWidget(old);
    if (old.marker != widget.marker) {
      old.marker.removeListener(_onMarker);
      widget.marker.addListener(_onMarker);
    }
    if (widget.follows != old.follows || widget.waiting != old.waiting) {
      _aimed = null;
      SchedulerBinding.instance.addPostFrameCallback((_) => _keep());
    }
  }

  @override
  void dispose() {
    widget.marker.removeListener(_onMarker);
    super.dispose();
  }

  void _onMarker() {
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.idle) {
      _keep();
    } else {
      SchedulerBinding.instance.addPostFrameCallback((_) => _keep());
    }
  }

  /// The marker kept in view (nothing lit yet: the word the page opened at, [PageLook.openAt]), once each time it
  /// moves.
  void _keep() {
    if (!mounted || widget.fill || !widget.follows || !(widget.mayScroll?.call() ?? true)) return; // filling: all seen
    final m = widget.marker.value;
    final w = litWord(m, widget.look, widget.index, waiting: widget.waiting) ?? widget.look.openAt;
    final page = _pageKey.currentContext?.findRenderObject();
    if (w == null || w < 0 || w >= widget.index.length || !widget.boxes.has(w)) return;
    if (page is! RenderBox || !page.hasSize) return;
    if (widget.index.pageOf(w) != widget.page) return;
    final shown = _shown, scale = page.size.width / shown.width;
    final r = _scaled(widget.boxes.tap(w).shift(-shown.topLeft), scale, scale);
    if (r == _aimed) return;
    _aimed = r;
    keepInView(context, page, r, 0);
  }

  static Rect _scaled(Rect r, double sx, double sy) => Rect.fromLTRB(r.left * sx, r.top * sy, r.right * sx, r.bottom * sy);

  /// The word whose box holds [at] (in the image's pixels), else null.
  int? _wordAt(Offset at) {
    for (final w in widget.boxes.pageWords[widget.page - 1]) {
      if (widget.boxes.tap(w).contains(at)) return w;
    }
    return null;
  }

  /// Between two words of a line, on an ayah's number: that ayah's last word (the word just before it, on its right).
  int? _ayahEndAt(Offset at) {
    final b = widget.boxes, q = widget.index.q;
    int? best;
    for (final w in b.pageWords[widget.page - 1]) {
      final r = b.tap(w);
      if (at.dy < r.top || at.dy > r.bottom || r.left < at.dx) continue;
      if (best == null || r.left < b.tap(best).left) best = w;
    }
    if (best == null) return null;
    final last = best + 1 >= q.length || q.ayah[best + 1] != q.ayah[best] || q.sura[best + 1] != q.sura[best];
    return last ? best : null;
  }

  Extra? _extraAt(Offset at) {
    if (widget.look.mode != Mode.memorize) return null;
    for (final x in widget.look.extras) {
      final c = _plusAt(x.after);
      if (c != null && (c - at).distance <= _plusR * 1.6) return x;
    }
    return null;
  }

  /// Where an extra word's "+" is drawn: after the word (on its left), on its line (image pixels).
  Offset? _plusAt(int w) {
    if (w < 0 || w >= widget.index.length || !widget.boxes.has(w) || widget.index.pageOf(w) != widget.page) return null;
    final r = widget.boxes.tap(w);
    return Offset(r.left, r.center.dy);
  }

  static const _plusR = 20.0; // image pixels

  @override
  Widget build(BuildContext context) {
    final b = widget.boxes, paper = widget.paper;
    final plain = paper.colors || !b.mushaf.colors ? null : (int p) => pageText(b, widget.index, p);
    final image =
        widget.image ?? (context, p) => _DownloadedPage(key: ValueKey((b.mushaf.kind, p)), mushaf: b.mushaf, page: p, plain: plain, tint: paperTint(paper.warmth));
    SchedulerBinding.instance.addPostFrameCallback((_) => _keep()); // after this frame's layout
    final marks = LayoutBuilder(builder: (context, box) {
      final sx = box.maxWidth / widget.boxes.width, sy = box.maxHeight / widget.boxes.height;
      Offset inImage(Offset local) => Offset(local.dx / sx, local.dy / sy);
      void hold(Offset at) {
        final w = _wordAt(at);
        if (w != null) return widget.onHold?.call(w, false);
        final end = _ayahEndAt(at);
        if (end != null) widget.onHold?.call(end, true);
      }

      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (d) {
          final at = inImage(d.localPosition);
          final x = _extraAt(at);
          if (x != null) return widget.onExtra(x);
          final w = _wordAt(at);
          if (w != null) return widget.onWord(w);
          widget.onTap?.call();
        },
        onLongPressStart: (d) => hold(inImage(d.localPosition)),
        onSecondaryTapUp: (d) => hold(inImage(d.localPosition)), // a mouse's right button
        // the image and the tints in one layer: the tints multiply with the page
        child: CustomPaint(
          foregroundPainter: _Marks(this, sx, sy, widget.marker),
          child: SizedBox.expand(child: image(context, widget.page)),
        ),
      );
    });
    // the text alone: that part of the page, with paper around it; framed: the page in the frame the app draws
    final shown = _shown, framed = pageFramed(b, widget.page, frame: paper.frame);
    final whole = !framed && pageWhole(b, widget.page, shown);
    final shownPart = whole ? marks : _ShownPart(shown: shown, width: b.width, height: b.height, child: marks);
    final part = framed
        ? Stack(fit: StackFit.expand, children: [
            pageFrame(b.mushaf, page: widget.page, index: widget.index, boxes: b, paper: paperColor(paper.warmth)),
            shownPart,
          ])
        : shownPart;
    final aspect = shown.width / shown.height;
    // filling the space: stretched down to a taller one, as a printed page on a phone, never sideways (a computer's
    // window is wider than the page): there the page as it is, in the middle (the text alone: [textWider] at most)
    final widest = whole || framed ? aspect : aspect * textWider;
    // pages 1 and 2 cut to their surah's title and text (a wide block): never stretched much taller, in the middle
    final tallest = widget.page <= 2 && b.mushaf.shown != null ? aspect / textWider : 0.0;
    Widget fitted(Widget child) => LayoutBuilder(builder: (context, box) {
          if (!box.maxHeight.isFinite) return child;
          final ratio = box.maxWidth / box.maxHeight;
          if (ratio <= widest && ratio >= tallest) return child;
          return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.onTap, // beside the page: as beside the words
              child: Center(child: AspectRatio(aspectRatio: ratio > widest ? widest : tallest, child: child)));
        });
    final sized = widget.fill
        ? (whole || framed
            ? SizedBox.expand(key: _pageKey, child: part)
            : fitted(SizedBox.expand(key: _pageKey, child: part)))
        : AspectRatio(key: _pageKey, aspectRatio: aspect, child: part);
    final page = RepaintBoundary(
      child: inkTheme(context, b.mushaf, paper, DecoratedBox(
        decoration: BoxDecoration(color: paperColor(paper.warmth)), // the page's paper (white, or warmer), dark theme too
        child: whole
            // a whole page: in its own frame; a cut Mushaf's (pages 1 and 2) its page and juz under it too
            ? (b.mushaf.cut ? _withPill(sized, widget.pageLabel, paperColor(paper.warmth)) : sized)
            : framed
            // in the frame the app draws: its page and juz under it, or in its cartouches
            ? (b.mushaf.labelled(widget.page) ? sized : _withPill(sized, widget.pageLabel, paperColor(paper.warmth)))
            : GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.onTap, // on the paper around the text: as beside the words
                child: Padding(
                  padding: textMargin,
                  child: Column(
                    mainAxisSize: widget.fill ? MainAxisSize.max : MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.fill) Expanded(child: sized) else sized,
                      if (widget.pageLabel != null)
                        PageEnd(widget.pageLabel!,
                            paper: paperColor(paper.warmth), padding: const EdgeInsets.fromLTRB(4, 2, 4, 0)),
                    ],
                  ),
                ),
              ),
      )),
    );
    if (widget.fill) return whole || framed ? fitted(page) : page; // the text alone: in the middle of its paper
    return Padding(padding: _pad, child: page);
  }
}

/// What the font page colours, over the image: the hidden words covered, the ayah's box, the mistakes, the marker,
/// the extra words. Painted again as the marker moves (nothing is built for it).
/// The mutashabihat ([alike], alikeWord) among [words] of a page image, lit lightly: one box per line of each ayah's
/// words there (not the words [skip] says are covered).
void paintAlike(Canvas canvas, WordBoxes b, QuranIndex index, Iterable<int> words, Set<int> alike, Rect Function(Rect) px,
    double scale, {required bool Function(int w) skip}) {
  final q = index.text.q;
  final boxes = <(int, int, int), Rect>{}; // (surah, ayah, line): the box
  for (final x in words) {
    if (!b.has(x) || !alikeWord(alike, index, x) || skip(x)) continue;
    final k = (q.sura[x], q.ayah[x], b.line[x]), r = px(b.tap(x));
    boxes[k] = boxes[k]?.expandToInclude(r) ?? r;
  }
  final fill = Paint()
    ..blendMode = BlendMode.multiply
    ..color = TalqinColors.light.alikeBg; // the page is white in both themes
  for (final r in boxes.values) {
    canvas.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(8 * scale)), fill);
  }
}

class _Marks extends CustomPainter {
  final _ImageMushafPageState s;
  final double sx, sy; // image pixels to the screen's, across and down (filling the screen: not the same)
  final ValueListenable<Marker> marker;
  _Marks(this.s, this.sx, this.sy, this.marker) : super(repaint: marker);

  double get scale => sx < sy ? sx : sy; // for widths and corners

  static const c = TalqinColors.light; // the page is white in both themes

  @override
  void paint(Canvas canvas, Size size) {
    final w = s.widget, b = w.boxes, look = w.look, q = w.index.q;
    final words = b.pageWords[w.page - 1];
    final m = marker.value;
    final at = litWord(m, look, w.index, waiting: w.waiting);
    final before = hiddenStart(look, m);
    Rect px(Rect r) => _ImageMushafPageState._scaled(r, sx, sy);
    final multiply = Paint()..blendMode = BlendMode.multiply;

    // the hidden words: covered with the paper, a line where each is (peeked at: shown as printed, no border)
    if (look.hidden) {
      final paper = Paint()..color = paperColor(w.paper.warmth);
      final line = Paint()
        ..color = c.hiddenLine
        ..strokeWidth = 2 * scale.clamp(0.6, 2.0);
      for (final x in words) {
        if (!look.hides(x, q.ayah[x], before)) continue;
        final ink = px(b.ink(x));
        if (look.revealed.contains(x)) continue;
        canvas.drawRect(px(b.tap(x).expandToInclude(b.ink(x)).inflate(2)), paper); // its marks over the line too
        if (x == at) continue; // the marker's box there
        // every line of a line of text at the same height: a fixed part of the line's box, under its words' ink
        final box = px(b.tap(x)), y = box.top + box.height * 0.8;
        canvas.drawLine(Offset(ink.left + 2, y), Offset(ink.right - 2, y), line);
      }
    }
    // the mutashabihat, lit lightly (not the words hidden)
    if (look.alike != null) {
      paintAlike(canvas, b, w.index, words, look.alike!, px, scale,
          skip: (x) => look.hidden && look.hides(x, q.ayah[x], before) && !look.revealed.contains(x));
    }
    // the marker's ayah (nothing lit yet: the place's): one box per line it is on in this page, from its first word's
    // edge to its last's
    // (or the words asked for, exactly: PageLook.boxWords)
    final boxed = boxedWord(m, look, w.index, at);
    final span = look.ayahBoxes && at == null ? look.boxWords : null;
    if (span != null || boxed != null && b.has(boxed)) {
      final lines = <int, Rect>{};
      for (final x in words) {
        if (span case (final from, final to)) {
          if (x < from || x > to) continue;
        } else if (!b.sameAyah(x, boxed!, w.index)) {
          continue; // as this Mushaf counts its ayat
        }
        final r = px(b.tap(x));
        lines[b.line[x]] = lines[b.line[x]]?.expandToInclude(r) ?? r;
      }
      final outline = Paint()
        ..color = c.ayahLine
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4;
      for (final r in lines.values) {
        final rr = RRect.fromRectAndRadius(r, Radius.circular(8 * scale));
        canvas.drawRRect(rr, multiply..color = c.ayahBox); // a faint tint: the letters keep their colours
        canvas.drawRRect(rr.deflate(0.7), outline);
      }
    }
    // the mistakes (mistake detection): the word's ink tinted, and ringed
    if (look.mode == Mode.memorize) {
      for (final x in words) {
        final v = look.verdicts[x];
        if (v == null || v.v == Verdict.ok) continue;
        final (fill, ring) = switch (v.v) {
          Verdict.tashkeel => (c.tashkeelBg, c.tashkeelRing),
          Verdict.letter => (c.letterBg, c.letterRing),
          Verdict.missing => (c.missingBg, c.missingLine),
          _ => (c.unsureBg, c.unsureLine),
        };
        final r = RRect.fromRectAndRadius(px(b.ink(x)).inflate(5 * scale + 2), Radius.circular(6 * scale + 2));
        canvas.drawRRect(r, multiply..color = fill);
        canvas.drawRRect(r,
            Paint()
              ..color = ring
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.4
              ..blendMode = BlendMode.multiply);
      }
    }
    // the marker, on the word's box (a dashed outline for a guess)
    if (at != null && b.has(at) && w.index.pageOf(at) == w.page) {
      final (color, dash) = markerColors(m, look, at, q.ayah[at], before, c);
      final r = RRect.fromRectAndRadius(px(b.tap(at)).deflate(1), Radius.circular(6 * scale + 2));
      canvas.drawRRect(r, multiply..color = color);
      if (dash != null) {
        canvas.drawPath(
            dashPath(Path()..addRRect(r.deflate(0.5)), dashArray: CircularIntervalList([4.0, 3.0])),
            Paint()
              ..color = dash
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.2);
      }
    }
    // an extra word: a "+" after the word it follows
    if (look.mode == Mode.memorize) {
      for (final x in look.extras) {
        final p = s._plusAt(x.after);
        if (p == null) continue;
        final o = Offset(p.dx * sx, p.dy * sy), r = _ImageMushafPageState._plusR * scale;
        canvas.drawCircle(o, r, Paint()..color = c.extra);
        final bar = Paint()
          ..color = Colors.white
          ..strokeWidth = r * 0.28
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(o.translate(-r * 0.5, 0), o.translate(r * 0.5, 0), bar);
        canvas.drawLine(o.translate(0, -r * 0.5), o.translate(0, r * 0.5), bar);
      }
    }
  }

  @override
  bool shouldRepaint(_Marks old) => true; // the page's look changed (a new frame of the list)
}

/// The page's image from the phone: there already, at once; else downloaded (a placeholder of the page's size
/// meanwhile, and a retry if it fails). The pages before and after are made ready too. In a browser, from its address
/// (the browser keeps it).
class _DownloadedPage extends StatefulWidget {
  final ImageMushaf mushaf;
  final int page;
  final PlainText? plain; // its ink black
  final Color? tint; // a warmer paper
  const _DownloadedPage({super.key, required this.mushaf, required this.page, this.plain, this.tint});

  @override
  State<_DownloadedPage> createState() => _DownloadedPageState();
}

class _DownloadedPageState extends State<_DownloadedPage> {
  late final MushafImages images = context.talqin.mushafs.imagesOf(widget.mushaf.kind);
  Future<File>? _file;

  @override
  void initState() {
    super.initState();
    if (kIsWeb || widget.mushaf.bundled) return;
    final pages = context.talqin.library.index!.pageCount;
    _load();
    images.warm(widget.page + 1, pages);
    images.warm(widget.page - 1, pages);
  }

  void _load() {
    final kept = images.kept(widget.page);
    _file = kept != null ? Future.value(kept) : images.page(widget.page);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // in black, the pages before and after made ready too (each takes a moment)
    final plain = widget.plain;
    if (plain == null || widget.mushaf.bundled) return;
    final pages = context.talqin.library.index!.pageCount;
    for (final p in [widget.page + 1, widget.page - 1]) {
      if (kIsWeb) {
        if (p >= 1 && p <= pages) {
          precacheImage(PlainPageImage.network(widget.mushaf.page(p), p, plain(p)), context, onError: (e, _) {});
        }
        continue;
      }
      final f = p >= 1 ? images.kept(p) : null;
      if (f != null) precacheImage(PlainPageImage(f, p, plain(p)), context, onError: (e, _) {});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.mushaf.bundled) return _fromAsset(widget.mushaf, widget.page, tint: widget.tint); // inside the app
    if (kIsWeb) {
      return _fromNetwork(widget.mushaf, widget.page, widget.plain,
          tint: widget.tint, waiting: const _Waiting(), failed: const _Waiting(failed: true));
    }
    final kept = images.kept(widget.page);
    if (kept != null) return _fromFile(kept, widget.page, widget.plain, tint: widget.tint);
    return FutureBuilder<File>(
      future: _file,
      builder: (context, got) {
        if (got.hasError) {
          return _Waiting(failed: true, onRetry: () => setState(_load));
        }
        final f = got.data;
        return f == null ? const _Waiting() : _fromFile(f, widget.page, widget.plain, tint: widget.tint);
      },
    );
  }
}

/// [page]'s image made ready before it is shown (downloaded if need be, then decoded, in black ink if [paper] says
/// so): it then shows at once. Quietly (a failure: as if not asked).
Future<void> warmPage(BuildContext context, int page, PaperLook paper, WordBoxes boxes, QuranIndex index) async {
  if (page < 1 || page > index.pageCount) return;
  final m = boxes.mushaf, black = !paper.colors && m.colors; // black ink made (from a Mushaf in colours)
  if (m.bundled) return precacheImage(AssetImage(m.asset(page)), context, onError: (e, _) {}); // inside the app
  if (kIsWeb) {
    // a browser: from the page's address
    final ImageProvider<Object> provider = black
        ? PlainPageImage.network(m.pagePath(page), page, pageText(boxes, index, page))
        : WebPageImage(m.pagePath(page));
    return precacheImage(provider, context, onError: (e, _) {});
  }
  final images = context.talqin.mushafs.imagesOf(m.kind);
  final File f;
  try {
    f = images.kept(page) ?? await images.page(page);
  } on Object {
    return;
  }
  if (!context.mounted) return;
  final provider = black ? PlainPageImage(f, page, pageText(boxes, index, page)) : FileImage(f);
  await precacheImage(provider as ImageProvider<Object>, context, onError: (e, _) {});
}

/// The page while its image comes: blank paper, a dot and "loading the page"; failed (no internet, most likely): said
/// so, a way to try again, (on a phone) the whole Mushaf to download for reading without internet, or the King Fahd
/// text instead (which needs none): the top bar's book changes it, or a tap here.
class _Waiting extends StatelessWidget {
  final bool failed;
  final VoidCallback? onRetry;
  const _Waiting({this.failed = false, this.onRetry});

  static const c = TalqinColors.light; // the page is white in both themes

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final soft = TextStyle(fontSize: 13.5, color: c.soft, height: 1.6);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: !failed
            ? Column(mainAxisSize: MainAxisSize.min, children: [
                const LoadingDot(size: 10),
                const SizedBox(height: 12),
                Text(t.pageLoading, textAlign: TextAlign.center, style: soft),
              ])
            : Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.wifi_off_rounded, size: 34, color: c.faint),
                const SizedBox(height: 10),
                Text(t.pageOffline,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: c.text, height: 1.5)),
                const SizedBox(height: 6),
                TextButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(t.retry),
                  style: TextButton.styleFrom(foregroundColor: c.primary),
                ),
                if (!kIsWeb) ...[
                  const SizedBox(height: 14),
                  Text(t.pageOfflineHelp, textAlign: TextAlign.center, style: soft),
                  const SizedBox(height: 6),
                  FilledButton.tonalIcon(
                    onPressed: () => context.push('/settings/mushaf?download=1'), // its settings, at "download all"
                    icon: const Icon(Icons.download_rounded, size: 18),
                    label: Text(t.pageDownloadAll),
                    style: FilledButton.styleFrom(backgroundColor: c.primarySoft, foregroundColor: c.primaryText),
                  ),
                ],
                const SizedBox(height: 16),
                // ...or the King Fahd text, which needs no internet: where to change it (the top bar's book), or here
                InkWell(
                  onTap: () => context.talqin.settings.mushaf = MushafKind.font.name,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: Text.rich(
                      TextSpan(children: [
                        TextSpan(text: '${t.pageOrTextA} '),
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                                color: c.card, shape: BoxShape.circle, border: Border.all(color: c.line)),
                            child: Icon(Icons.menu_book_rounded, size: 16, color: c.text),
                          ),
                        ),
                        TextSpan(text: ' ${t.pageOrTextB}'),
                      ]),
                      textAlign: TextAlign.center,
                      style: soft,
                    ),
                  ),
                ),
              ]),
      ),
    );
  }
}

/// Two pages side by side, [right] the first. The text alone ([line]): where an open Mushaf folds, [fold] between them
/// (the pages' paper and a small ornament: [pageFold]), else a grey line; with their borders, only [gap]. As wide as
/// the room there is, or each page in its own box ([tight]: both as wide). No [left] (the last of an odd number):
/// nothing between.
class PagePair extends StatelessWidget {
  static const lineGap = 16.0; // between the two pages, the line in it
  final Widget right;
  final Widget? left, fold;
  final bool tight, line;
  final double gap;
  const PagePair(
      {super.key, required this.right, this.left, required this.line, double gap = 3, this.tight = false, this.fold})
      : gap = line ? lineGap : gap;

  @override
  Widget build(BuildContext context) {
    Widget side(Widget w) => tight ? w : Expanded(child: w);
    return Stack(children: [
      Row(
          textDirection: TextDirection.rtl, // the first page on the right, whatever the app's language
          mainAxisSize: tight ? MainAxisSize.min : MainAxisSize.max,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [side(right), SizedBox(width: gap), side(left ?? const SizedBox.shrink())]),
      if (line && left != null && fold != null)
        Positioned.fill(child: IgnorePointer(child: Center(child: SizedBox(width: gap, child: fold))))
      else if (line && left != null)
        Positioned.fill(
          child: IgnorePointer(
            child: Center(
              child: Container(
                width: 3,
                margin: const EdgeInsets.symmetric(vertical: 4),
                decoration: BoxDecoration(color: context.colors.soft.withValues(alpha: 0.8), borderRadius: BorderRadius.circular(2)),
              ),
            ),
          ),
        ),
    ]);
  }
}

/// What goes between two pages of [m] side by side (PagePair.fold): their paper (dark too, as the pages are drawn)
/// and a small ornament on it.
Widget pageFold(BuildContext context, ImageMushaf m, PaperLook look) {
  final shown = look.of(m);
  return inkTheme(context, m, shown, CustomPaint(painter: _Fold(paperColor(shown.warmth)), size: Size.infinite));
}

/// The pages' paper, and on it a thin gold line down the middle, fading at its ends, an eight-pointed star in its
/// middle and a small diamond at each end.
class _Fold extends CustomPainter {
  final Color paper;
  _Fold(this.paper);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = paper);
    final x = size.width / 2, h = size.height, mid = h / 2;
    final top = h * 0.06, bottom = h * 0.94;
    final gold = pageGold;
    final line = Paint()
      ..strokeWidth = 1.1
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [gold.withValues(alpha: 0), gold.withValues(alpha: 0.75), gold.withValues(alpha: 0.75), gold.withValues(alpha: 0)],
        stops: const [0, 0.2, 0.8, 1],
      ).createShader(Rect.fromLTRB(0, top, size.width, bottom));
    canvas.drawLine(Offset(x, top), Offset(x, bottom), line);
    final stroke = Paint()
      ..color = gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    final fill = Paint()..color = paper;
    // the star: two squares, one turned an eighth of a turn
    final r = min(size.width * 0.42, 7.0);
    for (final turn in [0.0, pi / 4]) {
      final path = Path();
      for (var k = 0; k < 4; k++) {
        final a = turn + pi / 4 + k * pi / 2;
        final o = Offset(x + r * cos(a), mid + r * sin(a));
        k == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
      }
      path.close();
      canvas.drawPath(path, fill);
      canvas.drawPath(path, stroke);
    }
    canvas.drawCircle(Offset(x, mid), r * 0.28, Paint()..color = gold);
    // the diamonds at the line's ends, where it is still seen
    final d = r * 0.45;
    for (final y in [top + (bottom - top) * 0.12, bottom - (bottom - top) * 0.12]) {
      final path = Path()
        ..moveTo(x, y - d)
        ..lineTo(x + d * 0.7, y)
        ..lineTo(x, y + d)
        ..lineTo(x - d * 0.7, y)
        ..close();
      canvas.drawPath(path, fill);
      canvas.drawPath(path, Paint()..color = gold.withValues(alpha: 0.8));
    }
  }

  @override
  bool shouldRepaint(_Fold old) => old.paper != paper;
}

/// A lesson's ayahs on the page-image Mushaf (lesson_text.dart's twin, the same inputs): each page they are on, whole
/// (its own number on it), the page's other words greyed, a line between two pages; each word as the step wants it
/// ([look]: hidden, peeked at, skipped, judged), the marker on its word and a box behind its ayah, kept in view (the
/// lesson's first words at first). A hidden word held is [onPeek] (to see it), a word shown tapped [onWord] (its
/// verdict); any other tap (a hidden word's too: never seen by a tap) [onTapPage]. With
/// [two] (the phone on its side), two pages side by side, the first on the right; a page with none beside it (the
/// last of an odd number, or one alone) as wide as the screen. One page alone with [fill]: stretched to that height
/// when shorter (the bars hidden), as the Quran page fills the screen.
class LessonImages extends StatelessWidget {
  final QuranIndex index;
  final WordBoxes boxes;
  final int first, last; // the lesson's words
  final WordLook Function(int w) look;
  final int? marker; // the word the marker is on (null: none)
  final bool guess; // ...a guess, until the model hears it
  final void Function(int w)? onPeek, onWord;
  final void Function(int w)? onHold; // a word shown held (its ayah's sheet)
  final VoidCallback? onTapPage;
  final bool two;
  final PageImageBuilder? image; // null: the downloaded page (the tests: their own)
  final PaperLook _paper; // black ink, the text alone, a warmer paper (as on the Quran page)
  PaperLook get paper => _paper.of(boxes.mushaf); // ...as this Mushaf's pages are drawn
  final double? fill; // the height one page alone fills, when shorter
  // a word brought near the top once each time its second number changes (a lesson's step: its first word); none:
  // the lesson's first words at first
  final (int, Object)? focus;
  final List<int>? only; // these of its pages alone (one turned to by a swipe: [LessonPages])
  final (int, int)? boxed; // no marker: these words in the ayah's box (a challenge: the ayah to recite)
  final Set<int>? alike; // the mutashabihat lit (alikeWord; null: not lit)

  const LessonImages(
      {super.key,
      required this.index,
      required this.boxes,
      required this.first,
      required this.last,
      required this.look,
      this.marker,
      this.guess = false,
      this.onPeek,
      this.onWord,
      this.onHold,
      this.onTapPage,
      this.two = false,
      this.image,
      PaperLook paper = const PaperLook(),
      this.fill,
      this.focus,
      this.only,
      this.boxed,
      this.alike})
      : _paper = paper; // ignore: prefer_initializing_formals

  /// The pages the lesson's words are on, in order.
  List<int> get pages => <int>{
        for (var w = first; w <= last; w++)
          if (boxes.has(w)) boxes.pages.wordPage[w],
      }.toList()
        ..sort();

  /// The same, [these] of its pages alone (one or two side by side), filling [fill] when shorter.
  LessonImages onPages(List<int> these, {double? fill}) => LessonImages(
      index: index,
      boxes: boxes,
      first: first,
      last: last,
      look: look,
      marker: marker,
      guess: guess,
      onPeek: onPeek,
      onWord: onWord,
      onHold: onHold,
      onTapPage: onTapPage,
      two: these.length > 1,
      image: image,
      paper: paper,
      fill: fill,
      focus: focus,
      only: these,
      boxed: boxed,
      alike: alike);

  @override
  Widget build(BuildContext context) {
    final pages = only ?? this.pages;
    // a big window: a page alone no wider than a screen's reading width
    if (Frame.isBig(context) && !(two && pages.length > 1)) {
      return Center(
          heightFactor: 1,
          child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: maxAppWidth), child: _build(context, pages)));
    }
    return _build(context, pages);
  }

  Widget _build(BuildContext context, List<int> pages) {
    final c = context.colors;
    if (two && pages.length > 1) {
      return Directionality(
        textDirection: TextDirection.rtl, // the first page on the right, whatever the app's language
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (var i = 0; i < pages.length; i += 2) ...[
            if (i > 0) Divider(height: 14, thickness: 1, color: c.line),
            if (i + 1 < pages.length)
              PagePair(
                line: !paper.frame || boxes.mushaf.ink,
                gap: 10,
                fold: pageFold(context, boxes.mushaf, paper),
                right: _LessonStrip(key: ValueKey((boxes.mushaf.kind, pages[i])), lesson: this, page: pages[i], half: true),
                left: _LessonStrip(key: ValueKey((boxes.mushaf.kind, pages[i + 1])), lesson: this, page: pages[i + 1], half: true),
              )
            else
              // no second page: this one as wide as the screen
              _LessonStrip(key: ValueKey((boxes.mushaf.kind, pages[i])), lesson: this, page: pages[i]),
          ],
        ]),
      );
    }
    final room = fill;
    if (pages.length == 1 && room != null) {
      // one page alone: as tall as the room there is, if it is shorter (its page and juz under the text alone too)
      final p = pages.first, crop = pageShown(boxes, p, frame: paper.frame);
      return LayoutBuilder(builder: (context, box) {
        final natural = box.maxWidth * crop.height / crop.width +
            ((pageWhole(boxes, p, crop) && !boxes.mushaf.cut) || (paper.frame && boxes.mushaf.labelled(p))
                ? 0
                : (pageFramed(boxes, p, frame: paper.frame) || pageWhole(boxes, p, crop) ? 26 : 40));
        final strip = _LessonStrip(key: ValueKey((boxes.mushaf.kind, p)), lesson: this, page: p, fill: room > natural);
        return room > natural ? SizedBox(height: room, child: strip) : strip;
      });
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final (i, p) in pages.indexed) ...[
        if (i > 0) Divider(height: 14, thickness: 1, color: c.line),
        _LessonStrip(key: ValueKey((boxes.mushaf.kind, p)), lesson: this, page: p), // another page or Mushaf: another strip
      ],
    ]);
  }
}

/// Turns the pages shown from outside them (the keyboard): [turn] 1 the next, -1 the one before.
class PageTurner {
  void Function(int way)? turn;
}

/// A lesson's pages one at a time, turned by a swipe (as a book's: the next one to the left), or by themselves to the
/// page the marker is on (the reciter's word, or the reader's) and to a step's first word when it begins; not for a
/// few seconds after the reader turned one by hand (they look elsewhere a moment), then back to the marker's page by
/// itself while [live] (reciting, or the reciter reading), even with the marker still. Two side by side with [two] (on
/// its side). Each page as tall as the room there is (or scrolled down, when longer), [bottom] left free under it.
class LessonPages extends StatefulWidget {
  final LessonImages lesson;
  final double bottom;
  final PageTurner? turner;
  final bool live;
  const LessonPages({super.key, required this.lesson, this.bottom = 0, this.turner, this.live = false});

  @override
  State<LessonPages> createState() => _LessonPagesState();
}

class _LessonPagesState extends State<LessonPages> {
  late final PageController _turn = PageController(initialPage: _start());
  DateTime _byHand = DateTime(2000); // when the reader last turned a page themselves
  static const _hold = Duration(seconds: 4); // ...left on it that long
  Timer? _back; // then back to the marker's page (live)
  bool _dragged = false; // the page moving now is the reader's own swipe

  /// Each swipe's pages: one, or two side by side.
  List<List<int>> get _slots {
    final pages = widget.lesson.pages, two = widget.lesson.two;
    return [
      for (var i = 0; i < pages.length; i += two ? 2 : 1) pages.sublist(i, two ? (i + 2).clamp(0, pages.length) : i + 1),
    ];
  }

  /// The swipe word [w] is on (null: none of them).
  int? _slotOf(int? w) {
    final l = widget.lesson;
    if (w == null || !l.boxes.has(w)) return null;
    final page = l.boxes.pages.wordPage[w];
    final i = _slots.indexWhere((slot) => slot.contains(page));
    return i < 0 ? null : i;
  }

  int _start() => _slotOf(widget.lesson.marker) ?? _slotOf(widget.lesson.focus?.$1) ?? 0;

  @override
  void didUpdateWidget(LessonPages old) {
    super.didUpdateWidget(old);
    final l = widget.lesson, was = old.lesson;
    int? to;
    if (l.marker != null && l.marker != was.marker) {
      if (DateTime.now().difference(_byHand) > _hold) to = _slotOf(l.marker);
    } else if (l.focus != null && l.focus?.$2 != was.focus?.$2) {
      to = _slotOf(l.focus!.$1); // a step begun: its page, whatever the reader looked at
    }
    if (l.two != was.two || l.pages.length != was.pages.length) to ??= _slotOf(l.marker) ?? _slotOf(l.focus?.$1);
    if (!widget.live) _back?.cancel(); // paused: the reader looks where they like
    if (to == null) return;
    final target = to;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_turn.hasClients || (_turn.page ?? -1).round() == target) return;
      _turn.animateToPage(target, duration: const Duration(milliseconds: 350), curve: Curves.easeInOutCubic);
    });
  }

  @override
  void initState() {
    super.initState();
    widget.turner?.turn = _by;
  }

  void _by(int way) {
    final at = _turn.hasClients ? _turn.page : null;
    if (at == null) return;
    _byHand = DateTime.now();
    _turn.animateToPage((at.round() + way).clamp(0, _slots.length - 1),
        duration: const Duration(milliseconds: 260), curve: Curves.easeOutCubic);
    _backLater();
  }

  /// A page turned by hand: a moment later, still live, back to the marker's page (the reader may have stopped a
  /// while: no new word to turn it).
  void _backLater() {
    _back?.cancel();
    if (!widget.live) return;
    _back = Timer(_hold, () {
      final to = _slotOf(widget.lesson.marker);
      if (!mounted || !widget.live || _dragged || to == null || !_turn.hasClients) return;
      if ((_turn.page ?? -1).round() == to) return;
      _turn.animateToPage(to, duration: const Duration(milliseconds: 350), curve: Curves.easeInOutCubic);
    });
  }

  @override
  void dispose() {
    _back?.cancel();
    if (widget.turner?.turn == _by) widget.turner?.turn = null;
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slots = _slots;
    return Directionality(
      textDirection: TextDirection.rtl, // the next page to the left, as a Mushaf's, whatever the app's language
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.depth != 0) return false;
          if (n is ScrollStartNotification && n.dragDetails != null) {
            _byHand = DateTime.now();
            _dragged = true;
            _back?.cancel();
          } else if (n is ScrollEndNotification && _dragged) {
            _dragged = false;
            _byHand = DateTime.now(); // the hold counted from where the swipe ended
            _backLater();
          }
          return false;
        },
        child: PageView.builder(
          controller: _turn,
          itemCount: slots.length,
          itemBuilder: (context, i) => LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              padding: EdgeInsets.only(bottom: widget.bottom),
              child: widget.lesson.onPages(slots[i], fill: slots[i].length == 1 ? box.maxHeight - widget.bottom : null),
            ),
          ),
        ),
      ),
    );
  }
}

class _LessonStrip extends StatefulWidget {
  final LessonImages lesson;
  final int page;
  final bool half; // one of two pages side by side (its page and juz smaller under it)
  final bool fill; // the page stretched to the height it is given (LessonImages.fill)
  const _LessonStrip({super.key, required this.lesson, required this.page, this.half = false, this.fill = false});

  @override
  State<_LessonStrip> createState() => _LessonStripState();
}

class _LessonStripState extends State<_LessonStrip> {
  late final MushafImages images = context.talqin.mushafs.imagesOf(widget.lesson.boxes.mushaf.kind);
  Future<File>? _file;
  final _strip = GlobalKey();
  int? _aimed; // the word last kept in view
  Object? _focused; // the step last brought near the top (LessonImages.focus)
  double? _width; // ...at this width (wider, as the bars hide on its side: kept in view again)

  bool get _own => widget.lesson.image != null; // the tests' own image: nothing downloaded
  bool get _bundled => widget.lesson.boxes.mushaf.bundled; // the pages inside the app: nothing downloaded

  @override
  void initState() {
    super.initState();
    if (!kIsWeb && !_own && !_bundled) _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // the page after made ready meanwhile (a passage's next sheet)
    final l = widget.lesson;
    if (!_own && widget.page < l.index.pageCount) warmPage(context, widget.page + 1, l.paper, l.boxes, l.index);
  }

  void _load() {
    final kept = images.kept(widget.page);
    _file = kept != null ? Future.value(kept) : images.page(widget.page);
  }

  /// The page's image: on the phone (at once, or once downloaded), or from its address in a browser.
  Widget _image() {
    if (_own) return widget.lesson.image!(context, widget.page);
    final l = widget.lesson;
    if (_bundled) return _fromAsset(l.boxes.mushaf, widget.page, tint: paperTint(l.paper.warmth));
    final plain = l.paper.colors || !l.boxes.mushaf.colors ? null : (int p) => pageText(l.boxes, l.index, p);
    final tint = paperTint(l.paper.warmth);
    if (kIsWeb) return _fromNetwork(l.boxes.mushaf, widget.page, plain, tint: tint);
    final kept = images.kept(widget.page);
    if (kept != null) return _fromFile(kept, widget.page, plain, tint: tint);
    return FutureBuilder<File>(
      future: _file,
      builder: (context, got) => got.data != null
          ? _fromFile(got.data!, widget.page, plain, gapless: false, tint: tint)
          : const SizedBox.expand(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lesson, b = l.boxes, page = widget.page;
    final words = b.pageWords[page - 1];
    final mine = [
      for (final w in words)
        if (w >= l.first && w <= l.last) w
    ];
    if (mine.isEmpty) return const SizedBox.shrink();
    final crop = pageShown(b, page, frame: l.paper.frame); // the whole page, its frame too, or the text alone
    // not on the phone yet: a dot while it comes, or (no internet) a way to try again
    if (!kIsWeb && !_own && !_bundled && images.kept(page) == null) {
      return FutureBuilder<File>(
        future: _file,
        builder: (context, got) => got.hasError
            ? _Waiting(failed: true, onRetry: () => setState(_load))
            : got.data == null
                ? const SizedBox(height: 160, child: _Waiting())
                : inkTheme(context, b.mushaf, l.paper, _paper(_page(l, b, mine, crop), crop)),
      );
    }
    return inkTheme(context, b.mushaf, l.paper, _paper(_page(l, b, mine, crop), crop));
  }

  /// [strip] alone, or (the text alone: [crop] not the whole page) with paper around it and its page and juz under
  /// it (the frame had them).
  Widget _paper(Widget strip, Rect crop) {
    final l = widget.lesson, page = widget.page;
    if (pageWhole(l.boxes, page, crop) && !l.boxes.mushaf.cut) return strip;
    final paper = paperColor(l.paper.warmth);
    final label = pageEndLabel(AppLocalizations.of(context), l.index, page, l.boxes.pages.pageFirst[page - 1]);
    if (pageFramed(l.boxes, page, frame: l.paper.frame) && l.boxes.mushaf.labelled(page)) {
      // in the frame the app draws, its page and juz in its cartouches
      return GestureDetector(behavior: HitTestBehavior.opaque, onTap: l.onTapPage, child: ColoredBox(color: paper, child: strip));
    }
    if (pageFramed(l.boxes, page, frame: l.paper.frame) || pageWhole(l.boxes, page, crop)) {
      // in the frame the app draws, or whole (pages 1 and 2): its page and juz under it
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: l.onTapPage,
        child: ColoredBox(
            color: paper,
            child: _withPill(strip, label, paper, small: widget.half)),
      );
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: l.onTapPage,
      child: ColoredBox(
        color: paper,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (widget.fill) Expanded(child: strip) else strip,
            PageEnd(label,
                paper: paper,
                small: widget.half,
                padding: widget.half ? const EdgeInsets.fromLTRB(4, 2, 4, 0) : const EdgeInsets.fromLTRB(4, 3, 4, 0)),
          ]),
        ),
      ),
    );
  }

  /// The page's image, [crop] of it (in its pixels) as wide as the room there is.
  Widget _page(LessonImages l, WordBoxes b, List<int> mine, Rect crop) {
    final page = widget.page;
    return LayoutBuilder(builder: (context, box) {
      final scale = box.maxWidth / crop.width;
      if (_width != box.maxWidth) {
        _width = box.maxWidth;
        _aimed = null;
      }
      Rect onScreen(int w) {
        final r = b.tap(w);
        return Rect.fromLTRB((r.left - crop.left) * scale, (r.top - crop.top) * scale, (r.right - crop.left) * scale,
            (r.bottom - crop.top) * scale);
      }

      int? wordAt(Offset local) {
        final at = Offset(local.dx / scale + crop.left, local.dy / scale + crop.top);
        for (final w in mine) {
          if (b.tap(w).inflate(4).contains(at)) return w;
        }
        return null;
      }

      // the marker kept in view, once each time it moves; else a step begun on this page: its first word near the
      // top; else (no steps: a challenge) at first, the lesson's first words on this page
      final f = l.focus;
      final step = f != null && f.$2 != _focused && mine.contains(f.$1) ? f : null;
      final aim = l.marker != null && mine.contains(l.marker)
          ? l.marker
          : (step?.$1 ?? (f == null && _aimed == null && mine.first == l.first ? l.first : null));
      if (aim != null && (aim != _aimed || step != null)) {
        SchedulerBinding.instance.addPostFrameCallback((_) {
          final ro = _strip.currentContext?.findRenderObject();
          if (!mounted || ro is! RenderBox || !ro.hasSize) return;
          _aimed = aim;
          if (step != null) _focused = step.$2;
          keepInView(context, ro, onScreen(aim), 0, near: step != null && aim == step.$1 && aim != l.first);
        });
      }
      void hold(Offset at) {
        final w = wordAt(at);
        if (w == null) return;
        if (l.look(w) == WordLook.hidden) return l.onPeek?.call(w);
        if (l.look(w) != WordLook.blank) l.onHold?.call(w);
      }

      final strip = GestureDetector(
        key: _strip,
        behavior: HitTestBehavior.opaque,
        onTapUp: (d) {
          final w = wordAt(d.localPosition);
          if (w != null && l.look(w) != WordLook.hidden && l.onWord != null) return l.onWord!(w);
          l.onTapPage?.call(); // beside the words, or a hidden word: as a tap on the page
        },
        onLongPressStart: (d) => hold(d.localPosition),
        onSecondaryTapUp: (d) => hold(d.localPosition), // a mouse's right button
        child: SizedBox(
          height: crop.height * scale,
          child: Stack(clipBehavior: Clip.hardEdge, children: [
            Positioned(
              top: -crop.top * scale,
              left: -crop.left * scale,
              width: b.width * scale,
              height: b.height * scale,
              child: CustomPaint(
                foregroundPainter: _LessonMarks(l, page, mine, scale),
                child: ColoredBox(color: paperColor(l.paper.warmth), child: _image()),
              ),
            ),
            if (pageFramed(b, page, frame: l.paper.frame))
              Positioned.fill(
                  child: pageFrame(b.mushaf, page: page, index: l.index, boxes: b, paper: paperColor(l.paper.warmth))),
          ]),
        ),
      );
      // filling a taller room: stretched down to it, as a printed page on a phone (taps and marks stretched with it)
      final h = crop.height * scale;
      if (!widget.fill || !box.maxHeight.isFinite || box.maxHeight <= h) return strip;
      // pages 1 and 2 cut to their surah's title and text (a wide block): never stretched much taller, in the middle
      final most = page <= 2 && b.mushaf.shown != null ? h * textWider : box.maxHeight;
      final stretched = SizedBox(
        height: most < box.maxHeight ? most : box.maxHeight,
        child: FittedBox(fit: BoxFit.fill, child: SizedBox(width: box.maxWidth, height: h, child: strip)),
      );
      return most < box.maxHeight ? SizedBox(height: box.maxHeight, child: Center(child: stretched)) : stretched;
    });
  }
}

class _LessonMarks extends CustomPainter {
  final LessonImages l;
  final int page;
  final List<int> mine; // the lesson's words on this page
  final double scale;
  _LessonMarks(this.l, this.page, this.mine, this.scale);

  static const c = TalqinColors.light; // the page is white in both themes

  @override
  void paint(Canvas canvas, Size size) {
    final b = l.boxes, q = b.pageWords[page - 1];
    Rect px(Rect r) => Rect.fromLTRB(r.left * scale, r.top * scale, r.right * scale, r.bottom * scale);
    final multiply = Paint()..blendMode = BlendMode.multiply;
    // the page's other words: greyed
    final paper = paperColor(l.paper.warmth), veil = Paint()..color = paper.withValues(alpha: 0.62);
    for (final w in q) {
      if (w < l.first || w > l.last) canvas.drawRect(px(b.tap(w).expandToInclude(b.ink(w)).inflate(2)), veil);
    }
    final at = l.marker;
    for (final w in mine) {
      final ink = px(b.ink(w));
      switch (l.look(w)) {
        case WordLook.hidden || WordLook.blank:
          canvas.drawRect(px(b.tap(w).expandToInclude(b.ink(w)).inflate(2)), Paint()..color = paper);
          if (w != at) {
            final box = px(b.tap(w)), y = box.top + box.height * 0.8;
            canvas.drawLine(Offset(ink.left + 2, y), Offset(ink.right - 2, y),
                Paint()
                  ..color = c.hiddenLine
                  ..strokeWidth = 2 * scale.clamp(0.6, 2.0));
          }
        case WordLook.skipped || WordLook.tashkeel || WordLook.letter || WordLook.unsure:
          final (fill, ring) = switch (l.look(w)) {
            WordLook.skipped => (c.missingBg, c.missingLine),
            WordLook.tashkeel => (c.tashkeelBg, c.tashkeelRing),
            WordLook.letter => (c.letterBg, c.letterRing),
            _ => (c.unsureBg, c.unsureLine),
          };
          final r = RRect.fromRectAndRadius(ink.inflate(5 * scale + 2), Radius.circular(6 * scale + 2));
          canvas.drawRRect(r, multiply..color = fill);
          canvas.drawRRect(r,
              Paint()
                ..color = ring
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1.4
                ..blendMode = BlendMode.multiply);
        case WordLook.faded: // outside the step at hand: as the page's other words, a little less
          canvas.drawRect(px(b.tap(w).expandToInclude(b.ink(w)).inflate(2)), Paint()..color = paper.withValues(alpha: 0.5));
        case WordLook.plain || WordLook.heard || WordLook.peeked: // peeked: as printed, no border
          break;
      }
    }
    // the mutashabihat, lit lightly (not the words hidden, nor those of another step)
    if (l.alike != null) {
      paintAlike(canvas, b, l.index, mine, l.alike!, px, scale,
          skip: (w) => switch (l.look(w)) { WordLook.hidden || WordLook.blank || WordLook.faded => true, _ => false });
    }
    // the marker's ayah (no marker: [LessonImages.boxed]): one box per line, from its first word's edge to its last's;
    // over the hidden words' paper, so it is seen round them
    final boxed = at == null ? l.boxed : null;
    if (at != null && b.has(at) || boxed != null) {
      final lines = <int, Rect>{};
      for (final w in mine) {
        if (!b.has(w)) continue;
        if (boxed != null ? w < boxed.$1 || w > boxed.$2 : !b.sameAyah(w, at!, l.index)) continue; // as it counts
        final r = px(b.tap(w));
        lines[b.line[w]] = lines[b.line[w]]?.expandToInclude(r) ?? r;
      }
      final outline = Paint()
        ..color = c.ayahLine
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4;
      for (final r in lines.values) {
        final rr = RRect.fromRectAndRadius(r, Radius.circular(8 * scale));
        canvas.drawRRect(rr, multiply..color = c.ayahBox);
        canvas.drawRRect(rr.deflate(0.7), outline);
      }
    }
    // the marker, on its word's box (a dashed outline for a guess)
    if (at != null && at >= l.first && at <= l.last && b.has(at) && b.pages.wordPage[at] == page) {
      final r = RRect.fromRectAndRadius(px(b.tap(at)).deflate(1), Radius.circular(6 * scale + 2));
      canvas.drawRRect(r, multiply..color = l.guess ? c.guessFill : c.marker);
      if (l.guess) {
        canvas.drawPath(
            dashPath(Path()..addRRect(r.deflate(0.5)), dashArray: CircularIntervalList([4.0, 3.0])),
            Paint()
              ..color = c.guessLine
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.2);
      }
    }
  }

  @override
  bool shouldRepaint(_LessonMarks old) => true; // the lesson's look changed (a new frame)
}
