// The memorization plans: each plan with how far it has come, today's lesson, the reviews due, and (a challenge) the
// days left; with none yet, the ready plans at once; a reminder for the lessons; a new plan; how the plans work (the
// top bar's "?"). For a signed-in reader (a guest is asked to sign in). On the dashboard, PlanCard shows what is to do
// today. The level and badges: the account page (achievements_screen.dart).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../platform/desk.dart';
import '../../data/methods.dart' show stepsOf;
import '../../data/mushafs.dart' show MushafKind;
import '../../data/plans.dart';
import '../../data/stats.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../theme.dart';
import '../tour.dart';
import '../way_ui.dart' show lessonWhere;
import '../widgets/common.dart';
import '../widgets/lesson_text.dart' show lessonWords;
import '../widgets/sheet.dart';
import '../widgets/how_sheet.dart';
import '../widgets/stats_charts.dart';
import '../widgets/today_card.dart';
import '../plan_ui.dart';
import 'achievements_screen.dart' show BadgesLink;
import 'lesson_screen.dart';
import 'new_plan_screen.dart' show MemorizeDays, PlanHeader, memorizeDaysText;
import 'ready_plans_screen.dart' show ReadyPlans, presetTitle;
import 'wird_screen.dart' show RemindCard;

/// A plan's name: a ready plan's, or its surahs'.
String planTitle(BuildContext context, Plan p) {
  final t = AppLocalizations.of(context);
  if (const {'juz_amma', 'mulk_week', 'kahf_month', 'yasin_weeks', 'baqara'}.contains(p.preset)) {
    return presetTitle(t, p.preset);
  }
  return partsName(context, p.parts, chosen: p.chosen, mushaf: p.mushaf);
}

