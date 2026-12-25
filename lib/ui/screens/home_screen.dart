// The dashboard, where the app opens: where the reader stopped, the index, finding an ayah and the bookmarks (a row
// swiped sideways), then the app's tools in three parts: today (the wird, the days in a row, the adhkar), memorizing and
// reviewing (the lesson, the challenges, the ayahs that look alike, the saved mistakes), learning (the Quran's sciences
// and the hadiths); the notifications at the top (with how many are new); a bar at the bottom for the account, helping
// Talqin, contacting us and the settings. Its walk (tour.dart) the first time.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/library.dart';
import '../../l10n/app_localizations.dart';
import '../../app.dart' show quranAddress;
import '../../services.dart';
import '../bookmarks_sheet.dart';
import '../mushaf/mushaf_page.dart' show juzHizb;
import '../checking_ui.dart' show MistakesCard;
import '../share_sheet.dart';
import '../mistakes_soon.dart';
import '../theme.dart';
import '../tour.dart';
import '../challenge_ui.dart' show ChallengesCard;
import '../widgets/common.dart';
import '../widgets/misbaha.dart';
import '../widgets/fade_in.dart';
import 'account_screen.dart';
import 'contact_screen.dart' show openContact;
import 'plans_screen.dart';
import 'review_screen.dart' show ReviewCard;
import 'stats_screen.dart';
import 'wird_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.talqin;
    // over the dashboard: the question about sharing recitations (once); a newer version covers every screen (app.dart)
    return ShareAsk(
      child: Backdrop(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          bottomNavigationBar: const TourSpot('home.bar', child: _BottomBar()),
          body: SafeArea(
            bottom: false,
            child: ListenableBuilder(
              listenable: Listenable.merge([s.library, s.settings]),
              builder: (context, _) => switch (s.library.state) {
                LibraryState.loading => const SizedBox.shrink(), // the basmala loader covers it
                LibraryState.failed => const SetupFailed(),
                // ignore: prefer_const_constructors (built again on every change)
                LibraryState.ready => PageTour(id: 'home', steps: _tour, child: _Home()),
              },
            ),
          ),
        ),
      ),
    );
  }
}

const _side = 20.0; // the dashboard's margin at each side

class _Home extends StatelessWidget {
  const _Home();

  @override
  Widget build(BuildContext context) {
    final s = context.talqin;
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final index = (s.mushafs.reading ?? s.library.index!);
    var n = 0;
    Duration d() => Duration(milliseconds: 50 * n++);
    // the sides padded here, not by the list: the swiped row goes to the screen's edges
    Widget pad(Widget w) => Padding(padding: const EdgeInsets.symmetric(horizontal: _side), child: w);
    // more below: a fade and a round arrow that scrolls on (as on the plans' list)
    return MoreBelow(
      end: 84,
      // all its parts built at once (not a ListView: one further down would fade in late, as it is scrolled to)
      builder: (scroll) => SingleChildScrollView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(0, 8, 0, 84), // room for the round arrow (the bar keeps clear of the phone's)
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // the mark beside the headline, the notifications at its end (the account and settings: the bar at the bottom)
          FadeIn(
            delay: d(),
            child: Padding(padding: const EdgeInsetsDirectional.only(start: _side, end: _side - 10), child: Row(children: [
              Semantics(label: t.appName, child: const LogoMark(size: 26)),
              const SizedBox(width: 10),
              // on one line: smaller when the screen (or the language) needs it
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(t.homeHeadline,
                      maxLines: 1,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 19, height: 1.4, color: c.text)),
                ),
              ),
              const SizedBox(width: 4),
              const TourSpot('home.bell', child: _Bell()),
            ])),
          ),
          const SizedBox(height: 8),
          FadeIn(
            delay: d(),
            child: pad(TourSpot('home.continue', child: ValueListenableBuilder<int?>(
              valueListenable: s.settings.lastWordChanged, // where the reader last was, as it changes
              builder: (context, last, _) =>
                  _ContinueCard(word: last != null && last < index.length ? last : index.startWord(1, 1)!, first: last == null),
            ))),
          ),
          // mistake detection closed for now: said plainly, under where the reader recites (a tap: more)
          FadeIn(delay: d(), child: pad(const _FollowOnly())),
          const SizedBox(height: 12),
          // the index, finding an ayah and the bookmarks: small, two at a time and the third peeking, swiped sideways
          FadeIn(delay: d(), child: const TourSpot('home.quick', child: _Quick())),
          // today
          FadeIn(delay: d(), child: pad(_PartLabel(t.homeToday, top: 10))), // the row's dots above it make room too
          FadeIn(delay: d(), child: pad(const _Pair(TourSpot('home.wird', child: WirdCard()), StatsSummary()))),
          const SizedBox(height: 12),
          FadeIn(delay: d(), child: pad(const _AdhkarCard())),
          // memorizing and reviewing
          FadeIn(delay: d(), child: pad(_PartLabel(t.homeMemorize))),
          FadeIn(delay: d(), child: pad(const TourSpot('home.memorize', child: _Pair(PlanCard(), ReviewCard())))),
          const SizedBox(height: 12),
          FadeIn(
              delay: d(),
              child: pad(const _Pair(TourSpot('home.challenges', child: ChallengesCard()), _MutashabihatCard()))),
          const SizedBox(height: 12),
          FadeIn(delay: d(), child: pad(const MistakesCard())),
          // learning
          FadeIn(delay: d(), child: pad(_PartLabel(t.homeLearn))),
          FadeIn(delay: d(), child: pad(const TourSpot('home.learn', child: _LearnCard()))),
        ]),
      ),
    );
  }
}

