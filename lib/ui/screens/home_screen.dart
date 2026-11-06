// The dashboard (the menu of the Quran page): what Talqin does, the three ways to recite, and whether this phone
// follows you itself.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/library.dart';
import '../../data/settings.dart';
import '../../l10n/app_localizations.dart';
import '../../recite/ear.dart';
import '../../services.dart';
import '../mistakes_soon.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/fade_in.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.talqin;
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: ListenableBuilder(
            listenable: Listenable.merge([s.library, s.settings]),
            builder: (context, _) => switch (s.library.state) {
              LibraryState.loading => const SizedBox.shrink(), // the basmala loader covers it
              LibraryState.failed => const SetupFailed(),
              LibraryState.ready => _Home(), // ignore: prefer_const_constructors (built again on every change)
            },
          ),
        ),
      ),
    );
  }
}

class _Home extends StatefulWidget {
  const _Home();

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  @override
  Widget build(BuildContext context) {
    final s = context.talqin;
    final t = AppLocalizations.of(context);
    final c = context.colors;
    var n = 0;
    Duration d() => Duration(milliseconds: 60 * n++);
    return ListView(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 28 + MediaQuery.paddingOf(context).bottom),
      children: [
        FadeIn(delay: d(), child: _Header(short: s.library.info?.short ?? '')),
        const SizedBox(height: 26),
        FadeIn(
          delay: d(),
          child: Text(t.homeHeadline,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 26, height: 1.45, color: c.text)),
        ),
        const SizedBox(height: 12),
        FadeIn(delay: d(), child: const Align(alignment: AlignmentDirectional.centerStart, child: DeviceBadge())),
        const SizedBox(height: 22),
        FadeIn(delay: d(), child: SectionLabel(t.homeChoose)),
        FadeIn(
          delay: d(),
          child: _ModeCard(
            icon: Icons.spellcheck_rounded, // the same as the Quran page's mistakes option
            title: t.modeMemorizeTitle,
            help: t.modeMemorizeHelp,
            note: s.library.mistakes ? t.modeMemorizeNote : t.comingSoon,
            onTap: () => s.library.mistakes
                ? context.push('/home/start/${Mode.memorize.name}')
                : showMistakesSoon(context),
          ),
        ),
        const SizedBox(height: 12),
        FadeIn(
          delay: d(),
          child: _ModeCard(
            icon: Icons.menu_book_rounded,
            title: t.modeFollowTitle,
            help: t.modeFollowHelp,
            note: t.modeFollowNote,
            onTap: () => context.push('/home/start/${Mode.follow.name}'),
          ),
        ),
        const SizedBox(height: 12),
        FadeIn(
          delay: d(),
          child: _ModeCard(
            icon: Icons.manage_search_rounded,
            title: t.modeFindTitle,
            help: t.modeFindHelp,
            onTap: () => context.push('/home/find'),
          ),
        ),
        const SizedBox(height: 22),
        FadeIn(delay: d(), child: Note(kind: NoteKind.warn, child: Text(t.disclaimer))),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  final String short;
  const _Header({required this.short});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return Row(children: [
      if (context.canPop()) ...[
        IconButton(
          tooltip: t.backToQuran,
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        const SizedBox(width: 4),
      ],
      const LogoTile(size: 46),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t.appName, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: c.primary, height: 1.2)),
          Text(short.isEmpty ? t.appSubtitle : '${t.appSubtitle} · $short',
              style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.4)),
        ]),
      ),
      IconButton.filledTonal(
        onPressed: () => context.push('/settings'),
        tooltip: t.settingsTitle,
        style: IconButton.styleFrom(backgroundColor: c.card, foregroundColor: c.text, side: BorderSide(color: c.line)),
        icon: const Icon(Icons.tune_rounded),
      ),
    ]);
  }
}

/// Who follows the reciter: this phone (once its model is ready) or the server.
class DeviceBadge extends StatelessWidget {
  const DeviceBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.talqin;
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return ListenableBuilder(
      listenable: s.ear,
      builder: (context, _) {
        final e = s.ear.status;
        final (icon, text, bg, fg) = switch (e.kind) {
          // starting: the model is on the phone and loads in a few seconds; nothing to wait for or download
          EarKind.ready || EarKind.starting => (Icons.smartphone_rounded, t.deviceReady, c.primarySoft, c.primaryText),
          EarKind.loading => (
              null,
              e.loaded >= e.total && e.total > 0 ? t.deviceChecking : t.deviceLoading((100 * e.loaded / (e.total == 0 ? 1 : e.total)).round()),
              c.primarySoft,
              c.primaryText
            ),
          EarKind.slow => (Icons.cloud_outlined, t.deviceSlow, c.warnBg, c.warnText),
          EarKind.error => (Icons.cloud_outlined, t.deviceError, c.warnBg, c.warnText),
          EarKind.off => (
              Icons.cloud_outlined,
              t.deviceServer,
              c.cardHigh,
              c.soft
            ),
        };
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Pill(
            key: ValueKey(text),
            background: bg,
            foreground: fg,
            leading: icon != null
                ? Icon(icon)
                : SizedBox.square(
                    dimension: 13,
                    child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: fg,
                        value: e.total > 0 && e.loaded < e.total ? e.loaded / e.total : null)),
            child: Text(text, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
          ),
        );
      },
    );
  }
}

class _ModeCard extends StatelessWidget {
  final IconData icon;
  final String title, help;
  final String? note;
  final VoidCallback onTap;

  const _ModeCard({required this.icon, required this.title, required this.help, this.note, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SoftCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(16, 16, 10, 16),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: c.primarySoft,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: c.primary.withValues(alpha: 0.12)),
          ),
          child: Icon(icon, color: c.primary, size: 26),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.text, height: 1.35)),
            const SizedBox(height: 4),
            Text(help, style: TextStyle(fontSize: 13.5, color: c.soft, height: 1.6)),
            if (note != null) ...[
              const SizedBox(height: 6),
              Text(note!, style: TextStyle(fontSize: 12.5, color: c.primaryText, fontWeight: FontWeight.w700, height: 1.5)),
            ],
          ]),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Icon(Icons.chevron_right_rounded, color: c.faint),
        ),
      ]),
    );
  }
}

/// The Mushaf text could not be had (no text inside the app for this riwayah, and no server).
class SetupFailed extends StatelessWidget {
  const SetupFailed({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TalqinMark(size: 120, color: c.primary.withValues(alpha: 0.25)),
          const SizedBox(height: 26),
          Icon(Icons.cloud_off_rounded, size: 34, color: c.soft),
          const SizedBox(height: 12),
          Text(t.errorFirstLoad, textAlign: TextAlign.center, style: TextStyle(fontSize: 15.5, color: c.text, height: 1.7)),
          const SizedBox(height: 6),
          Text(s.settings.api, textDirection: TextDirection.ltr, style: TextStyle(fontSize: 12.5, color: c.faint)),
          const SizedBox(height: 22),
          FilledButton.icon(onPressed: s.library.open, icon: const Icon(Icons.refresh_rounded), label: Text(t.retry)),
          const SizedBox(height: 8),
          TextButton.icon(
              onPressed: () => context.push('/settings'),
              icon: const Icon(Icons.tune_rounded),
              label: Text(t.openSettings)),
        ]),
      ),
    );
  }
}
