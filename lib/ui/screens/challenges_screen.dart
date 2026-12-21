// تحدّيات الحفظ (challenges.dart): what the reader memorizes (the range every game draws from: set once, changed any
// time), today's challenge with its streak, the games (each with its best stars; a microphone or a finger says how it
// is played), the ayahs that needed help (each practised again with a tap), and the reader's numbers (the badges are
// with their level: achievements_screen.dart). They need an account.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/challenges.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../challenge_ui.dart';
import 'achievements_screen.dart' show BadgesLink;
import '../theme.dart';
import '../tour.dart';
import '../widgets/common.dart';
import '../widgets/how_sheet.dart';
import '../widgets/today_card.dart';

class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.talqin;
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(t.chTitle), actions: [
          IconButton(
              tooltip: t.howChTitle,
              onPressed: () => showHowChallengesWork(context),
              icon: const Icon(Icons.help_outline_rounded)),
          const HomeButton(),
        ]),
        body: ListenableBuilder(
          listenable: Listenable.merge([s.account, s.challenges, s.library]),
          builder: (context, _) {
            if (s.mushafs.reading == null) return const Center(child: LoadingDot(size: 12));
            // not const: drawn again at each change of the challenges (a const one would keep what it showed)
            return PageTour(id: 'challenges', steps: _tour, child: _Hub());
          },
        ),
      ),
    );
  }
}

/// How the challenges work, step by step: what they memorize, a challenge, the answer, a help, the ayahs to review.
Future<void> showHowChallengesWork(BuildContext context) {
  final t = AppLocalizations.of(context);
  return showHowSheet(context, t.howChTitle, [
    (Icons.menu_book_rounded, t.chStepRange, t.howChRange),
    (Icons.checklist_rounded, t.chStepGames, t.howChPick),
    (Icons.mic_rounded, t.howChAnswerTitle, t.howChAnswer),
    (Icons.lightbulb_outline_rounded, t.howChHelpTitle, t.howChHelp),
    (Icons.healing_rounded, t.chWeakTitle, t.howChWeak),
    (Icons.emoji_events_rounded, t.howPointsTitle, t.howChPoints),
  ]);
}

/// The challenges page's walk: the suggestion, what they memorize, a challenge, the places stumbled on.
List<TourStep> _tour(BuildContext context) {
  final t = AppLocalizations.of(context);
  return [
    TourStep('ch.suggest', t.chSuggested, t.tourChSuggestText),
    TourStep('ch.range', t.chStepRange, t.tourChRangeText),
    TourStep('ch.games', t.chStepGames, t.tourChGamesText),
    TourStep('ch.weak', t.chWeakTitle, t.tourChWeakText),
    TourStep('ch.records', t.chRecords, t.tourChRecordsText),
  ];
}

class _Hub extends StatelessWidget {
  // ignore: prefer_const_constructors_in_immutables
  _Hub();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    final ch = s.challenges;
    final memo = ch.range;
    final weak = ch.weakSpots;
    void play(Game g) => memo.isEmpty && g != Game.hidden ? showMemoRange(context) : showGameSetup(context, g);
    return MoreBelow.list(
      scrollCacheExtent: keepBuilt, // each part there for the walk
      padding: EdgeInsets.fromLTRB(16, 4, 16, 28 + MediaQuery.paddingOf(context).bottom),
      children: [
        // on top, one to try now: the places they stumbled on, else what they memorize (none chosen yet), else
        // their memorization tested
        const SizedBox(height: 8),
        TourSpot('ch.suggest', child: weak.isNotEmpty
          ? TodayCard(
            icon: Icons.healing_rounded,
            title: t.chSuggested,
            what: t.chSuggestWeak(weak.length),
            status: _spotName(context, weak.first),
            action: t.chPractise,
            actionIcon: Icons.mic_rounded,
            actionKey: const ValueKey('chSuggest'),
            onAction: () => _practise(context, weak.first),
          )
        : memo.isEmpty
          ? TodayCard(
            icon: Icons.menu_book_rounded,
            title: t.chSuggested,
            what: t.chRangeFirst,
            action: t.chStepRange,
            actionIcon: Icons.add_rounded,
            actionKey: const ValueKey('chSuggest'),
            onAction: () => showMemoRange(context),
          )
          : TodayCard(
            icon: gameLook(t, Game.hidden).icon,
            title: t.chSuggested,
            what: gameLook(t, Game.hidden).name,
            status: gameLook(t, Game.hidden).help,
            action: t.chStart,
            actionKey: const ValueKey('chSuggest'),
            onAction: () => play(Game.hidden),
          )),
        // the ayahs that needed help: folded, how many shown (a tap opens them)
        if (weak.isNotEmpty) ...[
          const SizedBox(height: 8),
          TourSpot('ch.weak', child: _WeakList(spots: weak)),
        ],
        // in two numbered steps: 1, what they memorize (every game draws from it); 2, a game
        StepHeader(1, t.chStepRange),
        TourSpot('ch.range', child: SoftCard(
          onTap: () => showMemoRange(context),
          padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
          child: Row(children: [
            const TileIcon(Icons.menu_book_rounded, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t.chRangeTitle, style: TextStyle(fontSize: 13, color: c.soft)),
                const SizedBox(height: 2),
                Text(rangeText(context, memo),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: memo.isEmpty ? c.primaryText : c.text)),
              ]),
            ),
            Icon(memo.isEmpty ? Icons.add_circle_rounded : Icons.edit_rounded, color: c.primary),
          ]),
        )),
        StepHeader(2, t.chStepGames),
        // the first across (seven: one, then pairs), the next ayah beside finishing one
        // all seven lit together in the page's walk
        TourSpot('ch.games', child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _GameTile(game: Game.hidden, wide: true, onTap: () => play(Game.hidden)),
          for (final pair in const [
            [Game.flash, Game.pageStarts],
            [Game.nextAyah, Game.finishAyah],
            [Game.similar, Game.whereIs],
          ]) ...[
            const SizedBox(height: 12),
            IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Expanded(child: _GameTile(game: pair[0], onTap: () => play(pair[0]))),
                const SizedBox(width: 12),
                Expanded(child: _GameTile(game: pair[1], onTap: () => play(pair[1]))),
              ]),
            ),
          ],
        ])),
        const SizedBox(height: 12),
        TourSpot('ch.records', child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SectionLabel(t.chRecords),
          _Records(), // not const: its numbers change
        ])),
      ],
    );
  }
}