/// The dashboard's walk: where to recite, the tools, the wird, memorizing, the challenges, learning, the notifications.
List<TourStep> _tour(BuildContext context) {
  final t = AppLocalizations.of(context);
  return [
    TourStep('home.continue', t.tourHomeQuran, t.tourHomeQuranText),
    TourStep('home.quick', t.tourHomeQuick, t.tourHomeQuickText),
    TourStep('home.wird', t.tourHomeWird, t.tourHomeWirdText),
    TourStep('home.memorize', t.tourHomeMemorize, t.tourHomeMemorizeText),
    TourStep('home.challenges', t.tourHomeChallenges, t.tourHomeChallengesText),
    TourStep('home.learn', t.tourHomeLearn, t.tourHomeLearnText),
    TourStep('home.bar', t.tourHomeBar, t.tourHomeBarText),
    TourStep('home.bell', t.tourHomeBell, t.tourHomeBellText),
  ];
}

/// The notifications, at the top: how many are new on it (inbox.dart).
class _Bell extends StatelessWidget {
  const _Bell();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    return ListenableBuilder(
      listenable: s.inbox,
      builder: (context, _) {
        final n = s.inbox.unread;
        // on a card's white (a soft edge and shadow), as the cards under it
        return IconButton(
          tooltip: n > 0 ? t.notificationsNew(n) : t.notificationsTitle,
          onPressed: () => context.push('/notifications'),
          style: IconButton.styleFrom(
            backgroundColor: c.card,
            fixedSize: const Size(44, 44),
            side: BorderSide(color: c.line),
            elevation: 1.5,
            shadowColor: Colors.black26,
          ),
          icon: Badge.count(
            count: n,
            maxCount: 99,
            isLabelVisible: n > 0,
            child: Icon(n > 0 ? Icons.notifications_rounded : Icons.notifications_outlined, size: 25, color: c.primary),
          ),
        );
      },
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

/// The index, finding an ayah and the bookmarks: two side by side and the third peeking at the edge, so the row shows
/// it goes on; swiped (it stops at either end), with a dot for each end under it (a tap goes there).
class _Quick extends StatefulWidget {
  const _Quick();

  @override
  State<_Quick> createState() => _QuickState();
}

class _QuickState extends State<_Quick> {
  final _scroll = ScrollController();
  static const _gap = 10.0, _peek = 60.0; // between the tiles; the third's part showing (from the screen's edge)

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _go(bool end) {
    if (!_scroll.hasClients) return;
    final p = _scroll.position;
    _scroll.animateTo(end ? p.maxScrollExtent : p.minScrollExtent,
        duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    final tiles = [
      _SmallTile(icon: Icons.menu_book_rounded, title: t.tileSurahTitle, onTap: () => context.push('/search')),
      _SmallTile(icon: Icons.manage_search_rounded, title: t.searchTitle, onTap: () => context.push('/search')),
      _SmallTile(
        icon: Icons.bookmarks_rounded,
        title: t.bookmarks,
        onTap: () => showBookmarks(context,
            index: (s.mushafs.reading ?? s.library.index!), onOpen: (w, ayah) => context.go(quranAddress(word: w, mark: ayah))),
      ),
    ];
    return LayoutBuilder(builder: (context, box) {
      final width = box.maxWidth;
      // two whole and the third's start; no wider than 200 (on a wide screen all three fit: no swiping, no dots)
      final w = ((width - 2 * _side - 2 * _gap - _peek + _side) / 2).clamp(96.0, 200.0);
      final swiped = tiles.length * w + (tiles.length - 1) * _gap + 2 * _side > width;
      return Column(children: [
        SizedBox(
          height: 58,
          child: ListView.separated(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            physics: const _EndsSnap(),
            padding: const EdgeInsets.symmetric(horizontal: _side),
            itemCount: tiles.length,
            separatorBuilder: (_, _) => const SizedBox(width: _gap),
            itemBuilder: (_, i) => SizedBox(width: w, child: tiles[i]),
          ),
        ),
        if (swiped)
          AnimatedBuilder(
            animation: _scroll,
            builder: (context, _) {
              final p = _scroll.hasClients && _scroll.position.hasContentDimensions ? _scroll.position : null;
              final atEnd = p != null && p.maxScrollExtent > 0 && p.pixels > p.maxScrollExtent / 2;
              Widget dot(bool on, bool end) => GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _go(end),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 8),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: on ? 18 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                            color: on ? c.primary : c.faint.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(3)),
                      ),
                    ),
                  );
              return ExcludeSemantics(
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [dot(!atEnd, false), dot(atEnd, true)]),
              );
            },
          ),
      ]);
    });
  }
}

