// The memorization plans: the reader's level and badges, each plan with how far it has come, today's lesson, the
// reviews due, and (a challenge) the days left; with none yet, the ready plans at once; a reminder for the lessons; a
// new plan; how the plans work (the top bar's "?"). For a signed-in reader (a guest is asked to sign in). On the
// dashboard, PlanCard shows what is to do today.
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/plans.dart';
import '../../data/stats.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../badges.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/sheet.dart';
import '../widgets/stats_charts.dart';
import '../../data/subscription.dart';
import '../plan_ui.dart';
import 'lesson_screen.dart';
import 'new_plan_screen.dart' show PlanHeader;
import 'ready_plans_screen.dart' show ReadyPlans, presetTitle;
import 'wird_screen.dart' show RemindCard;
import 'stats_screen.dart' show SignInFirst;

/// A plan's name: a ready plan's, or its surahs'.
String planTitle(BuildContext context, Plan p) {
  final t = AppLocalizations.of(context);
  final index = context.talqin.library.index!;
  if (const {'juz_amma', 'mulk_week', 'kahf_month', 'yasin_weeks', 'baqara'}.contains(p.preset)) {
    return presetTitle(t, p.preset);
  }
  // the reader's own: as it was chosen (a juz, surahs, juzs or pages from one to another), else its surahs and ayahs
  final boxes = p.mushaf == 'maarifah' ? context.talqin.mushafs.boxes : null;
  final scope = scopeOf(index, p.parts, chosen: p.chosen, pages: boxes?.pages);
  return switch (scope?.scope) {
    Scope.juz => t.juzN(scope!.a),
    Scope.juzs => t.planJuzRange(scope!.a, scope.b),
    Scope.pages => t.planPageRange(scope!.a, scope.b),
    Scope.surahs => t.planSurahRange(context.surahName(scope!.a), context.surahName(scope.b)),
    _ => p.parts.length == 1 && p.parts.first.from == 1 && p.parts.first.to == index.ayahCount(p.parts.first.sura)
        ? t.surahName(context.surahName(p.parts.first.sura))
        : [for (final x in p.parts) lessonTitle(context, Lesson(0, x.sura, x.from, x.to))].join('، '),
  };
}

class PlansScreen extends StatefulWidget {
  final bool toReminder; // opened for the lessons' reminder (from the settings): scrolled to it
  const PlansScreen({super.key, this.toReminder = false});

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  final _reminder = GlobalKey();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    if (widget.toReminder) WidgetsBinding.instance.addPostFrameCallback((_) => _toReminder());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// To the reminder (the list's last card): built only once near, so the list goes to its end first.
  Future<void> _toReminder() async {
    if (!mounted || !_scroll.hasClients) return;
    if (_reminder.currentContext == null) {
      await _scroll.animateTo(_scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 400), curve: Curves.easeInOutCubic);
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    final at = _reminder.currentContext;
    if (at != null && at.mounted) {
      await Scrollable.ensureVisible(at,
          alignment: 1, duration: const Duration(milliseconds: 350), curve: Curves.easeInOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.talqin;
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(t.plansTitle), actions: [
          IconButton(
              tooltip: t.howPlansTitle,
              onPressed: () => showHowPlansWork(context),
              icon: const Icon(Icons.help_outline_rounded)),
          const HomeButton(),
        ]),
        body: ListenableBuilder(
          listenable: Listenable.merge([s.account, s.plans, s.activity, s.library, s.subscription]),
          builder: (context, _) {
            if (!s.account.signedIn) {
              return SignInFirst(icon: Icons.school_rounded, title: t.plansTitle, text: t.plansSignIn);
            }
            if (isLocked(s, Feature.memorization)) {
              return LockedPage(icon: Icons.school_rounded, title: t.plansTitle, text: t.lockedMemorization);
            }
            final index = s.library.index;
            if (index == null) return const SizedBox.shrink();
            final today = dayOf(DateTime.now());
            // the plans scroll; a new plan stays at the bottom, however many there are
            return Column(children: [
              Expanded(
                // more plans below: the reader is shown so
                child: MoreBelow(
                  controller: _scroll,
                  builder: (scroll) => ListView(
                    controller: scroll,
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    children: [
                      const LevelCard(),
                      if (s.plans.plans.isNotEmpty) PlanHeader(icon: Icons.menu_book_rounded, title: t.plansYours),
                      for (final p in s.plans.plans) ...[
                        SectionLabel(planTitle(context, p)),
                        _PlanCard(plan: p, today: today),
                      ],
                      // none yet: the ready plans at once (a tap starts one), in the Mushaf the reader reads
                      if (s.plans.plans.isEmpty) ...[
                        PlanHeader(icon: Icons.auto_awesome_rounded, title: t.planReady, help: t.planReadyHelp),
                        ReadyPlans(mushaf: s.mushafs.chosen.name),
                      ] else ...[
                        const SizedBox(height: 18),
                        if (!kIsWeb) // a browser cannot remind
                          RemindCard(
                            key: _reminder,
                            listenable: s.settings,
                            at: () => s.settings.lessonRemindAt,
                            defaultAt: 18 * 60, // 6 in the evening
                            off: t.lessonRemind,
                            on: t.lessonRemindHelp,
                            set: (at) => s.settings.lessonRemindAt = at,
                          ),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 12 + MediaQuery.paddingOf(context).bottom),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => context.push('/plans/new'),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(t.planNew),
                  ),
                ),
              ),
            ]);
          },
        ),
      ),
    );
  }
}

