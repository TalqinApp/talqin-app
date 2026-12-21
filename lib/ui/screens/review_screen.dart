// The review of what the reader memorized (hifz.dart), as a hafiz reviews: today's (the recent past as it comes due,
// the distant past's share), what they memorized (from their plans, and what they add), how much a day, the days for
// review only. Each part recited from memory (the lesson page), or marked as reviewed alone (with a teacher, in prayer).
// Numbered steps, and (?) for how it works. On the dashboard: ReviewCard.
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';

import '../../data/hifz.dart';
import '../../data/library.dart' show PageMap, QuranIndex;
import '../../data/mushafs.dart' show MushafKind;
import '../../data/plans.dart';
import '../../data/stats.dart' show dateOf, dayOf;
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../plan_ui.dart' show reviewMostText, weekOrder, weekdayName;
import '../theme.dart';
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
  const ReviewCard({super.key});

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
    // opened or folded (also as the card is first built: after that frame)
    _setup.addListener(() => SchedulerBinding.instance.addPostFrameCallback((_) {
          if (mounted && _open != _setup.isExpanded) setState(() => _open = _setup.isExpanded);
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
        listenable: Listenable.merge([s.account, s.plans, s.library]),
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
          return ListView(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              if (r.empty) ...[
                Note(kind: NoteKind.info, icon: Icons.menu_book_rounded, child: Text(t.revStartHelp)),
                const SizedBox(height: 12),
              ],
              FoldedCard(
                key: const ValueKey('revSetup'),
                icon: Icons.tune_rounded,
                title: t.revSetup,
                subtitle: setup,
                open: r.empty,
                controller: _setup,
                children: [
                  ..._mine(context, index, r, 1),
                  ..._amount(context, r, 2),
                  ..._days(context, 3),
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
              ),
              // today's review once the setup is saved (folded): as steps, the setup first
              if (!r.empty && !_open) ..._today(context, index, r, today),
            ],
          );
        },
      ),
    );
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
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: c.soft, letterSpacing: 0.2)),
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
    return [
      const SizedBox(height: 16),
      card,
      if (!r.rest) ...[
        label(t.revNear),
        if (r.near.isEmpty)
          _Quiet(t.revNearNone)
        else
          for (final i in r.near) _ItemRow(item: i, today: today),
        label(t.revFar),
        if (r.farAyahs.isEmpty)
          _Quiet(t.revFarNone)
        else ...[
          if (r.farDone) ...[
            Note(kind: NoteKind.success, icon: Icons.task_alt_rounded, child: Text(t.revFarDone)),
            const SizedBox(height: 8),
          ],
          for (final i in r.far) _ItemRow(item: i, today: today),
          if (r.more.isNotEmpty) ...[
            help(t.revFarMore),
            for (final i in r.more) _ItemRow(item: i, today: today),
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
                  onPressed: () => s.plans.removeMemorized(id),
                  icon: Icon(Icons.close_rounded, size: 20, color: c.faint)),
            ]),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const ValueKey('revAdd'),
            onPressed: () => _add(context, index),
            icon: const Icon(Icons.add_rounded),
            label: Text(t.revMineAdd),
          ),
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

  /// Adding what they memorized: the whole Quran, juzs, hizbs or surahs, from one to another; lately, or long ago.
  Future<void> _add(BuildContext context, QuranIndex index) async {
    final added = await showSheet<(List<Part>, bool)>(context, builder: (_) => _AddSheet(index: index));
    if (added != null) await s.plans.addMemorized(added.$1, recent: added.$2);
  }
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
  final m = _divisions[index] ??= {
    for (final (kind, n, of) in [('juz', 30, juzParts), ('hizb', 60, hizbParts)])
      kind: [
        for (var d = 1; d <= n; d++)
          if (of(index, d, d) case final ps when ps.isNotEmpty)
            ((ps.first.sura, ps.first.from), (ps.last.sura, ps.last.to), ps.fold(0, (x, p) => x + p.ayahs)),
      ],
  };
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
        child: Text(text, style: TextStyle(fontSize: 13, color: context.colors.faint)),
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

/// A part opened to be recited from memory: a plan's lesson, or a part of what the reader memorized.
void openReviewItem(BuildContext context, ReviewItem i) {
  if (i.plan != null && i.lesson != null) {
    context.push('/plans/${i.plan!.id}/review/${i.lesson!.index}');
  } else {
    context.push(Uri(path: '/review/recite', queryParameters: {'kind': i.kind, 'key': i.key}).toString());
  }
}

class _ItemRow extends StatelessWidget {
  final ReviewItem item;
  final String today;
  const _ItemRow({required this.item, required this.today});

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

  /// Reviewed alone (with a teacher, in prayer): as recited with no peek, without the stars' points.
  Future<void> _self(BuildContext context) async {
    final s = context.talqin;
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final index = s.library.index;
    if (index == null) return;
    final i = item;
    if (i.plan != null && i.lesson != null) {
      final own = s.plans.countOf?.call(i.plan!.mushaf) ?? index;
      await s.plans.reviewed(i.plan!, i.lesson!, fullStars, index: own, manual: true);
    } else {
      await s.plans.reviewedPart(i.kind, i.key, fullStars, index: index, manual: true);
    }
    messenger.showSnackBar(SnackBar(content: Text(t.revSelfDone), duration: const Duration(seconds: 2)));
  }
}

