// تحدّيات الحفظ (challenges.dart): what the reader memorizes (the range every game draws from: set once, changed any
// time), today's challenge with its streak, the games (each with its best stars; a microphone or a finger says how it
// is played), the ayahs that needed help (each practised again with a tap), and the reader's numbers (the badges are
// with their level: achievements_screen.dart). Locked for Free (and signed out): the plans.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/challenges.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../challenge_ui.dart';
import '../plan_ui.dart';
import 'achievements_screen.dart' show BadgesLink;
import '../theme.dart';
import '../widgets/common.dart';

class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.talqin;
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(t.chTitle), actions: const [HomeButton()]),
        body: ListenableBuilder(
          listenable: Listenable.merge([s.account, s.subscription, s.challenges, s.library]),
          builder: (context, _) {
            if (!challengesOpen(s)) {
              return LockedPage(icon: Icons.emoji_events_rounded, title: t.chTitle, text: t.chLocked);
            }
            if (s.library.index == null) return const Center(child: LoadingDot(size: 12));
            // not const: drawn again at each change of the challenges (a const one would keep what it showed)
            return _Hub();
          },
        ),
      ),
    );
  }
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
    final now = DateTime.now();
    final weak = ch.weakSpots;
    void play(Game g) => memo.isEmpty && g != Game.hidden ? showMemoRange(context) : showGameSetup(context, g);
    return MoreBelow.list(
      padding: EdgeInsets.fromLTRB(16, 4, 16, 28 + MediaQuery.paddingOf(context).bottom),
      children: [
        // what they memorize: every game draws from it
        SoftCard(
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
        ),
        if (memo.isEmpty) ...[
          const SizedBox(height: 8),
          Note(kind: NoteKind.info, icon: Icons.lightbulb_outline_rounded, child: Text(t.chRangeFirst)),
        ],
        const SizedBox(height: 14),
        _Daily(done: ch.dailyDone(now), streak: ch.streakNow(now), onPlay: () => play(Game.daily)),
        // the ayahs that needed help: folded, how many shown (a tap opens them)
        if (weak.isNotEmpty) ...[
          const SizedBox(height: 12),
          _WeakList(spots: weak),
        ],
        SectionLabel(t.chGames),
        // the first across (seven: one, then pairs), the next ayah beside finishing one
        _GameTile(game: Game.hidden, wide: true, onTap: () => play(Game.hidden)),
        const SizedBox(height: 12),
        for (final pair in const [
          [Game.flash, Game.pageStarts],
          [Game.nextAyah, Game.finishAyah],
          [Game.similar, Game.whereIs],
        ]) ...[
          IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(child: _GameTile(game: pair[0], onTap: () => play(pair[0]))),
              const SizedBox(width: 12),
              Expanded(child: _GameTile(game: pair[1], onTap: () => play(pair[1]))),
            ]),
          ),
          const SizedBox(height: 12),
        ],
        SectionLabel(t.chRecords),
        _Records(), // not const: its numbers change
      ],
    );
  }
}

/// Today's challenge: five questions from what they memorize, the streak of days.
class _Daily extends StatelessWidget {
  final bool done;
  final int streak;
  final VoidCallback onPlay;
  const _Daily({required this.done, required this.streak, required this.onPlay});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final look = gameLook(t, Game.daily);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: dark ? const [Color(0xFF065F46), Color(0xFF064E3B)] : const [Palette.emerald500, Palette.emerald800],
          ),
        ),
        child: InkWell(
          onTap: onPlay,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(16)),
                child: Icon(done ? Icons.check_rounded : look.icon, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(look.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
                  const SizedBox(height: 2),
                  Text(done ? t.chDailyDone : look.help,
                      style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.88), height: 1.4)),
                ]),
              ),
              const SizedBox(width: 8),
              Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.local_fire_department_rounded, color: streak > 0 ? Palette.amber400 : Colors.white54, size: 26),
                Text('$streak', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}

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
    final best = context.talqin.challenges.record(game);
    final icon = TileIcon(look.icon, size: 38, background: look.color.withValues(alpha: 0.14), color: gameTint(context, game));
    final words = [
      Text(look.name, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: c.text, height: 1.3)),
      const SizedBox(height: 2),
      Text(look.help, style: TextStyle(fontSize: 12, color: c.soft, height: 1.45)),
      const SizedBox(height: 6),
      Row(children: [
        for (var i = 0; i < 3; i++)
          Icon(i < best.stars ? Icons.star_rounded : Icons.star_outline_rounded,
              size: 16, color: i < best.stars ? Palette.amber500 : c.faint),
        if (best.plays > 0) ...[
          const SizedBox(width: 6),
          // a narrow phone: the score cut rather than over the tile's edge
          Flexible(
            child: Text(t.chBest(best.best),
                maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, color: c.soft)),
          ),
        ],
      ]),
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
              title: Text('${t.surahName(context.surahName(w.sura))} · ${t.ayahN(w.ayah)}',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.text)),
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
                  onPressed: () => context.push(GameSetup(Game.hidden, Level.medium, 1,
                      [Span.ayahs(w.sura, w.ayah, w.sura, w.ayah)]).address),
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
          stat(Icons.local_fire_department_rounded, '${ch.bestStreak}', t.chBestStreak),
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
