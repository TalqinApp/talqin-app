// The dashboard, where the app opens: where the reader stopped, today's wird, their streak, the ways to start, what
// comes next in Talqin, and whether this phone follows the reciter itself.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/library.dart';
import '../../data/settings.dart';
import '../../l10n/app_localizations.dart';
import '../../recite/ear.dart';
import '../../app.dart' show quranAddress;
import '../../services.dart';
import '../mistakes_soon.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/fade_in.dart';
import 'account_screen.dart';
import 'stats_screen.dart';
import 'wird_screen.dart';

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

class _Home extends StatelessWidget {
  const _Home();

  @override
  Widget build(BuildContext context) {
    final s = context.talqin;
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final index = s.library.index!;
    final last = s.settings.lastWord;
    var n = 0;
    Duration d() => Duration(milliseconds: 50 * n++);
    return ListView(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 28 + MediaQuery.paddingOf(context).bottom),
      children: [
        FadeIn(delay: d(), child: _Header(short: s.library.info?.short ?? '')),
        const SizedBox(height: 22),
        FadeIn(delay: d(), child: Text(t.homeGreeting, style: TextStyle(fontSize: 14, color: c.soft))),
        const SizedBox(height: 2),
        FadeIn(
          delay: d(),
          child: Text(t.homeHeadline,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 23, height: 1.45, color: c.text)),
        ),
        const SizedBox(height: 16),
        FadeIn(
          delay: d(),
          child: _ContinueCard(word: last != null && last < index.length ? last : index.startWord(1, 1)!, first: last == null),
        ),
        const SizedBox(height: 12),
        FadeIn(delay: d(), child: const WirdCard()), // signed in: today's wird (with its own space below)
        FadeIn(delay: d(), child: const StatsSummary()),
        const SizedBox(height: 12),
        FadeIn(delay: d(), child: SectionLabel(t.homeChoose)),
        FadeIn(
          delay: d(),
          child: IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(
                child: _Tile(
                  icon: Icons.menu_book_rounded,
                  title: t.tileSurahTitle,
                  help: t.tileSurahHelp,
                  onTap: () => context.push('/search'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Tile(
                  icon: Icons.manage_search_rounded,
                  title: t.modeFindTitle,
                  help: t.tileFindHelp,
                  onTap: () => context.push('/find'),
                ),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        FadeIn(
          delay: d(),
          child: _Tile(
            icon: Icons.spellcheck_rounded, // the same as the Quran page's mistakes option
            title: t.modeMemorizeTitle,
            help: t.tileMistakesHelp,
            badge: s.library.mistakes ? null : t.comingSoon,
            wide: true,
            onTap: () => s.library.mistakes ? context.push('/start/${Mode.memorize.name}') : showMistakesSoon(context),
          ),
        ),
        const SizedBox(height: 24),
        FadeIn(delay: d(), child: const _Soon()),
        const SizedBox(height: 18),
        FadeIn(delay: d(), child: const Align(alignment: AlignmentDirectional.centerStart, child: DeviceBadge())),
        const SizedBox(height: 12),
        FadeIn(delay: d(), child: Note(kind: NoteKind.warn, child: Text(t.disclaimer))),
      ],
    );
  }
}

/// Where the reader stopped (or Al-Fatihah the first time): the surah, the ayah's first words, a tap to go on.
class _ContinueCard extends StatelessWidget {
  final int word;
  final bool first; // never read yet
  const _ContinueCard({required this.word, required this.first});

  @override
  Widget build(BuildContext context) {
    final s = context.talqin;
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final index = s.library.index!;
    final q = index.q;
    final sura = q.sura[word], ayah = q.ayah[word];
    final words = [for (var w = word; w < index.length && w < word + 8 && q.ayah[w] == ayah && q.sura[w] == sura; w++) q.text[w]];
    const white = Colors.white;
    final deep = Color.lerp(c.primary, Colors.black, 0.38)!;
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [c.primary, deep],
          ),
          boxShadow: [BoxShadow(color: c.primary.withValues(alpha: 0.25), blurRadius: 22, offset: const Offset(0, 8))],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => context.go(quranAddress(word: word)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(first ? Icons.auto_stories_rounded : Icons.bookmark_rounded, color: white.withValues(alpha: 0.85), size: 18),
                const SizedBox(width: 8),
                Text(first ? t.startFatiha : t.continueTitle,
                    style: TextStyle(color: white.withValues(alpha: 0.85), fontSize: 13.5, fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 10),
              Text(t.surahName(context.surahName(sura)),
                  style: const TextStyle(color: white, fontSize: 22, fontWeight: FontWeight.w700, height: 1.3)),
              const SizedBox(height: 6),
              Directionality(
                textDirection: TextDirection.rtl,
                child: Text('${words.join(' ')} …',
                    maxLines: 1,
                    overflow: TextOverflow.fade,
                    softWrap: false,
                    style: TextStyle(fontFamily: quranFont, fontSize: 21, color: white.withValues(alpha: 0.95), height: 1.9)),
              ),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                  child: Text(
                      '${ayah == 0 ? t.basmala : t.ayahN(ayah)} · ${t.pageN(index.pageOf(word))} · ${t.juzN(index.juzOf(word))}',
                      style: TextStyle(color: white.withValues(alpha: 0.8), fontSize: 12.5)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(color: white, borderRadius: BorderRadius.circular(99)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(t.continueAction, style: TextStyle(color: c.primary, fontWeight: FontWeight.w700, fontSize: 13.5)),
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_forward_rounded, color: c.primary, size: 17),
                  ]),
                ),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}

/// One way to start: an icon, a name, a line of help (and "soon" when it is not there yet).
class _Tile extends StatelessWidget {
  final IconData icon;
  final String title, help;
  final String? badge;
  final bool wide;
  final VoidCallback onTap;
  const _Tile({required this.icon, required this.title, required this.help, this.badge, this.wide = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final iconBox = Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: c.primarySoft,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: c.primary.withValues(alpha: 0.12)),
      ),
      child: Icon(icon, color: c.primary, size: 24),
    );
    final text = Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Row(children: [
        Flexible(child: Text(title, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: c.text, height: 1.35))),
        if (badge != null) ...[
          const SizedBox(width: 8),
          Pill(background: c.warnBg, foreground: c.warnText, child: Text(badge!, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700))),
        ],
      ]),
      const SizedBox(height: 3),
      Text(help, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
    ]);
    return SoftCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: wide
          ? Row(children: [iconBox, const SizedBox(width: 14), Expanded(child: text), Icon(Icons.chevron_right_rounded, color: c.faint)])
          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [iconBox, const SizedBox(height: 12), text]),
    );
  }
}

/// What comes next in Talqin (until it is here).
class _Soon extends StatelessWidget {
  const _Soon();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    Widget line(IconData icon, String text) => Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, size: 19, color: c.primary),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: TextStyle(fontSize: 13.5, color: c.text, height: 1.5))),
          ]),
        );
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.auto_awesome_rounded, size: 18, color: c.primary),
          const SizedBox(width: 8),
          Text(t.homeSoonTitle, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.primaryText)),
        ]),
        line(Icons.headphones_rounded, t.homeSoonPlans),
      ]),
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
      Tooltip(
        message: t.accountTitle,
        child: Material(
          color: c.card,
          shape: CircleBorder(side: BorderSide(color: c.line)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.push('/account'),
            child: const Padding(padding: EdgeInsets.all(3), child: AccountAvatar(size: 34)),
          ),
        ),
      ),
      const SizedBox(width: 8),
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
