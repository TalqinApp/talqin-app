// The Mushaf's look: its text (the riwayah's Mushaf font, the only one for now) with a few ayahs to see it by, and the
// text's size. The ayahs keep their room, scrolled inside it when the text grows: the size's slider stays where it
// is. In the first-run steps and in the settings.
import 'package:flutter/material.dart';

import '../data/settings.dart';
import '../l10n/app_localizations.dart';
import '../services.dart';
import 'quran_lines.dart';
import 'theme.dart';

class MushafLook extends StatelessWidget {
  const MushafLook({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    final index = s.library.index!;
    return ListenableBuilder(
      listenable: s.settings,
      builder: (context, _) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // the Mushaf: chosen (the only one there is now)
        Stack(clipBehavior: Clip.none, children: [
          Container(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: c.primary, width: 1.8),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(t.mushafWarsh,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: c.text)),
              const SizedBox(height: 2),
              Text(t.mushafFont, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
              Divider(height: 18, color: c.line),
              SizedBox(
                height: 210,
                child: SingleChildScrollView(
                  child: QuranLines(
                      index: index, from: index.startWord(1, 1)!, to: index.firstWord(1, 5)! - 1, size: s.settings.quranSize),
                ),
              ),
              const SizedBox(height: 6),
              Text(t.mushafPages(index.pageCount), style: TextStyle(fontSize: 12, color: c.soft)),
            ]),
          ),
          PositionedDirectional(
            top: -10,
            start: -8,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle, border: Border.all(color: c.page, width: 2.5)),
              child: const Icon(Icons.check_rounded, size: 18, color: Colors.white),
            ),
          ),
        ]),
        const SizedBox(height: 18),
        Text(t.quranTextSize, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: c.text)),
        Row(children: [
          Icon(Icons.text_decrease_rounded, size: 20, color: c.soft),
          Expanded(
            child: Slider(
              value: s.settings.quranSize,
              min: Settings.minQuranSize,
              max: Settings.maxQuranSize,
              divisions: 13,
              onChanged: (v) => s.settings.quranSize = v,
            ),
          ),
          Icon(Icons.text_increase_rounded, size: 26, color: c.soft),
        ]),
      ]),
    );
  }
}