/// A short row that stops at either end: where it starts, or the rest shown (no stop in between).
class _EndsSnap extends ScrollPhysics {
  const _EndsSnap({super.parent});

  @override
  _EndsSnap applyTo(ScrollPhysics? ancestor) => _EndsSnap(parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(ScrollMetrics position, double velocity) {
    if (position.outOfRange) return super.createBallisticSimulation(position, velocity);
    final tolerance = toleranceFor(position);
    final lo = position.minScrollExtent, hi = position.maxScrollExtent;
    // a flick goes its way; else the nearer end
    final to = velocity.abs() > 300 ? (velocity > 0 ? hi : lo) : (position.pixels - lo < hi - position.pixels ? lo : hi);
    if ((to - position.pixels).abs() < tolerance.distance) return null;
    return ScrollSpringSimulation(spring, position.pixels, to, velocity, tolerance: tolerance);
  }
}

/// The ayahs that look alike (mutashabihat_screen.dart): for everyone.
/// Mistake detection closed on the server for now (Library.mistakesSoon): the app follows the reader, it does not
/// correct them; said here so that a mistake followed is not taken for a fault. Gone once it opens again.
class _FollowOnly extends StatelessWidget {
  const _FollowOnly();

  @override
  Widget build(BuildContext context) {
    final library = context.talqin.library;
    return ListenableBuilder(
      listenable: library,
      builder: (context, _) {
        if (!library.mistakesSoon) return const SizedBox.shrink();
        final t = AppLocalizations.of(context);
        return Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              key: const ValueKey('followOnly'),
              borderRadius: BorderRadius.circular(16),
              onTap: () => showMistakesSoon(context),
              child: Note(
                kind: NoteKind.info,
                icon: Icons.hearing_rounded,
                child: Text.rich(TextSpan(children: [
                  TextSpan(text: '${t.followOnlyTitle}\n', style: const TextStyle(fontWeight: FontWeight.w700)),
                  TextSpan(text: t.followOnlyBody, style: const TextStyle(fontSize: 13.5)),
                ])),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MutashabihatCard extends StatelessWidget {
  const _MutashabihatCard();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return DashTile(
      leading: const TileIcon(Icons.compare_arrows_rounded),
      title: t.mutTitle,
      subtitle: Text(t.mutCardHelp),
      onTap: () => context.push('/mutashabihat'),
    );
  }
}

/// The Muslim's adhkar (adhkar_screen.dart).
class _AdhkarCard extends StatelessWidget {
  const _AdhkarCard();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return SoftCard(
      onTap: () => context.push('/adhkar'),
      color: c.warnBg,
      borderColor: c.warnLine,
      padding: const EdgeInsets.all(12),
      child: DashRow(
          leading: TileIcon.drawn((size, color) => Misbaha(size: size, color: color), warm: true),
          title: t.adhkarTitle,
          subtitle: Text(t.adhkarHelp)),
    );
  }
}

/// What helps to understand the Quran, and the hadiths: a list in one card.
class _LearnCard extends StatelessWidget {
  const _LearnCard();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final rows = [
      (Icons.info_outline_rounded, t.surahInfoTitle, t.surahInfoHelp, '/surahs'),
      (Icons.import_contacts_rounded, t.tafsirTitle, t.tafsirHelp, '/tafsir'),
      (Icons.receipt_long_outlined, t.asbabTitle, t.asbabHelp, '/asbab'),
      (Icons.lightbulb_outline_rounded, t.wordsTitle, t.wordsHelp, '/words'),
      (Icons.graphic_eq_rounded, t.tajweedTitle, t.tajweedHelp, '/tajweed'),
      (Icons.library_books_outlined, t.mutunTitle, t.mutunHelp, '/mutun'),
      (Icons.format_quote_rounded, t.hadithTitle, t.hadithHelp, '/hadith'),
    ];
    return SoftCard(
      padding: EdgeInsets.zero,
      child: Column(children: [
        for (final (i, (icon, title, help, page)) in rows.indexed) ...[
          if (i > 0) Divider(color: c.line, thickness: 1, height: 1),
          InkWell(
            onTap: () => context.push(page),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: DashRow(leading: TileIcon(icon), title: title, subtitle: Text(help)),
            ),
          ),
        ],
      ]),
    );
  }
}

/// Where the reader stopped (or Al-Fatihah the first time): the surah, its juz, hizb and page, a tap to go on; an open
/// Mushaf on its stand beside them (tool/make_mushaf_art.py).
class _ContinueCard extends StatelessWidget {
  final int word;
  final bool first; // never read yet
  const _ContinueCard({required this.word, required this.first});

