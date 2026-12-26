// The review of what the reader memorized (hifz.dart), as a hafiz reviews: today's (the recent past as it comes due,
// the distant past's share), what they memorized (from their plans, and what they add), how much a day, the days for
// review only. Each part recited from memory (the lesson page), or marked as reviewed alone (with a teacher, in prayer).
// Numbered steps, and (?) for how it works. On the dashboard: ReviewCard.
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';

import '../../data/hifz.dart';
import '../../data/mushafs.dart' show MushafKind, maarifahOn, shathiliOn;
import '../../data/library.dart' show QuranIndex;
import '../../data/plans.dart';
import '../../data/stats.dart' show dateOf, dayOf;
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../challenge_ui.dart' show addMemorized, syncChallenges;
import '../plan_ui.dart' show reviewMostText, weekOrder, weekdayName;
import '../theme.dart';
import '../tour.dart';
import '../widgets/common.dart';
import '../widgets/how_sheet.dart';
import '../widgets/sheet.dart';
import '../widgets/today_card.dart';
import 'lesson_screen.dart' show lessonTitle, partsTitle;
import 'new_plan_screen.dart' show FoldedCard, PlanCount, PlanHeader;

/// The amount a day in words: «ربع حزب»، «نصف حزب»، «حزبان»، «3 أجزاء»، «10 صفحات».
String amountText(AppLocalizations t, ReviewAmount a) => switch (a.unit) {
      'quarter' => a.count == 1 ? t.revQuarter : (a.count == 2 ? t.revHalf : reviewMostText(t, a.count, 'hizb')),
      _ => reviewMostText(t, a.count, a.unit),
    };

/// How the review works, step by step.
Future<void> showHowReviewWorks(BuildContext context) {
  final t = AppLocalizations.of(context);
  return showHowSheet(context, t.revHowTitle, [
    (Icons.bookmark_added_rounded, t.revMine, t.revHowMine),
    (Icons.history_rounded, t.revNear, t.revHowNear),
    (Icons.autorenew_rounded, t.revFar, t.revHowFar),
    (Icons.visibility_off_rounded, t.revRecite, t.revHowRecite),
    (Icons.how_to_reg_rounded, t.revSelf, t.revHowSelf),
    (Icons.push_pin_rounded, t.revWeakTitle, t.revHowWeak),
  ]);
}

