// What the reader sees when they ask for mistake checking and the server does not check: coming soon (closed for now
// on purpose, the models being improved: the server's "mistakes_soon"), or not now (its judge does not answer, or a
// server without one). The server is asked again meanwhile: it may check by the next try.
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services.dart';
import 'theme.dart';
import 'widgets/sheet.dart';

Future<void> showMistakesSoon(BuildContext context) {
  context.talqin.library.refresh();
  return _sheet(context);
}

Future<void> _sheet(BuildContext context) => showSheet<void>(
      context,
      scrollControlled: false,
      builder: (context) {
        final t = AppLocalizations.of(context);
        final c = context.colors;
        final soon = context.talqin.library.mistakesSoon;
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
            Text(soon ? t.mistakesComingTitle : t.mistakesSoonTitle,
                textAlign: TextAlign.center, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: c.text)),
            const SizedBox(height: 8),
            Text(soon ? t.mistakesComingBody : t.mistakesSoonBody,
                textAlign: TextAlign.center, style: TextStyle(fontSize: 14.5, color: c.soft, height: 1.6)),
            const SizedBox(height: 18),
            FilledButton(onPressed: () => Navigator.pop(context), child: Text(MaterialLocalizations.of(context).okButtonLabel)),
          ]),
        );
      },
    );
