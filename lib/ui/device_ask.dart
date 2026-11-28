// Over every screen (app.dart): one phone and one browser at a time for each account (device_place.dart). Another
// device holds the account's place: whether to go on here (the other one is signed out) or to sign out here. Another
// device took it: signed out here, and why. And in a browser on an Android phone, the app on Google Play instead.
import 'package:flutter/material.dart';

import '../data/device_place.dart';
import '../l10n/app_localizations.dart';
import 'links.dart';
import 'theme.dart';
import 'widgets/common.dart';

class DeviceAsk extends StatefulWidget {
  final DevicePlace place;
  const DeviceAsk({super.key, required this.place});

  @override
  State<DeviceAsk> createState() => _DeviceAskState();
}

class _DeviceAskState extends State<DeviceAsk> {
  bool _failed = false; // taking the place did not work (no internet): said, to try again

  Future<void> _take() async {
    final ok = await widget.place.take();
    if (mounted) setState(() => _failed = !ok);
  }

  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(listenable: widget.place, builder: (context, _) => _build(context));

  Widget _build(BuildContext context) {
    final p = widget.place;
    if (p.state != PlaceState.asking && p.state != PlaceState.replaced) {
      _failed = false;
      return const SizedBox.shrink();
    }
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final web = p.slot == 'web';
    final asking = p.state == PlaceState.asking;
    return Positioned.fill(
      child: ColoredBox(
        color: Colors.black54,
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Material(
                  color: c.card,
                  borderRadius: BorderRadius.circular(24),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 24, 22, 16),
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                      Center(
                        child: TileIcon(
                            asking
                                ? (web ? Icons.computer_rounded : Icons.phone_android_rounded)
                                : Icons.logout_rounded,
                            size: 52),
                      ),
                      const SizedBox(height: 14),
                      Text(
                          asking ? (web ? t.deviceAskTitleWeb : t.deviceAskTitlePhone) : t.deviceReplacedTitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 18.5, fontWeight: FontWeight.w700, color: c.text, height: 1.4)),
                      const SizedBox(height: 8),
                      Text(asking ? t.deviceAskBody : t.deviceReplacedBody,
                          textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: c.soft, height: 1.65)),
                      if (_failed) ...[
                        const SizedBox(height: 10),
                        Note(kind: NoteKind.warn, child: Text(t.deviceOffline)),
                      ],
                      const SizedBox(height: 18),
                      if (asking) ...[
                        SizedBox(
                          height: 48,
                          child: FilledButton(
                            onPressed: p.busy ? null : _take,
                            child: p.busy ? const LoadingDot(size: 9) : Text(t.deviceContinue),
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextButton(onPressed: p.busy ? null : p.leave, child: Text(t.signOut)),
                      ] else
                        SizedBox(
                          height: 48,
                          child: FilledButton(
                              onPressed: p.dismiss, child: Text(MaterialLocalizations.of(context).okButtonLabel)),
                        ),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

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
