// The Warsh text everywhere but the Mushaf itself (an ayah's or a word's sheet, the tafsir, the mutashabihat, a search,
// the mistakes, the challenges, the first-run steps): the Warsh 6236 Mushaf's own lines, never a font. The lines the
// words are on are cut from its pages (inside the app), whole and in order: the words asked for as printed, the
// line's other words greyed (never cut out and moved: a box a little off could drop a mark). A line next to another
// comes with it in one piece; each line's marks that reach past its box come too, its neighbours' do not. A page
// after another: a thin bar between them; a surah's basmala (it has no word boxes): its own line from the page.
//
// Over the lines, what the caller asks: a band behind some words (one per run of them, the line's whole height:
// every band as high), words hidden (the paper over them, a line where each is). Long: a box of [QuranStrip.lines]
// lines, scrolled inside (a bar and faded edges say so), opened at [QuranStrip.focus]; a drag at its end goes on to
// the list or sheet it is in. Every strip at one scale (the page's width to the room there is, no wider than
// [QuranStrip.maxWidth]): the text as large everywhere. The paper is the reader's (white, or warmer), in the dark theme
// too. A screen reader reads the words as text.
import 'dart:math' show max, min;
import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../data/challenges.dart' show ayahEnd;
import '../../data/library.dart';
import '../../data/mushafs.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../theme.dart';
import 'paper.dart';

Expando<List<String>>? _wrong;

/// The font of Warsh words that cannot be cut from a page: a challenge's choice (where it sits on its line would tell
/// the blank's), the Mushaf's words quoted in the checker's notes. In the Mashriqi dabt, as the Warsh 6236 Mushaf prints them
/// ([mashriqiFont]); the text Mushaf's reader: its Maghribi font. A [text] with a word the Mashriqi font draws wrong
/// (68:1's first, the last of 55:38, 55:55 and 55:73: docs/font-mashriqi.md): in the Maghribi one.
String wordsFont(BuildContext context, String text) {
  final s = context.talqin;
  if (s.mushafs.chosen == MushafKind.font) return mushafFont;
  final index = s.library.index;
  if (index != null && mashriqiDrawnWrong(index).any(text.contains)) return mushafFont;
  return mashriqiFont;
}

/// The words the Mashriqi font draws wrong, taken from [index]'s text.
List<String> mashriqiDrawnWrong(QuranIndex index) => (_wrong ??= Expando())[index] ??= [
      for (final (sura, ayah, last) in const [(68, 1, false), (55, 38, true)])
        if (index.firstWord(sura, ayah) case final w?) index.q.text[last ? ayahEnd(index, w) : w],
    ];

/// The bands' colours: words heard or found (green), a mistake's (red), the ones that differ (amber). Multiplied with
/// the page: the ink stays black.
const stripGreen = Color(0xFFB4EED3), stripRed = Color(0xFFFBCACA), stripAmber = Color(0xFFFCE3A6);

class QuranStrip extends StatefulWidget {
  final int from, to; // the words shown (the app's own: Library.index)
  final Map<int, Color> tints; // a band behind these words
  final Set<int> hidden; // covered (a line where each is)
  final Set<int> faded; // shown fainter (what follows, for its sense)
  final double others; // how much the line's other words are covered (1: not seen at all, an answer to find)
  final int? lines; // at most this many lines high, the rest scrolled inside (null: every line)
  final int? focus; // the box opened at this word's line (a line above it seen too)
  final void Function(int w)? onWord; // a word tapped
  final void Function(int w)? onHold; // a word held
  final double maxWidth;

  const QuranStrip({
    super.key,
    required this.from,
    required this.to,
    this.tints = const {},
    this.hidden = const {},
    this.faded = const {},
    this.others = 0.72,
    this.lines,
    this.focus,
    this.onWord,
    this.onHold,
    this.maxWidth = 620,
  });

  /// The words of [sura]'s ayahs [first] to [last] (its basmala when [first] is 0), in [index] (null: none).
  static (int, int)? ayahs(QuranIndex index, int sura, int first, [int? last]) {
    final from = index.firstWord(sura, first);
    if (from == null) return null;
    final q = index.q, end = last ?? first;
    var to = from;
    while (to + 1 < index.length && q.sura[to + 1] == sura && q.ayah[to + 1] <= end && q.ayah[to + 1] >= q.ayah[to]) {
      to++;
    }
    return (from, to);
  }

  @override
  State<QuranStrip> createState() => _QuranStripState();
}

/// A piece of the strip: lines from one page, or the room between two.
sealed class _Piece {
  double height(double scale);
}

