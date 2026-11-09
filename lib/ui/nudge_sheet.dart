// The reminders over the dashboard (nudges.dart): to sign in (Google's button right there), or, signed in, to answer
// the question about sharing recitations (its own sheet, share_sheet.dart). One at most each time the app opens, and
// none when another question showed this time (the share question, a newer version); a moment after the dashboard
// shows, and only if it is still the screen shown then (not when the reader went straight on to something).
import 'dart:async';

import 'package:flutter/material.dart';

import '../data/library.dart';
import '../data/nudges.dart';
import '../l10n/app_localizations.dart';
import '../services.dart';
import 'screens/account_screen.dart' show GoogleButton;
import 'share_sheet.dart';
import 'theme.dart';
import 'widgets/sheet.dart';

bool _askedThisRun = false;

/// A question was shown over the dashboard this time the app opened: no reminder after it.
void askedOnce() => _askedThisRun = true;

class NudgeAsk extends StatefulWidget {
  final Widget child;
  const NudgeAsk({super.key, required this.child});

  @override
  State<NudgeAsk> createState() => _NudgeAskState();
}

class _NudgeAskState extends State<NudgeAsk> {
  Services? _s;
  Timer? _wait;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_s == null) {
      _s = context.talqin;
      _s!.library.addListener(_later);
    }
    ModalRoute.isCurrentOf(context); // told again when the dashboard shows again (a page or a sheet over it closed)
    _later();
  }

  void _later() {
    if (_askedThisRun) return;
    _wait?.cancel();
    _wait = Timer(const Duration(milliseconds: 1500), _check);
  }

  Future<void> _check() async {
    final s = _s;
    if (_askedThisRun || !mounted || s == null || s.library.state != LibraryState.ready || s.account.busy) return;
    if (ModalRoute.of(context)?.isCurrent != true) return;
    final now = DateTime.now();
    final n = Nudges(s.settings);
    final uid = s.account.uid;
    if (!s.account.signedIn) {
      if (!s.account.available || !n.due(NudgeKind.signIn, now: now)) return;
      final again = n.seenBefore(NudgeKind.signIn);
      askedOnce();
      n.shown(NudgeKind.signIn, now: now);
      final signedIn = await showSheet<bool>(context,
          close: false, builder: (_) => _SignInSheet(noMore: again ? () => n.stop(NudgeKind.signIn) : null));
      if (signedIn == true && mounted) await askToShare(context); // the new account's own question
    } else if (uid != null &&
        s.recordings.sharing == false &&
        !s.settings.shareOffOf(uid) && // turned off by the reader: never asked again
        !s.settings.sharedAny(uid)) {
      if (!n.due(NudgeKind.share, uid: uid, now: now)) return;
      n.shown(NudgeKind.share, uid: uid, now: now);
      // asked before (the "not now" counts): they can ask for no more
      await askToShare(context, again: true, noMore: () => n.stop(NudgeKind.share, uid: uid));
    }
  }

  @override
  void dispose() {
    _wait?.cancel();
    _s?.library.removeListener(_later);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// For the screen pictures: the reminder to sign in, as reminded before (with "no more").
@visibleForTesting
Future<bool?> debugShowSignInReminder(BuildContext context) =>
    showSheet<bool>(context, close: false, builder: (_) => _SignInSheet(noMore: () {}));

/// Signing in, with what it keeps: Google's button, "later", and (reminded before) "no more".
class _SignInSheet extends StatelessWidget {
  final VoidCallback? noMore;
  const _SignInSheet({required this.noMore});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final a = context.talqin.account;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: ListenableBuilder(
        listenable: a,
        builder: (context, _) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Center(
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(18)),
              child: Icon(Icons.cloud_done_rounded, color: c.primary, size: 28),
            ),
          ),
          const SizedBox(height: 14),
          Text(t.accountKeepTitle,
              textAlign: TextAlign.center, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: c.text)),
          const SizedBox(height: 8),
          Text(t.nudgeSignInBody, textAlign: TextAlign.center, style: TextStyle(fontSize: 14.5, color: c.soft, height: 1.6)),
          const SizedBox(height: 20),
          GoogleButton(
            busy: a.busy,
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              try {
                if (await a.signIn() && context.mounted) Navigator.pop(context, true);
              } on Object catch (e) {
                debugPrint('nudge: sign-in failed: $e');
                messenger.showSnackBar(SnackBar(content: Text(t.signInFailed)));
              }
            },
          ),
          const SizedBox(height: 6),
          TextButton(onPressed: a.busy ? null : () => Navigator.pop(context, false), child: Text(t.nudgeLater)),
          if (noMore != null)
            TextButton(
              onPressed: a.busy
                  ? null
                  : () {
                      noMore!();
                      Navigator.pop(context, false);
                    },
              child: Text(t.nudgeNoMore, style: TextStyle(color: c.soft, fontSize: 13)),
            ),
        ]),
      ),
    );
  }
}