/// What a plan memorizes, by name: as it was chosen ([chosen]: a juz or hizb, surahs, juzs, hizbs or pages from one to
/// another), else its surahs and ayahs (as [mushaf] counts them).
String partsName(BuildContext context, List<Part> parts, {String? chosen, String mushaf = 'font'}) {
  final t = AppLocalizations.of(context);
  final index = context.talqin.plans.countOf?.call(mushaf) ?? context.talqin.library.index!;
  final kind = MushafKind.named(mushaf) ?? MushafKind.font; // its pages: its Mushaf's (once read)
  final boxes = kind.images ? context.talqin.mushafs.boxesOf(kind) : null;
  final scope = scopeOf(index, parts, chosen: chosen, pages: boxes?.pages);
  return switch (scope?.scope) {
    Scope.juz => t.juzN(scope!.a),
    Scope.juzs => t.planJuzRange(scope!.a, scope.b),
    Scope.hizb => t.hizbN(scope!.a),
    Scope.hizbs => t.planHizbRange(scope!.a, scope.b),
    Scope.pages => t.planPageRange(scope!.a, scope.b),
    Scope.surahs => t.planSurahRange(context.surahName(scope!.a), context.surahName(scope.b)),
    _ => parts.length == 1 && parts.first.from == 1 && parts.first.to == index.ayahCount(parts.first.sura)
        ? t.surahName(context.surahName(parts.first.sura))
        : [for (final x in parts) lessonTitle(context, Lesson(0, x.sura, x.from, x.to))].join('، '),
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
          listenable: Listenable.merge([s.account, s.plans, s.activity, s.library]),
          builder: (context, _) {
            final index = s.library.index;
            if (index == null) return const SizedBox.shrink();
            final today = dayOf(DateTime.now());
            // its walk: how to begin (no plan yet), or the plans (each once)
            final none = s.plans.plans.isEmpty;
            final tour = none ? 'plansStart' : 'plans';
            // the plans scroll; a new plan stays at the bottom, however many there are
            return PageTour(
              key: ValueKey(tour),
              id: tour,
              steps: (context) => _tour(context, none),
              ready: () => s.plans.loaded,
              child: Column(children: [
              Expanded(
                // more plans below: the reader is shown so
                child: MoreBelow(
                  controller: _scroll,
                  builder: (scroll) => ListView(
                    controller: scroll,
                    scrollCacheExtent: keepBuilt, // each part there for the walk
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    children: [
                      // on top, the one thing to do today: the lesson (one big button), else it done or a rest day
                      if (_today(context, today) case final card?) ...[
                        const SizedBox(height: 8),
                        TourSpot('plans.today', child: card),
                      ],
                      if (s.plans.plans.isNotEmpty) PlanHeader(icon: Icons.menu_book_rounded, title: t.plansYours),
                      for (final p in s.plans.plans) ...[
                        SectionLabel(planTitle(context, p)),
                        if (p == s.plans.plans.first)
                          TourSpot('plans.plan', child: _PlanCard(plan: p, today: today))
                        else
                          _PlanCard(plan: p, today: today),
                      ],
                      // none yet: the ready plans at once (a tap starts one), in the Mushaf the reader reads
                      if (s.plans.plans.isEmpty) ...[
                        PlanHeader(icon: Icons.auto_awesome_rounded, title: t.planReady, help: t.planReadyHelp, inline: true),
                        TourSpot('plans.ready', child: ReadyPlans(mushaf: s.mushafs.chosen.name)),
                      ] else ...[
                        // the days for memorizing, in sight: a tap changes them (for all the plans)
                        const SizedBox(height: 18),
                        TourSpot('plans.days', child: _MemorizeDaysRow(plans: s.plans)),
                        const SizedBox(height: 12),
                        if (canRemind)
                          TourSpot('plans.remind', child: RemindCard(
                            key: _reminder,
                            kind: 'lessons',
                            onSalah: t.lessonRemindSalah,
                            listenable: s.settings,
                            at: () => s.settings.lessonRemindAt,
                            defaultAt: 18 * 60, // 6 in the evening
                            off: t.lessonRemind,
                            on: t.lessonRemindHelp,
                            set: (at) => s.settings.lessonRemindAt = at,
                          )),
                      ],
                      // the reader's badges and level (their card is on the account page)
                      const SizedBox(height: 14),
                      const TourSpot('plans.badges', child: BadgesLink()),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 12 + MediaQuery.paddingOf(context).bottom),
                child: SizedBox(
                  width: double.infinity,
                  child: TourSpot('plans.new', child: FilledButton.icon(
                    onPressed: () => context.push('/plans/new'),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(t.planNew),
                  )),
                ),
              ),
            ]),
            );
          },
        ),
      ),
    );
  }

  /// The plans page's walk: the ready plans and making one; or today's lesson, a plan, the memorizing days, a new
  /// plan.
  List<TourStep> _tour(BuildContext context, bool none) {
    final t = AppLocalizations.of(context);
    if (none) {
      return [
        TourStep('plans.ready', t.planReady, t.tourPlansReadyText),
        TourStep('plans.new', t.planNew, t.tourPlansNewText),
      ];
    }
    return [
      TourStep('plans.today', t.todayLesson, t.tourPlansTodayText),
      TourStep('plans.plan', t.tourPlansPlan, t.tourPlansPlanText),
      TourStep('plans.days', t.memDays, t.tourPlansDaysText),
      TourStep('plans.remind', t.lessonRemind, t.tourPlansRemindText),
      TourStep('plans.badges', t.tourBadges, t.tourBadgesText),
      TourStep('plans.new', t.planNew, t.tourPlansNewText),
    ];
  }
}

/// The next day with a new lesson (after today), said; none: no day has one.
String? _nextLesson(BuildContext context, String today) {
  final t = AppLocalizations.of(context);
  final off = context.talqin.plans.hifz.weekdays;
  final now = dateOf(today);
  for (var k = 1; k <= 7 && off.length < 7; k++) {
    final d = now.add(Duration(days: k));
    if (off.contains(d.weekday)) continue;
    return t.todayNextLesson(k == 1 ? t.todayTomorrow : weekdayName(context, d.weekday));
  }
  return null;
}