/// Lines next to one another on [page] (or a basmala's): the part [src] of the page (its pixels), what of it is drawn
/// ([clip]), the words on them, each line's top and bottom.
class _Lines extends _Piece {
  final int page;
  final Rect src;
  final Path clip;
  final List<int> words;
  final List<(double, double)> rows;
  _Lines(this.page, this.src, this.clip, this.words, this.rows);

  @override
  double height(double scale) => src.height * scale;
}

/// Between two pages: a thin bar; [cut]: lines left out between (three dots).
class _Gap extends _Piece {
  final bool cut;
  _Gap(this.cut);

  @override
  double height(double scale) => cut ? 16 : 9;
}

class _QuranStripState extends State<QuranStrip> {
  ScrollController? _scroll;
  List<_Piece>? _pieces;
  Object? _laidFor;

  Mushafs get _mushafs => context.talqin.mushafs;

  @override
  void initState() {
    super.initState();
    if (_mushafs.boxesOf(MushafKind.warsh6236) == null) {
      _mushafs.loadBoxes(MushafKind.warsh6236).then((_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  /// The pieces for the words asked for, worked out once for them.
  List<_Piece> _layout(WordBoxes b, QuranIndex index) {
    final key = (b, widget.from, widget.to);
    if (_laidFor == key && _pieces != null) return _pieces!;
    _laidFor = key;
    return _pieces = _layoutStrip(b, index, widget.from, widget.to);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.talqin;
    final index = s.library.index!;
    final b = _mushafs.boxesOf(MushafKind.warsh6236);
    final text = [
      for (var w = widget.from; w <= widget.to && w < index.length; w++) index.q.text[w],
    ].join(' ');
    return Semantics(
      label: text,
      textDirection: TextDirection.rtl,
      child: ExcludeSemantics(
        child: LayoutBuilder(builder: (context, box) {
          final width = box.maxWidth.isFinite ? box.maxWidth.clamp(0.0, widget.maxWidth) : widget.maxWidth;
          if (b == null) return SizedBox(height: width * 0.11); // the boxes in a moment (read once): a line's room
          final scale = width / b.width;
          final pieces = _layout(b, index);
          if (pieces.isEmpty) return const SizedBox.shrink();
          final paper = paperColor(s.settings.pageWarmth);
          final strip = _Drawn(strip: this, boxes: b, pieces: pieces, scale: scale, width: width, paper: paper);
          return Center(child: SizedBox(width: width, child: _boxed(strip, pieces, b, scale)));
        }),
      ),
    );
  }

  /// [strip] whole, or in a box [QuranStrip.lines] lines high, scrolled inside.
  Widget _boxed(Widget strip, List<_Piece> pieces, WordBoxes b, double scale) {
    final rows = <(double, double)>[]; // each line's top and bottom in the strip
    var y = 0.0;
    for (final p in pieces) {
      if (p is _Lines) {
        for (final (top, bottom) in p.rows) {
          rows.add((y + (top - p.src.top) * scale, y + (bottom - p.src.top) * scale));
        }
      }
      y += p.height(scale);
    }
    final most = widget.lines;
    if (most == null || rows.length <= most) return strip;
    final total = y, view = rows[most - 1].$2 + 4;
    var start = 0.0;
    final focus = widget.focus;
    if (focus != null && b.has(focus)) {
      // the line before the focus at the top (the first line: from the start)
      final key = (b.pages.wordPage[focus], b.line[focus]);
      var i = 0;
      for (final p in pieces) {
        if (p is! _Lines) continue;
        for (final (top, _) in p.rows) {
          if (p.page == key.$1 && (top - _lineTop(b, key.$1, key.$2)).abs() < 1) {
            start = rows[(i - 1).clamp(0, rows.length - 1)].$1;
          }
          i++;
        }
      }
    }
    start = start.clamp(0.0, total - view);
    final scroll = _scroll ??= ScrollController(initialScrollOffset: start);
    return _ScrollBox(scroll: scroll, height: view, child: strip);
  }

  static double _lineTop(WordBoxes b, int page, int line) {
    for (final w in b.pageWords[page - 1]) {
      if (b.line[w] == line) return b.tap(w).top;
    }
    return 0;
  }
}

/// The pieces of a strip for words [from] to [to] (see the top of this file).
List<_Piece> _layoutStrip(WordBoxes b, QuranIndex index, int from, int to) {
  final q = index.q;
  to = to.clamp(0, index.length - 1);
  // every line the words are on, in order; a surah's basmala before its first ayah's line
  final lines = <(int, int, bool)>[]; // page, line, the basmala's (the line above that one)
  for (var w = from; w <= to; w++) {
    if (!b.has(w)) {
      // a basmala's word: its line, above the surah's first ayah (its own page's), once
      if (q.ayah[w] != 0 || q.sura[w] == 1) continue;
      var first = w;
      while (first < index.length && !b.has(first)) {
        first++;
      }
      if (first >= index.length) continue;
      final key = (b.pages.wordPage[first], b.line[first] - 1, true);
      if (key.$2 >= 1 && !lines.contains(key) && !_hasWords(b, key.$1, key.$2)) lines.add(key);
      continue;
    }
    final key = (b.pages.wordPage[w], b.line[w], false);
    if (lines.isEmpty || lines.last != key) lines.add(key);
  }
  final pieces = <_Piece>[];
  var i = 0;
  while (i < lines.length) {
    // lines next to one another on a page: one piece
    var j = i;
    while (j + 1 < lines.length && lines[j + 1].$1 == lines[i].$1 && lines[j + 1].$2 == lines[j].$2 + 1) {
      j++;
    }
    final page = lines[i].$1;
    if (pieces.isNotEmpty) pieces.add(_Gap(lines[i - 1].$1 == page));
    pieces.add(_piece(b, page, [for (var k = i; k <= j; k++) lines[k]]));
    i = j + 1;
  }
  return pieces;
}

bool _hasWords(WordBoxes b, int page, int line) => b.pageWords[page - 1].any((w) => b.line[w] == line);

/// The lines [lines] (one after another on [page]) as one piece: their band, the marks of their words that reach past
/// it, nothing of the lines above and below.
_Lines _piece(WordBoxes b, int page, List<(int, int, bool)> lines) {
  final words = b.pageWords[page - 1];
  final first = lines.first.$2, last = lines.last.$2;
  final mine = [for (final w in words) if (b.line[w] >= first && b.line[w] <= last) w];
  // each line's band: its words' boxes (all as high); a basmala's, the line above its surah's first ayah's
  (double, double) band(int line, bool basmala) {
    final on = [for (final w in words) if (b.line[w] == (basmala ? line + 1 : line)) w];
    final top = on.map((w) => b.tap(w).top).reduce((a, x) => a < x ? a : x);
    final bottom = on.map((w) => b.tap(w).bottom).reduce((a, x) => a > x ? a : x);
    return basmala ? (top - (bottom - top), top) : (top, bottom);
  }

  final rows = [for (final (_, line, basmala) in lines) band(line, basmala)];
  final width = b.width.toDouble();
  var top = rows.first.$1, bottom = rows.last.$2;
  final inks = Path();
  for (final w in mine) {
    final r = b.ink(w).inflate(2);
    inks.addRect(r);
    if (r.top < top) top = r.top;
    if (r.bottom > bottom) bottom = r.bottom;
  }
  top = top.clamp(0, b.height.toDouble());
  bottom = bottom.clamp(top, b.height.toDouble());
  // across: the whole page; the first two (whole, in their own frame): as far as their words go, not the frame
  var left = 0.0, right = width;
  final across = mine.isNotEmpty ? mine : [for (final w in words) if (b.line[w] == first + 1) w];
  final sides = b.mushaf.openingSides;
  if (page <= sides.length && across.isNotEmpty) {
    // (on the left, room for an ayah's end sign, which no word's box has)
    // and never past the frame's inner line
    final (inLeft, inRight) = sides[page - 1];
    final k = width / 1000;
    left = max(inLeft, across.map((w) => b.tap(w).left).reduce((a, x) => a < x ? a : x) - 45 * k);
    right = min(inRight, across.map((w) => b.tap(w).right).reduce((a, x) => a > x ? a : x) + 12 * k);
  }
  // drawn: the band and its words' marks, but the marks of the lines above and below that reach into it
  final bandPath = Path()..addRect(Rect.fromLTRB(left, rows.first.$1, right, rows.last.$2));
  final others = Path();
  for (final w in words) {
    final l = b.line[w];
    if (l == first - 1 || l == last + 1) others.addRect(b.ink(w).inflate(1));
  }
  var clip = Path.combine(PathOperation.union, bandPath, inks);
  clip = Path.combine(PathOperation.difference, clip, Path.combine(PathOperation.difference, others, inks));
  return _Lines(page, Rect.fromLTRB(0, top, width, bottom), clip, mine, rows);
}

/// The strip drawn: each piece of lines from its page (decoded at the size shown), what is asked for over it.
class _Drawn extends StatelessWidget {
  final _QuranStripState strip;
  final WordBoxes boxes;
  final List<_Piece> pieces;
  final double scale, width;
  final Color paper;
  const _Drawn(
      {required this.strip,
      required this.boxes,
      required this.pieces,
      required this.scale,
      required this.width,
      required this.paper});

  @override
  Widget build(BuildContext context) {
    final w = strip.widget, b = boxes;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final decode = (width * dpr).round().clamp(200, b.width); // never more pixels than shown
    final c = TalqinColors.light; // the page is white in both themes
    return ColoredBox(
      color: paper,
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final p in pieces)
          switch (p) {
            _Gap(cut: true) => SizedBox(
                height: p.height(scale),
                child: Center(
                    child: Text('⋯', style: TextStyle(fontSize: 16, height: 1, color: c.faint)))),
            _Gap() => Container(
                height: p.height(scale),
                alignment: Alignment.center,
                child: Container(height: 3, color: c.line)),
            _Lines() => _LinesView(
                strip: w,
                boxes: b,
                piece: p,
                scale: scale,
                paper: paper,
                decode: decode,
              ),
          },
      ]),
    );
  }
}

class _LinesView extends StatelessWidget {
  final QuranStrip strip;
  final WordBoxes boxes;
  final _Lines piece;
  final double scale;
  final Color paper;
  final int decode;
  const _LinesView(
      {required this.strip,
      required this.boxes,
      required this.piece,
      required this.scale,
      required this.paper,
      required this.decode});