/// On the dashboard, beside memorizing: the parts to review today (or that it is done; or how to begin).
class ReviewCard extends StatelessWidget {
  final bool wide; // a whole row (DashTile.wide)
  const ReviewCard({super.key, this.wide = false});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.talqin;
    return ListenableBuilder(
      listenable: Listenable.merge([s.account, s.plans, s.library]),
      builder: (context, _) {
        final index = s.library.index;
        final r = index == null ? null : s.plans.reviewDay(index, dayOf(DateTime.now()));
        final left = r?.left ?? 0;
        return DashTile(
          wide: wide,
          leading: TileIcon(left == 0 && r != null && !r.empty ? Icons.task_alt_rounded : Icons.replay_rounded),
          title: t.homeReviewTile,
          subtitle: Text(r == null || r.empty
              ? t.revStartHelp
              : r.rest
                  ? t.revRestToday
                  : (left > 0 ? t.revLeft(left) : (r.nothing ? t.revNothingToday : t.revAllDone))),
          onTap: () => context.push('/review'),
        );
      },
    );
  }
}

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  bool _custom = false; // the custom amount open (an amount not offered is custom too)
  final _setup = ExpansibleController(); // the setup, folded by its «save»
  final _scroll = ScrollController();
  bool _open = false; // the setup open: today's review hidden until it is saved (folded)

  @override
  void initState() {
    super.initState();
    // opened or folded (also as the card is first built: after that frame). Opened, it moves up from under today's
    // review: the page at its top, where it now is
    _setup.addListener(() => SchedulerBinding.instance.addPostFrameCallback((_) {
          if (!mounted || _open == _setup.isExpanded) return;
          setState(() => _open = _setup.isExpanded);
          if (_open && _scroll.hasClients) _scroll.jumpTo(0);
        }));
  }

  @override
  void dispose() {
    _setup.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// The setup done: folded, the page back at its top (today's review in sight under it).
  void _closeSetup() {
    _setup.collapse();
    if (_scroll.hasClients) _scroll.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.talqin;
    return Scaffold(
      appBar: AppBar(title: Text(t.revTitle), actions: [
        IconButton(
            tooltip: t.revHowTitle,
            onPressed: () => showHowReviewWorks(context),
            icon: const Icon(Icons.help_outline_rounded)),
        const HomeButton(),
      ]),
      body: ListenableBuilder(
        listenable: Listenable.merge([s.account, s.plans, s.library, s.settings]),
        builder: (context, _) {
          final index = s.library.index;
          // the plans read first: the setup opens at first only when nothing is memorized (not while they load)
          if (index == null || !s.plans.loaded) return const SizedBox.shrink();
          final today = dayOf(DateTime.now());
          final r = s.plans.reviewDay(index, today);
          // the setup, done once: what they memorized, how much a day, the days with no new lesson (only for a reader
          // with plans: the review itself is every day); on top, folded once there is something to review (open at
          // first); today's review under it
          final on = s.plans.hifz.reviewOn;
          final days = [for (final d in weekOrder(context)) if (on.contains(d)) weekdayName(context, d)];
          final setup = [
            if (!r.empty) t.revMineAmount(_juzText(juzShares(index, r.memorized).fold(0.0, (n, x) => n + x))),
            t.revPerDay(amountText(t, s.plans.hifz.amount)),
            if (on.length < 7) on.isEmpty ? t.revDaysNone : days.join('، '),
          ].join(' · ');
          // its walk: how to begin (nothing memorized yet), or the review itself (each once)
          final setupCard = TourSpot('review.setup', key: const ValueKey('revSetupSpot'), child: FoldedCard(
                key: const ValueKey('revSetup'),
                icon: Icons.tune_rounded,
                title: t.revSetup,
                subtitle: setup,
                open: r.empty || _open,
                controller: _setup,
                children: [
                  PlanHeader(icon: Icons.menu_book_rounded, step: 1, title: t.revMushaf),
                  const ReviewMushafChoice(),
                  ..._mine(context, index, r, 2),
                  ..._amount(context, r, 3),
                  ..._days(context, 4),
                  // something to review: done here, folded (today's review under it)
                  if (!r.empty) ...[
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      key: const ValueKey('revSetupSave'),
                      onPressed: _closeSetup,
                      icon: const Icon(Icons.check_rounded),
                      label: Text(t.revSetupSave),
                    ),
                  ],
                ],
              ));
          final tour = r.empty ? 'reviewStart' : 'review';
          return PageTour(
            key: ValueKey(tour),
            id: tour,
            steps: (context) => _tour(context, r.empty,
                due: !r.rest && [...r.near.where((i) => !i.done), if (!r.farDone) ...r.far.where((i) => !i.done)].isNotEmpty),
            child: Column(children: [
              Expanded(child: ListView(
            controller: _scroll,
            scrollCacheExtent: keepBuilt, // each part there for the walk
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              if (r.empty) ...[
                Note(kind: NoteKind.info, icon: Icons.menu_book_rounded, child: Text(t.revStartHelp)),
                const SizedBox(height: 12),
              ],
              // the setup on top while nothing is memorized, or while it is changed (today's review hidden); else
              // under today's review (done once, seldom changed)
              if (r.empty || _open) setupCard,
              if (!r.empty && !_open) ..._today(context, index, r, today),
            ],
          )),
              // done once, seldom changed: a button under the page, as the plans page's «خطة جديدة»
              if (!r.empty && !_open)
                Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 12 + MediaQuery.paddingOf(context).bottom),
                  child: SizedBox(
                    width: double.infinity,
                    child: TourSpot('review.setup', key: const ValueKey('revSetupSpot'), child: FilledButton.icon(
                      key: const ValueKey('revSetupOpen'),
                      onPressed: () {
                        setState(() => _open = true);
                        if (_scroll.hasClients) _scroll.jumpTo(0);
                      },
                      icon: const Icon(Icons.tune_rounded),
                      label: Text(t.revSetup),
                    )),
                  ),
                ),
            ]),
          );
        },
      ),
    );
  }

  /// The review page's walk: where to begin; or the setup, today's review, the two pasts, a part's buttons.
  /// [due]: something to review today (its button on the card; none: where it will be).
  List<TourStep> _tour(BuildContext context, bool empty, {bool due = true}) {
    final t = AppLocalizations.of(context);
    if (empty) return [TourStep('review.setup', t.tourReviewSetup, t.tourReviewStartText)];
    return [
      TourStep('review.today', t.revToday, due ? t.tourReviewTodayText : t.tourReviewTodayLaterText),
      TourStep('review.near', t.revNear, t.tourReviewNearText),
      TourStep('review.far', t.revFar, t.tourReviewFarText),
      TourStep('review.item', t.tourReviewItem, t.tourReviewItemText),
      TourStep('review.setup', t.tourReviewSetup, t.tourReviewSetupText),
    ];
  }

  /// Today's review: the recent past's parts due, then the distant past's share.
  List<Widget> _today(BuildContext context, QuranIndex index, ReviewDay r, String today) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    Widget help(String text) =>
        Padding(padding: const EdgeInsets.fromLTRB(6, 0, 6, 8), child: Text(text, style: TextStyle(fontSize: 12, color: c.soft, height: 1.5)));
    // a part's name, and (?) for how it works (no lines of help under each: the page kept short)
    Widget label(String text) => Padding(
          padding: const EdgeInsetsDirectional.only(start: 6, top: 10),
          child: Row(children: [
            Flexible(
              child: Text(text,
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: c.text)),
            ),
            IconButton(
              tooltip: t.revHowTitle,
              onPressed: () => showHowReviewWorks(context),
              visualDensity: VisualDensity.compact,
              icon: Icon(Icons.help_outline_rounded, size: 19, color: c.soft),
            ),
          ]),
        );
    // the next review day (after today), said
    final on = s.plans.hifz.reviewOn;
    String? nextDay;
    final now = dateOf(today);
    for (var k = 1; k <= 7 && on.isNotEmpty; k++) {
      final d = now.add(Duration(days: k));
      if (!on.contains(d.weekday)) continue;
      nextDay = k == 1 ? t.todayTomorrow : weekdayName(context, d.weekday);
      break;
    }
    final after = nextDay == null ? null : t.todayNextReview(nextDay);
    // on top, the one thing to do: the next part due (the recent past first), one big button; done: what comes next
    final next = [...r.near.where((i) => !i.done), if (!r.farDone) ...r.far.where((i) => !i.done)].firstOrNull;
    final begun = r.near.any((i) => i.done) || r.far.any((i) => i.done);
    final Widget card;
    if (r.rest) {
      // not a day for reviewing: nothing due (what came due waits for the next one)
      card = TodayCard(icon: Icons.event_busy_rounded, title: t.revToday, what: t.revRestToday, status: after);
    } else if (next != null) {
      card = TodayCard(
        icon: Icons.replay_rounded,
        title: t.revToday,
        what: _itemTitle(context, index, next),
        status: t.revLeft(r.left),
        action: begun ? t.todayGoOnReview : t.todayStartReview,
        actionIcon: Icons.mic_rounded,
        actionKey: const ValueKey('revStart'),
        onAction: () => openReviewItem(context, next),
      );
    } else if (r.nothing) {
      card = TodayCard(icon: Icons.event_note_rounded, title: t.revToday, what: t.revNothingToday, status: after);
    } else {
      card = TodayCard(icon: Icons.task_alt_rounded, title: t.revToday, what: t.todayReviewDone, status: after, done: true);
    }
    // the first part to review (its buttons, in the walk)
    final first = [...r.near, ...r.far].where((i) => !i.done).firstOrNull;
    // the distant past's parts reviewed today that can be taken back (a tap by mistake)
    final undo = context.talqin.plans.undoableFar(index.text, today);
    Widget row(ReviewItem i) {
      final x = _ItemRow(item: i, today: today, undo: i.done && i.kind == 'far' && undo.contains(i.key));
      return i == first ? TourSpot('review.item', child: x) : x;
    }
    return [
      const SizedBox(height: 16),
      TourSpot('review.today', child: card),
      if (!r.rest) ...[
        TourSpot('review.near', child: label(t.revNear)),
        if (r.near.isEmpty)
          _Quiet(t.revNearNone)
        else
          for (final i in r.near) row(i),
        TourSpot('review.far', child: label(t.revFar)),
        if (r.farAyahs.isEmpty)
          _Quiet(t.revFarNone)
        else ...[
          if (r.farDone) ...[
            Note(kind: NoteKind.success, icon: Icons.task_alt_rounded, child: Text(t.revFarDone)),
            const SizedBox(height: 8),
          ],
          for (final i in r.far) row(i),
          if (r.more.isNotEmpty) ...[
            help(t.revFarMore),
            for (final i in r.more) row(i),
          ],
        ],
      ],
    ];
  }

  Services get s => context.talqin;

  /// What they memorized: a map of the 30 juzs, from their plans, what they added (each removable), and adding more.
  List<Widget> _mine(BuildContext context, QuranIndex index, ReviewDay r, int step) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final shares = juzShares(index, r.memorized);
    final juzs = shares.fold(0.0, (n, x) => n + x);
    final fromPlans = s.plans.learnedAyahs(index).values.fold(0, (n, x) => n + x.length);
    return [
      PlanHeader(icon: Icons.bookmark_added_rounded, step: step, title: t.revMine, help: t.revMineHelp),
      SoftCard(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (!r.empty) ...[
            Text(t.revMineAmount(_juzText(juzs)), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.text)),
            const SizedBox(height: 10),
            _JuzMap(shares),
            const SizedBox(height: 12),
          ],
          if (fromPlans > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(children: [
                Icon(Icons.school_rounded, size: 18, color: c.primary),
                const SizedBox(width: 8),
                Expanded(child: Text(t.revMineFromPlans(fromPlans), style: TextStyle(fontSize: 13, color: c.text))),
              ]),
            ),
          if (s.plans.hifz.portions.isEmpty && fromPlans == 0)
            Text(t.revMineEmpty, style: TextStyle(fontSize: 13, color: c.soft)),
          for (final (id, parts, recent) in _added())
            Row(children: [
              Icon(Icons.bookmark_rounded, size: 18, color: c.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(reviewTitle(context, index, parts),
                      maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13.5, color: c.text)),
                  Text(recent ? t.revMineRecent : t.revMineLong, style: TextStyle(fontSize: 12, color: c.soft)),
                ]),
              ),
              IconButton(
                  tooltip: t.revRemove,
                  onPressed: () async {
                    await s.plans.removeMemorized(id);
                    if (context.mounted) await syncChallenges(context);
                  },
                  icon: Icon(Icons.close_rounded, size: 20, color: c.faint)),
            ]),
          // all of it memorized: nothing more to add
          if (shares.any((x) => x < 1)) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const ValueKey('revAdd'),
            onPressed: () => _add(context, index),
            icon: const Icon(Icons.add_rounded),
            label: Text(t.revMineAdd),
          ),
          ],
        ]),
      ),
    ];
  }

  /// What the reader added, each as it was added (a part memorized lately is kept a hizb at a time).
  List<(String, List<Part>, bool)> _added() {
    final out = <String, (String, List<Part>, bool)>{};
    for (final p in s.plans.hifz.portions) {
      final was = out[p.together];
      out[p.together] = (p.together, [...?was?.$2, ...p.parts], p.recent);
    }
    return [
      for (final (id, parts, recent) in out.values)
        (id, partsOf([for (final p in parts) for (var a = p.from; a <= p.to; a++) (p.sura, a)]), recent),
    ];
  }

  /// How much a day: the amounts offered, or one's own (so many pages, hizbs or juzs).
  List<Widget> _amount(BuildContext context, ReviewDay r, int step) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final now = s.plans.hifz.amount;
    final custom = _custom || !ReviewAmount.presets.contains(now);
    return [
      PlanHeader(icon: Icons.straighten_rounded, step: step, title: t.revAmount, help: t.revAmountHelp),
      Wrap(spacing: 6, runSpacing: 6, children: [
        for (final a in ReviewAmount.presets)
          ChoiceChip(
            key: ValueKey('amount${a.count}${a.unit}'),
            label: Text(amountText(t, a)),
            selected: !custom && now == a,
            showCheckmark: false,
            onSelected: (_) {
              setState(() => _custom = false);
              s.plans.setReviewAmount(a);
            },
          ),
        ChoiceChip(
          key: const ValueKey('amountCustom'),
          label: Text(t.revCustom),
          avatar: Icon(Icons.tune_rounded, size: 16, color: custom ? c.primary : c.soft),
          selected: custom,
          showCheckmark: false,
          onSelected: (_) => setState(() => _custom = true),
        ),
      ]),
      if (custom) ...[
        const SizedBox(height: 12),
        SegmentedButton<String>(
          showSelectedIcon: false,
          segments: [
            for (final (u, label) in [('page', t.reviewUnitPage), ('hizb', t.reviewUnitHizb), ('juz', t.reviewUnitJuz)])
              ButtonSegment(
                  value: u, label: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1, softWrap: false))),
          ],
          selected: {now.unit == 'quarter' ? 'hizb' : now.unit},
          onSelectionChanged: (v) => s.plans
              .setReviewAmount(ReviewAmount(now.count.clamp(1, ReviewAmount.most[v.first]!), v.first)),
        ),
        PlanCount(
          key: const ValueKey('amountCount'),
          label: t.revPerDay(amountText(t, now)),
          value: now.unit == 'quarter' ? 1 : now.count,
          min: 1,
          max: ReviewAmount.most[now.unit == 'quarter' ? 'hizb' : now.unit]!,
          onChanged: (v) => s.plans.setReviewAmount(ReviewAmount(v, now.unit == 'quarter' ? 'hizb' : now.unit)),
        ),
      ],
      if (r.farAyahs.isNotEmpty) ...[
        const SizedBox(height: 8),
        Text(t.revFarHelp(amountText(t, now), r.roundDays), style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
      ],
    ];
  }

  /// The days of the week for reviewing (the days for memorizing are on the plans page).
  List<Widget> _days(BuildContext context, int step) {
    final t = AppLocalizations.of(context);
    final days = s.plans.hifz.reviewOn;
    return [
      PlanHeader(icon: Icons.event_repeat_rounded, step: step, title: t.revDays, help: t.revDaysHelp),
      if (days.isEmpty) ...[
        Note(kind: NoteKind.warn, child: Text(t.revDaysNoneHelp)),
        const SizedBox(height: 8),
      ],
      Wrap(spacing: 6, runSpacing: 6, children: [
        for (final d in weekOrder(context))
          FilterChip(
            key: ValueKey('reviewDay$d'),
            label: Text(weekdayName(context, d)),
            selected: days.contains(d),
            showCheckmark: false,
            onSelected: (on) => s.plans.setReviewOn(on ? {...days, d} : ({...days}..remove(d))),
          ),
      ]),
    ];
  }

  /// Adding what they memorized: the challenges' sheet (surahs ticked, scattered too; juz, hizbs, pages, ayahs);
  /// lately, or long ago (challenge_ui.dart).
  Future<void> _add(BuildContext context, QuranIndex index) => addMemorized(context);
}

