// What the reader sees when they ask for mistake checking on a server that cannot do it yet (the production server,
// until the judging model is hosted).
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import 'theme.dart';
import 'widgets/sheet.dart';

Future<void> showMistakesSoon(BuildContext context) => showSheet<void>(
      context,
      close: false, // its own button closes it (or a tap beside it)
      scrollControlled: false,
      builder: (context) {
        final t = AppLocalizations.of(context);
        final c = context.colors;
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Center(
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(18)),
                child: Icon(Icons.spellcheck_rounded, color: c.primary, size: 28),
              ),
            ),
            const SizedBox(height: 14),
            Text(t.mistakesSoonTitle,
                textAlign: TextAlign.center, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: c.text)),
            const SizedBox(height: 8),
            Text(t.mistakesSoonBody,
                textAlign: TextAlign.center, style: TextStyle(fontSize: 14.5, color: c.soft, height: 1.6)),
            const SizedBox(height: 18),
            FilledButton(onPressed: () => Navigator.pop(context), child: Text(MaterialLocalizations.of(context).okButtonLabel)),
          ]),
        );
      },
    );
