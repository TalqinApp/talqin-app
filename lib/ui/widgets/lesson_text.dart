// A lesson's ayahs in the Mushaf's font, each word shown as the step wants it: plain, heard, hidden (a line where it is,
// so the lines never move), peeked at, skipped (left out of what was recited: in red), judged a mistake (its tashkeel,
// a letter, or unsure: coloured as on the Quran page; a tap shows it); each ayah's end with its
// number. The marker is a green box behind the text, as on the Quran page: on the word the reciter reads (listening),
// or where the reader is (reciting, the text hidden or not, a repeat too); a guess as the voice comes back is a soft
// box with a dashed edge. It goes to the word at once (nothing moves for nothing). Under it, a light box behind the
// marker's ayah, line by line. As in the Mushaf: a surah's title where it starts, its basmala on a line of its own
// (no number).
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:path_drawing/path_drawing.dart';

import '../../data/library.dart';
import '../../data/plans.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../mushaf/mushaf_page.dart' show alikeWord, keepInView;
import '../mushaf/ornaments.dart' show SurahTitle;
import '../theme.dart';
import 'common.dart';

/// [blank]: hidden as a line of one length, whatever the word (its size tells nothing: an answer to pick).
/// How a word shows. [faded]: the lesson's words outside the step (a part of it) at hand.
enum WordLook { plain, heard, hidden, blank, peeked, skipped, tashkeel, letter, unsure, faded }

/// The first and last word of [l] in the Mushaf text (several surahs: from the first's first word to the last's last,
/// the basmalas between them in).
(int, int) lessonWords(QuranIndex index, Lesson l) {
  final first = index.firstWord(l.sura, l.from)!;
  final sura = l.lastSura, ayah = l.lastAyah;
  var last = index.firstWord(sura, ayah)!;
  final q = index.q;
  while (last + 1 < index.length && q.sura[last + 1] == sura && q.ayah[last + 1] == ayah) {
    last++;
  }
  return (first, last);
}

class LessonText extends StatefulWidget {
  final QuranIndex index;
  final (int, int) words; // the first and last word shown (a lesson's: [lessonWords]; a challenge's passage)
  final WordLook Function(int w) look;
  final int? marker; // the word the marker is on (null: none)
  final bool guess; // ...a guess, until the model hears it
  final void Function(int w)? onPeek; // a hidden word held (to see it; a tap is the page's: never seen by a tap)
  final void Function(int w)? onWord; // a word shown tapped (its verdict)
  final void Function(int w)? onHold; // a word shown held (its ayah's sheet)
  final bool titles; // a surah's title and basmala where it starts (false: an ayah alone, its surah not told)
  // a word brought near the top once each time its second number changes (a lesson's step: its first word; the
  // lesson's first: its top)
  final (int, Object)? focus;
  final bool follow; // the marker kept in view as it moves (a lesson; a challenge's sheet fits the screen)
  final (int, int)? boxed; // no marker: these words in the ayah's box (a challenge: the ayah to recite)
  final Set<int>? alike; // the mutashabihat lit (alikeWord; null: not lit)

  const LessonText(
      {super.key,
      required this.index,
      required this.words,
      required this.look,
      this.marker,
      this.guess = false,
      this.onPeek,
      this.onWord,
      this.onHold,
      this.titles = true,
      this.focus,
      this.follow = false,
      this.boxed,
      this.alike});

  @override
  State<LessonText> createState() => _LessonTextState();
}

class _LessonTextState extends State<LessonText> {
  final _stack = GlobalKey();
  final _keys = <int, GlobalKey>{};
  final _ends = <int, GlobalKey>{}; // each ayah's number, by its last word
  Rect? _box; // where the marker is drawn
  List<Rect> _ayah = const []; // the marker's ayah, line by line
  Object? _focused; // the step last brought near the top
  int? _kept; // the marker's word last kept in view
  // laid out so far (a hizb's 1,500 words at once froze a small phone two seconds): a screenful first, then [_piece]
  // more words a frame, each piece to its ayah's end; a word asked for (the marker, a step's first) at once
  int? _built;
  (int, int)? _builtFor;
  static const _piece = 150;
  // the text's size: the reader's, as on the Quran page (its 27 is 25 here), changed with its Tt button
  late final _settings = context.talqin.settings;
  late double _size = _sizeNow;
  double get _sizeNow => 25.0 * _settings.quranSize / 27;

  @override
  void initState() {
    super.initState();
    _settings.addListener(_onSettings);
  }

  void _onSettings() {
    if (mounted && _sizeNow != _size) setState(() => _size = _sizeNow);
  }

  @override
  void dispose() {
    _settings.removeListener(_onSettings);
    super.dispose();
  }