/// Juzs in words: «12» or «12.5»; under one, a tenth: «0.1» (never 0 when something is memorized).
String _juzText(double juzs) {
  if (juzs > 0 && juzs < 1) {
    final tenths = (juzs * 10).ceil();
    return tenths >= 10 ? '1' : '0.$tenths';
  }
  final r = (juzs * 2).round() / 2; // to half a juz
  return r == r.roundToDouble() ? '${r.round()}' : r.toStringAsFixed(1);
}

/// Each juz's and hizb's first ayah, last ayah and ayahs, by the text ([QuranIndex] → kind → each).
final _divisions = Expando<Map<String, List<((int, int), (int, int), int)>>>();

/// [parts] as whole juzs or hizbs (from one to another), if they are: the kind and the first and last numbers.
(String, int, int)? wholeDivisions(QuranIndex index, List<Part> parts) {
  if (parts.isEmpty) return null;
  // found once, in one pass over the ayahs (as juzParts and hizbParts divide them)
  final m = _divisions[index] ??= () {
    final out = <String, List<((int, int), (int, int), int)>>{};
    for (final (kind, n, of) in [
      ('juz', 30, (int s, int a) => index.pageJuz(s, a).$2),
      ('hizb', 60, (int s, int a) => index.hizbOf(index.firstWord(s, a) ?? 0)),
    ]) {
      final first = List<(int, int)?>.filled(n + 1, null), last = List.filled(n + 1, (0, 0)), count = List.filled(n + 1, 0);
      for (var s = 1; s <= index.surahCount; s++) {
        for (var a = 1; a <= index.ayahCount(s); a++) {
          final d = of(s, a);
          if (d < 1 || d > n) continue;
          first[d] ??= (s, a);
          last[d] = (s, a);
          count[d]++;
        }
      }
      out[kind] = [for (var d = 1; d <= n; d++) if (first[d] case final f?) (f, last[d], count[d])];
    }
    return out;
  }();
  final first = (parts.first.sura, parts.first.from), last = (parts.last.sura, parts.last.to);
  final ayahs = parts.fold(0, (x, p) => x + p.ayahs);
  for (final kind in ['juz', 'hizb']) {
    final list = m[kind]!;
    final a = list.indexWhere((d) => d.$1 == first), b = list.indexWhere((d) => d.$2 == last);
    if (a < 0 || b < a) continue;
    if (list.sublist(a, b + 1).fold(0, (x, d) => x + d.$3) == ayahs) return (kind, a + 1, b + 1);
  }
  return null;
}

