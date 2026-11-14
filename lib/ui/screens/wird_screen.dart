// The daily wird: today's progress toward the goal, the last 7 days, the goal (minutes, pages or ayahs a day) and the
// reminder. For a signed-in reader (a guest is asked to sign in). On the dashboard, WirdCard shows today's progress.
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app.dart' show quranAddress;
import '../../data/stats.dart';
import '../../data/wird.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/stats_charts.dart';
import '../../data/subscription.dart';
import '../plan_ui.dart';
import 'stats_screen.dart' show SignInFirst;

/// A time of day (minutes since midnight) as the phone shows it, in Latin digits as the rest of the app: 8:00 PM.
String timeText(BuildContext context, int minute) {
  final s = MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay(hour: minute ~/ 60, minute: minute % 60));
  return s.replaceAllMapped(RegExp('[٠-٩]'), (m) => '${m[0]!.codeUnitAt(0) - 0x0660}');
}

class WirdScreen extends StatelessWidget {
  const WirdScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.talqin;
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(t.wirdTitle)),
        body: ListenableBuilder(
          listenable: Listenable.merge([s.account, s.wird, s.activity, s.library, s.subscription]),
          builder: (context, _) {
            if (!s.account.signedIn) {
              return SignInFirst(icon: Icons.flag_rounded, title: t.wirdTitle, text: t.homeSignInHelp);
            }
            if (isLocked(s, Feature.streaks)) {
              return LockedPage(icon: Icons.flag_rounded, title: t.wirdTitle, text: t.lockedMemorization);
            }
            final st = s.wird.stats;
            if (st == null) return const SizedBox.shrink();
            final ready = s.activity.statsReady; // a long history being added up: a dot for today's part meanwhile
            final g = s.wird.goal;
            return ListView(
              padding: EdgeInsets.fromLTRB(16, 4, 16, 28 + MediaQuery.paddingOf(context).bottom),
              children: [
                if (g != null && !ready)
                  const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40), child: Center(child: LoadingDot(size: 12))),
                if (g != null && ready) ...[
                  _Today(goal: g, stats: st),
                  SectionLabel(t.statsWeek),
                  SoftCard(
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      for (var i = 6; i >= 0; i--)
                        if (addDays(st.today, -i) case final d)
                          DayDot(label: weekdayLetter(context, d), counts: g.met(st.day(d)), today: i == 0),
                    ]),
                  ),
                ],
                SectionLabel(g == null ? t.wirdPick : t.wirdGoal),
                const _Goal(),
                if (g != null) ...[
                  if (!kIsWeb) ...[SectionLabel(t.wirdRemind), const _Reminder()], // a browser cannot remind
                  const SizedBox(height: 12),
                  Center(
                    child: TextButton.icon(
                      style: TextButton.styleFrom(foregroundColor: context.colors.danger),
                      onPressed: () => s.wird.goal = null,
                      icon: const Icon(Icons.flag_outlined, size: 19),
                      label: Text(t.wirdStop),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Today's progress: a ring, how much of the goal, and a way back to reciting.
class _Today extends StatelessWidget {
  final WirdGoal goal;
  final Stats stats;
  const _Today({required this.goal, required this.stats});

  @override
  Widget build(BuildContext context) {
    final s = context.talqin;
    // listened to here: this widget is const in its parent, so it is not built again with it
    return ListenableBuilder(listenable: Listenable.merge([s.settings, s.activity, s.library]), builder: (context, _) => _build(context));
  }

  Widget _build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    final day = stats.day(stats.today);
    final done = goal.met(day);
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
      child: Column(children: [
        ProgressRing(
          share: goal.share(day),
          size: 150,
          stroke: 12,
          child: done
              ? Icon(Icons.check_rounded, size: 64, color: c.primary)
              : Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(doneNumber(goal, day),
                      style: TextStyle(fontSize: 40, fontWeight: FontWeight.w700, color: c.text, height: 1.1)),
                  Text('/ ${goal.amount}', textDirection: TextDirection.ltr, style: TextStyle(fontSize: 14, color: c.soft)),
                ]),
        ),
        const SizedBox(height: 14),
        Text(done ? t.wirdDoneToday : progressText(t, goal, day),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: done ? c.primaryText : c.text)),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => context.go(quranAddress(word: s.settings.lastWord ?? s.library.index?.startWord(1, 1))),
          icon: const Icon(Icons.menu_book_rounded),
          label: Text(t.wirdContinue),
        ),
      ]),
    );
  }
}

/// The goal: minutes, pages or ayahs, and how many each day.
class _Goal extends StatefulWidget {
  const _Goal();

  @override
  State<_Goal> createState() => _GoalState();
}

class _GoalState extends State<_Goal> {
  late WirdKind _kind = context.talqin.wird.goal?.kind ?? WirdKind.minutes;

  @override
  Widget build(BuildContext context) {
    final s = context.talqin;
    // listened to here: this widget is const in its parent, so it is not built again with it
    return ListenableBuilder(listenable: Listenable.merge([s.wird, s.library]), builder: (context, _) => _build(context));
  }

