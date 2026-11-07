// Asking the reader, once, whether to share their recitations to train Talqin (recordings.dart): a guest after the
// first start, a reader when they sign in (unless they said yes as a guest). Only their tap on "Share" says yes;
// closing the sheet any other way is "not now" (they can turn it on in their account page).
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/library.dart';
import '../l10n/app_localizations.dart';
import '../services.dart';
import 'theme.dart';

bool _asking = false;

/// The question; the answer is kept for the account (or for the guest).
Future<void> askToShare(BuildContext context) async {
  final recordings = context.talqin.recordings;
  final signedIn = context.talqin.account.signedIn;
  if (_asking || recordings.sharing != null) return;
  _asking = true;
  try {
    final yes = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (context) {
        final t = AppLocalizations.of(context);
        final c = context.colors;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(18)),
                  child: Icon(Icons.record_voice_over_rounded, color: c.primary, size: 28),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                t.shareTitle,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: c.text),
              ),
              const SizedBox(height: 8),
              Text(
                signedIn ? t.shareBody : t.shareBodyGuest,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14.5, color: c.soft, height: 1.6),
              ),
              const SizedBox(height: 10),
              if (!kIsWeb) // a browser sends right away
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.wifi_rounded, size: 17, color: c.primary),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(t.shareWifiNote, style: TextStyle(fontSize: 13, color: c.soft)),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 50,
                child: FilledButton.icon(
                  onPressed: () => Navigator.pop(context, true),
                  icon: const Icon(Icons.favorite_rounded, size: 19),
                  label: Text(t.shareYes),
                ),
              ),
              const SizedBox(height: 6),
              TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.shareNo)),
            ],
          ),
        );
      },
    );
    await recordings.setSharing(yes == true);
  } finally {
    _asking = false;
  }
}

/// Around a screen: asks when the reader (or the guest) was not asked yet, once the texts are ready and while this
/// screen is the one shown: a guest at the first start, a reader right after signing in.
class ShareAsk extends StatefulWidget {
  final Widget child;
  const ShareAsk({super.key, required this.child});

  @override
  State<ShareAsk> createState() => _ShareAskState();
}

class _ShareAskState extends State<ShareAsk> {
  Services? _s;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_s != null) return;
    _s = context.talqin;
    _s!.account.addListener(_check);
    _s!.library.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  void _check() {
    final s = _s;
    if (!mounted || s == null || s.account.busy || s.recordings.sharing != null) return;
    if (s.library.state != LibraryState.ready || ModalRoute.of(context)?.isCurrent == false) return;
    askToShare(context);
  }

  @override
  void dispose() {
    _s?.account.removeListener(_check);
    _s?.library.removeListener(_check);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