/// Ayahs to review in a line: «القرآن كله»، «الجزء 30»، «الأحزاب 3–4»; a few by name; more from the first to the last:
/// «النبأ – الطارق».
String reviewTitle(BuildContext context, QuranIndex index, List<Part> parts) {
  final t = AppLocalizations.of(context);
  final all = <int, Set<int>>{};
  addAyahs(all, parts);
  if (all.length == index.surahCount && all.entries.every((e) => e.value.length == index.ayahCount(e.key))) {
    return t.revAddWhole;
  }
  switch (wholeDivisions(index, parts)) {
    case ('juz', final a, final b):
      return a == b ? t.juzN(a) : t.revJuzs(a, b);
    case ('hizb', final a, final b):
      return a == b ? t.hizbN(a) : t.revHizbs(a, b);
  }
  if (parts.length <= 2) return partsTitle(context, parts);
  final f = parts.first, l = parts.last;
  final from = f.from == 1 ? context.surahName(f.sura) : '${context.surahName(f.sura)} ${f.from}';
  final to = l.to == index.ayahCount(l.sura) ? context.surahName(l.sura) : '${context.surahName(l.sura)} ${l.to}';
  return '$from – $to';
}

/// A line of quiet text (nothing to do).
class _Quiet extends StatelessWidget {
  final String text;
  const _Quiet(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(6, 0, 6, 4),
        child: Text(text, style: TextStyle(fontSize: 13, color: context.colors.soft)),
      );
}