  Widget _build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    final goal = s.wird.goal;
    final pages = s.library.index?.pageCount ?? 604;
    return SoftCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SegmentedButton<WirdKind>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: WirdKind.minutes, label: Text(t.statsTime)),
            ButtonSegment(value: WirdKind.pages, label: Text(t.statsPages)),
            ButtonSegment(value: WirdKind.ayahs, label: Text(t.statsAyahs)),
          ],
          selected: {_kind},
          onSelectionChanged: (v) => setState(() => _kind = v.first),
        ),
        const SizedBox(height: 14),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final n in WirdGoal.choices[_kind]!)
            ChoiceChip(
              label: Text(goalText(t, WirdGoal(_kind, n))),
              selected: goal == WirdGoal(_kind, n),
              showCheckmark: false,
              // chosen: the green of a choice, as the kinds above
              selectedColor: c.primarySoft,
              side: BorderSide(color: goal == WirdGoal(_kind, n) ? c.primary : c.line),
              labelStyle: TextStyle(
                  fontWeight: FontWeight.w700, color: goal == WirdGoal(_kind, n) ? c.primaryText : c.soft),
              onSelected: (_) => s.wird.goal = WirdGoal(_kind, n),
            ),
        ]),
        if (goal != null && goal.kind == WirdKind.pages && _kind == WirdKind.pages) ...[
          const SizedBox(height: 12),
          Row(children: [
            Icon(Icons.auto_stories_outlined, size: 17, color: c.primary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(t.wirdKhatma((pages / goal.amount).ceil()), style: TextStyle(fontSize: 13, color: c.soft)),
            ),
          ]),
        ],
      ]),
    );
  }
}

/// The reminder: on or off, and when.
class _Reminder extends StatefulWidget {
  const _Reminder();

  @override
  State<_Reminder> createState() => _ReminderState();
}

class _ReminderState extends State<_Reminder> {
  late Future<bool> _allowed = context.talqin.reminders.allowed();

  Future<void> _turn(bool on) async {
    final s = context.talqin;
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (!on) {
      s.wird.remindAt = null;
      return;
    }
    final ok = await s.reminders.allow();
    if (!mounted) return;
    setState(() => _allowed = Future.value(ok));
    if (!ok) {
      messenger.showSnackBar(SnackBar(content: Text(t.wirdRemindDenied)));
      return;
    }
    s.wird.remindAt = s.wird.remindAt ?? Wird.defaultRemindAt;
  }

  Future<void> _pickTime() async {
    final s = context.talqin;
    final at = s.wird.remindAt ?? Wird.defaultRemindAt;
    final picked = await showTimePicker(context: context, initialTime: TimeOfDay(hour: at ~/ 60, minute: at % 60));
    if (picked != null) s.wird.remindAt = picked.hour * 60 + picked.minute;
  }

  @override
  Widget build(BuildContext context) {
    final s = context.talqin;
    // listened to here: this widget is const in its parent, so it is not built again with it
    return ListenableBuilder(listenable: Listenable.merge([s.wird]), builder: (context, _) => _build(context));
  }

  Widget _build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final at = context.talqin.wird.remindAt;
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(11)),
            child: Icon(Icons.notifications_active_outlined, size: 19, color: c.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(at == null ? t.wirdRemind : t.wirdRemindHelp(timeText(context, at)),
                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: c.text, height: 1.4)),
          ),
          Switch(value: at != null, onChanged: _turn),
        ]),
        if (at != null) ...[
          Divider(height: 22, color: c.line),
          Row(children: [
            const SizedBox(width: 4),
            Expanded(child: Text(t.wirdRemindTime, style: TextStyle(fontSize: 14, color: c.text))),
            OutlinedButton.icon(
              onPressed: _pickTime,
              icon: const Icon(Icons.schedule_rounded, size: 18),
              label: Text(timeText(context, at)),
            ),
          ]),
          const SizedBox(height: 10),
          FutureBuilder<bool>(
            future: _allowed,
            builder: (context, allowed) => allowed.data == false
                ? Note(kind: NoteKind.danger, child: Text(t.wirdRemindDenied))
                : Note(kind: NoteKind.info, child: Text(t.wirdBattery, style: const TextStyle(fontSize: 13))),
          ),
        ],
      ]),
    );
  }
}

/// On the dashboard: today's wird (or a way to choose one), for a signed-in reader; nothing for a guest.
class WirdCard extends StatelessWidget {
  const WirdCard({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    return ListenableBuilder(
      listenable: Listenable.merge([s.account, s.wird, s.activity, s.subscription]),
      builder: (context, _) {
        final g = s.wird.goal, st = s.wird.stats;
        if (!s.account.signedIn) {
          // a guest: what a wird is, and the account page (a wird needs one)
          return StartCard(
              icon: Icons.flag_rounded, title: t.wirdPick, subtitle: t.wirdPickHelp, onTap: () => context.push('/account'));
        }
        if (isLocked(s, Feature.streaks)) return LockedCard(icon: Icons.flag_rounded, title: t.wirdTitle);
        if (st == null) return const SizedBox.shrink();
        final ready = s.activity.statsReady; // a long history being added up: a dot meanwhile
        final day = st.day(st.today);
        final done = ready && g != null && g.met(day);
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: SoftCard(
            onTap: () => context.push('/wird'),
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              g == null
                  ? Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(15)),
                      child: Icon(Icons.flag_rounded, color: c.primary, size: 24),
                    )
                  : ProgressRing(
                      share: ready ? g.share(day) : 0,
                      size: 46,
                      stroke: 5,
                      child: !ready
                          ? const LoadingDot()
                          : done
                              ? Icon(Icons.check_rounded, size: 22, color: c.primary)
                              : Text(doneNumber(g, day),
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.text)),
                    ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(g == null ? t.wirdPick : t.wirdTitle,
                      style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: c.text, height: 1.35)),
                  const SizedBox(height: 3),
                  Pending(
                    ready: ready || g == null,
                    dot: false,
                    child: Text(
                        g == null
                            ? t.wirdPickHelp
                            : done
                                ? t.wirdDoneToday
                                : progressText(t, g, day),
                        style: TextStyle(fontSize: 12.5, color: done ? c.primaryText : c.soft, height: 1.5)),
                  ),
                ]),
              ),
              Icon(Icons.chevron_right_rounded, color: c.faint),
            ]),
          ),
        );
      },
    );
  }
}
