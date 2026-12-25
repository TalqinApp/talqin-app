// One paragraph of the Mushaf (an ayah run, or the basmala on its own line): the words laid out once as one text, each
// with its own colour, a rounded box behind the words that need one (a mistake), and a line where a hidden word is.
// It knows where every word is, for the marker, the box behind the ayah being recited, and taps.
import 'package:flutter/material.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

import 'ornaments.dart';

/// A piece of a paragraph: a word (with its look), a space, an ayah's end, or the sign of an extra word.
@immutable
class Run {
  final String text;
  final TextStyle style; // colour and decoration (the font comes from the block)
  final int? word; // the word's index in the whole Quran
  final Extra? extra; // the "+" of words heard that are not in the ayah
  final Color? fill; // a rounded box behind it
  final Color? ring; // a rounded outline around it
  final Color? line; // a line where it is (a hidden word: its place, to recite)
  final Color? band; // a light tint behind it, joined with the next words' on its line (up to its ayah's end)
  final int? ayah; // an ayah's end: its number, drawn in its ornament (ornaments.dart)...
  final Color? ornament; // ...in this colour
  final int? endOf; // ...and the ayah's last word (a tap on the ornament is a tap on the ayah)

  const Run(this.text, this.style, {this.word, this.extra, this.fill, this.ring, this.line, this.band})
      : ayah = null,
        ornament = null,
        endOf = null;

  /// An ayah's end: [glyph], the Mushaf font's own ayah-end sign, unseen between two no-break spaces, holds its place
  /// in the text (on the line of the ayah's last word, which a no-break space before it keeps), and the ornament
  /// with the number is drawn there.
  const Run.ayahEnd(int n, Color color, String glyph, {this.endOf})
      : text = '\u00A0$glyph\u00A0',
        style = const TextStyle(color: Color(0x00000000)),
        ayah = n,
        ornament = color,
        word = null,
        extra = null,
        fill = null,
        ring = null,
        line = null,
        band = null;

  bool get boxed => word != null || extra != null;
}

class WordsBlock extends LeafRenderObjectWidget {
  final List<Run> runs;
  final TextStyle base; // the Mushaf font, its size and line height
  final TextAlign align;
  final TextScaler scaler;

  const WordsBlock({super.key, required this.runs, required this.base, this.align = TextAlign.center, this.scaler = TextScaler.noScaling});

  @override
  RenderWordsBlock createRenderObject(BuildContext context) => RenderWordsBlock(runs, base, align, scaler);

  @override
  void updateRenderObject(BuildContext context, RenderWordsBlock renderObject) {
    renderObject
      ..scaler = scaler
      ..align = align
      ..setText(runs, base);
  }
}

class RenderWordsBlock extends RenderBox {
  List<Run> _runs;
  TextStyle _base;
  final TextPainter _tp;
  List<int> _starts = const []; // each run's first character
  Map<int, int> _wordRun = const {}; // word -> its run
  List<Rect?>? _rects; // each boxed run's rectangle, after layout

  RenderWordsBlock(this._runs, this._base, TextAlign align, TextScaler scaler)
      : _tp = TextPainter(textDirection: TextDirection.rtl, textAlign: align, textScaler: scaler) {
    _tp.text = _span();
  }

  set align(TextAlign a) {
    if (_tp.textAlign == a) return;
    _tp.textAlign = a;
    markNeedsLayout();
  }

  set scaler(TextScaler s) {
    if (_tp.textScaler == s) return;
    _tp.textScaler = s;
    markNeedsLayout();
  }

  void setText(List<Run> runs, TextStyle base) {
    if (identical(runs, _runs) && base == _base) return;
    final boxesChanged = !_sameBoxes(runs, _runs);
    _runs = runs;
    _base = base;
    final span = _span();
    switch (_tp.text!.compareTo(span)) {
      case RenderComparison.identical:
        if (boxesChanged) markNeedsPaint();
      case RenderComparison.metadata:
      case RenderComparison.paint:
        _tp.text = span;
        markNeedsPaint();
      case RenderComparison.layout:
        _tp.text = span;
        markNeedsLayout();
    }
  }

