// The first-run step that shows reciting with the text hidden, as an example played over and over, drawn as the Quran
// page draws it: Al-Ahzab 56 hidden (each word a line where it is), the dock's "hide" on, and as it is recited each word
// shows, the marker waiting on the next one; once all of it is said, a moment, and again.
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../mushaf/words_block.dart';
import '../quran_lines.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../../data/mushafs.dart' show MushafKind;
import '../mushaf/strip.dart';

class HideDemo extends StatefulWidget {
  const HideDemo({super.key});

  @override
  State<HideDemo> createState() => _HideDemoState();
}

class _HideDemoState extends State<HideDemo> with SingleTickerProviderStateMixin {
  // one turn: hidden a moment, the words said one by one (to 0.8), all of it shown a moment
  late final AnimationController _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 9000))
    ..repeat();
  static const _begin = 0.08, _said = 0.8;

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final index = context.talqin.library.index!;
    final from = index.firstWord(33, 56)!, to = index.firstWord(33, 57)! - 1;
    return AnimatedBuilder(
      animation: _a,
      builder: (context, _) {
        final v = _a.value;
        // the words before [shown] show; the marker waits on it (a hidden word: the stronger colour)
        final shown = v < _begin ? from : from + ((to - from + 1) * ((v - _begin) / (_said - _begin)).clamp(0.0, 1.0)).floor();
        final done = shown > to;
        return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // the dock's option, on
          Center(
            child: IgnorePointer(
              child: DockOption(
                  icon: Icons.visibility_off_rounded, label: t.optionHide, tooltip: t.hideText, on: true, onTap: () {}),
            ),
          ),
          const SizedBox(height: 10),
          // the Mushaf the reader chose: the Warsh 6236 one's lines, or the text Mushaf's
          if (context.talqin.mushafs.chosen != MushafKind.font)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: QuranStrip(
                from: from,
                to: to,
                hidden: {for (var w = shown; w <= to; w++) w},
                tints: done ? const {} : {shown: TalqinColors.light.marker},
              ),
            )
          else
            QuranLines(
              index: index,
              from: from,
              to: to,
              size: 25,
              marker: done ? null : shown,
              look: (w, text) => w < shown
                  ? Run(text, TextStyle(color: c.quranText), word: w)
                  : Run(text, const TextStyle(color: Colors.transparent), word: w, line: w == shown ? null : c.hiddenLine),
            ),
        ]);
      },
    );
  }
}