  int? _wordAt(Offset local) {
    final at = Offset(local.dx / scale, local.dy / scale + piece.src.top);
    for (final w in piece.words) {
      if (w >= strip.from && w <= strip.to && boxes.tap(w).contains(at)) return w;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final b = boxes, src = piece.src;
    final m = b.mushaf;
    final image = Image.asset(m.asset(piece.page),
        fit: BoxFit.fill,
        cacheWidth: decode,
        gaplessPlayback: true,
        color: paperTint(context.talqin.settings.pageWarmth),
        colorBlendMode: BlendMode.multiply,
        frameBuilder: (context, child, frame, sync) => frame == null && !sync ? const SizedBox.expand() : child);
    final drawn = SizedBox(
      height: src.height * scale,
      child: ClipPath(
        clipper: _Clip(piece.clip, src.top, scale),
        child: Stack(clipBehavior: Clip.hardEdge, children: [
          Positioned(
            top: -src.top * scale,
            left: 0,
            width: b.width * scale,
            height: b.height * scale,
            child: CustomPaint(foregroundPainter: _Marks(strip, b, piece, scale, paper), child: image),
          ),
        ]),
      ),
    );
    if (strip.onWord == null && strip.onHold == null) return drawn;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: strip.onWord == null
          ? null
          : (d) {
              final w = _wordAt(d.localPosition);
              if (w != null) strip.onWord!(w);
            },
      onLongPressStart: strip.onHold == null
          ? null
          : (d) {
              final w = _wordAt(d.localPosition);
              if (w != null) strip.onHold!(w);
            },
      child: drawn,
    );
  }
}

class _Clip extends CustomClipper<Path> {
  final Path path; // in the page's pixels
  final double top, scale;
  _Clip(this.path, this.top, this.scale);

