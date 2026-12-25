// One Mushaf page, in the Quran page's list that scrolls down from page to page: a title where a surah starts, the
// basmala on its own centred line, the ayahs flowing like a page (only mistakes coloured, mistake detection), and
// under it the page's number between two lines (where the next page starts). The page the reciter is on keeps the
// marker in view: a page just begun comes to the top of the screen, further down the list moves as the marker goes
// lower, scrolling gently (the one thing that moves while reciting: a jump is hard to read on from). The marker is not
// painted on the word: it is one box behind the text, in a layer of its own, that goes to the word at once (no glide:
// a slow phone keeps its time for the model, and the marker is on the word as soon as it is heard); under it, a light
// box behind the ayah it is in, line by line (where the reader is, at a glance).
import 'dart:math' show pi;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:path_drawing/path_drawing.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

import '../../data/library.dart';
import '../../data/settings.dart';
import '../../l10n/app_localizations.dart';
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
  final bool hidden; // the text hidden: only the words before the marker show (hides)
  final bool hideAll; // ...none of them: nothing recited yet (the words before show once the reader starts)
  final int? hiddenFrom; // ...those before this word, not reciting (as the last recitation left it): else the marker's
  final bool basmalaHeard; // said before the place was known, so its words got no verdicts
  final Set<int> revealed; // hidden words the reader tapped to peek at
  final bool playing; // a reciter reads (the marker on their word): hidden, the word being read shows too
  final bool ayahBoxes; // a box around the marker's ayah; off: only the words lit as they are heard
  final bool boxBefore; // ...its place boxed before anything is heard (else only once the reader is heard)
  final int? openAt; // nothing lit: the word kept in view, as the page opened at it (null: none, the page's top)
  // nothing lit: words [boxWords.$1]..[boxWords.$2] boxed exactly, not the boxed word's ayah (similar ayahs, counted
  // another way than the Mushaf's: may be part of one of its ayahs, or more than one)
  final (int, int)? boxWords;
  final Set<int>? alike; // the mutashabihat lit (alikeWord; null: not lit)

  const PageLook(
      {required this.mode,
      required this.verdicts,
      required this.said,
      required this.extras,
      required this.hidden,
      this.hideAll = false,
      this.hiddenFrom,
      required this.basmalaHeard,
      this.revealed = const {},
      this.playing = false,

      this.ayahBoxes = true,
      this.boxBefore = true,
      this.openAt,
      this.boxWords,
      this.alike});

  /// Whether word [w] (of ayah [ayah]) is hidden now, the words before [before] showing (shownBefore): all the words
  /// from the marker on, even those said or judged before (the reader went back to say them again); before reciting
  /// ([hideAll]), every word. The basmala is never hidden: it is not part of what is memorised.
  bool hides(int w, int ayah, int? before) {
    if (!hidden || ayah == 0) return false;
    if (hideAll) return true;
    if (before != null) return w >= before;
    // the place not known yet: the words heard show
    final v = verdicts[w];
    return !(said.contains(w) || (v != null && (mode == Mode.memorize || v.v != Verdict.missing)));
  }
}

/// The marker's word: the word being said (following) or the next word to say (memorize). Following, as the voice
/// comes back after a pause, it moves at once to the word the reciter is probably at, a guess until the model hears it.
int? markerWord(Marker m, Mode mode) =>
    m.next ?? (m.current == null ? null : (mode == Mode.memorize || m.before ? m.current! + 1 : m.current));

/// The text hidden: the words before this one show, those the reader is past (the last heard; a reciter [playing]: up
/// to the word being read). Not the marker's guess ahead.
int? shownBefore(Marker m, {bool playing = false}) => m.current == null ? null : m.current! + 1 + (playing ? 1 : 0);

/// The text hidden: the words before this one show, as the page is drawn now (null: not hidden, or the place unknown):
/// the reader's own (not reciting: where their last recitation got to), else the marker's (shownBefore).
int? hiddenStart(PageLook look, Marker m) =>
    !look.hidden ? null : look.hiddenFrom ?? shownBefore(m, playing: look.playing);

/// The word lit: the marker's (markerWord), not before anything is heard unless [waiting] (a reciter reads), and
/// never a word of a basmala ([index]'s count: in the Kufan one, the Fatiha's is its first ayah, lit as the others).
int? litWord(Marker m, PageLook look, QuranIndex index, {required bool waiting}) {
  if (m.before && m.next == null && !waiting) return null;
  final at = markerWord(m, look.mode);
  if (at == null || at < 0 || at >= index.length || index.q.ayah[at] == 0) return null;
  return at;
}

