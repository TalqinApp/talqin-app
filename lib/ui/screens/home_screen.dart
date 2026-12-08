// The dashboard, where the app opens: where the reader stopped (small), the index, finding an ayah and the bookmarks
// (a row swiped sideways), then the app's tools (today's wird, the days in a row, today's lesson, the challenges, the
// saved mistakes, the ayahs that look alike); a bar at the bottom for the account, the plans, the notifications (with
// how many are new) and the settings.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/library.dart';
import '../../l10n/app_localizations.dart';
import '../../app.dart' show quranAddress;
import '../../services.dart';
import '../bookmarks_sheet.dart';
import '../mushaf/mushaf_page.dart' show pageEndLabel;
import '../plan_ui.dart';
import '../widgets/contact_button.dart';
import '../launch_ended.dart';
import '../share_sheet.dart';
import '../theme.dart';
import '../challenge_ui.dart' show ChallengesCard;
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
    // over the dashboard: the question about sharing recitations (once), then the launch's gift (once), or its end
    // told to those who had it (once); a newer version covers every screen (app.dart)
    return ShareAsk(
      child: GiftOnce(
        child: LaunchEndedOnce(
          child: Backdrop(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              floatingActionButton: const _Floating(), // contact us and the launch's gift, floating
              bottomNavigationBar: const _BottomBar(),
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
      builder: (scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(0, 14, 0, 84), // room for contact us (the bar keeps clear of the phone's)
        children: [
          // the mark beside the headline (the account, plans, notifications and settings: the bar at the bottom)
          FadeIn(
            delay: d(),
            child: pad(Row(children: [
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
            ])),
          ),
          const SizedBox(height: 14),
          FadeIn(
            delay: d(),
            child: pad(ValueListenableBuilder<int?>(
              valueListenable: s.settings.lastWordChanged, // where the reader last was, as it changes
              builder: (context, last, _) =>
                  _ContinueCard(word: last != null && last < index.length ? last : index.startWord(1, 1)!, first: last == null),
            )),
          ),
          const SizedBox(height: 12),
          // the index, finding an ayah and the bookmarks: small, two at a time and the third peeking, swiped sideways
          FadeIn(delay: d(), child: const _Quick()),
          FadeIn(delay: d(), child: pad(_ToolsLabel(t.homeTools))),
          // the app's tools: today's wird and the days in a row, today's lesson and the challenges, the saved mistakes and
          // the ayahs that look alike
          FadeIn(delay: d(), child: pad(const _Pair(WirdCard(), StatsSummary()))),
          const SizedBox(height: 12),
          // تحدّيات الحفظ (from Basic: locked for the others)
          FadeIn(delay: d(), child: pad(const _Pair(PlanCard(), ChallengesCard()))),
          const SizedBox(height: 12),
          // the ayahs that look alike (mutashabihat_screen.dart): for everyone
          FadeIn(delay: d(), child: pad(const _Pair(MistakesCard(), _MutashabihatCard()))),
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
      _SmallTile(icon: Icons.manage_search_rounded, title: t.modeFindTitle, onTap: () => context.push('/find')),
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
    final index = (s.mushafs.reading ?? s.library.index!);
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
          // what and where on top, the surah and "continue" beside it, its first words under
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // its page, juz and hizb: never more than most of the line (cut short on a narrow one)
              LayoutBuilder(
                builder: (context, box) => Row(children: [
                  Icon(first ? Icons.auto_stories_rounded : Icons.bookmark_rounded,
                      color: white.withValues(alpha: 0.85), size: 15),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(first ? t.startFatiha : t.continueTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: white.withValues(alpha: 0.85), fontSize: 13, fontWeight: FontWeight.w700)),
                  ),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: box.maxWidth * 0.6),
                    child: Text(pageEndLabel(t, index, page, opens),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: white.withValues(alpha: 0.8), fontSize: 12.5)),
                  ),
                ]),
              ),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                  child: Text(t.surahName(context.surahName(sura)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: white, fontSize: 20, fontWeight: FontWeight.w700, height: 1.3)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(color: white, borderRadius: BorderRadius.circular(99)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(t.continueAction, style: TextStyle(color: c.primary, fontWeight: FontWeight.w700, fontSize: 14.5)),
                    const SizedBox(width: 5),
                    Icon(Icons.arrow_forward_rounded, color: c.primary, size: 17),
                  ]),
                ),
              ]),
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

/// A small divider with its title between: the app's tools.
class _ToolsLabel extends StatelessWidget {
  final String text;
  const _ToolsLabel(this.text);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 10, 2, 12), // the row's dots above it make room too
      child: Row(children: [
        Text(text, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: c.soft)),
        const SizedBox(width: 10),
        Expanded(child: Divider(color: c.line, thickness: 1, height: 1)),
      ]),
    );
  }
}

/// At the bottom: the account (its picture ringed in the plan's colour), the plans, the notifications, the settings.
class _BottomBar extends StatelessWidget {
  const _BottomBar();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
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
              // the reader's picture, ringed in their plan's colour (none for Free)
              ListenableBuilder(
                listenable: s.subscription,
                builder: (context, _) {
                  final look = planLook(s.subscription.plan);
                  return Container(
                    padding: const EdgeInsets.all(1.5),
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: look != null ? planTint(context, look.$1) : c.line, width: 1.5)),
                    child: const AccountAvatar(size: 20),
                  );
                },
              ),
              () => context.push('/account'),
            ),
            item(t.subPlans, glyph(Icons.workspace_premium_outlined), () => context.push('/plan')),
            // the notifications, with how many are new (inbox.dart)
            ListenableBuilder(
              listenable: s.inbox,
              builder: (context, _) {
                final n = s.inbox.unread;
                return item(
                  n > 0 ? t.notificationsNew(n) : t.notificationsTitle,
                  Badge.count(
                    count: n,
                    maxCount: 99,
                    isLabelVisible: n > 0,
                    child: glyph(n > 0 ? Icons.notifications_rounded : Icons.notifications_outlined),
                  ),
                  () => context.push('/notifications'),
                  text: t.notificationsTitle,
                );
              },
            ),
            item(t.settingsTitle, glyph(Icons.settings_outlined), () => context.push('/settings')),
          ]),
        ),
      ),
    );
  }
}

/// Floating at the bottom: contact us, and above it the launch's gift while it is there to ask for (gold, hopping as
/// the contact button does, a moment after it).
class _Floating extends StatelessWidget {
  const _Floating();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final sub = context.talqin.subscription;
    final (gold, _) = planLook('pro')!;
    return ListenableBuilder(
      listenable: sub,
      builder: (context, _) => Column(mainAxisSize: MainAxisSize.min, children: [
        if (giftOpen(sub)) ...[
          Hop(
            delay: 0.35,
            child: FloatingActionButton.small(
              heroTag: 'gift',
              tooltip: t.giftTitle,
              backgroundColor: gold,
              foregroundColor: Colors.white,
              shape: const CircleBorder(),
              elevation: 3,
              onPressed: () => context.push('/gift'),
              child: const Icon(Icons.redeem_rounded),
            ),
          ),
          const SizedBox(height: 10),
        ],
        const ContactButton(),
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
          const SizedBox(height: 22),
          FilledButton.icon(onPressed: s.library.open, icon: const Icon(Icons.refresh_rounded), label: Text(t.retry)),
        ]),
      ),
    );
  }
}