  @override
  Path getClip(Size size) {
    // page pixels to the piece's: y' = (y - top) * scale
    return path.transform(Float64List.fromList([scale, 0, 0, 0, 0, scale, 0, 0, 0, 0, 1, 0, 0, -top * scale, 0, 1]));
  }

  @override
  bool shouldReclip(_Clip old) => old.path != path || old.top != top || old.scale != scale;
}

/// Over the page: the words not asked for greyed, the bands, the hidden words.
class _Marks extends CustomPainter {
  final QuranStrip strip;
  final WordBoxes b;
  final _Lines piece;
  final double scale;
  final Color paper;
  _Marks(this.strip, this.b, this.piece, this.scale, this.paper);

  @override
  void paint(Canvas canvas, Size size) {
    Rect px(Rect r) => Rect.fromLTRB(r.left * scale, r.top * scale, r.right * scale, r.bottom * scale);
    bool shown(int w) => w >= strip.from && w <= strip.to;
    // the line's other words: greyed
    final veil = Paint()..color = paper.withValues(alpha: strip.others), fade = Paint()..color = paper.withValues(alpha: 0.5);
    for (final w in piece.words) {
      if (!shown(w)) {
        canvas.drawRect(px(b.tap(w).expandToInclude(b.ink(w)).inflate(2)), veil);
      } else if (strip.faded.contains(w)) {
        canvas.drawRect(px(b.tap(w).expandToInclude(b.ink(w)).inflate(2)), fade);
      }
    }
    // a band behind each run of words of one colour on a line, the line's whole height
    final multiply = Paint()..blendMode = BlendMode.multiply;
    Rect? run;
    Color? color;
    int? line;
    void end() {
      if (run != null && color != null) {
        final r = RRect.fromRectAndRadius(px(run!).deflate(1.5), Radius.circular(8 * scale + 3));
        canvas.drawRRect(r, multiply..color = color);
      }
      run = null;
    }

    for (final w in piece.words) {
      final tint = shown(w) && !strip.hidden.contains(w) ? strip.tints[w] : null;
      if (tint == null || tint != color || b.line[w] != line) end();
      if (tint == null) {
        color = null;
        continue;
      }
      color = tint;
      line = b.line[w];
      run = run == null ? b.tap(w) : run!.expandToInclude(b.tap(w));
    }
    end();
    // the hidden words: the paper over them, a line where each is
    final cover = Paint()..color = paper;
    final mark = Paint() // clear, on white: a word is missing there
      ..color = Palette.gray500
      ..strokeCap = StrokeCap.round
      ..strokeWidth = (2 * scale * 2.5).clamp(2.0, 3.0);
    for (final w in piece.words) {
      if (!shown(w) || !strip.hidden.contains(w)) continue;
      canvas.drawRect(px(b.tap(w).expandToInclude(b.ink(w)).inflate(2)), cover);
      final box = px(b.tap(w)), ink = px(b.ink(w)), y = box.top + box.height * 0.8;
      final tint = strip.tints[w];
      if (tint != null) {
        canvas.drawRRect(RRect.fromRectAndRadius(box.deflate(1.5), Radius.circular(8 * scale + 3)), multiply..color = tint);
      }
      canvas.drawLine(Offset(ink.left + 2, y), Offset(ink.right - 2, y), mark);
    }
  }

