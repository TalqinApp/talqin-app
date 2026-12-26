// The dashboard, where the app opens: where the reader stopped, the index, finding an ayah and the bookmarks, then the
// app's tools in three parts, one open at a time (tabs, each in its colour): today (the wird, the days in a row, the
// adhkar), memorizing and reviewing (the lesson, the review, the challenges, the ayahs that look alike, the saved
// mistakes), learning (the Quran's sciences and the hadiths); the notifications at the top (with how many are new); a bar
// at the bottom for the account, helping Talqin, contacting us and the settings. Its walk (tour.dart) the first time.

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';

import '../../data/library.dart';
import '../../data/stats.dart' show dayOf;
import '../../l10n/app_localizations.dart';
import '../../app.dart' show quranAddress;
import '../../services.dart';
import '../bookmarks_sheet.dart';
import '../mushaf/mushaf_page.dart' show juzHizb;
import '../checking_ui.dart' show MistakesCard;
import '../day_ayah.dart';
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
          // the index and finding an ayah (one page), the bookmarks: side by side
          FadeIn(delay: d(), child: pad(const TourSpot('home.quick', child: _Quick()))),
          const SizedBox(height: 18),
          // today, memorizing and reviewing, learning: one open at a time, each in its colour
          FadeIn(delay: d(), child: pad(const _Parts())),
        ]),
      ),
    );
  }
}

/// The dashboard's walk: where to recite, the tools, the three parts' tabs (today's: the wird), the bar, the notifications.
List<TourStep> _tour(BuildContext context) {
  final t = AppLocalizations.of(context);
  return [
    TourStep('home.continue', t.tourHomeQuran, t.tourHomeQuranText),
    TourStep('home.quick', t.tourHomeQuick, t.tourHomeQuickText),
    TourStep('home.wird', t.tourHomeWird, t.tourHomeWirdText),
    TourStep('home.memorize', t.tourHomeMemorize, t.tourHomeMemorizeText),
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

/// The index and finding an ayah (one page), the bookmarks: side by side.
class _Quick extends StatelessWidget {
  const _Quick();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.talqin;
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(child: _SmallTile(icon: Icons.manage_search_rounded, title: t.homeIndexSearch, onTap: () => context.push('/search'))),
        const SizedBox(width: 10),
        Expanded(
          child: _SmallTile(
            icon: Icons.bookmarks_rounded,
            title: t.bookmarks,
            onTap: () => showBookmarks(context,
                index: (s.mushafs.reading ?? s.library.index!),
                onOpen: (w, ayah) => context.go(quranAddress(word: w, mark: ayah))),
          ),
        ),
      ]),
    );
  }
}

/// A part's colours: amber for today, the app's green for memorizing and reviewing, blue for learning.
class _Hue {
  final Color accent, text, bg, line;
  const _Hue(this.accent, this.text, this.bg, this.line);

  static List<_Hue> of(BuildContext context) => Theme.of(context).brightness == Brightness.dark
      ? const [
          _Hue(Palette.amber400, Palette.amber300, Color(0xFF15120A), Color(0x73FBBF24)),
          _Hue(Palette.emerald500, Palette.emerald400, Color(0xFF0A1712), Color(0x8010B981)),
          _Hue(Color(0xFF38BDF8), Color(0xFF7DD3FC), Color(0xFF09131A), Color(0x7338BDF8)),
        ]
      : const [
          _Hue(Palette.amber500, Color(0xFFB45309), Palette.amber50, Palette.amber300),
          _Hue(Palette.emerald600, Palette.emerald700, Palette.emerald50, Palette.emerald300),
          _Hue(Color(0xFF0284C7), Color(0xFF0369A1), Palette.sky50, Color(0xFF7DD3FC)),
        ];
}

/// The dashboard's three parts, one open at a time: their tabs on a strip, the open one taller, a line of its colour
/// on top, open onto its panel. Memorizing's tab, not open, shows today's reviews left. The panel as tall as the tallest
/// part (no jump from one to another); swiped sideways, the next part. Another part shown: a short fade and slide, the
/// panel's colour blending, the tab rising, all on one clock started once the new part is on the screen (a fifth of a
/// second, then nothing moves: no frame drawn while it is still; at once when the phone asks for less motion), and the
/// page scrolled to the tabs. The part open is kept for the next time.
class _Parts extends StatefulWidget {
  const _Parts();

