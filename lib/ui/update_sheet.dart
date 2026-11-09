// A newer version of the app (updates.dart): its message and what it brings, with a button to the store. Shown on
// the dashboard each time the app opens, as long as the reader has an older version and the release is active.
import 'package:flutter/material.dart';

import '../data/library.dart';
import '../data/updates.dart';
import '../l10n/app_localizations.dart';
import '../services.dart';
import 'links.dart';
import 'nudge_sheet.dart' show askedOnce;
import 'theme.dart';
import 'widgets/common.dart';

Future<void> showUpdate(BuildContext context, Release r) => showDialog<void>(
      context: context,
      barrierDismissible: false, // answered with its buttons, not closed by a tap beside it
      builder: (context) {
        final t = AppLocalizations.of(context);
        final c = context.colors;
        final lang = Localizations.localeOf(context).languageCode;
        final message = r.messageIn(lang), changes = r.changesIn(lang);
        return AlertDialog(
          icon: Icon(Icons.system_update_rounded, color: c.primary, size: 32),
          title: Text(t.updateTitle),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Center(
                child: Pill(
                  background: c.primarySoft,
                  foreground: c.primaryText,
                  child: Text(t.versionN(r.version), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                ),
              ),
              if (message.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(message, style: TextStyle(fontSize: 14.5, color: c.text, height: 1.6)),
              ],
              if (changes.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(t.updateWhatsNew, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: c.text)),
                const SizedBox(height: 4),
                for (final change in changes)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Icon(Icons.check_circle_rounded, size: 16, color: c.primary),
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(change, style: TextStyle(fontSize: 13.5, color: c.text, height: 1.5))),
                    ]),
                  ),
              ],
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(t.updateLater)),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(context);
                openLink(context, r.url);
              },
              icon: const Icon(Icons.download_rounded, size: 19),
              label: Text(t.updateNow),
            ),
          ],
        );
      },
    );

/// Around the dashboard: tells of a newer version once each time the app opens, when the texts are ready and no
/// other question is open over it (the share sheet first, then this).
class UpdateAsk extends StatefulWidget {
  final Widget child;
  const UpdateAsk({super.key, required this.child});

  @override
  State<UpdateAsk> createState() => _UpdateAskState();
}

class _UpdateAskState extends State<UpdateAsk> {
  static bool _told = false; // this time the app opened
  Services? _s;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_s == null) {
      _s = context.talqin;
      _s!.update.addListener(_later);
      _s!.library.addListener(_later);
    }
    ModalRoute.isCurrentOf(context); // told again when another route (a sheet) closes over this one
    _later();
  }

  /// After the next frame (not while building), and a frame asked for: an idle screen draws none by itself.
  void _later() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _check() {
    final s = _s, r = s?.update.value;
    if (_told || !mounted || s == null || r == null || s.library.state != LibraryState.ready) return;
    if (ModalRoute.of(context)?.isCurrent == false) return;
    _told = true;
    askedOnce(); // no reminder after it this time
    showUpdate(context, r);
  }

  @override
  void dispose() {
    _s?.update.removeListener(_later);
    _s?.library.removeListener(_later);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
