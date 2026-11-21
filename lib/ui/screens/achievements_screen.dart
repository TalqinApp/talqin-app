// The reader's achievements: their level and points (how far to the next level, and how points come), and every badge,
// earned (with its day) or still to earn (with what earns it).
import 'package:flutter/material.dart';

import '../../data/plans.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../badges.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/stats_charts.dart';
import '../../data/subscription.dart';
import '../plan_ui.dart';
import 'stats_screen.dart' show SignInFirst;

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
          listenable: Listenable.merge([s.account, s.plans, s.activity, s.library, s.subscription]),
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
            final points = s.plans.points(st);
            final level = levelOf(points);
            final from = pointsFor(level), to = pointsFor(level + 1);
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
                  ]),
                ),
                const SizedBox(height: 10),
                Note(kind: NoteKind.info, child: Text(t.pointsHow)),
                SectionLabel(t.badgesTitle),
                for (final b in badgeIds) ...[
                  _Badge(id: b, earned: s.plans.badges[b]),
                  const SizedBox(height: 8),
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
