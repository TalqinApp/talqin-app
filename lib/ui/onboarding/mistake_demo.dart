// The first-run step that shows mistake detection, as an example played over and over, drawn as the app draws a real
// one: Al-Ahzab 56 recited (the marker going word by word, the light box behind its ayah), a moment for
// the check after the pause, then the word said wrong coloured as on the Quran page, and its sheet as a tap on it
// opens it (the word, the kind of mistake, what is correct and what was heard). Mistakes come after each pause.
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/material.dart';
import 'package:talqin_tracker/talqin_tracker.dart' show Sounds;

import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../mushaf/words_block.dart';
import '../quran_lines.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../word_sheet.dart' show SaidBox;
import '../../data/mushafs.dart' show MushafKind;
import '../mushaf/strip.dart';

class MistakeDemo extends StatefulWidget {
  const MistakeDemo({super.key});

  @override
  State<MistakeDemo> createState() => _MistakeDemoState();
}

class _MistakeDemoState extends State<MistakeDemo> with SingleTickerProviderStateMixin {
  // one turn: reciting (to 0.34), checking (to 0.46), the mistake shown (to the end)
  late final AnimationController _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 8000))
    ..repeat();
  static const _recited = 0.34, _checked = 0.46;
  static const _wrong = 2; // the word said wrong: Al-Ahzab 56's third

  // the word as the checker writes what it expects (its sounds in plain letters: sounds.json, read off the screen's
  // thread), null until then (or without them: the word as written)
  String? _expected;
  bool _asked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_asked) return;
    _asked = true;
    final s = context.talqin;
    final json = s.library.sounds, index = s.library.index;
    if (json == null || index == null) return;
    compute(_written, (json, index.firstWord(33, 56)! + _wrong)).then((w) {
      if (mounted) setState(() => _expected = w);
    }, onError: (Object _) {});
  }

  /// Word [w]'s sounds as the checker writes them (talqin/checker.py to_arabic, the tracker's Sounds.toArabic).
  static String _written((String, int) job) {
    final s = Sounds(jsonDecode(job.$1) as Map<String, dynamic>), w = job.$2;
    return s.toArabic(s.stream.sublist(s.wordStart[w], s.after(w)));
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  /// The word as if said with a vowel changed: a damma on its taa (a common mistake), else its last vowel (a damma
  /// said as a fatha, or the other way).
  static String _saidWrong(String word) {
    final taa = word.indexOf('تَ');
    if (taa >= 0) return word.replaceRange(taa + 1, taa + 2, 'ُ');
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
    final from = index.firstWord(33, 56)!, to = index.firstWord(33, 57)! - 1;
    final wrong = from + _wrong;
    final q = index.q;
    final expected = _expected ?? q.text[wrong];
    return AnimatedBuilder(
      animation: _a,
      builder: (context, _) {
        final v = _a.value;
        final reciting = v < _recited;
        final checking = v >= _recited && v < _checked;
        final at = from + ((to - from + 1) * v / _recited).floor(); // the word being said
        final sheet = Curves.easeOutCubic.transform(((v - _checked - 0.04) / 0.08).clamp(0.0, 1.0));
        return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // the Mushaf the reader chose: the Warsh 6236 one's lines, or the text Mushaf's
          if (context.talqin.mushafs.chosen != MushafKind.font)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: QuranStrip(from: from, to: to, tints: {
                if (reciting) math.min(at, to): TalqinColors.light.markerSoft,
                if (!reciting && !checking) wrong: TalqinColors.light.tashkeelBg,
              }),
            )
          else
            QuranLines(
              index: index,
              from: from,
              to: to,
              size: 27,
              marker: reciting ? math.min(at, to) : null,
              soft: true, // mistake detection: the marker's lighter colour
              look: (w, text) => !reciting && !checking && w == wrong
                  ? Run(text, TextStyle(color: c.tashkeelText), word: w, fill: c.tashkeelBg, ring: c.tashkeelRing)
                  : Run(text, TextStyle(color: c.quranText), word: w),
            ),
          const SizedBox(height: 8),
          // the room the sheet takes, kept the same all through (nothing below jumps)
          SizedBox(
            height: 262,
            child: checking
                ? Center(child: _Checking(t.demoChecking))
                : reciting
                    ? null
                    : Align(
                        alignment: Alignment.bottomCenter,
                        child: Opacity(
                          opacity: sheet,
                          child: Transform.translate(
                            offset: Offset(0, 40 * (1 - sheet)),
                            child: _Sheet(at: wrong, word: q.text[wrong], expected: expected, said: _saidWrong(expected)),
                          ),
                        ),
                      ),
          ),
          const SizedBox(height: 8),
          Text(t.demoExample, textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: c.soft)),
        ]);
      },
    );
  }
}

/// "Checking your recitation", with three dots that rise in turn.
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

/// The word's sheet, as a tap on a mistake opens it (word_sheet.dart), drawn in place: the word, the kind of mistake,
/// what it means, then what is correct and what was heard (as the checker writes them: plain letters, the app's font).
class _Sheet extends StatelessWidget {
  final int at; // the word
  final String word, expected, said;
  const _Sheet({required this.at, required this.word, required this.expected, required this.said});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: c.line),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 18, offset: const Offset(0, 6))],
      ),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Center(
          child: Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(color: c.line, borderRadius: BorderRadius.circular(99)),
          ),
        ),
        // the word on its line, as the Mushaf read prints it (the text Mushaf: in its font)
        if (context.talqin.mushafs.chosen != MushafKind.font)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: QuranStrip(from: at, to: at, tints: {at: TalqinColors.light.tashkeelBg})),
          )
        else
          Text(word,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: mushafFont, fontSize: 36, height: 1.8, color: c.quranText)),
        Center(
          child: Pill(
            background: c.dangerBg,
            foreground: c.dangerText,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            child: Text(t.verdictTashkeel, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          ),
        ),
        const SizedBox(height: 6),
        Text(t.helpTashkeel,
            textAlign: TextAlign.center, maxLines: 2, style: TextStyle(color: c.soft, fontSize: 12.5, height: 1.5)),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: SaidBox(label: t.expected, text: expected, good: true, against: said)),
          const SizedBox(width: 10),
          Expanded(child: SaidBox(label: t.heardFromYou, text: said, good: false, against: expected)),
        ]),
      ]),
    );
  }
}
