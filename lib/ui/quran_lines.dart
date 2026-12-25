// A few ayahs in the Mushaf's font, drawn as on the Quran page: the basmala on its own line, each ayah's number in its
// ornament, the words in the look the caller gives them, and the marker as the page draws it (its box on the word,
// a faint outlined box behind its ayah, line by line). For the first-run steps and the Mushaf's look in the settings.
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:path_drawing/path_drawing.dart';

import '../data/library.dart';
import 'mushaf/words_block.dart';
import 'theme.dart';

class QuranLines extends StatefulWidget {
  final QuranIndex index;
  final int from, to; // the first and the last word
  final double size;
  final Run Function(int w, String text)? look; // a word's look (null: the text's colour)
  final int? marker; // the word the marker is on (null: none)
  final bool soft; // the marker's lighter colour (mistake detection, or a guess)
  final bool guess; // ...with a dashed outline (following, before the model heard the word)
  final String? font; // another font than the reader's (the Mushaf's settings: each dabt's own sight)

  const QuranLines({
    super.key,
    required this.index,
    required this.from,
    required this.to,
    required this.size,
    this.look,
    this.marker,
    this.soft = false,
    this.guess = false,
    this.font,
  });

  @override
  State<QuranLines> createState() => _QuranLinesState();
}

class _QuranLinesState extends State<QuranLines> {
  final _stack = GlobalKey();
  final List<GlobalKey> _keys = [];
  final _box = _Box();

  @override
  void dispose() {
    _box.dispose();
    super.dispose();
  }

  /// The marker's box and its ayah's lines, once the words are laid out (in the stack's own place).
  void _place() {
    if (!mounted) return;
    final stack = _stack.currentContext?.findRenderObject() as RenderBox?;
    final w = widget.marker;
    final q = widget.index.q;
    if (stack == null || !stack.hasSize || w == null || w < widget.from || w > widget.to || q.ayah[w] == 0) {
      return _box.set(null, const []);
    }
    var a = w, b = w;
    while (a > widget.from && q.ayah[a - 1] == q.ayah[w] && q.sura[a - 1] == q.sura[w]) {
      a--;
    }
    while (b < widget.to && q.ayah[b + 1] == q.ayah[w] && q.sura[b + 1] == q.sura[w]) {
      b++;
    }
    final pad = widget.size * 0.12;
    Rect? rect;
    final lines = <Rect>[];
    for (final k in _keys) {
      if (k.currentContext?.findRenderObject() case final RenderWordsBlock ro when ro.hasSize) {
        final at = ro.localToGlobal(Offset.zero, ancestor: stack);
        if (ro.hasWord(w)) rect = ro.wordRect(w)?.shift(at);
        for (final r in ro.linesOf(a, b)) {
          lines.add(Rect.fromLTRB(r.left - pad, r.top, r.right + pad, r.bottom).shift(at));
        }
      }
    }
    _box.set(rect, lines);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final q = widget.index.q;
    final base = TextStyle(
      fontFamily: widget.font ?? mushafFont,
      fontSize: widget.size,
      height: 2.05,
      leadingDistribution: TextLeadingDistribution.even,
      color: c.quranText,
    );
    final blocks = <List<Run>>[];
    var block = <Run>[];
    for (var w = widget.from; w <= widget.to && w < widget.index.length; w++) {
      final sura = q.sura[w], ayah = q.ayah[w];
      if (w > widget.from && (ayah == 0) != (q.ayah[w - 1] == 0) && block.isNotEmpty) {
        blocks.add(block); // the basmala is a line of its own
        block = [];
      }
      block.add(widget.look?.call(w, q.text[w]) ?? Run(q.text[w], TextStyle(color: c.quranText), word: w));
      final last = w == widget.to || q.ayah[w + 1] != ayah || q.sura[w + 1] != sura;
      if (ayah != 0 && last) {
        block.add(const Run(' ', TextStyle()));
        block.add(Run.ayahEnd(ayah, c.ayahMark, q.markers['$sura:$ayah'] ?? '   ', endOf: w));
      }
      block.add(const Run(' ', TextStyle()));
    }
    if (block.isNotEmpty) blocks.add(block);
    while (_keys.length < blocks.length) {
      _keys.add(GlobalKey());
    }
    _box.look(widget.guess ? c.guessFill : (widget.soft ? c.markerSoft : c.marker), widget.guess ? c.guessLine : null, c.ayahBox,
        c.ayahLine, widget.size * 0.22);
    SchedulerBinding.instance.addPostFrameCallback((_) => _place()); // after the words are laid out
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Stack(key: _stack, children: [
        Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: _Painter(_box)))),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [for (var i = 0; i < blocks.length; i++) WordsBlock(key: _keys[i], runs: blocks[i], base: base)],
        ),
      ]),
    );
  }
}

class _Box extends ChangeNotifier {
  Rect? rect;
  List<Rect> ayah = const [];
  Color color = Colors.transparent, ayahColor = Colors.transparent, ayahLine = Colors.transparent;
  Color? dash;
  double radius = 6;

  void look(Color c, Color? d, Color a, Color line, double rad) {
    if (c == color && d == dash && a == ayahColor && line == ayahLine && rad == radius) return;
    color = c;
    dash = d;
    ayahColor = a;
    ayahLine = line;
    radius = rad;
    notifyListeners(); // painted again (nothing is built for it)
  }

  void set(Rect? r, List<Rect> lines) {
    if (r == rect && _same(lines, ayah)) return;
    rect = r;
    ayah = lines;
    notifyListeners();
  }

  static bool _same(List<Rect> a, List<Rect> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// As the Quran page paints it (mushaf_page.dart's _MarkerPainter): the ayah's lines, then the word's box.
class _Painter extends CustomPainter {
  final _Box box;
  _Painter(this.box) : super(repaint: box);

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Paint()
      ..color = box.ayahLine
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    for (final a in box.ayah) {
      final rr = RRect.fromRectAndRadius(a, Radius.circular(box.radius * 1.4));
      canvas.drawRRect(rr, Paint()..color = box.ayahColor);
      canvas.drawRRect(rr.deflate(0.65), outline);
    }
    final r = box.rect;
    if (r == null) return;
    final rr = RRect.fromRectAndRadius(r, Radius.circular(box.radius));
    canvas.drawRRect(rr, Paint()..color = box.color);
    if (box.dash != null) {
      canvas.drawPath(
        dashPath(Path()..addRRect(rr.deflate(0.5)), dashArray: CircularIntervalList([4.0, 3.0])),
        Paint()
          ..color = box.dash!
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
  }

  @override
  bool shouldRepaint(_Painter old) => old.box != box;
}