/// A place stumbled on, named: its surah and ayah (as the Mushaf read numbers it).
String _spotName(BuildContext context, WeakSpot w) {
  final t = AppLocalizations.of(context);
  final s = context.talqin;
  return '${t.surahName(context.surahName(w.sura))} · ${t.ayahN(Span.ayahs(w.sura, w.ayah, w.sura, w.ayah).shownIn(s.mushafs.reading ?? s.library.index!).b)}';
}

/// A place stumbled on, recited again from memory (its words hidden but each ayah's first).
void _practise(BuildContext context, WeakSpot w) =>
    context.push(GameSetup(Game.hidden, Level.medium, 1, [Span.ayahs(w.sura, w.ayah, w.sura, w.ayah)]).address);

/// A challenge: its icon, name, what it is, its best stars.
class _GameTile extends StatelessWidget {
  final Game game;
  final VoidCallback onTap;
  final bool wide; // across the page: its icon beside the words
  const _GameTile({required this.game, required this.onTap, this.wide = false});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final look = gameLook(t, game);
    final icon = TileIcon(look.icon, size: 38, background: look.color.withValues(alpha: 0.14), color: gameTint(context, game));
    // its name and what it is only: no stars nor best score here (the Quran practised, not a game; a round's result
    // tells them)
    final words = [
      Text(look.name, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: c.text, height: 1.3)),
      const SizedBox(height: 2),
      Text(look.help, style: TextStyle(fontSize: 12, color: c.soft, height: 1.45)),
    ];
    return SoftCard(
      onTap: onTap,
      radius: 18,
      padding: const EdgeInsets.all(12),
      child: wide
          ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              icon,
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: words)),
            ])
          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [icon, const SizedBox(height: 8), ...words]),
    );
  }
}

/// The ayahs that needed help, folded (its title and how many); opened, the latest first: each practised again with a
/// tap (its words hidden but the first of each ayah), or put aside. Opened and closed at once (no sliding).
class _WeakList extends StatefulWidget {
  final List<WeakSpot> spots;
  const _WeakList({required this.spots});

  @override
  State<_WeakList> createState() => _WeakListState();
}

class _WeakListState extends State<_WeakList> {
  bool _open = false, _all = false;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    final shown = _all ? widget.spots : widget.spots.take(4).toList();
    return SoftCard(
      padding: EdgeInsets.zero,
      child: Column(children: [
        Semantics(
          button: true,
          expanded: _open,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 10, 12),
              child: Row(children: [
                const Icon(Icons.healing_rounded, color: Palette.amber500),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(t.chWeakTitle, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                  decoration: BoxDecoration(
                      color: Palette.amber500.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(99)),
                  child: Text('${widget.spots.length}',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.text)),
                ),
                const SizedBox(width: 4),
                Icon(_open ? Icons.expand_less_rounded : Icons.expand_more_rounded, color: c.soft),
              ]),
            ),
          ),
        ),
        if (_open) ...[
          Divider(height: 1, color: c.line),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
            child: Text(t.chWeakHelp, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
          ),
          for (final w in shown)
            ListTile(
              dense: true,
              // kept as the text counts the ayahs: as the Mushaf read numbers it
              title: Text(_spotName(context, w), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.text)),
              subtitle: Text(t.chWeakTimes(w.misses), style: TextStyle(fontSize: 12, color: c.soft)),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(
                  tooltip: t.chWeakAside,
                  onPressed: () => s.challenges.dismiss(w),
                  icon: Icon(Icons.check_rounded, color: c.soft),
                ),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact, padding: const EdgeInsets.symmetric(horizontal: 12)),
                  onPressed: () => _practise(context, w),
                  child: Text(t.chPractise),
                ),
              ]),
            ),
          if (widget.spots.length > 4)
            TextButton(
              onPressed: () => setState(() => _all = !_all),
              child: Text(_all ? t.chShowLess : t.chShowAll(widget.spots.length)),
            ),
          const SizedBox(height: 4),
        ],
      ]),
    );
  }
}

/// The best streak, the answers right, the games played; the badges are with the reader's level (a tap there).
class _Records extends StatelessWidget {
  // ignore: prefer_const_constructors_in_immutables
  _Records();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final ch = context.talqin.challenges;
    final plays = Game.values.fold(0, (n, g) => n + ch.record(g).plays);
    Widget stat(IconData icon, String value, String label) => Expanded(
          child: Column(children: [
            Icon(icon, color: c.primary, size: 22),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.text)),
            Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 11.5, color: c.soft)),
          ]),
        );
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 6),
      child: Column(children: [
        Row(children: [
          stat(Icons.check_circle_rounded, '${ch.rightAnswers}', t.chRightAnswers),
          stat(Icons.task_alt_rounded, '$plays', t.chPlayed),
        ]),
        Divider(height: 22, color: c.line),
        // the badges: with the lessons', on the achievements page
        const BadgesLink(bare: true),
      ]),
    );
  }
}