  @override
  State<_Parts> createState() => _PartsState();
}

class _PartsState extends State<_Parts> with SingleTickerProviderStateMixin {
  late int _open = context.talqin.settings.homeTab;
  late int _from = _open; // the part open before (its tab going down, its colour leaving)
  var _later = true; // the part shown is after the one before it (it comes from that side)
  static const _tall = 70.0, _low = 56.0; // the open tab, the others
  static const _time = Duration(milliseconds: 220);
  late final _move = AnimationController(vsync: this, duration: _time, value: 1);
  late final _ease = CurvedAnimation(parent: _move, curve: Curves.easeOutCubic);

  @override
  void dispose() {
    _ease.dispose();
    _move.dispose();
    super.dispose();
  }

  void _show(int i) {
    if (i == _open || i < 0 || i > 2) return;
    setState(() {
      _later = i > _open;
      _from = _open;
      _open = i;
    });
    context.talqin.settings.homeTab = i;
    if (MediaQuery.disableAnimationsOf(context)) {
      _move.value = 1;
      _bringUp(Duration.zero);
      return;
    }
    // the new part's first frame is slow to draw (a fifth of a second on a slow phone): it is shown still, and the move
    // starts three frames later (once it is on the screen), not to jump halfway
    _move.value = 0;
    final mine = ++_moves;
    () async {
      for (var k = 0; k < 3; k++) {
        SchedulerBinding.instance.scheduleFrame();
        await SchedulerBinding.instance.endOfFrame;
      }
      if (!mounted || mine != _moves) return;
      _move.forward(from: 0);
      _bringUp(const Duration(milliseconds: 350));
    }();
  }

  // the page scrolled to the tabs, their part under them (as far as it goes)
  void _bringUp(Duration time) {
    if (Scrollable.maybeOf(context) == null) return;
    Scrollable.ensureVisible(context, duration: time, curve: Curves.easeOutCubic);
  }

  var _moves = 0; // the last move asked for (another tab tapped meanwhile: only its own starts)