/// Where the plan's current lesson stands: its part and step (lesson_screen.dart's own steps); not begun, null.
String? _where(BuildContext context, Plan p) {
  final s = context.talqin;
  final lesson = p.current;
  final index = s.plans.countOf?.call(p.mushaf) ?? s.library.index;
  if (lesson == null || index == null || !p.inProgress) return null;
  return lessonWhere(AppLocalizations.of(context), stepsOf(p.method, index, lessonWords(index, lesson)), p.stage);
}

/// Lines under a card's title, one under the other; none: null.
String? _status(List<String> lines) => lines.isEmpty ? null : lines.join('\n');

/// Today's lesson, on top: the first plan with one to learn today, its button; done (or a day with no new lesson),
/// what comes next. None: no plans, or all finished.
Widget? _today(BuildContext context, String today) {
  final t = AppLocalizations.of(context);
  final s = context.talqin;
  final plans = s.plans.plans.where((p) => !p.finished).toList();
  if (plans.isEmpty) return null;
  final after = _nextLesson(context, today);
  final p = plans.where((p) => !p.learnedOn(today) && !p.restsOn(today)).firstOrNull;
  final lesson = p?.current;
  if (p != null && lesson != null) {
    return TodayCard(
      icon: Icons.school_rounded,
      title: t.todayLesson,
      what: '${t.planLesson(lesson.index + 1)} · ${lessonTitle(context, lesson)}',
      // which plan (more than one), where the lesson stands (begun)
      status: _status([if (plans.length > 1) planTitle(context, p), ?_where(context, p)]),
      action: p.inProgress ? t.planContinue : t.planBegin,
      actionKey: const ValueKey('planStart'),
      onAction: () => context.push('/plans/${p.id}/lesson'),
    );
  }
  if (plans.any((p) => p.learnedOn(today))) {
    return TodayCard(icon: Icons.task_alt_rounded, title: t.todayLesson, what: t.todayLessonDone, status: after, done: true);
  }
  // a day with no new lesson: the review, if some is due
  final index = s.library.index;
  final review = index != null && s.plans.reviewDay(index, today).left > 0;
  return TodayCard(
    icon: Icons.event_busy_rounded,
    title: t.todayLesson,
    what: t.revDayNote,
    status: after,
    action: review ? t.todayOpenReview : null,
    actionIcon: Icons.replay_rounded,
    onAction: review ? () => context.push('/review') : null,
  );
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
    // its reviews are on the review page (review_screen.dart), with all the reader memorized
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
                    if (daysLeft != null && !p.finished) daysLeft < 0 ? t.planLate(dayText(context, dateOf(p.deadline!))) : t.planDaysLeft(daysLeft),
                    // a challenge not begun yet: its days count from its first lesson
                    if (daysLeft == null && p.days != null && !p.finished) t.planInDays(p.days!),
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
        else if (p.restsOn(today))
          // no new lesson today (the card on top says so): the next one, and its day
          _LessonRow(
            icon: Icons.event_busy_rounded,
            title: '${t.planLesson(lesson.index + 1)} · ${lessonTitle(context, lesson)}',
            subtitle: _nextLesson(context, today) ?? t.revDayNote,
            done: true,
          )
        else
          _LessonRow(
            icon: learnedToday ? Icons.check_circle_rounded : Icons.play_circle_rounded,
            title: '${t.planLesson(lesson.index + 1)} · ${lessonTitle(context, lesson)}',
            // where it stands (the card on top has the button)
            subtitle: learnedToday
                ? t.planTodayDone
                : (p.inProgress ? _where(context, p) ?? t.lessonStarted : t.lessonNotStarted),
            done: learnedToday,
            onTap: () => context.push('/plans/${p.id}/lesson'),
          ),
        if (due.isNotEmpty && context.talqin.plans.reviewsToday(today)) ...[
          const SizedBox(height: 8),
          _LessonRow(
            icon: Icons.replay_rounded,
            title: t.revTitle,
            subtitle: t.reviewsDue(due.length),
            onTap: () => context.push('/review'),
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
  final VoidCallback? onTap; // none: not to open now
  const _LessonRow({required this.icon, required this.title, required this.subtitle, this.done = false, this.onTap});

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
              if (onTap != null) Icon(Icons.chevron_right_rounded, color: c.faint),
            ]),
          ),
        ),
      ),
    );
  }
}