  @override
  Widget build(BuildContext context) {
    final s = context.talqin;
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final index = (s.mushafs.reading ?? s.library.index!);
    final q = index.q;
    // the page and the surah the reader was in (not the ayah: reciting, they are found wherever they start): the page
    // from its top, or the surah from its title when it starts lower on the page
    final at = index.ayahStart(word), page = index.pageOf(at), sura = q.sura[at];
    final surahStart = index.firstWord(sura, 1)!;
    final top = index.pageFirst[page - 1];
    final from = index.pageOf(surahStart) == page && surahStart > top ? surahStart : top;
    final opens = q.ayah[from] == 0 ? index.firstWord(q.sura[from], 1)! : from; // its words: not the basmala's
    const white = Colors.white;
    final deep = Color.lerp(c.primary, Colors.black, 0.38)!;
    // one line each, smaller when there is no room (a long name, large text)
    Widget line(Widget child) => FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: child);
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [c.primary, deep],
          ),
          // no shadow: a green glow showed around its corners
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          // that page, from its top (or the surah's title): the reader is found as they recite
          onTap: () => context.go(quranAddress(word: from)),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(18, 14, 8, 14),
            child: Row(children: [
              Expanded(
                flex: 11,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  line(Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(first ? Icons.auto_stories_rounded : Icons.bookmark_rounded,
                        color: white.withValues(alpha: 0.85), size: 15),
                    const SizedBox(width: 6),
                    Text(first ? t.startFatiha : t.continueTitle,
                        style: TextStyle(color: white.withValues(alpha: 0.85), fontSize: 13, fontWeight: FontWeight.w700)),
                  ])),
                  const SizedBox(height: 8),
                  line(Text(t.surahName(context.surahName(sura)),
                      style: const TextStyle(color: white, fontSize: 20, fontWeight: FontWeight.w700, height: 1.3))),
                  const SizedBox(height: 4),
                  line(Text('${juzHizb(t, index, opens)} · ${t.pageN(page)}',
                      style: TextStyle(color: white.withValues(alpha: 0.85), fontSize: 12.5, height: 1.4))),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(maxWidth: 220), // a big window
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(color: white, borderRadius: BorderRadius.circular(99)),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Text(t.continueAction, style: TextStyle(color: c.primary, fontWeight: FontWeight.w700, fontSize: 14.5)),
                        const SizedBox(width: 6),
                        Icon(Icons.arrow_forward_rounded, color: c.primary, size: 17),
                      ]),
                    ),
                  ),
                ]),
              ),
              const SizedBox(width: 8),
              const Expanded(
                flex: 10,
                child: ExcludeSemantics(
                  child: Image(
                      image: AssetImage('assets/art/mushaf.webp'),
                      height: 136,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.medium),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// A small card: an icon and a name.
class _SmallTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  const _SmallTile({required this.icon, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) => SoftCard(
        onTap: onTap,
        radius: 18,
        padding: const EdgeInsetsDirectional.fromSTEB(10, 10, 10, 10),
        child: Row(children: [
          TileIcon(icon, size: 34),
          const SizedBox(width: 8),
          Expanded(
            child: Text(title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: context.colors.text, height: 1.25)),
          ),
        ]),
      );
}

/// A part's title with a thin line after it.
class _PartLabel extends StatelessWidget {
  final String text;
  final double top;
  const _PartLabel(this.text, {this.top = 22});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: EdgeInsets.fromLTRB(2, top, 2, 12),
      child: Row(children: [
        Text(text, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: c.text)),
        const SizedBox(width: 10),
        Expanded(child: Divider(color: c.line, thickness: 1, height: 1)),
      ]),
    );
  }
}

