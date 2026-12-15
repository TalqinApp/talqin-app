// In a browser on an Android phone, instead of the web app (app.dart): the app on Google Play.
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import 'links.dart';
import 'theme.dart';
import 'widgets/common.dart';

/// In a browser on an Android phone: the app is on Google Play (the web app is for computers).
class GetTheApp extends StatelessWidget {
  const GetTheApp({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const LogoTile(size: 88),
                const SizedBox(height: 22),
                Text(t.webAndroidTitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: c.text, height: 1.4)),
                const SizedBox(height: 10),
                Text(t.webAndroidBody,
                    textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: c.soft, height: 1.7)),
                const SizedBox(height: 26),
                SizedBox(
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: () => openLink(context, storePage),
                    icon: const Icon(Icons.shop_rounded),
                    label: Text(t.webAndroidButton),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