  /// The same boxes behind the words, and the same ayah ends (which the text itself does not show)?
  static bool _sameBoxes(List<Run> a, List<Run> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].fill != b[i].fill || a[i].ring != b[i].ring || a[i].line != b[i].line || a[i].band != b[i].band) {
        return false;
      }
      if (a[i].ayah != b[i].ayah || a[i].ornament != b[i].ornament) return false;
    }
    return true;
  }

  TextSpan _span() {
    final starts = <int>[];
    final wordRun = <int, int>{};
    var at = 0;
    for (var i = 0; i < _runs.length; i++) {
      starts.add(at);
      at += _runs[i].text.length;
      final w = _runs[i].word;
      if (w != null) wordRun[w] = i;
    }
    _starts = starts;
    _wordRun = wordRun;
    _rects = null;
    return TextSpan(style: _base, children: [for (final r in _runs) TextSpan(text: r.text, style: r.style)]);
  }

  double get _fontSize => _tp.textScaler.scale(_base.fontSize ?? 28);

  @override
  void performLayout() {
    _tp.layout(minWidth: constraints.maxWidth, maxWidth: constraints.maxWidth);
    _rects = null;
    size = constraints.constrain(Size(constraints.maxWidth, _tp.height));
  }

  /// Where run i's glyphs are, on their (first) line: from its first glyph to its last, and the line's middle.
  (double, double, double)? _spanOf(int i) {
    final r = _runs[i];
    if (r.text.isEmpty) return null;
    final boxes =
        _tp.getBoxesForSelection(TextSelection(baseOffset: _starts[i], extentOffset: _starts[i] + r.text.length));
    if (boxes.isEmpty) return null;
    final first = boxes.first;
    var left = first.left, right = first.right;
    for (final b in boxes) {
      if ((b.top - first.top).abs() < 1) {
        if (b.left < left) left = b.left;
        if (b.right > right) right = b.right;
      }
    }
    return (left, right, (first.top + first.bottom) / 2);
  }

  /// The box of run i: its glyphs on their line, a little wider, as tall as the words' letters and marks.
  Rect? _rectOf(int i) {
    final at = _spanOf(i);
    if (at == null) return null;
    final (left, right, cy) = at;
    final fs = _fontSize;
    final padX = fs * 0.12;
    return Rect.fromLTRB(left - padX, cy - fs * 0.78, right + padX, cy + fs * 0.72);
  }

  List<Rect?> get rects {
    if (_rects != null) return _rects!;
    return _rects = [for (var i = 0; i < _runs.length; i++) _runs[i].boxed ? _rectOf(i) : null];
  }

  bool hasWord(int w) => _wordRun.containsKey(w);

  /// Where words [first]..[last] are in this block (with their ayah's end), line by line: one rectangle per line.
  List<Rect> linesOf(int first, int last) {
    if (!hasSize) return const [];
    final rs = rects;
    final fs = _fontSize;
    final lines = <Rect>[];
    for (var i = 0; i < _runs.length; i++) {
      final run = _runs[i];
      final w = run.word ?? run.endOf;
      if (w == null || w < first || w > last) continue;
      Rect? r = rs[i];
      if (r == null && run.endOf != null) {
        final at = _spanOf(i);
        if (at != null) r = Rect.fromLTRB(at.$1, at.$3 - fs * 0.78, at.$2, at.$3 + fs * 0.72);
      }
      if (r == null) continue;
      final k = lines.indexWhere((l) => (l.center.dy - r!.center.dy).abs() < fs * 0.5);
      if (k < 0) {
        lines.add(r);
      } else {
        lines[k] = lines[k].expandToInclude(r);
      }
    }
    return lines;
  }

  /// Where word w is in this block (null: not here).
  Rect? wordRect(int w) {
    final i = _wordRun[w];
    return i == null || !hasSize ? null : rects[i];
  }

  /// The word (or extra word) at a point, or the nearest within a finger's reach.
  Run? runAt(Offset p) {
    if (!hasSize) return null;
    Run? best;
    var bestD = 18.0;
    final rs = rects;
    for (var i = 0; i < _runs.length; i++) {
      final r = rs[i];
      if (r == null) continue;
      if (r.contains(p)) return _runs[i];
      final dx = p.dx < r.left ? r.left - p.dx : (p.dx > r.right ? p.dx - r.right : 0.0);
      final dy = p.dy < r.top ? r.top - p.dy : (p.dy > r.bottom ? p.dy - r.bottom : 0.0);
      final d = dx + dy;
      if (d < bestD) {
        bestD = d;
        best = _runs[i];
      }
    }
    return best;
  }

  @override
  bool hitTestSelf(Offset position) => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    final canvas = context.canvas;
    final rs = rects;
    final radius = Radius.circular(_fontSize * 0.22);
    // the bands first: the words' rectangles joined on each line, until a word without one or an ayah's end
    Rect? band;
    Color? bandColor;
    void endBand() {
      if (band != null) canvas.drawRRect(RRect.fromRectAndRadius(band!.shift(offset), radius), Paint()..color = bandColor!);
      band = null;
    }

    for (var i = 0; i < _runs.length; i++) {
      final run = _runs[i], r = rs[i];
      if (run.ayah != null || (run.boxed && run.band == null)) {
        endBand();
        continue;
      }
      if (r == null || run.band == null) continue; // a space: the band goes on over it
      if (band != null && (bandColor != run.band || (band!.center.dy - r.center.dy).abs() >= _fontSize * 0.5)) endBand();
      band = band?.expandToInclude(r) ?? r;
      bandColor = run.band;
    }
    endBand();
    for (var i = 0; i < _runs.length; i++) {
      final run = _runs[i];
      final r = rs[i];
      if (r == null) continue;
      final rr = RRect.fromRectAndRadius(r.shift(offset), radius);
      if (run.fill != null) canvas.drawRRect(rr, Paint()..color = run.fill!);
      if (run.ring != null) {
        canvas.drawRRect(
            rr.deflate(0.75),
            Paint()
              ..color = run.ring!
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5);
      }
      if (run.line != null) {
        // under where the letters would be, from the word's first letter to its last
        final fs = _fontSize, y = r.bottom - fs * 0.17;
        canvas.drawLine(
            offset + Offset(r.left + fs * 0.12, y),
            offset + Offset(r.right - fs * 0.12, y),
            Paint()
              ..color = run.line!
              ..strokeWidth = fs * 0.08 < 2 ? 2 : fs * 0.08
              ..strokeCap = StrokeCap.round);
      }
    }
    _tp.paint(canvas, offset);
    for (var i = 0; i < _runs.length; i++) {
      final run = _runs[i];
      if (run.ayah == null) continue;
      final at = _spanOf(i);
      if (at == null) continue;
      final (left, right, cy) = at;
      final color = run.ornament ?? _base.color!;
      // a little larger than the font's own sign, for the Latin digits; its medallion on the line's middle, where the
      // font puts it too
      paintAyahMark(canvas, offset + Offset((left + right) / 2, cy), _fontSize * 1.35, run.ayah!, color,
          fill: color.withValues(alpha: 0.08));
    }
  }

  @override
  void dispose() {
    _tp.dispose();
    super.dispose();
  }
}