/// The word whose ayah is boxed: the lit one ([lit]); nothing lit yet, the next word to say (the place: the reader
/// recites from its ayah's first word), only when the place is boxed before anything is heard ([PageLook.boxBefore]),
/// or a reciter reads. Never the basmala; none when the reader turned the boxes off.
int? boxedWord(Marker m, PageLook look, QuranIndex index, int? lit) {
  if (!look.ayahBoxes) return null;
  if (lit == null && m.before && m.next == null && !look.boxBefore && !look.playing) return null;
  final at = lit ?? markerWord(m, look.mode);
  if (at == null || at < 0 || at >= index.length || index.q.ayah[at] == 0) return null;
  return at;
}

/// The marker box's look on word [w] of ayah [ayah] (lookOf on the web page): its colour, and a dashed outline for a
/// guess; [before]: the text hidden, the words before it show (shownBefore).
(Color, Color?) markerColors(Marker m, PageLook look, int w, int ayah, int? before, TalqinColors c) {
  if (look.mode != Mode.memorize) return m.next != null ? (c.guessFill, c.guessLine) : (c.marker, null);
  return (look.hides(w, ayah, before) ? c.marker : c.markerSoft, null); // waiting on a hidden word: the stronger
}

/// Keeps the marker (rectangle [r] on [page], whose content starts [top] below its edge) in view, by moving the list
/// [context] is in: while it is on the page's first part, the page's top at the top of the screen (a page just begun
/// is placed there); further down, when it leaves the middle of the screen, back to a little above the middle. [near]:
/// a lesson's step begun there: near the top of the screen (the page's top, while it is on its first part).
void keepInView(BuildContext context, RenderBox page, Rect r, double top, {bool near = false}) {
  if (!page.attached) return;
  final viewport = RenderAbstractViewport.maybeOf(page);
  final scrollable = Scrollable.maybeOf(context);
  if (viewport == null || scrollable == null) return;
  final pos = scrollable.position;
  if (pos.isScrollingNotifier.value && !near) return; // the reader is scrolling (or it is moving there already)
  final h = pos.viewportDimension;
  final double target;
  if (near && r.top + top > 0.2 * h) {
    target = viewport.getOffsetToReveal(page, 0, rect: r).offset - h * 0.06; // a little below the top
  } else if (r.bottom + top <= 0.75 * h) {
    target = viewport.getOffsetToReveal(page, 0).offset - top; // the page's top at the top
  } else {
    final at = viewport.getOffsetToReveal(page, 0, rect: r).offset; // the list's offset with the marker at the top
    final above = at - pos.pixels;
    if (above >= 0.15 * h && above + r.height <= 0.75 * h) return;
    target = at - h * 0.38;
  }
  final to = target.clamp(pos.minScrollExtent, pos.maxScrollExtent);
  if ((to - pos.pixels).abs() < 4) return;
  pos.animateTo(to, duration: const Duration(milliseconds: 400), curve: Curves.easeInOutCubic);
}

/// Where the marker box is, and how it looks: the painter listens to it. With the box behind its ayah.
class _MarkerBox extends ChangeNotifier {
  Rect? rect;
  Color color = Colors.transparent;
  Color? dash; // a guess: a dashed outline
  double radius = 6;
  List<Rect> ayah = const []; // the marker's ayah on this page: one rectangle per line
  Color ayahColor = Colors.transparent, ayahLine = Colors.transparent; // its fill and outline

  void setAyah(List<Rect> lines, Color c, Color line) {
    if (listEquals(lines, ayah) && c == ayahColor && line == ayahLine) return;
    ayah = lines;
    ayahColor = c;
    ayahLine = line;
    notifyListeners();
  }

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
  bool shouldRepaint(_MarkerPainter old) => old.box != box;
}

class MushafPage extends StatefulWidget {
  final QuranIndex index;
  final int page;
  final PageLook look;
  final ValueListenable<Marker> marker;
  final bool waiting; // before anything is heard: the word to say lit (a reciter reads), else its ayah boxed only
  final double fontSize;
  final bool follows; // the page the reciter is on: the marker is kept in view
  final bool Function()? mayScroll; // ...unless the reader is moving the list by hand (or just did)
  final String Function(int sura) surahTitle;
  final String pageLabel;
  final void Function(int word) onWord; // a word tapped
  final void Function(Extra extra) onExtra;
  final void Function(int word, bool number)? onHold; // a word held ([number]: an ayah's number, its last word)
  final VoidCallback? onTap; // a tap beside the words (or on an ayah's number)

