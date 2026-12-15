// About Talqin: what it is, why Warsh, helping it, the notice about mistakes found by AI, the recitations shared, and a dua under an ayah from
// the app's own text; its social media; then following on this device, contacting the team, and the licenses (the
// fonts', the drawing's, the software's: licenses_screen.dart).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/settings.dart';
import '../../l10n/app_localizations.dart';
import '../../recite/ear.dart';
import '../../recite/listen.dart';
import '../../services.dart';
import '../ai_note.dart' show aiNoteTexts;
import '../links.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/social.dart';
import 'contact_screen.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(t.sectionAbout), actions: const [HomeButton()]),
        body: MoreBelow.list(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 28 + MediaQuery.paddingOf(context).bottom),
          children: [
            const Center(child: LogoTile(size: 84)),
            const SizedBox(height: 14),
            Text(t.appName,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: c.primary)),
            Text(t.versionN(appVersion), textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: c.soft)),
            const SizedBox(height: 18),
            const _Ayah(),
            _Part(icon: Icons.auto_stories_rounded, title: t.aboutTalqin, texts: [t.aboutWhat1, t.aboutWhat2]),
            _Part(icon: Icons.public_rounded, title: t.aboutWhyTitle, texts: [t.aboutWhy1, t.aboutWhy2]),
            _Part(
              icon: Icons.favorite_rounded,
              iconColor: c.danger,
              title: t.aboutSupportTitle,
              texts: [t.aboutSupport1, t.aboutSupport2],
              // Google Play: no page that asks for money is linked from an app of its store
              action: playBuild
                  ? null
                  : FilledButton.tonalIcon(
                      onPressed: () => openLink(context, supportUrl),
                      icon: const Icon(Icons.favorite_outline_rounded, size: 19),
                      label: Text(t.aboutSupportAction),
                    ),
            ),
            _Part(icon: Icons.spellcheck_rounded, title: t.aiNoteIcon, texts: aiNoteTexts(t)),
            // the way to share: only for a reader who does not share (the question over the dashboard asks once)
            ListenableBuilder(
              listenable: Listenable.merge([context.talqin.settings, context.talqin.recordings]),
              builder: (context, _) => _Part(
                icon: Icons.record_voice_over_rounded,
                title: t.aboutSharingTitle,
                texts: [t.aboutSharing],
                action: !context.talqin.recordings.on
                    ? OutlinedButton.icon(
                        onPressed: () => context.push('/settings/sharing'),
                        icon: const Icon(Icons.mic_rounded, size: 19),
                        label: Text(t.shareSwitch),
                      )
                    : null,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 20, 12, 2),
              child: Text(t.aboutDua,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14.5, height: 1.8, fontWeight: FontWeight.w700, color: c.primaryText)),
            ),
            const SizedBox(height: 16),
            const FollowUs(),
            const _Device(),
            const SizedBox(height: 14),
            SoftCard(
              onTap: () => openContact(context),
              child: Row(children: [
                Icon(Icons.mail_outline_rounded, color: c.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(t.contactTitle, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text)),
                    Text(t.contactSubtitle, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
                  ]),
                ),
                Icon(Icons.chevron_right_rounded, color: c.faint),
              ]),
            ),
            const SizedBox(height: 10),
            SoftCard(
              onTap: () => context.push('/settings/about/licenses'),
              child: Row(children: [
                Icon(Icons.description_outlined, color: c.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(t.licenses, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text)),
                    Text(t.licensesHelp, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
                  ]),
                ),
                Icon(Icons.chevron_right_rounded, color: c.faint),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

/// Al-Qamar 17 from the app's own text (Warsh), and its meaning under it in English.
class _Ayah extends StatelessWidget {
  const _Ayah();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final library = context.talqin.library;
    return ListenableBuilder(
      listenable: library,
      builder: (context, _) {
        final index = library.index;
        final words = index == null ? const <int>[] : ReciterPlayer.wordsOf(index, 54, 17);
        if (words.isEmpty) return const SizedBox.shrink(); // the text not read yet
        return SoftCard(
          color: c.primarySoft,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: Column(children: [
            FittedBox(
              fit: BoxFit.scaleDown, // on one line, smaller on a narrow phone
              child: Text('﴿${[for (final w in words) index!.q.text[w]].join(' ')}﴾',
                  softWrap: false,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(fontFamily: quranFont, fontSize: 25, height: 1.9, color: c.quranText)),
            ),
            if (t.aboutAyahMeaning.isNotEmpty)
              Text(t.aboutAyahMeaning,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14.5, height: 1.5, fontStyle: FontStyle.italic, color: c.soft)),
            const SizedBox(height: 4),
            Text(t.aboutAyahRef, textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: c.soft)),
          ]),
        );
      },
    );
  }
}

/// A part of the page: its icon and title, its paragraphs, and what to do from it.
class _Part extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String title;
  final List<String> texts;
  final Widget? action;
  const _Part({required this.icon, this.iconColor, required this.title, required this.texts, this.action});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: SoftCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Icon(icon, color: iconColor ?? c.primary, size: 22),
            const SizedBox(width: 10),
            Expanded(child: Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: c.text))),
          ]),
          for (final p in texts) ...[
            const SizedBox(height: 8),
            Text(p,
                // the notice's Arabic text on an English page
                textDirection: RegExp('^[\u0600-\u06FF]').hasMatch(p) ? TextDirection.rtl : null,
                style: TextStyle(fontSize: 14, height: 1.75, color: c.text)),
          ],
          if (action != null) ...[const SizedBox(height: 12), Align(alignment: AlignmentDirectional.centerStart, child: action!)],
        ]),
      ),
    );
  }
}

/// Whether this device follows the reciter by itself (its streaming model, fast enough here) or the server does.
class _Device extends StatelessWidget {
  const _Device();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final svc = context.talqin;
    final c = context.colors;
    return ListenableBuilder(
      listenable: Listenable.merge([svc.ear, svc.library]),
      builder: (context, _) {
        if (svc.library.modelSources.firstOrNull == null) return const SizedBox.shrink();
        final e = svc.ear.status;
        final status = switch (e.kind) {
          // the speed as a "performance": readers need not know the phone follows them
          EarKind.ready => e.speed > 0 ? t.deviceSpeed(e.speed.toStringAsFixed(1)) : t.deviceReady,
          EarKind.starting => t.deviceChecking,
          EarKind.loading =>
            e.total > 0 && e.loaded < e.total ? t.deviceLoading((100 * e.loaded / e.total).round()) : t.deviceChecking,
          EarKind.slow => t.deviceSlow,
          EarKind.error => t.deviceError,
          EarKind.off => t.deviceServer,
        };
        final good = e.kind == EarKind.ready;
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SectionLabel(t.sectionDevice),
          SoftCard(
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.graphic_eq_rounded, color: c.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t.deviceSwitch, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text)),
                  Text(t.deviceSwitchHelp,
                      style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
                  const SizedBox(height: 8),
                  Text(status,
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: good ? c.primaryText : (e.kind == EarKind.error ? c.warnText : c.soft))),
                ]),
              ),
            ]),
          ),
        ]);
      },
    );
  }
}
