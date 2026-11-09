// A lesson's ayahs in the Mushaf's font, each word shown as the step wants it: plain, heard, hidden (its place kept,
// so the lines never move), peeked at, skipped (left out of what was recited: in red); each ayah's end with its
// number. The marker is a green box behind the text, as on the Quran page: on the word the reciter reads (listening),
// or where the reader is (reciting, the text hidden or not, a repeat too); a guess as the voice comes back is a soft
// box with a dashed edge. It glides along a line and moves at once to another line.
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:path_drawing/path_drawing.dart';

import '../../data/library.dart';
import '../../data/plans.dart';
import '../theme.dart';
import 'common.dart';

enum WordLook { plain, heard, hidden, peeked, skipped }

/// The first and last word of [l] in the Mushaf text.
(int, int) lessonWords(QuranIndex index, Lesson l) {
  final first = index.firstWord(l.sura, l.from)!;
  var last = index.firstWord(l.sura, l.to)!;
  final q = index.q;
  while (last + 1 < index.length && q.sura[last + 1] == l.sura && q.ayah[last + 1] == l.to) {
    last++;
  }
  return (first, last);
}

class LessonText extends StatefulWidget {
  final QuranIndex index;
  final Lesson lesson;
  final WordLook Function(int w) look;
  final int? marker; // the word the marker is on (null: none)
  final bool guess; // ...a guess, until the model hears it
  final void Function(int w)? onTap; // a hidden word tapped (to peek)

  const LessonText(
      {super.key, required this.index, required this.lesson, required this.look, this.marker, this.guess = false, this.onTap});

  @override
  State<LessonText> createState() => _LessonTextState();
}

class _LessonTextState extends State<LessonText> {
  final _stack = GlobalKey();
  final _keys = <int, GlobalKey>{};
  Rect? _box; // where the marker is drawn
  bool _glide = false; // ...moved along the same line: it glides there

  /// Where the marker's word is (after this frame's layout): the box goes there.
  void _measure() {
    if (!mounted) return;
    final w = widget.marker;
    final stack = _stack.currentContext?.findRenderObject() as RenderBox?;
    final word = w == null ? null : _keys[w]?.currentContext?.findRenderObject() as RenderBox?;
    Rect? r;
    if (stack != null && stack.hasSize && word != null && word.hasSize && word.attached) {
      r = word.localToGlobal(Offset.zero, ancestor: stack) & word.size;
    }
    final old = _box;
    if (r == old ||
        (r != null &&
            old != null &&
            (r.topLeft - old.topLeft).distance < 0.5 &&
            (r.width - old.width).abs() < 0.5 &&
            (r.height - old.height).abs() < 0.5)) {
      return;
    }
    setState(() {
      _glide = r != null && old != null && (r.center.dy - old.center.dy).abs() < r.height * 0.4;
      _box = r;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final q = widget.index.q;
    final (first, last) = lessonWords(widget.index, widget.lesson);
    const size = 25.0;
    final children = <Widget>[];
    for (var w = first; w <= last; w++) {
      final l = widget.look(w);
      final here = w == widget.marker;
      final text = Text(q.text[w],
          style: TextStyle(
            fontFamily: quranFont,
            fontSize: size,
            height: 1.9,
            color: switch (l) {
              WordLook.hidden => Colors.transparent,
              WordLook.heard => here ? c.quranText : c.quranHeard, // on the green box: dark, to be read
              WordLook.peeked => c.unsureText,
              WordLook.skipped => c.missingText,
              WordLook.plain => c.quranText,
            },
          ));
      children.add(GestureDetector(
        onTap: l == WordLook.hidden && widget.onTap != null ? () => widget.onTap!(w) : null,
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
                      WordLook.hidden => c.hiddenBg,
                      WordLook.skipped => c.missingBg,
                      _ => null,
                    },
              borderRadius: BorderRadius.circular(8),
            ),
            child: text,
          ),
        ),
      ));
      if (w == last || q.ayah[w + 1] != q.ayah[w]) {
        children.add(Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: NumberBadge(q.ayah[w], size: 30),
        ));
      }
    }
    SchedulerBinding.instance.addPostFrameCallback((_) => _measure());
    final box = widget.marker == null ? null : _box;
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Stack(key: _stack, children: [
        if (box != null)
          AnimatedPositioned.fromRect(
            rect: box,
            duration: Duration(milliseconds: _glide && !reduce ? 160 : 0),
            curve: const Cubic(0.3, 0.7, 0.4, 1),
            child: IgnorePointer(
              child: CustomPaint(painter: _Box(widget.guess ? c.markerSoft : c.marker, widget.guess ? c.markerLine : null)),
            ),
          ),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          children: children,
        ),
      ]),
    );
  }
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