  const MushafPage({
    super.key,
    required this.index,
    required this.page,
    required this.look,
    required this.marker,
    this.waiting = true,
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

class _MushafPageState extends State<MushafPage> {
  final _stackKey = GlobalKey();
  final _blockKeys = <GlobalKey>[];
  final _box = _MarkerBox();
  Rect? _to; // where the marker is
  int? _shown; // the word it is on
  Rect? _aim; // where the list is kept in view: the marker, else (nothing lit yet) the word the page opened at
  int? _before; // the text hidden: the words before this one show, as last built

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
    if (widget.waiting != old.waiting) {
      SchedulerBinding.instance.addPostFrameCallback((_) => _place()); // lit now, or no longer
    }
    if (widget.follows && !old.follows) {
      // the reciter came to this page (its marker may be placed already): into view
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted && _aim != null) _keepInView(_aim!);
      });
    }
  }

  @override
  void dispose() {
    widget.marker.removeListener(_onMarker);
    _box.dispose();
    super.dispose();
  }

  int? _litWord() => litWord(widget.marker.value, widget.look, widget.index, waiting: widget.waiting);

  void _onMarker() {
    final phase = SchedulerBinding.instance.schedulerPhase;
    if (_wordsChange()) {
      // the text hidden, words to show or hide here: built again (the box placed after)
      if (phase == SchedulerPhase.persistentCallbacks) {
        SchedulerBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() {});
        });
      } else {
        setState(() {});
      }
      return;
    }
    // the marker moved without the words changing: the layout is the same, the box can move now
    if (phase == SchedulerPhase.idle) {
      _place();
    } else {
      SchedulerBinding.instance.addPostFrameCallback((_) => _place());
    }
  }

  /// The text hidden: whether the marker's move shows or hides words of this page (those between where the words
  /// before it showed from, and now).
  bool _wordsChange() {
    if (!widget.look.hidden || widget.look.hideAll) return false;
    final a = _before, b = hiddenStart(widget.look, widget.marker.value);
    if (a == b) return false;
    if (a == null || b == null) return true;
    final lo = a < b ? a : b, hi = a < b ? b : a;
    return lo <= _last && hi > _first;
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

  (Color, Color?) _look(int w, TalqinColors c) =>
      markerColors(widget.marker.value, widget.look, w, widget.index.q.ayah[w], _before, c);

  void _paintMarker() {
    if (!mounted) return;
    final w = _shown;
    if (w == null || _to == null) return _box.set(null, Colors.transparent, null, 0);
    final (color, dash) = _look(w, context.colors);
    _box.set(_to, color, dash, widget.fontSize * 0.22);
  }

  /// The box behind the ayah word [at] is in: its words on this page, line by line (an ayah may go on to the next
  /// page). Not the basmala.
  void _placeAyah(int? at, (int, int)? words) {
    final q = widget.index.q;
    var lines = const <Rect>[];
    if (words case (final a, final b)) {
      if (a <= _last && b >= _first) lines = _linesOf(a < _first ? _first : a, b > _last ? _last : b);
    } else if (at != null && at >= 0 && at < widget.index.length && q.ayah[at] != 0) {
      var a = at, b = at;
      while (a > 0 && q.sura[a - 1] == q.sura[at] && q.ayah[a - 1] == q.ayah[at]) {
        a--;
      }
      while (b + 1 < widget.index.length && q.sura[b + 1] == q.sura[at] && q.ayah[b + 1] == q.ayah[at]) {
        b++;
      }
      if (a <= _last && b >= _first) lines = _linesOf(a < _first ? _first : a, b > _last ? _last : b);
    }
    _box.setAyah(lines, context.colors.ayahBox, context.colors.ayahLine);
  }

  /// Where words [a]..[b] of this page are, line by line, in the page's own place (a little wider than the words).
  List<Rect> _linesOf(int a, int b) {
    final stack = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    if (stack == null || !stack.hasSize) return const [];
    final pad = widget.fontSize * 0.12;
    return [
      for (final k in _blockKeys)
        if (k.currentContext?.findRenderObject() case final RenderWordsBlock ro when ro.hasSize)
          for (final r in ro.linesOf(a, b))
            Rect.fromLTRB(r.left - pad, r.top, r.right + pad, r.bottom).shift(ro.localToGlobal(Offset.zero, ancestor: stack)),
    ];
  }

  /// The marker to its word, at once (and the list moved to keep it in view).
  void _place() {
    if (!mounted) return;
    final at = _litWord();
    final look = widget.look;
    _placeAyah(boxedWord(widget.marker.value, look, widget.index, at), look.ayahBoxes && at == null ? look.boxWords : null);
    if (at == null || at < _first || at > _last) {
      _shown = _to = null;
      _paintMarker();
      _aimAt(at == null ? _openedAt() : null);
      return;
    }
    final rect = _rectOf(at);
    if (rect == null) return;
    if (_shown == at && _to != null && (rect.topLeft - _to!.topLeft).distance < 0.5 && (rect.width - _to!.width).abs() < 0.5 && (rect.height - _to!.height).abs() < 0.5) {
      _paintMarker(); // the same place (its look may have changed)
      return;
    }
    _to = _aim = rect;
    _shown = at;
    _paintMarker();
    if (widget.follows) _keepInView(rect);
  }

  /// Nothing lit: the word the page opened at ([PageLook.openAt]: an ayah asked for, or a surah starting low on it).
  int? _openedAt() {
    final at = widget.look.openAt;
    return at == null || at < 0 || at >= widget.index.length ? null : at;
  }

  /// Nothing lit: the word the page opened at still comes into view (low on its page), once each time it moves.
  void _aimAt(int? w) {
    final rect = w == null || w < _first || w > _last ? null : _rectOf(w);
    final was = _aim;
    _aim = rect;
    if (rect != null && widget.follows && (was == null || (rect.topLeft - was.topLeft).distance >= 0.5)) _keepInView(rect);
  }

  /// Keeps the marker (rectangle [r] on this page) in view, by moving the list: while it is on the page's first part,
  /// the page's top at the top of the screen (a page just begun is placed there); further down, when it leaves the
  /// middle of the screen, back to a little above the middle.
  void _keepInView(Rect r) {
    if (!widget.follows || !(widget.mayScroll?.call() ?? true)) return;
    final page = _stackKey.currentContext?.findRenderObject();
    if (page is RenderBox) keepInView(context, page, r, _pad.top);
  }

  static const _pad = EdgeInsets.fromLTRB(18, 14, 18, 0);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final q = widget.index.q;
    final look = widget.look;
    final memorize = look.mode == Mode.memorize;
    final base = TextStyle(
      fontFamily: mushafFont,
      fontSize: widget.fontSize,
      height: 2.05,
      leadingDistribution: TextLeadingDistribution.even,
      color: c.quranText,
    );
    final at = _litWord();
    final before = _before = hiddenStart(look, widget.marker.value);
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
      void hold(Offset at) {
        final run = runAt(at);
        final w = run?.word ?? run?.endOf;
        if (w != null) widget.onHold?.call(w, run?.word == null);
      }
      children.add(GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (d) {
          final run = runAt(d.localPosition);
          if (run?.word != null) return widget.onWord(run!.word!);
          if (run?.extra != null) return widget.onExtra(run!.extra!);
          widget.onTap?.call();
        },
        onLongPressStart: (d) => hold(d.localPosition),
        onSecondaryTapUp: (d) => hold(d.localPosition), // a mouse's right button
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
      block.add(_wordRun(w, q.text[w], v, w == at, look, look.hides(w, ayah, before), c));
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
    SchedulerBinding.instance.addPostFrameCallback((_) => _place());
    return Padding(
      padding: _pad,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Stack(key: _stackKey, children: [
          Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: _MarkerPainter(_box)))),
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
        ]),
        PageEnd(widget.pageLabel),
      ]),
    );
  }

  /// A hidden word: a line where it is (the marker on it: its box only); or, once the reader tapped it to peek, in a
  /// soft colour (seen, not said), no border.
  Run _hiddenRun(int w, String text, bool here, PageLook look, TalqinColors c) => look.revealed.contains(w)
      ? Run(text, TextStyle(color: c.soft), word: w)
      : Run(text, const TextStyle(color: Colors.transparent), word: w, line: here ? null : c.hiddenLine);

  /// A word's own look (classOf on the web page); [hide]: PageLook.hides.
  Run _wordRun(int w, String text, WordVerdict? v, bool here, PageLook look, bool hide, TalqinColors c) {
    if (hide) return _hiddenRun(w, text, here, look, c);
    final alike = alikeWord(look.alike, widget.index, w) ? c.alikeBg : null; // a mistake's box instead, if any
    if (look.mode != Mode.memorize) {
      // following: the words keep the text's colour (the marker shows where the reciter is)
      return Run(text, TextStyle(color: c.quranText), word: w, band: alike);
    }
    if (v != null) {
      final ring = here ? c.markerLine : null; // said again: the marker on a word already judged
      return switch (v.v) {
        Verdict.ok => Run(text, TextStyle(color: c.quranText), word: w, ring: ring, band: alike), // only the mistakes are coloured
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
    return Run(text, TextStyle(color: c.quranText), word: w, band: alike); // said: its verdict comes at the pause
  }
}

/// Whether word [w] is in one of the mutashabihat: [alike], their ayahs (Mutashabihat.ayahs, the text's count; null:
/// none lit).
bool alikeWord(Set<int>? alike, QuranIndex index, int w) {
  if (alike == null) return false;
  final q = index.text.q;
  return q.ayah[w] != 0 && alike.contains(q.sura[w] * 1000 + q.ayah[w]);
}

/// "Page n · Juz m · Hizb k" for [page], whose first word is [first].
String pageEndLabel(AppLocalizations t, QuranIndex index, int page, int first) =>
    '${t.pageN(page)} · ${juzHizb(t, index, first)}';

/// "Juz m · Hizb k": those word [w] is in.
String juzHizb(AppLocalizations t, QuranIndex index, int w) =>
    '${t.juzN(index.juzOf(w))} · ${t.hizbN(index.hizbOf(w))}';

/// A page's end: its number, juz and hizb between two eight-pointed stars, thin gold lines fading out to the sides.
/// On a page image's [paper] (its text alone, without the frame that had them): the light theme's colours, in the
/// dark theme too.
class PageEnd extends StatelessWidget {
  final String label;
  final Color? paper;
  final EdgeInsets padding;
  final bool small; // under a page half as wide (two side by side)
  const PageEnd(this.label,
      {super.key, this.paper, this.padding = const EdgeInsets.fromLTRB(4, 18, 4, 6), this.small = false});

  @override
  Widget build(BuildContext context) {
    Widget line(bool start) => Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                  begin: start ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
                  end: start ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
                  colors: [pageGold.withValues(alpha: 0), pageGold.withValues(alpha: 0.55)]),
            ),
          ),
        );
    return Padding(
      padding: padding,
      // a narrow screen: cut rather than over the edge (a line left each side, the same: in the middle)
      child: LayoutBuilder(builder: (context, box) => Row(children: [
        line(true),
        ConstrainedBox(
            constraints: BoxConstraints(maxWidth: (box.maxWidth - 32).clamp(0, double.infinity)),
            child: Padding(
                padding: EdgeInsets.symmetric(horizontal: small ? 3 : 5),
                child: PagePill(label, paper: paper, small: small))),
        line(false),
      ])),
    );
  }
}

