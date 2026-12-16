// Signing in with Google on a computer happens in the reader's browser: until it answers, the app says so, with a way to
// stop (account.dart's waitsForBrowser; nothing on a phone, whose picker is over the app).
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services.dart';
import 'theme.dart';

Future<T> whileInBrowser<T>(BuildContext context, Future<T> Function() act) async {
  final account = context.talqin.account;
  if (!account.waitsForBrowser) return act();
  final navigator = Navigator.of(context, rootNavigator: true);
  final route = DialogRoute<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      final t = AppLocalizations.of(context);
      final c = context.colors;
      return PopScope(
        onPopInvokedWithResult: (_, _) => account.stopWaiting(),
        child: AlertDialog(
          icon: Icon(Icons.open_in_browser_rounded, color: c.primary),
          title: Text(t.browserSignInTitle),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(t.browserSignInBody, textAlign: TextAlign.center, style: const TextStyle(height: 1.6)),
            const SizedBox(height: 18),
            const SizedBox(width: 26, height: 26, child: CircularProgressIndicator(strokeWidth: 2.6)),
          ]),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel))],
        ),
      );
    },
  );
  navigator.push(route);
  try {
    return await act();
  } finally {
    if (route.isActive) navigator.removeRoute(route);
  }
}