  /// The last word laid out this frame, at an ayah's end; more next frame, until the last.
  int _upTo() {
    final q = widget.index.q;
    final (first, last) = widget.words;
    if (_builtFor != widget.words) {
      _builtFor = widget.words;
      _built = null;
    }
    var end = _built ?? first + _piece - 1;
    for (final w in [widget.marker, widget.focus?.$1]) {
      if (w != null && w > end) end = w;
    }
    if (end >= last) return _built = last;
    while (end < last && q.sura[end + 1] == q.sura[end] && q.ayah[end + 1] == q.ayah[end]) {
      end++;
    }
    _built = end;
    if (end < last) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted && _builtFor == widget.words && _built == end) setState(() => _built = end + _piece);
      });
    }
    return end;
  }

  /// A step begun ([LessonText.focus]): its first word near the top of the list it is in (the lesson's first: the top).
  void _toFocus() {
    final f = widget.focus;
    if (!mounted || f == null || f.$2 == _focused) return;
    final word = _keys[f.$1]?.currentContext;
    final pos = Scrollable.maybeOf(context)?.position;
    if (word == null || pos == null) return;
    _focused = f.$2;
    const go = Duration(milliseconds: 400);
    if (f.$1 == widget.words.$1) {
      if (pos.pixels > pos.minScrollExtent + 1) pos.animateTo(pos.minScrollExtent, duration: go, curve: Curves.easeInOutCubic);
    } else {
      Scrollable.ensureVisible(word, alignment: 0.06, duration: go, curve: Curves.easeInOutCubic);
    }
  }

  /// The marker kept in view, once each time it moves (as the Quran page: a long lesson or review scrolls with the
  /// reader; one scrolling themselves is left alone, until the next word).
  void _follow() {
    final w = widget.marker;
    if (!mounted || !widget.follow || w == null || w == _kept) return;
    final stack = _stack.currentContext?.findRenderObject(), ro = _keys[w]?.currentContext?.findRenderObject();
    if (stack is! RenderBox || ro is! RenderBox || !stack.hasSize || !ro.hasSize || !ro.attached) return;
    _kept = w;
    keepInView(context, stack, ro.localToGlobal(Offset.zero, ancestor: stack) & ro.size, 0);
  }

  /// Where the marker's word is (after this frame's layout): the box goes there; and where its ayah is.
  void _measure() {
    if (!mounted) return;
    final w = widget.marker;
    final stack = _stack.currentContext?.findRenderObject() as RenderBox?;
    Rect? at(GlobalKey? k) {
      final ro = k?.currentContext?.findRenderObject() as RenderBox?;
      if (stack == null || !stack.hasSize || ro == null || !ro.hasSize || !ro.attached) return null;
      return ro.localToGlobal(Offset.zero, ancestor: stack) & ro.size;
    }
    final r = w == null ? null : at(_keys[w]);
    final lines = <Rect>[];
    final boxed = w == null ? widget.boxed : null;
    if (w != null || boxed != null) {
      final q = widget.index.q;
      final (first, last) = widget.words;
      for (var x = first; x <= last; x++) {
        if (boxed != null ? x < boxed.$1 || x > boxed.$2 : q.sura[x] != q.sura[w!] || q.ayah[x] != q.ayah[w]) continue;
        for (final b in [at(_keys[x]), at(_ends[x])]) {
          if (b == null) continue;
          final i = lines.indexWhere((l) => (l.center.dy - b.center.dy).abs() < 14);
          if (i < 0) {
            lines.add(b);
          } else {
            lines[i] = lines[i].expandToInclude(b);
          }
        }
      }
    }
    final old = _box;
    final same = r == old ||
        (r != null &&
            old != null &&
            (r.topLeft - old.topLeft).distance < 0.5 &&
            (r.width - old.width).abs() < 0.5 &&
            (r.height - old.height).abs() < 0.5);
    if (same && listEquals(lines, _ayah)) return;
    setState(() {
      _box = r;
      _ayah = lines;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final q = widget.index.q;
    final (first, _) = widget.words;
    final last = _upTo();
    final size = _size;
    final t = AppLocalizations.of(context);
    // the blocks one under the other: a surah's title, its basmala (centred, alone), its ayahs flowing
    final blocks = <Widget>[];
    var children = <Widget>[];
    void flush() {
      if (children.isEmpty) return;
      blocks.add(Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 4,
        children: children,
      ));
      children = <Widget>[];
    }

    // from a surah's first ayah: its basmala shown above it too, as in the Mushaf (not among the words asked)
    var from = first;
    if (widget.titles && q.ayah[first] == 1) {
      while (from > 0 && q.sura[from - 1] == q.sura[first] && q.ayah[from - 1] == 0) {
        from--;
      }
    }
    for (var w = from; w <= last; w++) {
      final sura = q.sura[w], ayah = q.ayah[w];
      // a surah starting here: its title
      if (widget.titles && (w == 0 || q.sura[w - 1] != sura)) {
        flush();
        blocks.add(SurahTitle(t.surahName(context.surahName(sura))));
      }
      // the basmala: a line of its own, before and after
      if (ayah == 0 && w > from && q.ayah[w - 1] != 0) flush();
      if (ayah != 0 && w > from && q.ayah[w - 1] == 0 && q.sura[w - 1] == sura) flush();
      if (w < first) {
        // the basmala above the first ayah asked: as printed, nothing to tap
        children.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 3),
          child: Text(q.text[w],
              style: TextStyle(fontFamily: mushafFont, fontSize: size, height: 1.9, color: c.quranText)),
        ));
        continue;
      }
      final l = widget.look(w);
      final here = w == widget.marker;
      final shown = Text(q.text[w],
          style: TextStyle(
            fontFamily: mushafFont,
            fontSize: size,
            height: 1.9,
            color: switch (l) {
              WordLook.hidden || WordLook.blank => Colors.transparent,
              WordLook.heard => c.quranText, // as the text: the marker shows where the reader is
              WordLook.peeked => c.unsureText,
              WordLook.skipped => c.missingText,
              WordLook.plain => c.quranText,
              WordLook.tashkeel => c.tashkeelText,
              WordLook.letter => c.letterText,
              WordLook.unsure => c.unsureText,
              WordLook.faded => c.quranText.withValues(alpha: 0.3),
            },
          ));
      final line = Container(
          height: 2.5, decoration: BoxDecoration(color: c.hiddenLine, borderRadius: BorderRadius.circular(2)));
      // a hidden word: a line where it is (the marker on it: its box only); a blank: a line of one length
      final text = switch (l) {
        WordLook.blank => SizedBox(
            width: 64,
            height: size * 1.9,
            child: Padding(padding: EdgeInsets.only(top: size * 1.9 - 11.5, bottom: 9), child: line)),
        WordLook.hidden when !here => Stack(children: [shown, Positioned(left: 0, right: 0, bottom: 9, child: line)]),
        _ => shown,
      };
      final hold = l == WordLook.hidden
          ? (widget.onPeek == null ? null : () => widget.onPeek!(w))
          : (l == WordLook.blank || widget.onHold == null ? null : () => widget.onHold!(w));
      children.add(GestureDetector(
        onTap: l == WordLook.hidden || l == WordLook.blank || widget.onWord == null ? null : () => widget.onWord!(w),
        onLongPress: hold,
        onSecondaryTap: hold, // a mouse's right button
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Container(
            key: _keys.putIfAbsent(w, GlobalKey.new), // the marker box takes this one's place
            padding: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              // the marker's word lets the box behind it show (a hidden word too: where the reader is)
              color: here
                  ? null
                  : switch (l) {
                      WordLook.skipped => c.missingBg,
                      WordLook.tashkeel => c.tashkeelBg,
                      WordLook.letter => c.letterBg,
                      WordLook.unsure => c.unsureBg,
                      // one of the mutashabihat, lit (not hidden, nor of another step)
                      WordLook.plain || WordLook.heard || WordLook.peeked when alikeWord(widget.alike, widget.index, w) =>
                        c.alikeBg,
                      _ => null,
                    },
              borderRadius: BorderRadius.circular(8),
            ),
            child: text,
          ),
        ),
      ));
      if (ayah != 0 && (w == last || q.ayah[w + 1] != ayah)) {
        children.add(Padding(
          key: _ends.putIfAbsent(w, GlobalKey.new),
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: NumberBadge(ayah, size: 30),
        ));
      }
    }
    flush();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _measure();
      _toFocus();
      _follow();
    });
    final box = widget.marker == null ? null : _box;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Stack(key: _stack, children: [
        if ((widget.marker != null || widget.boxed != null) && _ayah.isNotEmpty)
          Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _Lines(_ayah, c.ayahBox)))),
        if (box != null)
          Positioned.fromRect(
            rect: box,
            child: IgnorePointer(
              child: CustomPaint(painter: _Box(widget.guess ? c.markerSoft : c.marker, widget.guess ? c.markerLine : null)),
            ),
          ),
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: blocks),
      ]),
    );
  }
}

/// The box behind the marker's ayah: a rounded rectangle on each of its lines.
class _Lines extends CustomPainter {
  final List<Rect> lines;
  final Color color;
  const _Lines(this.lines, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    for (final r in lines) {
      canvas.drawRRect(RRect.fromRectAndRadius(r.inflate(2), const Radius.circular(10)), Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_Lines old) => !listEquals(old.lines, lines) || old.color != color;
}

/// The marker box: filled, and a dashed edge when it is a guess.
class _Box extends CustomPainter {
  final Color fill;
  final Color? dash;
  const _Box(this.fill, this.dash);

  @override
  void paint(Canvas canvas, Size size) {
    final rr = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8));
    canvas.drawRRect(rr, Paint()..color = fill);
    if (dash != null) {
      canvas.drawPath(
        dashPath(Path()..addRRect(rr.deflate(0.5)), dashArray: CircularIntervalList([4.0, 3.0])),
        Paint()
          ..color = dash!
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
  }

  @override
  bool shouldRepaint(_Box old) => old.fill != fill || old.dash != dash;
}