/// The gold of a page's end ([PageEnd]).
const pageGold = Color(0xFFB0904F);

/// A page's number, juz and hizb between two small eight-pointed stars ([PageEnd]'s; on the frame drawn round a page
/// image, its bottom line: image_page.dart). On a page image's [paper]: the light theme's colours, in the dark theme
/// too.
class PagePill extends StatelessWidget {
  final String label;
  final Color? paper;
  final bool small;
  const PagePill(this.label, {super.key, this.paper, this.small = false});

  /// Its height (the frame's bottom line goes through its middle).
  static double heightOf({bool small = false}) => small ? 17 : 21;

  @override
  Widget build(BuildContext context) {
    final c = paper == null ? context.colors : TalqinColors.light;
    final star = SizedBox.square(
        dimension: small ? 7 : 9, child: CustomPaint(painter: _Star(pageGold, paper ?? c.page)));
    return SizedBox(
      height: heightOf(small: small),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        star,
        SizedBox(width: small ? 5 : 7),
        Flexible(
          child: Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: small ? 10 : 11, height: 1.2, color: c.soft, fontWeight: FontWeight.w700)),
        ),
        SizedBox(width: small ? 5 : 7),
        star,
      ]),
    );
  }
}

/// An eight-pointed star (two squares, one turned an eighth), a dot of the paper in its middle.
class _Star extends CustomPainter {
  final Color color, paper;
  const _Star(this.color, this.paper);

  @override
  void paint(Canvas canvas, Size size) {
    final o = size.center(Offset.zero), r = size.shortestSide / 2;
    final star = Path();
    for (final turn in [0.0, pi / 4]) {
      star.addPolygon([for (var i = 0; i < 4; i++) o + Offset.fromDirection(turn + i * pi / 2, r)], true);
    }
    canvas.drawPath(star, Paint()..color = color.withValues(alpha: 0.85));
    canvas.drawCircle(o, r * 0.3, Paint()..color = paper);
  }

  @override
  bool shouldRepaint(_Star old) => old.color != color || old.paper != paper;
}
