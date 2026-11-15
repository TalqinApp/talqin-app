// The launch (until 2027): Pro is free for the readers who ask for it on talqin.app/free. Told once over the
// dashboard, after the share question; on the plan page too. In the Google Play build the website is named, without a
// link (the plans are never sold or linked from it).
import 'package:flutter/material.dart';

import '../data/library.dart';
import '../data/subscription.dart';
import '../l10n/app_localizations.dart';
import '../services.dart';
import 'links.dart';
import 'nudge_sheet.dart' show askedOnce;
import 'plan_ui.dart';
import 'theme.dart';

Future<void> showLaunch(BuildContext context) => showDialog<void>(
      context: context,
      builder: (context) {
        final t = AppLocalizations.of(context);
        final c = context.colors;
        final (color, icon) = planLook('pro')!;
        return AlertDialog(
          icon: Icon(icon, color: planTint(context, color), size: 36),
          title: Text(t.launchTitle, textAlign: TextAlign.center),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(t.launchBody, style: TextStyle(fontSize: 14.5, color: c.text, height: 1.6)),
              const SizedBox(height: 12),
              Text(t.launchHow, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.text, height: 1.6)),
            ]),
          ),
          actions: [
            if (playBuild)
              FilledButton(onPressed: () => Navigator.pop(context), child: Text(t.launchOk))
            else ...[
              TextButton(onPressed: () => Navigator.pop(context), child: Text(t.launchLater)),
              FilledButton(
                onPressed: () {
                  Navigator.pop(context);
                  openLink(context, launchPage);
                },
                child: Text(t.launchAsk),
              ),
            ],
          ],
        );
      },
    );

/// Around the dashboard: tells of the launch's free Pro once, when no other question is open over it (the share
/// question first), while the launch lasts and the reader does not have it yet.
class LaunchAsk extends StatefulWidget {
  final Widget child;
  const LaunchAsk({super.key, required this.child});

  @override
  State<LaunchAsk> createState() => _LaunchAskState();
}

class _LaunchAskState extends State<LaunchAsk> {
  Services? _s;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_s == null) {
      _s = context.talqin;
      _s!.library.addListener(_later);
      _s!.recordings.addListener(_later);
    }
    ModalRoute.isCurrentOf(context); // told again when a sheet over the dashboard closes (the share question)
    _later();
  }

  void _later() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _check() {
    final s = _s;
    if (!mounted || s == null || s.settings.launchSeen || s.library.state != LibraryState.ready) return;
    if (s.recordings.sharing == null || ModalRoute.of(context)?.isCurrent == false) return; // the share question first
    final sub = s.subscription;
    if (!sub.launchOn || sub.onLaunch || sub.launchGiven) return;
    s.settings.launchSeen = true;
    askedOnce(); // no reminder after it this time
    showLaunch(context);
  }

  @override
  void dispose() {
    _s?.library.removeListener(_later);
    _s?.recordings.removeListener(_later);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