/// The reader's level, points and badges, to their achievements.
class LevelCard extends StatelessWidget {
  const LevelCard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.talqin;
    // listened to here: this widget is const in its parent, so it is not built again with it
    return ListenableBuilder(listenable: Listenable.merge([s.plans, s.activity, s.library]), builder: (context, _) => _build(context));
  }

  Widget _build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    final index = s.library.index;
    final st = index == null ? null : s.activity.stats(index, s.library.riwayah);
    final ready = st == null || s.activity.statsReady; // the points count the ayahs recited: a dot meanwhile
    final points = s.plans.points(st);
    final level = levelOf(points);
    final from = pointsFor(level), to = pointsFor(level + 1);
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
              child: Text(t.levelN(level),
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: c.text)),
            ),
            const SizedBox(height: 2),
            Pending(
              ready: ready,
              dot: false,
              child: Text('${t.pointsN(points)} · ${t.badgesN(s.plans.badges.length)}',
                  style: TextStyle(fontSize: 12.5, color: c.soft)),
            ),
          ]),
        ),
        for (final b in badgeIds.where(s.plans.badges.containsKey).take(3))
          Padding(padding: const EdgeInsetsDirectional.only(start: 4), child: BadgeIcon(b, size: 30)),
        Icon(Icons.chevron_right_rounded, color: c.faint),
      ]),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final Plan plan;
  final String today;
  const _PlanCard({required this.plan, required this.today});

  Future<void> _delete(BuildContext context) async {
    final t = AppLocalizations.of(context);
    final s = context.talqin;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.planDeleteAsk),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t.deleteAction)),
        ],
      ),
    );
    if (yes == true) await s.plans.remove(plan.id);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final p = plan;
    final lesson = p.current;
    final due = p.due(today);
    final learnedToday = p.learnedOn(today);
    final daysLeft = p.deadline == null ? null : dateOf(p.deadline!).difference(dateOf(today)).inDays;
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          ProgressRing(
            share: p.ayahs == 0 ? 0 : p.learnedAyahs / p.ayahs,
            size: 46,
            stroke: 5,
            child: Text('${(100 * p.learnedAyahs / (p.ayahs == 0 ? 1 : p.ayahs)).floor()}%',
                textDirection: TextDirection.ltr, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: c.text)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.wirdOfAyahs('${p.learnedAyahs}', p.ayahs),
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.text)),
              Text(
                  [
                    t.planLessonsOf(p.done.length, p.lessons.length),
                    if (daysLeft != null && !p.finished) daysLeft < 0 ? t.planLate : t.planDaysLeft(daysLeft),
                  ].join(' · '),
                  style: TextStyle(fontSize: 12.5, color: daysLeft != null && daysLeft < 0 ? c.warnText : c.soft)),
            ]),
          ),
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert_rounded, color: c.faint),
            onSelected: (v) => v == 'edit' ? context.push('/plans/${p.id}/edit') : _delete(context),
            itemBuilder: (_) => [
              PopupMenuItem(value: 'edit', child: Text(t.planEdit)),
              PopupMenuItem(value: 'delete', child: Text(t.planDelete)),
            ],
          ),
        ]),
        const SizedBox(height: 12),
        if (lesson == null)
          Note(kind: NoteKind.success, child: Text(t.planFinished))
        else
          _LessonRow(
            icon: learnedToday ? Icons.check_circle_rounded : Icons.play_circle_rounded,
            title: '${t.planLesson(lesson.index + 1)} · ${lessonTitle(context, lesson)}',
            subtitle: learnedToday
                ? t.planTodayDone
                : (p.listened > 0 || p.repeated > 0 ? t.planContinue : t.planBegin),
            done: learnedToday,
            onTap: () => context.push('/plans/${p.id}/lesson'),
          ),
        for (final l in due.take(5)) ...[
          const SizedBox(height: 8),
          _LessonRow(
            icon: Icons.replay_rounded,
            title: '${t.reviewTitle} · ${lessonTitle(context, l)}',
            subtitle: t.reviewHint,
            onTap: () => context.push('/plans/${p.id}/review/${l.index}'),
          ),
        ],
      ]),
    );
  }
}

