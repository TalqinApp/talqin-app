// The first screen: what Talqin does, the three ways to recite, where you stopped, and whether this phone follows you
// itself.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/library.dart';
import '../../data/settings.dart';
import '../../l10n/app_localizations.dart';
import '../../recite/ear.dart';
import '../../services.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/fade_in.dart';
import 'recite_screen.dart' show autoStart;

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
              LibraryState.failed => const _SetupFailed(),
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
  void initState() {
    super.initState();
    // testing on a phone (--dart-define=TALQIN_AUTOSTART=follow): straight to that recitation
    if (autoStart.isNotEmpty) WidgetsBinding.instance.addPostFrameCallback((_) => context.push('/recite/$autoStart'));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.talqin;
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final last = s.settings.lastPlace;
    final index = s.library.index!;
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
        if (last != null && last.$1 < index.length) ...[
          FadeIn(delay: d(), child: _ContinueCard(word: last.$1, mode: last.$2)),
          const SizedBox(height: 18),
        ],
        FadeIn(delay: d(), child: SectionLabel(t.homeChoose)),
        FadeIn(
          delay: d(),
          child: _ModeCard(
            icon: Icons.visibility_off_rounded,
            title: t.modeMemorizeTitle,
            help: t.modeMemorizeHelp,
            note: t.modeMemorizeNote,
            onTap: () => context.push('/start/${Mode.memorize.name}'),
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
            onTap: () => context.push('/start/${Mode.follow.name}'),
          ),
        ),
        const SizedBox(height: 12),
        FadeIn(
          delay: d(),
          child: _ModeCard(
            icon: Icons.manage_search_rounded,
            title: t.modeFindTitle,
            help: t.modeFindHelp,
            onTap: () => context.push('/find'),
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
        final hasModel = s.library.modelSources.isNotEmpty;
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
              hasModel && !s.settings.deviceTracking ? t.deviceOff : t.deviceServer,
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

class _ContinueCard extends StatelessWidget {
  final int word;
  final Mode mode;
  const _ContinueCard({required this.word, required this.mode});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final index = context.talqin.library.index!;
    final sura = index.q.sura[word], ayah = index.q.ayah[word];
    return SoftCard(
      onTap: () => context.push('/recite/${mode.name}?word=$word'),
      color: c.primary,
      borderColor: c.primary,
      padding: const EdgeInsets.all(16),
      child: Row(children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(15)),
          child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 28),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.continueTitle, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 2),
            Text(
              '${t.surahName(context.surahName(sura))} · ${ayah == 0 ? t.basmala : t.ayahN(ayah)} · '
              '${mode == Mode.memorize ? t.modeMemorizeShort : t.modeFollowShort}',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13),
            ),
          ]),
        ),
        const Icon(Icons.chevron_right_rounded, color: Colors.white),
      ]),
    );
  }
}

class _SetupFailed extends StatelessWidget {
  const _SetupFailed();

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