  // opened at once, nothing moving (the page's walk shows it, and scrolls to it itself)
  void _showNow(int i) {
    if (i == _open) return;
    _moves++;
    setState(() {
      _from = _open = i;
    });
    _move.value = 1;
    context.talqin.settings.homeTab = i;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    final hues = _Hue.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return ListenableBuilder(
      listenable: Listenable.merge([s.account, s.plans, s.library]),
      builder: (context, _) {
        final index = s.library.index;
        final review = index == null ? null : s.plans.reviewDay(index, dayOf(DateTime.now()));
        final reviews = review == null || review.empty || review.rest ? 0 : review.left;
        final tabs = [
          (Icons.wb_sunny_outlined, t.homeToday, null, 'home.wird'),
          (Icons.school_rounded, t.homeMemorize, reviews > 0 ? '$reviews' : null, 'home.memorize'),
          (Icons.lightbulb_outline_rounded, t.homeLearn, null, 'home.learn'),
        ];
        Widget tab(int i) {
          final (icon, label, badge, _) = tabs[i];
          final on = i == _open, h = hues[i];
          final face = Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            if (badge == null || on)
              Icon(icon, size: 21, color: on ? h.text : h.text.withValues(alpha: 0.75))
            else
              Badge(
                label: Text(badge),
                backgroundColor: h.accent,
                textColor: dark ? Palette.darkPage : Colors.white,
                child: Icon(icon, size: 21, color: h.text.withValues(alpha: 0.75)),
              ),
            const SizedBox(height: 5),
            // on one line, smaller where there is no room (large text)
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label,
                  maxLines: 1,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, height: 1.2, color: on ? h.text : c.soft)),
            ),
          ]);
          return Semantics(
              selected: on,
              button: true,
              // rising as it opens, the one before going down
              child: AnimatedBuilder(
                animation: _ease,
                builder: (context, child) {
                  final up = i == _open ? _ease.value : (i == _from ? 1 - _ease.value : 0.0);
                  return SizedBox(height: _low + (_tall - _low) * up, child: child);
                },
                child: CustomPaint(
                  painter: on ? _TabShape(fill: h.bg, line: h.line, top: h.accent, radius: 18) : null,
                  child: InkWell(
                    key: ValueKey('homePart$i'),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                    onTap: () => _show(i),
                    child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: face),
                  ),
                ),
              ),
          );
        }

        final panel = GestureDetector(
          // swiped: the part on the side the finger comes from
          onHorizontalDragEnd: (e) {
            final v = e.primaryVelocity ?? 0;
            if (v.abs() < 300) return;
            _show(_open + ((v > 0) == rtl ? 1 : -1));
          },
          // its colour from the part before to this one's
          child: AnimatedBuilder(
            animation: _ease,
            builder: (context, child) {
              final a = hues[_from], b = hues[_open], k = _ease.value;
              return DecoratedBox(
                decoration: BoxDecoration(
                    color: Color.lerp(a.bg, b.bg, k),
                    border: Border.all(color: Color.lerp(a.line, b.line, k)!),
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(22))),
                child: child,
              );
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
              // in from the side of the part it comes after (a little: within the panel's margin), from faint
              child: FadeTransition(
                opacity: Tween(begin: 0.4, end: 1.0).animate(_ease),
                child: SlideTransition(
                  position: Tween(begin: Offset(_later == rtl ? -0.03 : 0.03, 0), end: Offset.zero).animate(_ease),
                  // its cards outlined in its colour
                  child: IndexedStack(index: _open, children: [
                    for (final (i, part) in const [_Today(), _Memorize(), _Learn()].indexed)
                      CardOutline(color: hues[i].line, child: part),
                  ]),
                ),
              ),
            ),
          ),
        );
        // the tabs over the panel's top edge: the open one covers it, open onto its panel; in the page's walk, each part
        // lit whole (its tab and panel), opened first
        Widget lit(int i, Widget child) => TourSpot(tabs[i].$4, onShow: () => _showNow(i), child: child);
        return lit(0, lit(1, lit(2, Stack(children: [
          Padding(padding: const EdgeInsets.only(top: _tall - 1), child: panel),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: _tall,
            child: Stack(children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 1,
                height: _low - 1,
                child: CustomPaint(painter: _TabShape(fill: c.card, line: c.line, radius: 16)),
              ),
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [for (var i = 0; i < 3; i++) Expanded(child: tab(i))]),
            ]),
          ),
        ]))));
      },
    );
  }
}

/// A tab's shape: its top corners round, its sides and top drawn, open at the bottom; [top]: a line across its top.
class _TabShape extends CustomPainter {
  final Color fill, line;
  final Color? top;
  final double radius;
  const _TabShape({required this.fill, required this.line, this.top, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final r = Radius.circular(radius);
    final shape = RRect.fromRectAndCorners(Offset.zero & size, topLeft: r, topRight: r);
    canvas.drawRRect(shape, Paint()..color = fill);
    const k = 0.5; // the 1-pixel line inside the shape
    final w = size.width, h = size.height;
    final edge = Path()
      ..moveTo(k, h)
      ..lineTo(k, radius)
      ..arcToPoint(Offset(radius, k), radius: Radius.circular(radius - k))
      ..lineTo(w - radius, k)
      ..arcToPoint(Offset(w - k, radius), radius: Radius.circular(radius - k))
      ..lineTo(w - k, h);
    canvas.drawPath(edge, Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1);
    if (top != null) {
      canvas.save();
      canvas.clipRRect(shape);
      canvas.drawRect(Rect.fromLTWH(0, 0, w, 3), Paint()..color = top!);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_TabShape old) => old.fill != fill || old.line != line || old.top != top || old.radius != radius;
}

/// Today: the wird and the days in a row, the day's ayah, the adhkar.
class _Today extends StatelessWidget {
  const _Today();

  @override
  Widget build(BuildContext context) => const Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _Pair(WirdCard(), StatsSummary()),
        SizedBox(height: 10),
        DayAyah(),
        SizedBox(height: 10),
        _AdhkarCard(),
      ]);
}

