// The dashboard, where the app opens: where the reader stopped, today's lesson and reviews, today's wird, their
// streak, the ways to start, and whether this phone follows the reciter itself.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/library.dart';
import '../../l10n/app_localizations.dart';
import '../../app.dart' show quranAddress;
import '../../services.dart';
import '../bookmarks_sheet.dart';
import '../plan_ui.dart';
import '../widgets/contact_button.dart';
import '../share_sheet.dart';
import '../update_sheet.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/fade_in.dart';
import 'account_screen.dart';
import 'gift_screen.dart';
import 'plans_screen.dart';
import 'stats_screen.dart';
import 'wird_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.talqin;
    // over the dashboard: sharing recitations set on (unless the reader chose), the launch's gift (once), then a newer
    // version if there is one
    return ShareOn(
      child: GiftOnce(
        child: UpdateAsk(
          child: Backdrop(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              floatingActionButton: const ContactButton(), // contact us, floating (no longer in the top bar)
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
    // more below: a fade and a round arrow that scrolls on (as on the plans' list)
    return MoreBelow(
      builder: (scroll) => ListView(
        controller: scroll,
        padding: EdgeInsets.fromLTRB(20, 12, 20, 84 + MediaQuery.paddingOf(context).bottom), // room for contact us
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
          // today's wird and the days in a row, small on one line; then today's lesson and the mistakes
          FadeIn(delay: d(), child: const _Pair(WirdCard(compact: true), StatsSummary(compact: true))),
          const SizedBox(height: 12),
          FadeIn(delay: d(), child: const _Pair(PlanCard(), MistakesCard())),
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
        ],
      ),
    );
  }
}

/// Two dashboard tiles side by side, as tall as the taller.
class _Pair extends StatelessWidget {
  final Widget a, b;
  const _Pair(this.a, this.b);

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(child: a),
          const SizedBox(width: 12),
          Expanded(child: b),
        ]),
      );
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
    // the page and the surah the reader was in (not the ayah: reciting, they are found wherever they start): the page
    // from its top, or the surah from its title when it starts lower on the page; its first words, as much as one line
    // holds
    final at = index.ayahStart(word), page = index.pageOf(at), sura = q.sura[at];
    final surahStart = index.firstWord(sura, 1)!;
    final top = index.pageFirst[page - 1];
    final from = index.pageOf(surahStart) == page && surahStart > top ? surahStart : top;
    final opens = q.ayah[from] == 0 ? index.firstWord(q.sura[from], 1)! : from; // its words: not the basmala's
    final ayah = q.ayah[opens];
    final words = [
      for (var w = opens; w < index.length && w < opens + 30 && q.ayah[w] == ayah && q.sura[w] == sura; w++) q.text[w]
    ];
    const white = Colors.white;
    final deep = Color.lerp(c.primary, Colors.black, 0.38)!;
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [c.primary, deep],
          ),
          // no shadow: a green glow showed around its corners
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          // that page, from its top (or the surah's title): the reader is found as they recite
          onTap: () => context.go(quranAddress(word: from)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(first ? Icons.auto_stories_rounded : Icons.bookmark_rounded, color: white.withValues(alpha: 0.85), size: 16),
                const SizedBox(width: 7),
                Text(first ? t.startFatiha : t.continueTitle,
                    style: TextStyle(color: white.withValues(alpha: 0.85), fontSize: 13, fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 6),
              Text(t.surahName(context.surahName(sura)),
                  style: const TextStyle(color: white, fontSize: 19.5, fontWeight: FontWeight.w700, height: 1.3)),
              const SizedBox(height: 2),
              // wrapped, then one line: its first words show (unwrapped, a right-to-left line too long loses its start)
              Directionality(
                textDirection: TextDirection.rtl,
                child: SizedBox(
                  width: double.infinity,
                  child: Text(words.join(' '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontFamily: quranFont, fontSize: 19, color: white.withValues(alpha: 0.95), height: 1.8)),
                ),
              ),
              const SizedBox(height: 4),
              Row(children: [
                Expanded(
                  child: Text(
                      '${t.pageN(page)} · ${t.juzN(index.juzOf(opens))}',
                      style: TextStyle(color: white.withValues(alpha: 0.8), fontSize: 12.5)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
                  decoration: BoxDecoration(color: white, borderRadius: BorderRadius.circular(99)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(t.continueAction, style: TextStyle(color: c.primary, fontWeight: FontWeight.w700, fontSize: 13)),
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_forward_rounded, color: c.primary, size: 16),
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
  final VoidCallback onTap;
  const _Tile({required this.icon, required this.title, required this.help, required this.onTap});

  @override
  Widget build(BuildContext context) => DashTile(
        leading: TileIcon(icon),
        title: title,
        subtitle: Text(help),
        onTap: onTap,
      );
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
      // the launch's gift, while it is there to ask for
      ListenableBuilder(
        listenable: context.talqin.subscription,
        builder: (context, _) => giftOpen(context.talqin.subscription)
            ? Padding(
                padding: const EdgeInsetsDirectional.only(end: 4),
                child: _GiftButton(onPressed: () => context.push('/gift')),
              )
            : const SizedBox.shrink(),
      ),
      action(t.subPlans, Icons.workspace_premium_outlined, () => context.push('/plan')),
      action(t.bookmarks, Icons.bookmarks_outlined, () {
        showBookmarks(context,
            index: context.talqin.library.index!, onOpen: (w, ayah) => context.go(quranAddress(word: w, mark: ayah)));
      }),
      action(t.settingsTitle, Icons.settings_outlined, () => context.push('/settings')),
      const SizedBox(width: 6),
      // the reader's plan: the avatar ringed in its colour, its badge in the corner (none for Free)
      ListenableBuilder(
        listenable: context.talqin.subscription,
        builder: (context, _) {
          final look = planLook(context.talqin.subscription.plan);
          return Tooltip(
            message: t.accountTitle,
            child: Stack(clipBehavior: Clip.none, children: [
              Material(
                color: c.card,
                shape: CircleBorder(
                    side: BorderSide(color: look != null ? planTint(context, look.$1) : c.line, width: look != null ? 2 : 1)),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => context.push('/account'),
                  child: const Padding(padding: EdgeInsets.all(3), child: AccountAvatar(size: 30)),
                ),
              ),
              if (look != null)
                PositionedDirectional(
                  bottom: -3,
                  end: -3,
                  child: IgnorePointer(
                    child: Container(
                      width: 17,
                      height: 17,
                      decoration: BoxDecoration(color: look.$1, shape: BoxShape.circle, border: Border.all(color: c.page, width: 1.5)),
                      child: Icon(look.$2, size: 10, color: Colors.white),
                    ),
                  ),
                ),
            ]),
          );
        },
      ),
    ]);
  }
}

/// The gift in the top bar: gold, swaying a little now and then.
class _GiftButton extends StatefulWidget {
  final VoidCallback onPressed;
  const _GiftButton({required this.onPressed});

  @override
  State<_GiftButton> createState() => _GiftButtonState();
}

class _GiftButtonState extends State<_GiftButton> with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 3200))..repeat();

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final (gold, _) = planLook('pro')!;
    return IconButton.filledTonal(
      onPressed: widget.onPressed,
      tooltip: t.giftTitle,
      iconSize: 19,
      style: IconButton.styleFrom(
        backgroundColor: gold.withValues(alpha: 0.14),
        foregroundColor: planTint(context, gold),
        padding: EdgeInsets.zero,
        minimumSize: const Size.square(36),
        fixedSize: const Size.square(36),
      ),
      // a short sway at the start of each turn, then still
      icon: AnimatedBuilder(
        animation: _a,
        builder: (context, child) {
          final v = _a.value;
          final sway = v < 0.2 ? math.sin(v / 0.2 * 3 * math.pi) * 0.22 * (1 - v / 0.2) : 0.0;
          return Transform.rotate(angle: sway, child: child);
        },
        child: const Icon(Icons.redeem_rounded),
      ),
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
          const SizedBox(height: 22),
          FilledButton.icon(onPressed: s.library.open, icon: const Icon(Icons.refresh_rounded), label: Text(t.retry)),
        ]),
      ),
    );
  }
}
