// The notice that mistakes are found by AI, which can be wrong, and is no teacher: shown on the Quran page when mistake
// checking is on and before any recitation that checks (until the reader asks not to see it again), again from the
// amber icon beside the mistakes option, and always on the About page. Its four points, and the Arabic text whatever
// the app's language, are asked by the licence of the model ours was trained from (Quran Muaalem License 1.0, section
// 2.1).
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services.dart';
import 'theme.dart';

bool _shown = false; // since mistake checking was last turned on (this run)

/// Mistake checking is on: the notice, once each time it is turned on (unless the reader asked not to see it again).
Future<void> aiNoteOnce(BuildContext context) async {
  if (_shown || context.talqin.settings.aiNoteHidden) return;
  _shown = true;
  await showAiNote(context);
}

/// Checking was turned off: the notice again when it is next on.
void aiNoteAgain() => _shown = false;

/// The notice in the app's language, then in Arabic.
List<String> aiNoteTexts(AppLocalizations t) =>
    [t.disclaimer, if (t.localeName != 'ar') lookupAppLocalizations(const Locale('ar')).disclaimer];

Future<void> showAiNote(BuildContext context) {
  final settings = context.talqin.settings;
  var hide = settings.aiNoteHidden;
  return showDialog<void>(
    context: context,
    barrierDismissible: false, // answered with its buttons, not closed by a tap beside it
    builder: (context) {
      final t = AppLocalizations.of(context);
      final c = context.colors;
      return StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          icon: Icon(Icons.warning_amber_rounded, color: c.warnIcon, size: 30),
          title: Text(t.aiNoteTitle),
          scrollable: true, // two texts, a small phone, large letters
          content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final (i, text) in aiNoteTexts(t).indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(text,
                    textDirection: i == 0 ? null : TextDirection.rtl,
                    style: TextStyle(fontSize: 14.5, color: c.text, height: 1.6)),
              ),
            CheckboxListTile(
              value: hide,
              onChanged: (v) => setState(() => hide = v ?? false),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(t.aiNoteDontShow, style: TextStyle(fontSize: 14, color: c.text)),
            ),
          ]),
          actions: [
            FilledButton(
              onPressed: () {
                settings.aiNoteHidden = hide;
                Navigator.pop(context);
              },
              child: Text(t.aiNoteOk),
            ),
          ],
        ),
      );
    },
  );
}
