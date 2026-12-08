// The launch is over (the staff ended it on the dashboard, or its date passed): the readers who had its gift are told
// once, over the dashboard, in the staff's words (core's launch.notice; the app's own when it has none). It is to be
// read: OK appears only after 5 seconds, and nothing else closes it (not a tap beside it, not the phone's back); the
// app closed before OK, it is told again. The website is said as plain text, never a link (Google Play's rules).
import 'package:flutter/material.dart';

import '../data/library.dart';
import '../l10n/app_localizations.dart';
import '../services.dart';
import 'theme.dart';

/// How long the reader reads before OK appears.
const launchEndedWait = Duration(seconds: 5);

/// Around the dashboard: tells the launch's end once to each reader who had its gift (on this phone).
class LaunchEndedOnce extends StatefulWidget {
  final Widget child;
  const LaunchEndedOnce({super.key, required this.child});

  @override
  State<LaunchEndedOnce> createState() => _LaunchEndedOnceState();
}

class _LaunchEndedOnceState extends State<LaunchEndedOnce> {
  Services? _s;
  bool _showing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_s == null) {
      _s = context.talqin;
      _s!.library.addListener(_later);
      _s!.subscription.addListener(_later);
    }
    ModalRoute.isCurrentOf(context); // told again when a page or sheet over the dashboard closes
    _later();
  }

  void _later() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Future<void> _check() async {
    final s = _s;
    if (_showing || !mounted || s == null || s.library.state != LibraryState.ready) return;
    final sub = s.subscription, uid = s.account.uid;
    if (!sub.launchEndToTell || uid == null || ModalRoute.of(context)?.isCurrent == false) return;
    final key = '$uid ${sub.launchEnded}';
    if (s.settings.launchEndTold(key)) return;
    _showing = true;
    try {
      final lang = Localizations.localeOf(context).languageCode;
      final ok = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (_) => LaunchEndedDialog(title: sub.launchTitle[lang], message: sub.launchMessage[lang]));
      if (ok == true) s.settings.tellLaunchEnd(key);
    } finally {
      _showing = false;
    }
  }

  @override
  void dispose() {
    _s?.library.removeListener(_later);
    _s?.subscription.removeListener(_later);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The launch's end, in the staff's words ([title], [message]; the app's own when empty); OK after [launchEndedWait],
/// a ring filling meanwhile with the seconds left. Answers true on OK.
class LaunchEndedDialog extends StatefulWidget {
  final String? title, message;
  const LaunchEndedDialog({super.key, this.title, this.message});

  @override
  State<LaunchEndedDialog> createState() => _LaunchEndedDialogState();
}

class _LaunchEndedDialogState extends State<LaunchEndedDialog> with SingleTickerProviderStateMixin {
  late final AnimationController _wait = AnimationController(vsync: this, duration: launchEndedWait)..forward();

  @override
  void dispose() {
    _wait.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    String text(String? s, String fallback) => s != null && s.trim().isNotEmpty ? s.trim() : fallback;
    return PopScope(
      canPop: false, // only OK closes it
      child: Dialog(
        backgroundColor: c.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(color: c.primarySoft, shape: BoxShape.circle),
              child: Icon(Icons.info_outline_rounded, size: 32, color: c.primary),
            ),
            const SizedBox(height: 16),
            Text(text(widget.title, t.launchEndedTitle),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: c.text, height: 1.35)),
            const SizedBox(height: 10),
            Flexible(
              child: SingleChildScrollView(
                child: Text(text(widget.message, t.launchEndedBody),
                    textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: c.text, height: 1.65)),
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              height: 48,
              child: AnimatedBuilder(
                animation: _wait,
                builder: (context, _) => AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: _wait.isCompleted
                      ? SizedBox(
                          key: const ValueKey('ok'),
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: () => Navigator.of(context).pop(true),
                            child: Text(t.launchEndedOk, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                          ),
                        )
                      : SizedBox(
                          key: const ValueKey('wait'),
                          width: 40,
                          height: 40,
                          child: Stack(alignment: Alignment.center, children: [
                            SizedBox.expand(
                              child: CircularProgressIndicator(
                                  value: _wait.value, strokeWidth: 3, color: c.primary, backgroundColor: c.primarySoft),
                            ),
                            Text('${(launchEndedWait.inSeconds * (1 - _wait.value)).ceil()}',
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.soft)),
                          ]),
                        ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