/// On the dashboard, beside the review (review_screen.dart): memorizing, today's lesson of the reader's plans (or a
/// way to start one).
class PlanCard extends StatelessWidget {
  final bool wide; // a whole row (DashTile.wide)
  const PlanCard({super.key, this.wide = false});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    return ListenableBuilder(
      listenable: Listenable.merge([s.account, s.plans]),
      builder: (context, _) {
        final today = dayOf(DateTime.now());
        final plans = s.plans.plans;
        // a plan with a lesson to learn today (not a review day), else the first not finished, else the first
        final p = plans.where((p) => !p.finished && !p.learnedOn(today) && !p.restsOn(today)).firstOrNull ??
            plans.where((p) => !p.finished).firstOrNull ??
            plans.firstOrNull;
        final lesson = p?.current;
        final String subtitle;
        if (s.library.index == null || p == null) {
          subtitle = t.planStart;
        } else if (p.restsOn(today) && p.current != null) {
          subtitle = t.revDayNote;
        } else if (lesson == null || p.learnedOn(today)) {
          subtitle = lesson == null ? t.planFinished : t.planTodayDone;
        } else {
          subtitle = '${t.planLesson(lesson.index + 1)} · ${lessonTitle(context, lesson)}';
        }
        return DashTile(
          wide: wide,
          onTap: () => context.push(p == null ? '/plans/new' : '/plans'),
          leading: p == null
              ? const TileIcon(Icons.school_rounded)
              : ProgressRing(
                  share: p.ayahs == 0 ? 0 : p.learnedAyahs / p.ayahs,
                  size: 46,
                  stroke: 5,
                  child: Icon(Icons.school_rounded, size: 20, color: c.primary),
                ),
          title: t.homeMemorizeTile,
          subtitle: Text(subtitle, maxLines: 3, overflow: TextOverflow.ellipsis),
        );
      },
    );
  }
}

/// The days for memorizing, on the plans list: a line, a tap changes them (in a sheet, for all the plans).
class _MemorizeDaysRow extends StatelessWidget {
  final Plans plans;
  const _MemorizeDaysRow({required this.plans});

  Set<int> get _on => {for (var d = 1; d <= 7; d++) if (!plans.hifz.weekdays.contains(d)) d};

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return SoftCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        key: const ValueKey('memorizeDays'),
        leading: Icon(Icons.event_available_rounded, color: c.primary),
        title: Text(t.memDays, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text)),
        subtitle: Text(memorizeDaysText(context, _on), style: TextStyle(fontSize: 12.5, color: c.soft)),
        trailing: Icon(Icons.edit_rounded, size: 20, color: c.soft),
        onTap: () => showSheet<void>(
          context,
          builder: (sheet) => ListenableBuilder(
            listenable: plans,
            builder: (sheet, _) => Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(t.memDays, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: c.text)),
                const SizedBox(height: 6),
                Text(t.memDaysHelp, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
                const SizedBox(height: 14),
                MemorizeDays(on: _on, onChanged: plans.setMemorizeOn),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// How the plans work, step by step: listen, repeat, recite from memory, review; points and badges.
Future<void> showHowPlansWork(BuildContext context) {
  final t = AppLocalizations.of(context);
  return showHowSheet(context, t.howPlansTitle, [
    (Icons.route_rounded, t.planWay, t.howWay),
    (Icons.headphones_rounded, t.stepListen, t.howListen),
    (Icons.record_voice_over_rounded, t.stepRepeat, t.howRepeat),
    (Icons.visibility_off_rounded, t.stepRecite, t.howRecite),
    (Icons.replay_rounded, t.howReviewTitle, t.howReview),
    (Icons.emoji_events_rounded, t.howPointsTitle, t.howPoints),
  ]);
}