/// The 30 juzs in a row of cells, each tinted by how much of it is memorized.
class _JuzMap extends StatelessWidget {
  final List<double> shares;
  const _JuzMap(this.shares);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return LayoutBuilder(builder: (context, box) {
      const gap = 4.0, perRow = 10;
      final size = (box.maxWidth - gap * (perRow - 1)) / perRow;
      return Wrap(spacing: gap, runSpacing: gap, children: [
        for (var j = 0; j < shares.length; j++)
          Container(
            width: size,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Color.lerp(c.cardHigh, c.primary, shares[j].clamp(0, 1)),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: c.line),
            ),
            child: Text('${j + 1}',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: shares[j] > 0.5 ? c.onPrimary : c.soft)),
          ),
      ]);
    });
  }
}

/// A part to review: its ayahs, when it was due (or that it is to be made firm), and recite it or mark it reviewed.
/// A part to review, named: a lesson's, or its surahs and ayahs.
String _itemTitle(BuildContext context, QuranIndex? index, ReviewItem i) => i.lesson != null
    ? lessonTitle(context, i.lesson!)
    : (index == null ? partsTitle(context, i.parts) : reviewTitle(context, index, i.parts));

/// A part opened to be recited from memory, in the Mushaf chosen for reviews (asked first, the first time): a plan's
/// lesson (in another Mushaf than its plan's: its ayahs there, still its plan's review), or a part of what the reader
/// memorized.
Future<void> openReviewItem(BuildContext context, ReviewItem i) async {
  final s = context.talqin;
  if (reviewMushaf(s) == null) {
    await askReviewMushaf(context);
    if (!context.mounted || reviewMushaf(s) == null) return;
  }
  final mushaf = reviewMushaf(s)!.name;
  if (i.plan != null && i.lesson != null && i.plan!.mushaf == mushaf) {
    context.push('/plans/${i.plan!.id}/review/${i.lesson!.index}');
  } else {
    context.push(Uri(path: '/review/recite', queryParameters: {'kind': i.kind, 'key': i.key}).toString());
  }
}