/// What to add: the whole Quran, juzs, hizbs or surahs (from one to another), memorized lately or long ago.
class _AddSheet extends StatefulWidget {
  final QuranIndex index;
  const _AddSheet({required this.index});

  @override
  State<_AddSheet> createState() => _AddSheetState();
}

class _AddSheetState extends State<_AddSheet> {
  String _kind = 'whole';
  int _from = 1, _to = 1;
  bool _recent = false;
  // pages: those of the Mushaf the reader reads (a page-image Mushaf's own, once read), as it counts its ayahs
  late final String _mushaf = context.talqin.mushafs.chosen.name;
  PageMap? _imagePages;

  @override
  void initState() {
    super.initState();
    final kind = MushafKind.named(_mushaf);
    if (kind != null && kind.images) {
      context.talqin.mushafs.loadBoxes(kind).then((b) {
        if (mounted && b != null) setState(() => _imagePages = b.pages);
      });
    }
  }

  QuranIndex get _own => context.talqin.plans.countOf?.call(_mushaf) ?? widget.index;
  PageMap get _pages => _imagePages ?? _own.fontPages;

  int get _most => switch (_kind) { 'juz' => 30, 'hizb' => 60, 'page' => _pages.pageCount, _ => widget.index.surahCount };

  /// The ayahs chosen, as the text counts them.
  List<Part> get _parts {
    final index = widget.index;
    final a = _from <= _to ? _from : _to, b = _from <= _to ? _to : _from;
    if (_kind == 'page') {
      final own = _own, parts = pageParts(own, pagesOf(own, _pages), a, b);
      return own == index ? parts : recount(parts, own, index);
    }
    return switch (_kind) {
      'juz' => juzParts(index, a, b),
      'hizb' => hizbParts(index, a, b),
      'surah' => surahParts(index, a, b),
      _ => surahParts(index, 1, index.surahCount),
    };
  }

  /// The surah a page of the reader's Mushaf begins with.
  String _pageSurah(int page) => context.surahName(_own.q.sura[_pages.pageFirst[(page - 1).clamp(0, _pages.pageCount - 1)]]);

  String _name(int n) {
    final t = AppLocalizations.of(context);
    return switch (_kind) {
      'juz' => t.juzN(n),
      'hizb' => t.hizbN(n),
      _ => '$n · ${context.surahName(n)}',
    };
  }

  Widget _pick(String label, int value, ValueChanged<int> onChanged) => DropdownButtonFormField<int>(
        key: ValueKey('$_kind$label'),
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: [for (var n = 1; n <= _most; n++) DropdownMenuItem(value: n, child: Text(_name(n), overflow: TextOverflow.ellipsis))],
        onChanged: (v) {
          if (v != null) setState(() => onChanged(v));
        },
      );

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Text(t.revAddTitle, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: c.text)),
        const SizedBox(height: 14),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final (k, label) in [
            ('whole', t.revAddWhole),
            ('juz', t.revAddJuzs),
            ('hizb', t.revAddHizbs),
            ('surah', t.revAddSurahs),
            ('page', t.revAddPages),
          ])
            ChoiceChip(
              key: ValueKey('add$k'),
              label: Text(label),
              selected: _kind == k,
              showCheckmark: false,
              onSelected: (_) => setState(() {
                _kind = k;
                _from = 1;
                _to = 1;
              }),
            ),
        ]),
        if (_kind == 'page') ...[
          const SizedBox(height: 8),
          PlanCount(
              key: const ValueKey('addFromPage'),
              label: '${t.planFromPage} · ${_pageSurah(_from)}',
              value: _from,
              min: 1,
              max: _most,
              onChanged: (v) => setState(() => _from = v)),
          PlanCount(
              key: const ValueKey('addToPage'),
              label: '${t.planToPage} · ${_pageSurah(_to)}',
              value: _to,
              min: 1,
              max: _most,
              onChanged: (v) => setState(() => _to = v)),
        ] else if (_kind != 'whole') ...[
          const SizedBox(height: 14),
          _pick(t.revFrom, _from, (v) => _from = v),
          const SizedBox(height: 10),
          _pick(t.revTo, _to, (v) => _to = v),
        ],
        const SizedBox(height: 18),
        Text(t.revAddWhen, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.text)),
        const SizedBox(height: 8),
        RadioGroup<bool>(
          groupValue: _recent,
          onChanged: (v) => setState(() => _recent = v ?? false),
          child: Column(children: [
            RadioListTile<bool>(
              key: const ValueKey('addLong'),
              value: false,
              contentPadding: EdgeInsets.zero,
              title: Text(t.revMineLong),
              subtitle: Text(t.revAddLongHelp),
            ),
            RadioListTile<bool>(
              key: const ValueKey('addRecent'),
              value: true,
              contentPadding: EdgeInsets.zero,
              title: Text(t.revMineRecent),
              subtitle: Text(t.revAddRecentHelp),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        FilledButton(
          key: const ValueKey('addDone'),
          onPressed: () => Navigator.pop(context, (_parts, _recent)),
          child: Text(t.revAddButton),
        ),
      ]),
    );
  }
}