class _LessonRow extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final bool done;
  final VoidCallback onTap;
  const _LessonRow({required this.icon, required this.title, required this.subtitle, this.done = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: Material(
        color: done ? c.cardHigh : c.primarySoft,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Icon(icon, color: done ? c.soft : c.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.text)),
                  Text(subtitle, style: TextStyle(fontSize: 12.5, color: done ? c.soft : c.primaryText)),
                ]),
              ),
              Icon(Icons.chevron_right_rounded, color: c.faint),
            ]),
          ),
        ),
      ),
    );
  }
}

/// On the dashboard: today's lesson and reviews of the reader's plans (or a way to start one); nothing for a guest.
class PlanCard extends StatelessWidget {
  const PlanCard({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    return ListenableBuilder(
      listenable: Listenable.merge([s.account, s.plans, s.subscription]),
      builder: (context, _) {
        if (!s.account.signedIn) {
          // a guest: what a plan is, and the account page (plans need one)
          return DashTile(
              leading: const TileIcon(Icons.school_rounded),
              title: t.planStart,
              subtitle: Text(t.planStartHelp),
              onTap: () => context.push('/account'));
        }
        if (isLocked(s, Feature.memorization)) {
          return LockedCard(icon: Icons.school_rounded, title: t.plansTitle, help: t.planStartHelp);
        }
        final today = dayOf(DateTime.now());
        final plans = s.plans.plans;
        final due = plans.fold(0, (n, p) => n + p.due(today).length);
        final p = plans.where((p) => !p.finished && !p.learnedOn(today)).firstOrNull ?? plans.firstOrNull;
        final lesson = p?.current;
        final String title, subtitle;
        if (s.library.index == null || p == null) {
          title = t.planStart;
          subtitle = t.planStartHelp;
        } else if (lesson == null || p.learnedOn(today)) {
          title = planTitle(context, p);
          subtitle = [if (lesson == null) t.planFinished else t.planTodayDone, if (due > 0) t.reviewsDue(due)].join(' · ');
        } else {
          title = '${t.planLesson(lesson.index + 1)} · ${lessonTitle(context, lesson)}';
          subtitle = [planTitle(context, p), if (due > 0) t.reviewsDue(due)].join(' · ');
        }
        return DashTile(
          onTap: () => context.push(p == null ? '/plans/new' : '/plans'),
          leading: p == null
              ? const TileIcon(Icons.school_rounded)
              : ProgressRing(
                  share: p.ayahs == 0 ? 0 : p.learnedAyahs / p.ayahs,
                  size: 46,
                  stroke: 5,
                  child: Icon(due > 0 ? Icons.replay_rounded : Icons.school_rounded, size: 20, color: c.primary),
                ),
          title: title,
          subtitle: Text(subtitle, maxLines: 3, overflow: TextOverflow.ellipsis),
        );
      },
    );
  }
}

/// How the plans work, step by step: listen, repeat, recite from memory, review; points and badges.
Future<void> showHowPlansWork(BuildContext context) {
  final t = AppLocalizations.of(context);
  return showSheet<void>(
    context,
    builder: (context) {
      final c = context.colors;
      Widget step(IconData icon, String title, String text) => Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              TileIcon(icon),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text)),
                  const SizedBox(height: 2),
                  Text(text, style: TextStyle(fontSize: 13.5, color: c.soft, height: 1.6)),
                ]),
              ),
            ]),
          );
      return MoreBelow(
        inSheet: true,
        builder: (scroll) => SingleChildScrollView(
          controller: scroll,
          padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.paddingOf(context).bottom),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(t.howPlansTitle,
                textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: c.text)),
            const SizedBox(height: 18),
            step(Icons.headphones_rounded, t.stepListen, t.howListen),
            step(Icons.record_voice_over_rounded, t.stepRepeat, t.howRepeat),
            step(Icons.visibility_off_rounded, t.stepRecite, t.howRecite),
            step(Icons.replay_rounded, t.howReviewTitle, t.howReview),
            step(Icons.emoji_events_rounded, t.howPointsTitle, t.howPoints),
            const SizedBox(height: 4),
            FilledButton(onPressed: () => Navigator.pop(context), child: Text(t.howPlansOk)),
          ]),
        ),
      );
    },
  );
}