/// The Mushaf chosen for reviews (null: not chosen yet, or not offered in this build).
MushafKind? reviewMushaf(Services s) {
  final k = MushafKind.named(s.settings.reviewMushaf);
  return k != null && k.offered ? k : null;
}

/// The Mushaf to review in, asked before the first review (and changed in the review's setup).
Future<void> askReviewMushaf(BuildContext context) => showSheet<void>(
      context,
      builder: (context) {
        final t = AppLocalizations.of(context);
        final c = context.colors;
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(t.revMushaf,
                textAlign: TextAlign.center, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.text)),
            const SizedBox(height: 12),
            ReviewMushafChoice(onChosen: () => Navigator.of(context).pop()),
          ]),
        );
      },
    );

/// The Mushafs to review in, side by side (as a plan's «تحفظ من»): each with how it counts its ayahs.
class ReviewMushafChoice extends StatelessWidget {
  final VoidCallback? onChosen;
  const ReviewMushafChoice({super.key, this.onChosen});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: context.talqin.settings, // chosen: shown at once
      builder: (context, _) => _MushafTiles(onChosen: onChosen));
}

class _MushafTiles extends StatelessWidget {
  final VoidCallback? onChosen;
  const _MushafTiles({this.onChosen});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.talqin;
    final c = context.colors;
    final chosen = reviewMushaf(s);
    Widget tile(MushafKind kind, IconData icon, String title) {
      final on = chosen == kind;
      return Expanded(
        child: Material(
          color: on ? c.primarySoft : c.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: on ? c.primary : c.line, width: on ? 1.6 : 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: ValueKey('revMushaf-${kind.name}'),
            onTap: () {
              s.settings.reviewMushaf = kind.name;
              // the text in the Maghribi dabt, as a plan chosen so sets it
              if (kind == MushafKind.font && s.settings.quranScript != 'maghribi') s.settings.quranScript = 'maghribi';
              onChosen?.call();
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(icon, size: 26, color: on ? c.primary : c.soft),
                const SizedBox(height: 6),
                Text(title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 13.5, fontWeight: FontWeight.w700, color: on ? c.primaryText : c.text, height: 1.35)),
                const SizedBox(height: 5),
                CountBadge(kind, on: on),
                if (kind == MushafKind.kfqc || kind == MushafKind.font) ...[
                  const SizedBox(height: 4),
                  CountBadge(kind, on: on, label: AppLocalizations.of(context).dabtMaghribi),
                ],
              ]),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(children: [
        if (maarifahOn) ...[tile(MushafKind.maarifah, Icons.menu_book_rounded, t.readingImages), const SizedBox(width: 8)],
        tile(MushafKind.warsh6236, Icons.chrome_reader_mode_rounded, t.mushafWarsh6236),
        const SizedBox(width: 8),
        tile(MushafKind.kfqc, Icons.import_contacts_rounded, t.mushafKfqcShort),
        const SizedBox(width: 8),
        if (shathiliOn) ...[tile(MushafKind.shathili, Icons.auto_stories_rounded, t.mushafShathili), const SizedBox(width: 8)],
        tile(MushafKind.font, Icons.article_rounded, t.readingMaghribi),
      ]),
    );
  }
}

