// The warning that mistakes are found by AI, and can be wrong: shown on the Quran page when mistake checking is on
// (until the reader asks not to see it again), and again from the amber icon beside the mistakes option.
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services.dart';
import 'theme.dart';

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
          content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.disclaimer, style: TextStyle(fontSize: 14.5, color: c.text, height: 1.6)),
            const SizedBox(height: 10),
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
