// The first-run step that shows mistake detection, as an example played over and over: two ayahs of Al-Ikhlas are
// recited (their words lit one by one), a moment for the check after the pause, then a vowel said wrong is marked
// and its card shows what is written and what was said. Mistakes come after each pause, not live.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../mushaf/words_block.dart';
import '../quran_lines.dart';
import '../theme.dart';

class MistakeDemo extends StatefulWidget {
  const MistakeDemo({super.key});

  @override
  State<MistakeDemo> createState() => _MistakeDemoState();
}

class _MistakeDemoState extends State<MistakeDemo> with SingleTickerProviderStateMixin {
  // one turn: reciting (to 0.34), checking (to 0.48), the mistake shown (to the end)
  late final AnimationController _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 7600))
    ..repeat();
  static const _recited = 0.34, _checked = 0.48;

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  /// The word as if said with its last vowel changed (a damma said as a fatha, or the other way).
  static String _saidWrong(String word) {
    for (final (from, to) in const [('ُ', 'َ'), ('َ', 'ُ'), ('ِ', 'َ')]) {
      final i = word.lastIndexOf(from);
      if (i >= 0) return word.replaceRange(i, i + 1, to);
    }
    return word;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final index = context.talqin.library.index!;
    final from = index.firstWord(112, 1)!, to = index.firstWord(112, 3)! - 1;
    final wrong = to; // ٱلصَّمَدُ
    final q = index.q;
    return AnimatedBuilder(
      animation: _a,
      builder: (context, _) {
        final v = _a.value;
        final heardUpTo = from + ((to - from + 1) * math.min(1.0, v / _recited)).floor() - 1;
        final checking = v >= _recited && v < _checked;
        final shown = v >= _checked;
        final card = Curves.easeOutCubic.transform(((v - _checked) / 0.08).clamp(0.0, 1.0));
        return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          QuranLines(
            index: index,
            from: from,
            to: to,
            size: 27,
            look: (w, text) {
              if (shown && w == wrong) {
                return Run(text, TextStyle(color: c.tashkeelText), word: w, fill: c.tashkeelBg, ring: c.tashkeelRing);
              }
              if (!shown && !checking && w == heardUpTo + 1) {
                return Run(text, TextStyle(color: c.quranText), word: w, fill: c.marker); // where the reciter is
              }
              return Run(text, TextStyle(color: w <= heardUpTo && !shown ? c.primary : c.quranText), word: w);
            },
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 150,
            child: checking
                ? Center(child: _Checking(t.demoChecking))
                : shown
                    ? Align(
                        alignment: Alignment.topCenter,
                        child: Opacity(
                          opacity: card,
                          child: Transform.translate(
                            offset: Offset(0, 16 * (1 - card)),
                            child: _Result(
                              where: '112:2',
                              kind: t.verdictTashkeel,
                              written: q.text[wrong],
                              said: _saidWrong(q.text[wrong]),
                            ),
                          ),
                        ),
                      )
                    : null,
          ),
          const SizedBox(height: 6),
          Text(t.demoExample, textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: c.soft)),
        ]);
      },
    );
  }
}

/// "Checking…", with three dots that rise in turn.
class _Checking extends StatefulWidget {
  final String label;
  const _Checking(this.label);

  @override
  State<_Checking> createState() => _CheckingState();
}

class _CheckingState extends State<_Checking> with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Text(widget.label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.primaryText)),
      const SizedBox(width: 8),
      AnimatedBuilder(
        animation: _a,
        builder: (context, _) => Row(children: [
          for (var i = 0; i < 3; i++)
            Transform.translate(
              offset: Offset(0, -4 * math.max(0, math.sin((_a.value - i * 0.18) * 2 * math.pi))),
              child: Container(
                width: 6,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle),
              ),
            ),
        ]),
      ),
    ]);
  }
}

/// The mistake's card: where, what kind, what is written and what was said.
class _Result extends StatelessWidget {
  final String where, kind, written, said;
  const _Result({required this.where, required this.kind, required this.written, required this.said});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    Widget row(String label, String text, Color color) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          child: Row(children: [
            Expanded(
              child: Text(text,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.start,
                  style: TextStyle(fontFamily: quranFont, fontSize: 24, height: 1.6, color: color)),
            ),
            Text(label, style: TextStyle(fontSize: 12.5, color: c.soft)),
          ]),
        );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.line),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: c.line)),
              child: Text(where, textDirection: TextDirection.ltr, style: TextStyle(fontSize: 12, color: c.soft)),
            ),
            const SizedBox(width: 8),
            Icon(Icons.circle, size: 9, color: c.tashkeelRing),
            const SizedBox(width: 6),
            Text(kind, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: c.text)),
          ]),
        ),
        row(t.demoWritten, written, c.quranText),
        Divider(height: 1, indent: 14, endIndent: 14, color: c.line),
        row(t.demoSaid, said, c.tashkeelText),
        const SizedBox(height: 4),
      ]),
    );
  }
}
