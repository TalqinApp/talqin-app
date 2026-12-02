// The reader's achievements: their level and points (how far to the next level, and how points come), and every badge,
// the lessons' and reciting's then the challenges', earned (with its day) or still to earn (with what earns it). Its
// card (the level, the points, the latest badges) is on the account page.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/plans.dart';
import '../../data/stats.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../badges.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/stats_charts.dart';
import '../../data/subscription.dart';
import '../plan_ui.dart';
import 'stats_screen.dart' show SignInFirst;

/// Each badge the reader has, with the day it was earned (yyyy-mm-dd).
Map<String, String> earnedDays(Services s) => {
      for (final e in s.badges.entries) e.key: dayOf(DateTime.fromMillisecondsSinceEpoch(e.value)),
    };

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(t.achievementsTitle), actions: const [HomeButton()]),
        body: ListenableBuilder(
          listenable: Listenable.merge([s.account, s.plans, s.challenges, s.activity, s.library, s.subscription]),
          builder: (context, _) {
            if (!s.account.signedIn) {
              return SignInFirst(icon: Icons.emoji_events_rounded, title: t.achievementsTitle, text: t.plansSignIn);
            }
            if (isLocked(s, Feature.statistics)) {
              return LockedPage(icon: Icons.emoji_events_rounded, title: t.achievementsTitle, text: t.lockedMemorization);
            }
            final index = s.library.index;
            if (index == null) return const SizedBox.shrink();
            final st = s.activity.stats(index, s.library.riwayah);
            if (!s.activity.statsReady) return const Center(child: LoadingDot(size: 12)); // a long history: a moment
            final points = s.points(st);
            final level = levelOf(points);
            final from = pointsFor(level), to = pointsFor(level + 1);
            final earned = earnedDays(s);
            return MoreBelow.list(
              padding: EdgeInsets.fromLTRB(16, 4, 16, 28 + MediaQuery.paddingOf(context).bottom),
              children: [
                SoftCard(
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
                  child: Column(children: [
                    ProgressRing(
                      share: (points - from) / (to - from),
                      size: 130,
                      stroke: 11,
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Text('$level', style: TextStyle(fontSize: 44, fontWeight: FontWeight.w700, color: c.text, height: 1.1)),
                        Text(t.levelLabel, style: TextStyle(fontSize: 13, color: c.soft)),
                      ]),
                    ),
                    const SizedBox(height: 12),
                    Text(t.pointsN(points), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: c.text)),
                    Text(t.levelNext(t.pointsN(to - points)), style: TextStyle(fontSize: 13, color: c.soft)),
                    const SizedBox(height: 4),
                    Text(t.badgesN(earned.length), style: TextStyle(fontSize: 13, color: c.soft)),
                  ]),
                ),
                const SizedBox(height: 10),
                Note(kind: NoteKind.info, child: Text(t.pointsHow)),
                for (final (title, ids) in [
                  (t.badgesLessons, badgeIds),
                  (t.chTitle, [...challengeBadgeIds, for (final b in retiredBadgeIds) if (earned[b] != null) b]),
                ]) ...[
                  SectionLabel(title),
                  for (final b in ids) ...[
                    _Badge(id: b, earned: earned[b]),
                    const SizedBox(height: 8),
                  ],
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String id;
  final String? earned; // the day it was earned
  const _Badge({required this.id, required this.earned});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return SoftCard(
      padding: const EdgeInsets.all(12),
      child: Row(children: [
        BadgeIcon(id, earned: earned != null, size: 48),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(badgeName(t, id),
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: earned != null ? c.text : c.soft)),
            Text(badgeWhy(t, id), style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
            if (earned != null)
              Text(t.badgeEarned(longDay(context, earned!)), style: TextStyle(fontSize: 11.5, color: c.primaryText)),
          ]),
        ),
      ]),
    );
  }
}

/// On the account page: the reader's level, points and latest badges, to their achievements (locked for Free).
class LevelCard extends StatelessWidget {
  const LevelCard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.talqin;
    // listened to here: this widget is const in its parent, so it is not built again with it
    return ListenableBuilder(
        listenable: Listenable.merge([s.plans, s.challenges, s.activity, s.library, s.subscription]),
        builder: (context, _) => _build(context));
  }

  Widget _build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    if (isLocked(s, Feature.statistics)) {
      return LockedCard(icon: Icons.emoji_events_rounded, title: t.achievementsTitle, help: t.levelLocked, compact: true);
    }
    final index = s.library.index;
    final st = index == null ? null : s.activity.stats(index, s.library.riwayah);
    final ready = st == null || s.activity.statsReady; // the points count the ayahs recited: a dot meanwhile
    final points = s.points(st);
    final level = levelOf(points);
    final from = pointsFor(level), to = pointsFor(level + 1);
    final badges = s.badges;
    final latest = (badges.keys.toList()..sort((a, b) => badges[b]!.compareTo(badges[a]!))).take(3);
    return SoftCard(
      onTap: () => context.push('/achievements'),
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        ProgressRing(
          share: ready ? (points - from) / (to - from) : 0,
          size: 54,
          stroke: 6,
          child: ready
              ? Text('$level', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: c.text))
              : const LoadingDot(),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Pending(
              ready: ready,
              dot: false,
              child: Text(t.levelN(level), style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: c.text)),
            ),
            const SizedBox(height: 2),
            Pending(
              ready: ready,
              dot: false,
              child: Text('${t.pointsN(points)} · ${t.badgesN(badges.length)}',
                  style: TextStyle(fontSize: 12.5, color: c.soft)),
            ),
          ]),
        ),
        for (final b in latest)
          Padding(padding: const EdgeInsetsDirectional.only(start: 4), child: BadgeIcon(b, size: 30)),
        Icon(Icons.chevron_right_rounded, color: c.faint),
      ]),
    );
  }
}

/// A row to the reader's badges and level (their level, how many badges): on the plans' page and the challenges'.
/// [bare]: inside a card already.
class BadgesLink extends StatelessWidget {
  final bool bare;
  const BadgesLink({super.key, this.bare = false});

  @override
  Widget build(BuildContext context) {
    final s = context.talqin;
    return ListenableBuilder(
      listenable: Listenable.merge([s.plans, s.challenges, s.activity, s.library]),
      builder: (context, _) {
        final t = AppLocalizations.of(context);
        final c = context.colors;
        final index = s.library.index;
        final st = index == null ? null : s.activity.stats(index, s.library.riwayah);
        final badges = s.badges.length;
        final row = ListTile(
          dense: true,
          contentPadding: EdgeInsetsDirectional.only(start: bare ? 4 : 14, end: bare ? 0 : 8),
          leading: Icon(Icons.workspace_premium_rounded, color: badges > 0 ? Palette.amber500 : c.faint),
          title: Text(t.chBadgesThere, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.text)),
          subtitle: Text(
              s.activity.statsReady ? '${t.levelN(levelOf(s.points(st)))} · ${t.badgesN(badges)}' : t.badgesN(badges),
              style: TextStyle(fontSize: 12, color: c.soft)),
          trailing: Icon(Icons.chevron_right_rounded, color: c.faint),
          onTap: () => context.push('/achievements'),
        );
        return bare ? row : SoftCard(padding: const EdgeInsets.symmetric(vertical: 2), child: row);
      },
    );
  }
}
