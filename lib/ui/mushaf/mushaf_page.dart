// One Mushaf page, in the Quran page's list that scrolls down from page to page: a title where a surah starts, the
// basmala on its own centred line, the ayahs flowing like a page (only mistakes coloured, reciting from memory), and
// under it the page's number between two lines (where the next page starts). The page the reciter is on keeps the marker in
// view: a page just begun comes to the top of the screen, further down the list moves as the marker goes lower. The yellow marker is not painted on the word: it is one box behind the text
// that glides from word to word. On the same line the edge on the side it moves to goes first and the other follows,
// so the box stretches over the gap and settles on the new word; on a new line it grows from the word's start.
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:path_drawing/path_drawing.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

import '../../data/library.dart';
import '../../data/settings.dart';
import '../theme.dart';
import 'ornaments.dart';
import 'words_block.dart';

/// What the words of a page look like now.
@immutable
class PageLook {
  final Mode mode;
  final Map<int, WordVerdict> verdicts;
  final Set<int> said; // heard live, not judged yet (memorize: shown at once)
  final List<Extra> extras;
  final bool hidden; // the text hidden: each word shows as it is said
  final bool basmalaHeard; // said before the place was known, so its words got no verdicts
  final Set<int> revealed; // hidden words the reader tapped to peek at
  final Set<int> recited; // hidden: words recited in an earlier recitation on this screen, shown as they are

  const PageLook(
      {required this.mode,
      required this.verdicts,
      required this.said,
      required this.extras,
      required this.hidden,
      required this.basmalaHeard,
      this.revealed = const {},
      this.recited = const {}});
}

/// The marker's word: the word being said (following) or the next word to say (memorize). Following, as the voice
/// comes back after a pause, it moves at once to the word the reciter is probably at, a guess until the model hears it.
int? markerWord(Marker m, Mode mode) =>
    m.next ?? (m.current == null ? null : (mode == Mode.memorize || m.before ? m.current! + 1 : m.current));

const _glideMs = 140;
const _followMs = 70; // the trailing edge starts this much later
const _ease = Cubic(0.3, 0.7, 0.4, 1);

enum _Glide { jump, stretch, grow }

/// Where the marker box is, and how it looks: the painter listens to it.
class _MarkerBox extends ChangeNotifier {
  Rect? rect;
  Color color = Colors.transparent;
  Color? dash; // a guess: a dashed outline
  double radius = 6;

  void set(Rect? r, Color c, Color? d, double rad) {
    if (r == rect && c == color && d == dash && rad == radius) return;
    rect = r;
    color = c;
    dash = d;
    radius = rad;
    notifyListeners();
  }
}

class _MarkerPainter extends CustomPainter {
  final _MarkerBox box;
  _MarkerPainter(this.box) : super(repaint: box);

  @override
  void paint(Canvas canvas, Size size) {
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
  bool shouldRepaint(_MarkerPainter old) => old.box != box;
}

class MushafPage extends StatefulWidget {
  final QuranIndex index;
  final int page;
  final PageLook look;
  final ValueListenable<Marker> marker;
  final double fontSize;
  final bool follows; // the page the reciter is on: the marker is kept in view
  final bool Function()? mayScroll; // ...unless the reader is moving the list by hand (or just did)
  final String Function(int sura) surahTitle;
  final String pageLabel;
  final void Function(int word) onWord; // a word tapped
  final void Function(Extra extra) onExtra;
  final void Function(int word)? onHold; // a word held (an ayah's number: its last word)
  final VoidCallback? onTap; // a tap beside the words (or on an ayah's number)

  const MushafPage({
    super.key,
    required this.index,
    required this.page,
    required this.look,
    required this.marker,
    required this.fontSize,
    required this.follows,
    this.mayScroll,
    required this.surahTitle,
    required this.pageLabel,
    required this.onWord,
    required this.onExtra,
    this.onHold,
    this.onTap,
  });

  @override
  State<MushafPage> createState() => _MushafPageState();
}

class _MushafPageState extends State<MushafPage> with TickerProviderStateMixin {
  final _stackKey = GlobalKey();
  final _blockKeys = <GlobalKey>[];
  final _box = _MarkerBox();
  late final AnimationController _glide =
      AnimationController(vsync: this, duration: const Duration(milliseconds: _glideMs + _followMs))..addListener(_paintMarker);
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
    ..addListener(_paintMarker);
  _Glide _kind = _Glide.jump;
  Rect? _from, _to;
  int? _shown; // the word the marker is on (or going to)

