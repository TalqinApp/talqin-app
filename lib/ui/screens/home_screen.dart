// The dashboard, where the app opens: where the reader stopped, today's lesson and reviews, today's wird, their
// streak, the ways to start, and whether this phone follows the reciter itself.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/library.dart';
import '../../data/settings.dart';
import '../../l10n/app_localizations.dart';
import '../../app.dart' show quranAddress;
import '../../services.dart';
import '../bookmarks_sheet.dart';
import '../mistakes_soon.dart';
import '../nudge_sheet.dart';
import '../plan_ui.dart';
import '../share_sheet.dart';
import '../update_sheet.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/fade_in.dart';
import 'account_screen.dart';
import 'contact_screen.dart';
import 'plans_screen.dart';
import 'stats_screen.dart';
import 'wird_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.talqin;
    // asked over the dashboard: whether to share recitations (once), then a newer version if there is one, else now
    // and then a reminder (to sign in, or to answer the share question)
    return ShareAsk(
      child: UpdateAsk(
        child: NudgeAsk(
          child: Backdrop(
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
    var n = 0;
    Duration d() => Duration(milliseconds: 50 * n++);
    return ListView(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 28 + MediaQuery.paddingOf(context).bottom),
      children: [
        FadeIn(delay: d(), child: const _Header()),
        const SizedBox(height: 22),
        FadeIn(
          delay: d(),
          child: Text(t.homeHeadline,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 23, height: 1.45, color: c.text)),
        ),
        const SizedBox(height: 16),
        FadeIn(
          delay: d(),
          child: ValueListenableBuilder<int?>(
            valueListenable: s.settings.lastWordChanged, // where the reader last was, as it changes
            builder: (context, last, _) =>
                _ContinueCard(word: last != null && last < index.length ? last : index.startWord(1, 1)!, first: last == null),
          ),
        ),
        const SizedBox(height: 12),
        // signed in: today's lesson and reviews, and today's wird (each with its own space below)
        FadeIn(delay: d(), child: const PlanCard()),
        FadeIn(delay: d(), child: const WirdCard()),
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
            badge: s.library.mistakes ? null : t.notNow,
            wide: true,
            onTap: () async {
              if (!s.library.mistakes) return showMistakesSoon(context);
              if (await mayCheck(context) && context.mounted) context.push('/start/${Mode.memorize.name}');
            },
          ),
        ),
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
    // the ayah from its first word (the place may be in its middle), as much as one line holds
    final from = index.firstWord(sura, ayah) ?? word;
    final words = [for (var w = from; w < index.length && w < from + 30 && q.ayah[w] == ayah && q.sura[w] == sura; w++) q.text[w]];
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
              // wrapped, then one line: its first words show (unwrapped, a right-to-left line too long loses its start)
              Directionality(
                textDirection: TextDirection.rtl,
                child: SizedBox(
                  width: double.infinity,
                  child: Text(words.join(' '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontFamily: quranFont, fontSize: 21, color: white.withValues(alpha: 0.95), height: 1.9)),
                ),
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

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    Widget action(String tip, IconData icon, VoidCallback onPressed) => IconButton.filledTonal(
          onPressed: onPressed,
          tooltip: tip,
          iconSize: 19,
          style: IconButton.styleFrom(
            backgroundColor: c.card,
            foregroundColor: c.text,
            side: BorderSide(color: c.line),
            padding: EdgeInsets.zero,
            minimumSize: const Size.square(36),
            fixedSize: const Size.square(36),
          ),
          icon: Icon(icon),
        );
    // the mark in one corner, everything else in the other
    return Row(children: [
      // its soft glow is wider than the mark: the mark itself lines up with the cards' edge
      Transform.translate(
        offset: Offset(Directionality.of(context) == TextDirection.rtl ? 7 : -7, 0),
        child: Semantics(label: t.appName, child: const LogoMark(size: 28)),
      ),
      const Spacer(),
      action(t.bookmarks, Icons.bookmarks_outlined, () {
        showBookmarks(context, index: context.talqin.library.index!, onOpen: (w) => context.go(quranAddress(word: w)));
      }),
      action(t.contactTitle, Icons.mail_outline_rounded, () => openContact(context)),
      action(t.settingsTitle, Icons.settings_outlined, () => context.push('/settings')),
      const SizedBox(width: 6),
      Tooltip(
        message: t.accountTitle,
        child: Material(
          color: c.card,
          shape: CircleBorder(side: BorderSide(color: c.line)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.push('/account'),
            child: const Padding(padding: EdgeInsets.all(3), child: AccountAvatar(size: 30)),
          ),
        ),
      ),
    ]);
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
              icon: const Icon(Icons.settings_outlined),
              label: Text(t.openSettings)),
        ]),
      ),
    );
  }
}
