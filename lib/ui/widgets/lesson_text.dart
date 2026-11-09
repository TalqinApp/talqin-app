// A lesson's ayahs in the Mushaf's font, each word shown as the step wants it: plain, heard, hidden (its place kept,
// so the lines never move), peeked at, skipped (left out of what was recited: in red); the word the reciter is reading
// in the marker's green; each ayah's end with its number.
import 'package:flutter/material.dart';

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

class LessonText extends StatelessWidget {
  final QuranIndex index;
  final Lesson lesson;
  final WordLook Function(int w) look;
  final int? reading; // the word the reciter reads now
  final void Function(int w)? onTap; // a hidden word tapped (to peek)

  const LessonText({super.key, required this.index, required this.lesson, required this.look, this.reading, this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final q = index.q;
    final (first, last) = lessonWords(index, lesson);
    final size = 25.0;
    final children = <Widget>[];
    for (var w = first; w <= last; w++) {
      final l = look(w);
      final now = w == reading;
      final text = Text(q.text[w],
          style: TextStyle(
            fontFamily: quranFont,
            fontSize: size,
            height: 1.9,
            color: switch (l) {
              WordLook.hidden => Colors.transparent,
              WordLook.heard => c.quranHeard,
              WordLook.peeked => c.unsureText,
              WordLook.skipped => c.missingText,
              WordLook.plain => c.quranText,
            },
          ));
      children.add(GestureDetector(
        onTap: l == WordLook.hidden && onTap != null ? () => onTap!(w) : null,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 3),
          padding: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: switch (l) {
              WordLook.hidden => c.hiddenBg,
              WordLook.skipped => c.missingBg,
              _ => now ? c.marker : null,
            },
            borderRadius: BorderRadius.circular(8),
          ),
          child: text,
        ),
      ));
      if (w == last || q.ayah[w + 1] != q.ayah[w]) {
        children.add(Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: NumberBadge(q.ayah[w], size: 30),
        ));
      }
    }
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 4,
        children: children,
      ),
    );
  }
}