class _ItemRow extends StatelessWidget {
  final ReviewItem item;
  final String today;
  final bool undo; // reviewed today: can be taken back
  const _ItemRow({required this.item, required this.today, this.undo = false});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    final i = item;
    final late = i.due == null ? 0 : dateOf(today).difference(dateOf(i.due!)).inDays;
    final index = s.library.index;
    final title = _itemTitle(context, index, i);
    // a part of a hizb: which one
    final hizb = i.kind == 'far' && index != null && wholeDivisions(index, i.parts) == null
        ? index.hizbOf(index.firstWord(i.parts.first.sura, i.parts.first.from) ?? 0)
        : null;
    final subtitle = [
      if (hizb != null) t.hizbN(hizb),
      if (i.done) t.reviewedToday else if (i.weak) t.revWeak else if (late > 0) t.reviewLate(late) else t.revNotYet,
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      // plain (the card on top is the green one): a part of the list
      child: Material(
        color: i.done ? c.cardHigh : c.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: c.line)),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 8, 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(
                    i.done ? Icons.check_circle_rounded : (i.weak ? Icons.push_pin_rounded : Icons.replay_rounded),
                    size: 20,
                    color: i.done ? c.soft : c.primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.text, height: 1.4)),
                  if (subtitle.isNotEmpty)
                    Text(subtitle,
                        style: TextStyle(
                            fontSize: 12, color: i.done ? c.soft : (late > 0 || i.weak ? c.warnText : c.primaryText))),
                ]),
              ),
              if (undo)
                TextButton.icon(
                  key: ValueKey('undo${i.key}'),
                  style: _small,
                  onPressed: () => _undo(context),
                  icon: const Icon(Icons.undo_rounded, size: 18),
                  label: Text(t.revUndo),
                ),
            ]),
            if (!i.done)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 26, top: 6),
                child: Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  FilledButton.tonalIcon(
                    key: ValueKey('recite${i.key}'),
                    style: _small,
                    onPressed: () => openReviewItem(context, i),
                    icon: const Icon(Icons.mic_rounded, size: 18),
                    label: Text(t.revRecite),
                  ),
                  TextButton.icon(
                    key: ValueKey('self${i.key}'),
                    style: _small,
                    onPressed: () => _self(context),
                    icon: const Icon(Icons.how_to_reg_rounded, size: 18),
                    label: Text(t.revSelf),
                  ),
                ]),
              ),
          ]),
        ),
      ),
    );
  }

  static final _small = ButtonStyle(
    visualDensity: VisualDensity.compact,
    minimumSize: const WidgetStatePropertyAll(Size(0, 38)),
    padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 14)),
  );

  /// Reviewed today taken back (a tap by mistake): to review again.
  Future<void> _undo(BuildContext context) async {
    final s = context.talqin;
    final index = s.library.index;
    if (index != null) await s.plans.unreviewFar(item.key, index: index);
  }

  /// Reviewed alone (with a teacher, in prayer), once they say so: as recited with no peek, without the stars' points.
  Future<void> _self(BuildContext context) async {
    final s = context.talqin;
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final index = s.library.index;
    if (index == null) return;
    final i = item;
    if (!await askYes(context, t.revSelfAsk(_itemTitle(context, index, i)), t.revSelfYes)) return;
    if (i.plan != null && i.lesson != null) {
      final own = s.plans.countOf?.call(i.plan!.mushaf) ?? index;
      await s.plans.reviewed(i.plan!, i.lesson!, fullStars, index: own, manual: true);
    } else {
      await s.plans.reviewedPart(i.kind, i.key, fullStars, index: index, manual: true);
    }
    messenger.showSnackBar(SnackBar(content: Text(t.revSelfDone), duration: const Duration(seconds: 2)));
  }
}