  @override
  bool shouldRepaint(_Marks old) =>
      old.strip != strip || old.scale != scale || old.paper != paper || old.piece != piece;
}

/// A box [height] high showing [child], scrolled inside: a bar beside it and the edges faded where there is more; a
/// drag at its end goes on to the list or sheet around it.
class _ScrollBox extends StatefulWidget {
  final ScrollController scroll;
  final double height;
  final Widget child;
  const _ScrollBox({required this.scroll, required this.height, required this.child});

  @override
  State<_ScrollBox> createState() => _ScrollBoxState();
}

class _ScrollBoxState extends State<_ScrollBox> {
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final outer = Scrollable.maybeOf(context);
    final box = SizedBox(
      height: widget.height,
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          // at its end, a drag goes on to the list around it (the box is not a trap)
          if (n is OverscrollNotification && n.dragDetails != null && outer != null) {
            final o = outer.position;
            o.jumpTo((o.pixels + n.overscroll).clamp(o.minScrollExtent, o.maxScrollExtent));
          }
          if (n is ScrollUpdateNotification || n is ScrollEndNotification) setState(() {});
          return true; // the list around it hears nothing of this one's scrolling
        },
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(
              overscroll: false, dragDevices: {...PointerDeviceKind.values}), // a mouse drags it too
          child: Scrollbar(
            controller: widget.scroll,
            thumbVisibility: true,
            child: ListenableBuilder(
              listenable: widget.scroll,
              builder: (context, child) {
                final p = widget.scroll.hasClients ? widget.scroll.position : null;
                final above = p != null && p.hasContentDimensions && p.pixels > 1;
                final below = p == null || !p.hasContentDimensions || p.pixels < p.maxScrollExtent - 1;
                return ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (r) => LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      above ? Colors.transparent : Colors.black,
                      Colors.black,
                      Colors.black,
                      below ? Colors.transparent : Colors.black,
                    ],
                    stops: [0, 26 / r.height, 1 - 26 / r.height, 1],
                  ).createShader(r),
                  child: child,
                );
              },
              child: SingleChildScrollView(
                controller: widget.scroll,
                physics: const ClampingScrollPhysics(),
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      box,
      Padding(
        padding: const EdgeInsets.only(top: 3),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.unfold_more_rounded, size: 14, color: c.primaryText),
          const SizedBox(width: 3),
          Text(t.stripScroll, style: TextStyle(fontSize: 11.5, color: c.primaryText, height: 1.3)),
        ]),
      ),
    ]);
  }
}
