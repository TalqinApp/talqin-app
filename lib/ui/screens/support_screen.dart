// Supporting Talqin, from the bottom of the dashboard: it is free, and these are the ways to help it: donations (not
// open yet: where they will be told), sharing recitations, telling what it got wrong, building it, telling others.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../links.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/social.dart';
import 'contact_screen.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    Widget button(IconData icon, String label, VoidCallback onPressed) =>
        OutlinedButton.icon(onPressed: onPressed, icon: Icon(icon, size: 19), label: Text(label));
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(t.aboutSupportTitle), actions: const [HomeButton()]),
        body: MoreBelow.list(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 28 + MediaQuery.paddingOf(context).bottom),
          children: [
            Center(
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(color: c.primary.withValues(alpha: .1), shape: BoxShape.circle),
                child: Icon(Icons.favorite_rounded, color: c.primary, size: 36),
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(t.supportIntro,
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 15, height: 1.75, color: c.text)),
            ),
            const SizedBox(height: 6),
            InfoPart(
              icon: Icons.volunteer_activism_rounded,
              title: t.supportGiveTitle,
              texts: [t.supportGiveBody],
              // Google Play: no page about giving money is linked from an app of its store, only named
              action: playBuild
                  ? Text(supportPlain,
                      textDirection: TextDirection.ltr,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text))
                  : FilledButton.tonalIcon(
                      onPressed: () => openLink(context, supportUrl),
                      icon: const Icon(Icons.language_rounded, size: 19),
                      label: const Text(supportPlain, textDirection: TextDirection.ltr),
                    ),
            ),
            InfoPart(
              icon: Icons.mic_rounded,
              title: t.supportVoiceTitle,
              texts: [t.supportVoiceBody],
              // only for a reader who does not share yet
              action: ListenableBuilder(
                listenable: Listenable.merge([s.settings, s.recordings]),
                builder: (context, _) => s.recordings.on
                    ? Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.check_circle_rounded, size: 19, color: c.primary),
                        const SizedBox(width: 8),
                        Flexible(
                            child: Text(t.supportVoiceOn,
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.primaryText))),
                      ])
                    : button(Icons.mic_rounded, t.shareSwitch, () => context.push('/settings/sharing')),
              ),
            ),
            InfoPart(
              icon: Icons.flag_rounded,
              title: t.supportReportTitle,
              texts: [t.supportReportBody],
              action: button(Icons.mail_outline_rounded, t.contactTitle, () => openContact(context)),
            ),
            InfoPart(
              icon: Icons.code_rounded,
              title: t.supportCodeTitle,
              texts: [t.supportCodeBody],
              action: button(Icons.mail_outline_rounded, t.contactTitle, () => openContact(context)),
            ),
            InfoPart(
              icon: Icons.groups_rounded,
              title: t.supportTellTitle,
              texts: [t.supportTellBody],
              action: button(Icons.share_rounded, t.shareApp,
                  () => SharePlus.instance.share(ShareParams(text: t.shareAppText(storePage), subject: t.appName))),
            ),
            const SizedBox(height: 14),
            const FollowUs(),
          ],
        ),
      ),
    );
  }
}