/// At the bottom: the account (its picture), helping Talqin, contacting us, the settings.
class _BottomBar extends StatelessWidget {
  const _BottomBar();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    // [text] under the icon ([label] for screen readers, when it says more)
    Widget item(String label, Widget icon, VoidCallback onTap, {String? text}) => Expanded(
          child: Semantics(
            button: true,
            label: label,
            excludeSemantics: true,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  SizedBox(height: 26, child: Center(child: icon)),
                  const SizedBox(height: 3),
                  Text(text ?? label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: c.text)),
                ]),
              ),
            ),
          ),
        );
    Widget glyph(IconData icon) => Icon(icon, size: 23, color: c.primary);
    return DecoratedBox(
      decoration: BoxDecoration(color: c.card, border: Border(top: BorderSide(color: c.line))),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          child: Row(children: [
            item(
              t.navAccount,
              Container(
                padding: const EdgeInsets.all(1.5),
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.line, width: 1.5)),
                child: const AccountAvatar(size: 20),
              ),
              () => context.push('/account'),
            ),
            item(t.navSupport, glyph(Icons.favorite_outline_rounded), () => context.push('/support')),
            item(t.contactTitle, glyph(Icons.mail_outline_rounded), () => openContact(context), text: t.navContact),
            item(t.settingsTitle, glyph(Icons.settings_outlined), () => context.push('/settings')),
          ]),
        ),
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
