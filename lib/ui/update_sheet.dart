// A newer version of the app (updates.dart, announced from the dashboard): over every screen, its message and what it
// brings, a button to the store, and "later", which lets the reader go on (not when an update is required). Told again each time the app is opened, until
// it is updated (services.dart).
import 'package:flutter/material.dart';

import '../data/updates.dart';
import '../l10n/app_localizations.dart';
import 'links.dart';
import 'theme.dart';
import 'widgets/common.dart';

class UpdateWall extends StatelessWidget {
  final Release release;
  final VoidCallback onLater;
  const UpdateWall({super.key, required this.release, required this.onLater});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final r = release;
    final lang = Localizations.localeOf(context).languageCode;
    final message = r.messageIn(lang), changes = r.changesIn(lang);
    // opaque, over the app and any sheet: no tap reaches what is under it
    return Material(
      color: c.page,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 40, 24, 16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Center(
                      child: Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(color: c.primarySoft, shape: BoxShape.circle),
                        child: Icon(Icons.system_update_rounded, size: 42, color: c.primary),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(t.updateTitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: c.text, height: 1.3)),
                    const SizedBox(height: 10),
                    Center(
                      child: Pill(
                        background: c.primarySoft,
                        foreground: c.primaryText,
                        child: Text(t.versionN(r.version), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(t.updateBody,
                        textAlign: TextAlign.center, style: TextStyle(fontSize: 14.5, color: c.soft, height: 1.6)),
                    if (message.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(message, style: TextStyle(fontSize: 15, color: c.text, height: 1.6)),
                    ],
                    if (changes.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(t.updateWhatsNew, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text)),
                      const SizedBox(height: 4),
                      for (final change in changes)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 3),
                              child: Icon(Icons.check_circle_rounded, size: 17, color: c.primary),
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: Text(change, style: TextStyle(fontSize: 14, color: c.text, height: 1.5))),
                          ]),
                        ),
                    ],
                  ]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton.icon(
                    onPressed: () => openLink(context, r.url),
                    icon: const Icon(Icons.download_rounded),
                    label: Text(t.updateNow, style: const TextStyle(fontSize: 16)),
                  ),
                ),
              ),
              if (r.forced)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 4, 24, 20),
                  child: Text(t.updateRequired,
                      key: const ValueKey('updateRequired'),
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13.5, color: c.soft, height: 1.5)),
                )
              else
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: TextButton(onPressed: onLater, child: Text(t.updateLater, style: const TextStyle(fontSize: 15))),
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}