/// Memorizing and reviewing: today's lesson and review, each a whole row; the challenges, the ayahs that look alike, the
/// saved mistakes.
class _Memorize extends StatelessWidget {
  const _Memorize();

  @override
  Widget build(BuildContext context) => const Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        PlanCard(wide: true),
        SizedBox(height: 10),
        ReviewCard(wide: true),
        SizedBox(height: 10),
        _Pair(ChallengesCard(), _MutashabihatCard()),
        SizedBox(height: 10),
        MistakesCard(),
      ]);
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
        // small, a soft red: seen, not alarming
        final dark = Theme.of(context).brightness == Brightness.dark;
        final ink = dark ? Palette.red300 : Palette.red700;
        return Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Material(
            color: dark ? Palette.red900.withValues(alpha: 0.22) : Palette.red50,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: dark ? Palette.red400.withValues(alpha: 0.28) : Palette.red200)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: const ValueKey('followOnly'),
              onTap: () => showMistakesSoon(context),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 8),
                child: Row(children: [
                  Icon(Icons.hearing_rounded, size: 17, color: ink),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text.rich(
                      TextSpan(children: [
                        TextSpan(text: '${t.followOnlyTitle} ', style: const TextStyle(fontWeight: FontWeight.w700)),
                        TextSpan(text: t.followOnlyBody),
                      ]),
                      style: TextStyle(fontSize: 12.5, height: 1.5, color: ink),
                    ),
                  ),
                ]),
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
    // as the cards beside it (its icon keeps the warm colour)
    return SoftCard(
      onTap: () => context.push('/adhkar'),
      padding: const EdgeInsets.all(12),
      child: DashRow(
          leading: TileIcon.drawn((size, color) => Misbaha(size: size, color: color), warm: true),
          title: t.adhkarTitle,
          subtitle: Text(t.adhkarHelp)),
    );
  }
}

/// What helps to understand the Quran, and the hadiths: their names, two by two.
class _Learn extends StatelessWidget {
  const _Learn();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final hue = _Hue.of(context)[2];
    final rows = [
      (Icons.info_outline_rounded, t.surahInfoTitle, '/surahs'),
      (Icons.import_contacts_rounded, t.tafsirTitle, '/tafsir'),
      (Icons.receipt_long_outlined, t.asbabTitle, '/asbab'),
      (Icons.lightbulb_outline_rounded, t.wordsTitle, '/words'),
      (Icons.graphic_eq_rounded, t.tajweedTitle, '/tajweed'),
      (Icons.library_books_outlined, t.mutunTitle, '/mutun'),
      (Icons.format_quote_rounded, t.hadithTitle, '/hadith'),
    ];
    Widget tile((IconData, String, String) r) => SoftCard(
          onTap: () => context.push(r.$3),
          radius: 16,
          padding: const EdgeInsets.all(10),
          child: Row(children: [
            TileIcon(r.$1, size: 34, color: hue.text, background: hue.line.withValues(alpha: 0.22)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(r.$2,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: c.text, height: 1.25)),
            ),
          ]),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (var i = 0; i < rows.length; i += 2) ...[
        if (i > 0) const SizedBox(height: 10),
        i + 1 < rows.length ? _Pair(tile(rows[i]), tile(rows[i + 1])) : tile(rows[i]),
      ],
    ]);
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
    // no shadow: a green glow showed around its corners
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

/// A small card: an icon and a name, on one line (smaller where there is no room).
class _SmallTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  const _SmallTile({required this.icon, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // its edge a touch green
    return SoftCard(
        onTap: onTap,
        radius: 16,
        borderColor: c.primary.withValues(alpha: 0.28),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 20, color: c.primary),
              const SizedBox(width: 6),
              Text(title, maxLines: 1, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.text)),
            ]),
          ),
        ),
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
