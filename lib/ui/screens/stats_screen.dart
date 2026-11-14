// The reader's statistics: the streak of days, today, the last 7 days, the calendar of days recited, how much of the
// Quran they have recited, and everything since they started. For a signed-in reader only (a guest is asked to sign
// in). Worked out from the recitations kept on the phone (data/stats.dart).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/stats.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/stats_charts.dart';
import '../../data/subscription.dart';
import '../plan_ui.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.talqin;
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(t.statsTitle)),
        body: ListenableBuilder(
          listenable: Listenable.merge([s.account, s.activity, s.library, s.subscription]),
          builder: (context, _) {
            final index = s.library.index;
            if (!s.account.signedIn) {
              return SignInFirst(icon: Icons.insights_rounded, title: t.statsTitle, text: t.statsSignIn);
            }
            if (isLocked(s, Feature.statistics)) {
              return LockedPage(icon: Icons.insights_rounded, title: t.statsTitle, text: t.lockedMemorization);
            }
            if (index == null) return const SizedBox.shrink();
            final st = s.activity.stats(index, s.library.riwayah);
            if (!s.activity.statsReady) return const Center(child: LoadingDot(size: 12)); // a long history: a moment
            return ListView(
              padding: EdgeInsets.fromLTRB(16, 4, 16, 28 + MediaQuery.paddingOf(context).bottom),
              children: [
                StreakCard(stats: st),
                SectionLabel(t.statsToday),
                _Numbers([
                  (t.statsTime, duration(t, st.day(st.today).seconds)),
                  (t.statsPages, pagesText(st.day(st.today).pages)),
                  (t.statsAyahs, grouped(st.day(st.today).ayahs)),
                ]),
                SectionLabel(t.statsWeek),
                SoftCard(child: WeekBars(stats: st)),
                SectionLabel(t.statsCalendar),
                SoftCard(child: DayGrid(stats: st)),
                SectionLabel(t.statsQuran),
                SoftCard(child: Coverage(stats: st)),
                SectionLabel(t.statsTotal),
                _Numbers([(t.statsTime, duration(t, st.seconds)), (t.statsDays, grouped(st.activeDays))]),
                const SizedBox(height: 10),
                _Numbers([(t.statsPages, pagesText(st.pages)), (t.statsAyahs, grouped(st.ayahs))]),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Numbers side by side, each with its name.
class _Numbers extends StatelessWidget {
  final List<(String, String)> items;
  const _Numbers(this.items);

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(child: StatTile(label: items[i].$1, value: items[i].$2)),
          ],
        ]),
      );
}

/// A guest: [title] comes with an account ([text] says why).
class SignInFirst extends StatelessWidget {
  final IconData icon;
  final String title, text;
  const SignInFirst({super.key, required this.icon, required this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(color: c.primarySoft, shape: BoxShape.circle),
            child: Icon(icon, size: 44, color: c.primary),
          ),
          const SizedBox(height: 18),
          Text(title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 22, color: c.text)),
          const SizedBox(height: 8),
          Text(text, textAlign: TextAlign.center, style: TextStyle(fontSize: 14.5, color: c.soft, height: 1.7)),
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: () => context.push('/account'),
            icon: const Icon(Icons.person_rounded),
            label: Text(t.signIn),
          ),
        ]),
      ),
    );
  }
}

/// On the dashboard: the streak and today's reciting, to the statistics (or, for a guest, why to sign in).
class StatsSummary extends StatelessWidget {
  const StatsSummary({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    return ListenableBuilder(
      listenable: Listenable.merge([s.account, s.activity, s.subscription]),
      builder: (context, _) {
        final index = s.library.index;
        if (!s.account.signedIn) {
          // a guest: the streak to come, and the account page (recitations are counted with one)
          return StartCard(
              icon: Icons.local_fire_department_rounded,
              title: t.streakDays(0),
              subtitle: t.streakGuestHelp,
              bottom: 0,
              onTap: () => context.push('/account'));
        }
        if (isLocked(s, Feature.statistics)) {
          return LockedCard(icon: Icons.local_fire_department_rounded, title: t.statsTitle, bottom: 0);
        }
        final Stats? st = index != null ? s.activity.stats(index, s.library.riwayah) : null;
        final ready = st == null || s.activity.statsReady; // a long history being added up: a dot meanwhile
        final lit = (st?.streak ?? 0) > 0;
        return SoftCard(
          onTap: () => context.push(st == null ? '/account' : '/stats'),
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: st == null ? c.primarySoft : (lit ? c.warnBg : c.cardHigh),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(st == null ? Icons.insights_rounded : Icons.local_fire_department_rounded,
                  color: st == null ? c.primary : (lit ? c.warnIcon : c.faint), size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Pending(
                  ready: ready,
                  child: Text(st == null ? t.homeSignInTitle : t.streakDays(st.streak),
                      style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: c.text, height: 1.35)),
                ),
                const SizedBox(height: 3),
                Pending(
                  ready: ready,
                  dot: false,
                  child: Text(
                      st == null
                          ? t.homeSignInHelp
                          : '${t.statsToday}: ${duration(t, st.day(st.today).seconds)} · ${t.ayahCount(st.day(st.today).ayahs)}',
                      style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
                ),
              ]),
            ),
            Icon(Icons.chevron_right_rounded, color: c.faint),
          ]),
        );
      },
    );
  }
}