  int get _first => widget.index.pageFirst[widget.page - 1];
  int get _last => widget.index.pageLast[widget.page - 1];

  @override
  void initState() {
    super.initState();
    widget.marker.addListener(_onMarker);
  }

  @override
  void didUpdateWidget(MushafPage old) {
    super.didUpdateWidget(old);
    if (old.marker != widget.marker) {
      old.marker.removeListener(_onMarker);
      widget.marker.addListener(_onMarker);
    }
    if (widget.follows && !old.follows) {
      // the reciter came to this page (its marker may be placed already): into view
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted && _to != null) _keepInView(_to!);
      });
    }
  }

  @override
  void dispose() {
    widget.marker.removeListener(_onMarker);
    _glide.dispose();
    _pulse.dispose();
    _box.dispose();
    super.dispose();
  }

  void _onMarker() {
    // the marker moved without the words changing: the layout is the same, the box can move now
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.idle) {
      _place(animate: true);
    } else {
      SchedulerBinding.instance.addPostFrameCallback((_) => _place(animate: true));
    }
  }

  Rect? _rectOf(int w) {
    final stack = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    if (stack == null || !stack.hasSize) return null;
    for (final k in _blockKeys) {
      final ro = k.currentContext?.findRenderObject();
      if (ro is RenderWordsBlock && ro.hasWord(w)) {
        final r = ro.wordRect(w);
        return r?.shift(ro.localToGlobal(Offset.zero, ancestor: stack));
      }
    }
    return null;
  }

  Rect _current() {
    final t = _glide.value;
    final to = _to!;
    switch (_kind) {
      case _Glide.jump:
        return to;
      case _Glide.stretch:
        final from = _from!;
        final lead = _ease.transform((t * (_glideMs + _followMs) / _glideMs).clamp(0.0, 1.0));
        final trail = _ease.transform(((t * (_glideMs + _followMs) - _followMs) / _glideMs).clamp(0.0, 1.0));
        final leftLeads = to.left < from.left;
        double l(double a, double b, double p) => a + (b - a) * p;
        return Rect.fromLTRB(
          l(from.left, to.left, leftLeads ? lead : trail),
          l(from.top, to.top, lead),
          l(from.right, to.right, leftLeads ? trail : lead),
          l(from.bottom, to.bottom, lead),
        );
      case _Glide.grow:
        final p = _ease.transform(t);
        return Rect.fromLTRB(to.right + (to.left - to.right) * p, to.top, to.right, to.bottom);
    }
  }

  /// The marker box's look on the word it is on (lookOf on the web page).
  (Color, Color?) _look(int w, TalqinColors c) {
    final look = widget.look;
    if (look.mode != Mode.memorize) {
      final guess = widget.marker.value.next != null;
      return guess ? (c.markerSoft, c.markerLine) : (c.marker, null);
    }
    final hide = look.hidden && widget.index.q.ayah[w] != 0;
    final waiting = !look.verdicts.containsKey(w) && !look.said.contains(w) && hide;
    if (waiting) {
      if (!_pulse.isAnimating) _pulse.repeat(reverse: true);
      return (Color.lerp(c.marker, c.markerSoft, Curves.easeInOut.transform(_pulse.value))!, null);
    }
    if (_pulse.isAnimating) _pulse.stop();
    return (c.markerSoft, null);
  }

  void _paintMarker() {
    if (!mounted) return;
    final w = _shown;
    if (w == null || _to == null) return _box.set(null, Colors.transparent, null, 0);
    final (color, dash) = _look(w, context.colors);
    _box.set(_current(), color, dash, widget.fontSize * 0.22);
  }

  void _place({required bool animate}) {
    if (!mounted) return;
    final at = markerWord(widget.marker.value, widget.look.mode);
    if (at == null || at < _first || at > _last) {
      _shown = _to = null;
      if (_pulse.isAnimating) _pulse.stop();
      _paintMarker();
      return;
    }
    final rect = _rectOf(at);
    if (rect == null) return;
    if (_shown == at && _to != null && (rect.topLeft - _to!.topLeft).distance < 0.5 && (rect.width - _to!.width).abs() < 0.5 && (rect.height - _to!.height).abs() < 0.5) {
      _paintMarker(); // the same place (its look may have changed)
      return;
    }
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final from = _to == null ? null : _current();
    if (from == null || !animate || reduce || _shown == at) {
      _kind = _Glide.jump; // the same word moved (text size, a word's look), or less motion asked for
    } else if ((from.center.dy - rect.center.dy).abs() < rect.height * 0.4) {
      _kind = _Glide.stretch;
    } else {
      _kind = _Glide.grow;
    }
    _from = from;
    _to = rect;
    _shown = at;
    if (_kind == _Glide.jump) {
      _glide.value = 1;
    } else {
      _glide.forward(from: 0);
    }
    _paintMarker();
    if (widget.follows) _keepInView(rect);
  }

  /// Keeps the marker (rectangle [r] on this page) in view, by moving the list: while it is on the page's first part,
  /// the page's top at the top of the screen (a page just begun is placed there); further down, when it leaves the
  /// middle of the screen, back to a little above the middle.
  void _keepInView(Rect r) {
    if (!widget.follows || !(widget.mayScroll?.call() ?? true)) return;
    final page = _stackKey.currentContext?.findRenderObject();
    if (page is! RenderBox || !page.attached) return;
    final viewport = RenderAbstractViewport.maybeOf(page);
    final scrollable = Scrollable.maybeOf(context);
    if (viewport == null || scrollable == null) return;
    final pos = scrollable.position;
    if (pos.isScrollingNotifier.value) return; // the reader is scrolling (or it is moving there already)
    final h = pos.viewportDimension;
    final double target;
    if (r.bottom + _pad.top <= 0.75 * h) {
      target = viewport.getOffsetToReveal(page, 0).offset - _pad.top; // the page's top at the top
    } else {
      final at = viewport.getOffsetToReveal(page, 0, rect: r).offset; // the list's offset with the marker at the top
      final top = at - pos.pixels;
      if (top >= 0.15 * h && top + r.height <= 0.75 * h) return;
      target = at - h * 0.38;
    }
    final to = target.clamp(pos.minScrollExtent, pos.maxScrollExtent);
    if ((to - pos.pixels).abs() < 4) return;
    pos.animateTo(to, duration: const Duration(milliseconds: 460), curve: Curves.easeInOutCubic);
  }

  static const _pad = EdgeInsets.fromLTRB(18, 14, 18, 0);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final q = widget.index.q;
    final look = widget.look;
    final memorize = look.mode == Mode.memorize;
    final base = TextStyle(
      fontFamily: quranFont,
      fontSize: widget.fontSize,
      height: 2.05,
      leadingDistribution: TextLeadingDistribution.even,
      color: c.quranText,
    );
    final at = markerWord(widget.marker.value, look.mode);
    final extrasAfter = <int, List<Extra>>{};
    if (memorize) {
      for (final x in look.extras) {
        (extrasAfter[x.after] ??= []).add(x);
      }
    }
    final children = <Widget>[];
    var block = <Run>[];
    var basmalaLine = false;
    var blockIndex = 0;
    void flush() {
      if (block.isEmpty) return;
      if (_blockKeys.length <= blockIndex) _blockKeys.add(GlobalKey());
      final key = _blockKeys[blockIndex++];
      final runs = block;
      Run? runAt(Offset at) {
        final ro = key.currentContext?.findRenderObject();
        return ro is RenderWordsBlock ? ro.runAt(at) : null;
      }
      children.add(GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (d) {
          final run = runAt(d.localPosition);
          if (run?.word != null) return widget.onWord(run!.word!);
          if (run?.extra != null) return widget.onExtra(run!.extra!);
          widget.onTap?.call();
        },
        onLongPressStart: (d) {
          final run = runAt(d.localPosition);
          final w = run?.word ?? run?.endOf;
          if (w != null) widget.onHold?.call(w);
        },
        child: WordsBlock(key: key, runs: runs, base: base),
      ));
      block = [];
    }

    for (var w = _first; w <= _last; w++) {
      final sura = q.sura[w], ayah = q.ayah[w];
      if (w == 0 || q.sura[w - 1] != sura) {
        flush();
        children.add(SurahTitle(widget.surahTitle(sura)));
      }
      if ((ayah == 0) != basmalaLine) {
        flush();
        basmalaLine = ayah == 0;
      }
      final v = look.verdicts[w] ??
          (ayah == 0 && look.basmalaHeard ? WordVerdict(w: w, v: Verdict.ok, t0: 0, t1: 0) : null);
      final hide = look.hidden && ayah != 0; // the basmala is never hidden: it is not part of what is memorised
      block.add(_wordRun(w, q.text[w], v, w == at, look, hide, c));
      for (final x in extrasAfter[w] ?? const <Extra>[]) {
        block.add(const Run(' ', TextStyle()));
        block.add(Run(' + ', TextStyle(fontFamily: uiFont, fontSize: widget.fontSize * 0.55, color: Colors.white, fontWeight: FontWeight.w700),
            extra: x, fill: c.extra));
      }
      final last = w == _last || q.ayah[w + 1] != ayah || q.sura[w + 1] != sura;
      if (ayah != 0 && last) {
        block.add(const Run('\u00A0', TextStyle())); // a space that keeps the ayah's end on its last word's line
        block.add(Run.ayahEnd(ayah, c.ayahMark, q.markers['$sura:$ayah'] ?? '\u2007\u2007\u2007', endOf: w));
        block.add(const Run(' ', TextStyle()));
      } else {
        block.add(const Run(' ', TextStyle()));
      }
    }
    flush();
    // after this frame's layout: the marker to its word (the words may have moved)
    SchedulerBinding.instance.addPostFrameCallback((_) => _place(animate: true));
    return Padding(
      padding: _pad,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Stack(key: _stackKey, children: [
          Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: _MarkerPainter(_box)))),
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
        ]),
        // the page's end: its number and juz between two lines, the next page under it
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 18, 4, 6),
          child: Row(children: [
            Expanded(child: Divider(color: c.line, thickness: 1)),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 10),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: c.line),
              ),
              child: Text(widget.pageLabel, style: TextStyle(fontSize: 12.5, color: c.soft, fontWeight: FontWeight.w700)),
            ),
            Expanded(child: Divider(color: c.line, thickness: 1)),
          ]),
        ),
      ]),
    );
  }

  /// A hidden word: a grey box; the word itself once recited in an earlier recitation here; or, once the reader tapped
  /// it to peek, in a soft colour (seen, not said).
  Run _hiddenRun(int w, String text, bool here, PageLook look, TalqinColors c) => look.recited.contains(w)
      ? Run(text, TextStyle(color: c.quranText), word: w)
      : look.revealed.contains(w)
          ? Run(text, TextStyle(color: c.soft), word: w, ring: here ? null : c.line)
          : Run(text, const TextStyle(color: Colors.transparent), word: w, fill: here ? null : c.hiddenBg);

  /// A word's own look (classOf on the web page).
  Run _wordRun(int w, String text, WordVerdict? v, bool here, PageLook look, bool hide, TalqinColors c) {
    if (look.mode != Mode.memorize) {
      // following: the words keep the text's colour (the marker shows where the reciter is); with the text hidden, a
      // word shows once heard (the words just said come with every move of the marker); a word skipped is not heard
      final heard = (v != null && v.v != Verdict.missing) || look.said.contains(w);
      if (hide && !heard) return _hiddenRun(w, text, here, look, c);
      return Run(text, TextStyle(color: c.quranText), word: w);
    }
    if (v != null) {
      final ring = here ? c.markerLine : null; // said again: the marker on a word already judged
      return switch (v.v) {
        Verdict.ok => Run(text, TextStyle(color: c.quranText), word: w, ring: ring), // only the mistakes are coloured
        Verdict.tashkeel => Run(text, TextStyle(color: c.tashkeelText), word: w, fill: c.tashkeelBg, ring: ring ?? c.tashkeelRing),
        Verdict.letter => Run(text, TextStyle(color: c.letterText), word: w, fill: c.letterBg, ring: ring ?? c.letterRing),
        Verdict.missing => Run(
            text,
            TextStyle(color: c.missingText, decoration: TextDecoration.lineThrough, decorationColor: c.missingLine, decorationThickness: 1.5),
            word: w,
            fill: c.missingBg,
            ring: ring),
        Verdict.unsure => Run(
            text,
            TextStyle(
                color: c.unsureText,
                decoration: TextDecoration.underline,
                decorationStyle: TextDecorationStyle.dotted,
                decorationColor: c.unsureLine,
                decorationThickness: 2),
            word: w,
            fill: c.unsureBg,
            ring: ring),
      };
    }
    if (look.said.contains(w)) return Run(text, TextStyle(color: c.quranText), word: w); // its verdict comes at the pause
    if (hide) return _hiddenRun(w, text, here, look, c);
    return Run(text, TextStyle(color: c.quranText), word: w);
  }
}
