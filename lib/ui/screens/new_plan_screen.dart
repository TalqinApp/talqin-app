// A new memorization plan: its way of memorizing last (before the ready plans), folded (a ready one, the reader's own,
// or one made now: way_screen.dart; its steps shown on the plan's first lesson), the Mushaf its lessons are learned in
// (when the page images are offered: Dar Al-Maarifah first), the reader's own plan (a surah and its ayahs, a juz,
// surahs or juzs from one to another, or pages from one to another; so many ayahs a day, never more than the ayahs
// chosen, so many pages a day (in the plan's Mushaf's pages), or done by a day: a challenge), and the ready plans
// folded at the bottom (a tap starts one: ready_plans_screen.dart); its button stays at the bottom. The reciter is
// chosen in the lesson itself. The same page changes a plan ([NewPlanScreen.planId]): its Mushaf, its practice and its
// pace (from the next lesson), and what the reader's own plan learns while no lesson of it is done. The numbers can be
// typed too.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../data/library.dart';
import '../../data/methods.dart';
import '../../data/mushafs.dart';
import '../../data/plans.dart';
import '../../data/stats.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../challenge_ui.dart' show hizbChoice;
import '../plan_ui.dart' show weekdayName, weekOrder;
import '../theme.dart';
import '../tour.dart';
import '../way_ui.dart';
import '../widgets/common.dart';
import '../widgets/lesson_text.dart' show lessonWords;
import 'plans_screen.dart' show planTitle, showHowPlansWork;
import 'lesson_screen.dart' show lessonTitle;
import 'ready_plans_screen.dart';
import 'way_screen.dart';

/// How a plan's lessons are measured: ayahs a lesson, pages a lesson, or all done by a day (a challenge).
enum _Pace { ayahs, pages, days }

class NewPlanScreen extends StatefulWidget {
  final String? planId; // a plan to change (else a new one)
  const NewPlanScreen({super.key, this.planId});

  @override
  State<NewPlanScreen> createState() => _NewPlanScreenState();
}

class _NewPlanScreenState extends State<NewPlanScreen> {
  late final Plan? _plan = widget.planId == null ? null : context.talqin.plans.byId(widget.planId!);
  // the days with no new lesson (the others: the days for memorizing): one choice for all the plans, kept on saving;
  // the most to review on each: the plan's, else the reader's rule
  late final Set<int> _reviewDays = context.talqin.plans.hifz.weekdays.toSet();
  late final ReviewCap _reviewCap = _plan != null && _plan.reviewWeekdays.isNotEmpty
      ? _plan.reviewCap
      : () {
          final kept = context.talqin.settings.reviewMost.split(' ');
          return ReviewCap.fromJson(kept.length == 2 ? [int.tryParse(kept[0]) ?? 1, kept[1]] : null);
        }();
  // its way of memorizing (a new plan: the whole lesson, as the reader may have changed it)
  late Method _method = _plan?.method ?? context.talqin.plans.readyWays.first;
  // what the reader's own plan learns: a surah's ayahs, a juz or hizb (from its end, if chosen), or surahs, juzs or
  // hizbs from one to another
  Scope _scope = Scope.surah;
  int _sura = 67;
  late RangeValues _ayahs = RangeValues(1, _count(_sura).toDouble());
  int _juz = 30, _fromSura = 67, _toSura = 114, _fromJuz = 1, _toJuz = 3, _fromPage = 1, _toPage = 20;
  bool _juzBack = false;
  int _hizb = 60, _fromHizb = 1, _toHizb = 4;
  bool _hizbBack = false;
  /// The text as the plan's Mushaf counts its ayahs (the Shathili one: Kufan): what it learns is chosen so.
  QuranIndex get _index => context.talqin.plans.countOf?.call(_mushaf) ?? context.talqin.library.index!;
  late final List<int> _juzFirsts = juzFirstSurahs(context.talqin.library.index!); // each juz's first surah
  _Pace _pace = _Pace.ayahs;
  int _perDay = 5, _days = 7, _pagesPerDay = 1;
  final Map<MushafKind, WordBoxes> _boxes = {}; // the page-image Mushafs', once read: their pages
  // its lessons' Mushaf: at first the one the reader reads (Dar Al-Maarifah's pages when offered and never chosen)
  late String _mushaf = _plan?.mushaf ?? context.talqin.mushafs.chosen.name;
  // the text's dabt (Maghribi or Mashriqi): the reader's own for all the text, set as the plan is saved
  late String _script = context.talqin.settings.quranScript;

  @override
  void initState() {
    super.initState();
    // the page-image Mushaf's pages (its pages differ from the text's on a few ayat): pages are counted in the plan's
    for (final kind in imageMushafs.keys) {
      context.talqin.mushafs.loadBoxes(kind).then((b) {
        if (mounted && b != null) setState(() => _boxes[kind] = b);
      });
    }
    final p = _plan;
    if (p == null) return;
    // as the plan is now: its pace, a challenge's days left (today too)
    final scope = scopeOf(_index, p.parts, chosen: p.chosen);
    if (scope != null) {
      _scope = scope.scope;
      switch (scope.scope) {
        case Scope.surah:
          _sura = p.parts.first.sura;
          _ayahs = RangeValues(p.parts.first.from.toDouble(), p.parts.first.to.toDouble());
        case Scope.juz:
          _juz = scope.a;
          _juzBack = scope.back;
        case Scope.surahs:
          _fromSura = scope.a;
          _toSura = scope.b;
        case Scope.juzs:
          _fromJuz = scope.a;
          _toJuz = scope.b;
        case Scope.hizb:
          _hizb = scope.a;
          _hizbBack = scope.back;
        case Scope.hizbs:
          _fromHizb = scope.a;
          _toHizb = scope.b;
        case Scope.pages:
          _fromPage = scope.a;
          _toPage = scope.b;
      }
    }
    _perDay = p.perDay;
    _pace = p.days != null ? _Pace.days : (p.pages > 0 ? _Pace.pages : _Pace.ayahs);
    if (p.pages > 0) _pagesPerDay = p.pages;
    if (p.deadline != null) {
      // the days left; its time over, as many days as it had at first, from today (not all it has left in one day)
      final end = dateOf(p.deadline!), left = end.difference(dateOf(dayOf(DateTime.now()))).inDays + 1;
      _days = left >= 1 ? left : max(1, p.days ?? 1);
    } else if (p.days != null) {
      _days = p.days!; // not begun yet: its days still count from its first lesson
    }
  }

  int _count(int sura) => _index.ayahCount(sura);

  /// The pages of the Mushaf the plan is learned in (the text's own until the page images' are read).
  PageMap get _pageMap => _boxes[MushafKind.named(_mushaf)]?.pages ?? _index.fontPages;
  int Function(int sura, int ayah) get _pageOf => pagesOf(_index, _pageMap);

  /// The surah a page begins with (beside its number).
  String _pageSurah(int page) => context.surahName(_index.q.sura[_pageMap.pageFirst[page - 1]]);

  /// What it learns can be chosen: a new plan, or the reader's own (as it was chosen) with no lesson done yet.
  bool get _free {
    final p = _plan;
    return p == null || (p.preset == 'own' && p.through == 0 && scopeOf(_index, p.parts, chosen: p.chosen) != null);
  }

  /// The ayahs chosen, in the order they are learned.
  List<Part> get _parts => switch (_scope) {
        Scope.surah => [Part(_sura, _ayahs.start.round(), _ayahs.end.round())],
        Scope.juz => juzParts(_index, _juz, _juz, back: _juzBack),
        Scope.surahs => surahParts(_index, _fromSura, _toSura),
        Scope.juzs => juzParts(_index, _fromJuz, _toJuz),
        Scope.hizb => hizbParts(_index, _hizb, _hizb, back: _hizbBack),
        Scope.hizbs => hizbParts(_index, _fromHizb, _toHizb),
        Scope.pages => pageParts(_index, _pageOf, _fromPage, _toPage),
      };

  /// What was chosen, as the plan keeps it (to show it and change it as chosen).
  String get _chosenText => switch (_scope) {
        Scope.surah => scopeText(Scope.surah, _sura, _sura),
        Scope.juz => scopeText(Scope.juz, _juz, _juz, back: _juzBack),
        Scope.surahs => scopeText(Scope.surahs, _fromSura, _toSura),
        Scope.juzs => scopeText(Scope.juzs, _fromJuz, _toJuz),
        Scope.hizb => scopeText(Scope.hizb, _hizb, _hizb, back: _hizbBack),
        Scope.hizbs => scopeText(Scope.hizbs, _fromHizb, _toHizb),
        Scope.pages => scopeText(Scope.pages, _fromPage, _toPage),
      };

  /// Ayahs to learn (chosen, or left after the lessons kept): a lesson cannot have more.
  int get _chosen {
    final p = _plan;
    if (_free) return _parts.fold(0, (n, x) => n + x.ayahs);
    return max(1, p!.ayahs - [for (final l in p.lessons.take(p.through)) l.ayahs].fold(0, (a, b) => a + b));
  }

  /// Pages to learn (chosen, or left after the lessons kept): a lesson cannot have more.
  int get _chosenPages {
    final p = _plan;
    final parts = _free ? _parts : after(p!.parts, [for (final l in p.lessons.take(p.through)) l.ayahs].fold(0, (a, b) => a + b));
    return max(1, pageCountOf(parts, _pageOf));
  }

  Future<void> _save() async {
    await context.talqin.plans.edit(
      _plan!,
      parts: _free ? _parts : null,
      chosen: _free ? _chosenText : null,
      perDay: min(_perDay, _chosen),
      pages: _pace == _Pace.pages ? min(_pagesPerDay, _chosenPages) : 0,
      pageOf: _pageOf,
      days: _pace == _Pace.days ? _days : null,
      method: _method,
      mushaf: _mushaf,
      reviewWeekdays: _reviewDays,
      reviewCap: _reviewCap,
    );
    if (!mounted) return;
    _keepScript(context.talqin);
    await context.talqin.plans.setReviewWeekdays(_reviewDays); // for every plan
    if (!mounted) return;
    _keepReviewRule();
    if (mounted) context.pop();
  }

  /// Learned in the text: its dabt as chosen here, for the reader's text everywhere (one font for the app).
  void _keepScript(Services s) {
    final own = MushafKind.named(_mushaf) ?? MushafKind.font;
    if (!own.images && s.settings.quranScript != _script) s.settings.quranScript = _script;
  }

  Future<void> _create() async {
    final s = context.talqin;
    final p = await s.plans.add(
      preset: 'own',
      parts: _parts,
      chosen: _chosenText,
      perDay: min(_perDay, _chosen),
      pages: _pace == _Pace.pages ? min(_pagesPerDay, _chosenPages) : 0,
      pageOf: _pageOf,
      days: _pace == _Pace.days ? _days : null,
      reciter: s.settings.reciter,
      method: _method,
      mushaf: _mushaf,
      reviewWeekdays: _reviewDays,
      reviewCap: _reviewCap,
    );
    if (p != null) {
      _keepScript(s);
      await s.plans.setReviewWeekdays(_reviewDays); // for every plan
    }
    if (p != null) _keepReviewRule();
    if (p != null && mounted) context.go('/plans');
  }

  /// The most to review on a review day: the reader's rule for their next plans.
  void _keepReviewRule() => context.talqin.settings.reviewMost = '${_reviewCap.count} ${_reviewCap.unit}';

  void _setAyahs(RangeValues v) => _choose(() => _ayahs = v);

  /// Another choice of what to learn: no more ayahs (or pages) a day than it has.
  void _choose(VoidCallback change) => setState(() {
        change();
        _perDay = min(_perDay, _chosen);
        _pagesPerDay = min(_pagesPerDay, _chosenPages);
      });

  /// A juz to choose: its number and its first surah.
  Widget _juzField(String label, int value, ValueChanged<int> onChanged) => DropdownButtonFormField<int>(
        key: ValueKey(label),
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: [
          for (var j = 1; j <= _juzFirsts.length; j++)
            DropdownMenuItem(
                value: j,
                child: Text('${AppLocalizations.of(context).juzN(j)} · ${context.surahName(_juzFirsts[j - 1])}')),
        ],
        onChanged: (v) {
          if (v != null) _choose(() => onChanged(v));
        },
      );

  /// A hizb to choose: its number and where it starts.
  Widget _hizbField(String label, int value, ValueChanged<int> onChanged) => DropdownButtonFormField<int>(
        key: ValueKey(label),
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: [
          for (var h = 1; h <= _index.hizbFirsts.length; h++)
            DropdownMenuItem(value: h, child: Text(hizbChoice(context, _index, h))),
        ],
        onChanged: (v) {
          if (v != null) _choose(() => onChanged(v));
        },
      );

  /// A surah to choose: its number and name.
  Widget _surahField(String label, int value, ValueChanged<int> onChanged) => DropdownButtonFormField<int>(
        key: ValueKey(label),
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: [
          for (var su = 1; su <= _index.surahCount; su++)
            DropdownMenuItem(value: su, child: Text('$su. ${context.surahName(su)}')),
        ],
        onChanged: (v) {
          if (v != null) _choose(() => onChanged(v));
        },
      );

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final index = context.talqin.library.index!;
    final plan = _plan;
    if (widget.planId != null && plan == null) {
      // deleted meanwhile
      return Backdrop(child: Scaffold(backgroundColor: Colors.transparent, appBar: AppBar(actions: const [HomeButton()])));
    }
    // the page read in numbered steps, as shown: the practice, the Mushaf, what to memorize (while it can still be
    // chosen), how much each day, then the button
    final steps = ['mushaf', if (_free) 'what', 'pace', 'way', 'days', 'go'];
    int step(String s) => steps.indexOf(s) + 1;
    // its walk: making a plan (not changing one)
    return PageTour(
      id: 'newPlan',
      steps: plan == null ? _tour : (_) => const [],
      child: Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(plan != null ? t.planEdit : t.planNew), actions: [
          IconButton(
              tooltip: t.howPlansTitle,
              onPressed: () => showHowPlansWork(context),
              icon: const Icon(Icons.help_outline_rounded)),
          const HomeButton(),
        ]),
        // the page scrolls (more of it below: the reader is shown so); its button stays at the bottom, as on the plans
        // page
        body: Column(children: [
          Expanded(
            child: MoreBelow(
              builder: (scroll) => ListView(
                controller: scroll,
                scrollCacheExtent: keepBuilt, // each step there for the walk (scrolled to)
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                children: [
                  // the Mushaf its lessons are learned in (a ready plan's too)
                  // each step a part of the page's walk (lit whole: its title and its choices)
                  TourSpot('np.mushaf', child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  PlanHeader(step: step('mushaf'), icon: Icons.menu_book_rounded, title: t.planMushaf),
                  // the page images, then the King Fahd text in either dabt (the reader's one choice, as in a
                  // lesson's reading sheet): three in a row, two by two when there are four
                  for (final (r, row) in _rows([
                    if (maarifahOn) _mushafTile(MushafKind.maarifah, Icons.menu_book_rounded, t.readingImages),
                    _mushafTile(MushafKind.shathili, Icons.chrome_reader_mode_rounded, t.mushafShathili),
                    _mushafTile(MushafKind.font, Icons.article_rounded, t.readingMaghribi, script: 'maghribi'),
                    _mushafTile(MushafKind.font, Icons.article_rounded, t.readingMashriqi, script: 'mashriqi'),
                  ]).indexed) ...[
                    if (r > 0) const SizedBox(height: 8),
                    IntrinsicHeight(
                      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        for (final (i, tile) in row.indexed) ...[
                          if (i > 0) const SizedBox(width: 8),
                          Expanded(child: tile),
                        ],
                      ]),
                    ),
                  ],
                  ])),
                  if (_free) TourSpot('np.what', child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    PlanHeader(step: step('what'), icon: Icons.edit_note_rounded, title: t.planWhat),
                    SoftCard(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        // what to learn: a surah's ayahs, surahs from one to another or pages; a juz or a hizb,
                        // or juzs or hizbs from one to another (two rows, one choice)
                        for (final (i, row) in [
                          [(Scope.surah, t.planScopeSurah), (Scope.surahs, t.planScopeSurahs), (Scope.pages, t.planScopePages)],
                          [
                            (Scope.juz, t.planScopeJuz),
                            (Scope.juzs, t.planScopeJuzs),
                            (Scope.hizb, t.planScopeHizb),
                            (Scope.hizbs, t.planScopeHizbs),
                          ],
                        ].indexed) ...[
                          if (i > 0) const SizedBox(height: 8),
                          SegmentedButton<Scope>(
                            showSelectedIcon: false,
                            emptySelectionAllowed: true,
                            style: SegmentedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4)),
                            segments: [
                              // each on one line: a narrow phone makes the word a little smaller, never cuts it in two
                              for (final (scope, label) in row)
                                ButtonSegment(
                                  value: scope,
                                  label: FittedBox(
                                      fit: BoxFit.scaleDown, child: Text(label, maxLines: 1, softWrap: false)),
                                ),
                            ],
                            selected: {if (row.any((x) => x.$1 == _scope)) _scope},
                            onSelectionChanged: (v) {
                              if (v.isNotEmpty) _choose(() => _scope = v.first);
                            },
                          ),
                        ],
                        const SizedBox(height: 14),
                        ...switch (_scope) {
                          Scope.surah => [
                              DropdownButtonFormField<int>(
                                initialValue: _sura,
                                isExpanded: true,
                                decoration: InputDecoration(labelText: t.planSurah),
                                items: [
                                  for (var su = 1; su <= index.surahCount; su++)
                                    DropdownMenuItem(value: su, child: Text('$su. ${context.surahName(su)}')),
                                ],
                                onChanged: (v) {
                                  _sura = v ?? _sura;
                                  _setAyahs(RangeValues(1, _count(_sura).toDouble()));
                                },
                              ),
                              const SizedBox(height: 12),
                              Text(t.planAyahsRange(_ayahs.start.round(), _ayahs.end.round()),
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.text)),
                              if (_count(_sura) > 1)
                                RangeSlider(
                                  values: _ayahs,
                                  min: 1,
                                  max: _count(_sura).toDouble(),
                                  divisions: _count(_sura) - 1,
                                  onChanged: (v) =>
                                      _setAyahs(RangeValues(v.start.roundToDouble(), v.end.roundToDouble())),
                                ),
                            ],
                          Scope.juz => [
                              _juzField(t.planJuz, _juz, (v) => _juz = v),
                              const SizedBox(height: 4),
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                value: _juzBack,
                                onChanged: (v) => _choose(() => _juzBack = v),
                                title: Text(t.planJuzBack, style: const TextStyle(fontSize: 14)),
                                subtitle: Text(t.planJuzBackHelp, style: TextStyle(fontSize: 12, color: c.soft)),
                              ),
                            ],
                          // from a later one to an earlier: going back (the short surahs first)
                          Scope.surahs => [
                              _surahField(t.planFromSurah, _fromSura, (v) => _fromSura = v),
                              const SizedBox(height: 12),
                              _surahField(t.planToSurah, _toSura, (v) => _toSura = v),
                            ],
                          Scope.juzs => [
                              _juzField(t.planFromJuz, _fromJuz, (v) => _fromJuz = v),
                              const SizedBox(height: 12),
                              _juzField(t.planToJuz, _toJuz, (v) => _toJuz = v),
                            ],
                          Scope.hizb => [
                              _hizbField(t.planHizb, _hizb, (v) => _hizb = v),
                              const SizedBox(height: 4),
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                value: _hizbBack,
                                onChanged: (v) => _choose(() => _hizbBack = v),
                                title: Text(t.planHizbBack, style: const TextStyle(fontSize: 14)),
                                subtitle: Text(t.planJuzBackHelp, style: TextStyle(fontSize: 12, color: c.soft)),
                              ),
                            ],
                          Scope.hizbs => [
                              _hizbField(t.planFromHizb, _fromHizb, (v) => _fromHizb = v),
                              const SizedBox(height: 12),
                              _hizbField(t.planToHizb, _toHizb, (v) => _toHizb = v),
                            ],
                          // from a later page to an earlier: going back, as the juzs
                          Scope.pages => [
                              PlanCount(
                                  key: const ValueKey('fromPage'),
                                  label: '${t.planFromPage} · ${_pageSurah(_fromPage)}',
                                  value: _fromPage,
                                  min: 1,
                                  max: _pageMap.pageCount,
                                  onChanged: (v) => _choose(() => _fromPage = v)),
                              PlanCount(
                                  key: const ValueKey('toPage'),
                                  label: '${t.planToPage} · ${_pageSurah(_toPage)}',
                                  value: _toPage,
                                  min: 1,
                                  max: _pageMap.pageCount,
                                  onChanged: (v) => _choose(() => _toPage = v)),
                            ],
                        },
                        // how many ayahs that is (a surah's: its range above)
                        if (_scope != Scope.surah)
                          Padding(
                            padding: const EdgeInsets.only(top: 10, bottom: 6),
                            child: Text(
                                [t.ayahCount(_chosen), if (_scope == Scope.pages) t.mushafPages(_chosenPages)].join(' · '),
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.text)),
                          ),
                      ]),
                    ),
                  ])),
                  TourSpot('np.pace', child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  PlanHeader(
                      step: step('pace'),
                      icon: Icons.speed_rounded,
                      title: t.planHowMuch,
                      help: plan != null && plan.through > 0 ? t.planPaceKept : t.planHowMuchHelp,
                      inline: plan != null && plan.through > 0), // lessons done: what stays, said now
                  SoftCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      if (!_free) ...[
                        // a ready plan, or lessons done: its ayahs stay
                        Text(planTitle(context, plan!),
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.text)),
                        const SizedBox(height: 8),
                      ],
                      SegmentedButton<_Pace>(
                        showSelectedIcon: false,
                        style: SegmentedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4)),
                        segments: [
                          for (final (pace, label) in [
                            (_Pace.ayahs, t.planByAyahs),
                            (_Pace.pages, t.planByPages),
                            (_Pace.days, t.planByDays),
                          ])
                            ButtonSegment(
                              value: pace,
                              label: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1, softWrap: false)),
                            ),
                        ],
                        selected: {_pace},
                        onSelectionChanged: (v) => setState(() => _pace = v.first),
                      ),
                      const SizedBox(height: 6),
                      ...switch (_pace) {
                        _Pace.days => [
                            PlanCount(
                                label: t.planDaysLabel,
                                value: _days,
                                min: 1,
                                max: 365,
                                onChanged: (v) => setState(() => _days = v)),
                          ],
                        // no more pages a day than the pages chosen; a lesson stays in its surah
                        _Pace.pages => [
                            PlanCount(
                                label: t.planPagesLabel,
                                value: min(_pagesPerDay, _chosenPages),
                                min: 1,
                                max: min(20, _chosenPages),
                                onChanged: (v) => setState(() => _pagesPerDay = v)),
                            Text(t.planPagesHelp, style: TextStyle(fontSize: 12, color: c.soft, height: 1.5)),
                          ],
                        // no more ayahs a day than the ayahs chosen
                        _Pace.ayahs => [
                            PlanCount(
                                label: t.planAyahsLabel,
                                value: min(_perDay, _chosen),
                                min: 1,
                                max: min(30, _chosen),
                                onChanged: (v) => setState(() => _perDay = v)),
                          ],
                      },
                    ]),
                  ),
                  ])),
                  // its way of memorizing, last: as most readers keep it, folded
                  const SizedBox(height: 16),
                  TourSpot('np.way', child: FoldedCard(
                    key: const ValueKey('way'),
                    step: step('way'),
                    icon: Icons.route_rounded,
                    title: t.planWay,
                    subtitle: '${wayName(t, _method)} · ${waySummary(t, _method)}',
                    children: [_ways()],
                  )),
                  // the days for memorizing, for all the plans: in sight, a tap changes them
                  TourSpot('np.days', child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  PlanHeader(step: step('days'), icon: Icons.event_available_rounded, title: t.memDays, help: t.memDaysHelp),
                  SoftCard(
                    child: MemorizeDays(
                      on: {for (var d = 1; d <= 7; d++) if (!_reviewDays.contains(d)) d},
                      onChanged: (on) => setState(() => _reviewDays
                        ..clear()
                        ..addAll([for (var d = 1; d <= 7; d++) if (!on.contains(d)) d])),
                    ),
                  ),
                  ])),
                  // the ready plans, folded at the bottom, apart from making one's own (a line, "or"; a tinted card
                  // of their own): a tap starts one
                  if (plan == null) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 26, 4, 14),
                      child: Row(children: [
                        Expanded(child: Divider(color: c.line, thickness: 1)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(t.planOrReady,
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.soft)),
                        ),
                        Expanded(child: Divider(color: c.line, thickness: 1)),
                      ]),
                    ),
                    TourSpot('np.ready', child: FoldedCard(
                      key: const ValueKey('ready'),
                      icon: Icons.auto_awesome_rounded,
                      title: t.planReady,
                      subtitle: t.planReadyHelp,
                      tinted: true,
                      children: [
                        ReadyPlans(mushaf: _mushaf),
                      ],
                    )),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 12 + MediaQuery.paddingOf(context).bottom),
            child: SizedBox(
              width: double.infinity,
              // the last step's number on it
              child: TourSpot('np.go', child: FilledButton.icon(
                  onPressed: plan != null ? _save : _create,
                  icon: StepNumber(step('go'), size: 22, onColor: true),
                  label: Text(plan != null ? t.save : t.planCreate))),
            ),
          ),
        ]),
      ),
      ),
    );
  }

  /// Making a plan, its walk: the steps in order, the way of memorizing, the button.
  List<TourStep> _tour(BuildContext context) {
    final t = AppLocalizations.of(context);
    return [
      TourStep('np.mushaf', t.planMushaf, t.tourNpMushafText),
      TourStep('np.what', t.planWhat, t.tourNpWhatText),
      TourStep('np.pace', t.planHowMuch, t.tourNpPaceText),
      TourStep('np.way', t.planWay, t.tourNpWayText),
      TourStep('np.days', t.memDays, t.tourNpDaysText),
      TourStep('np.ready', t.planReady, t.tourNpReadyText),
      TourStep('np.go', t.planCreate, t.tourNpGoText),
    ];
  }

  /// The plan's first lesson as chosen now (a plan changed: the lesson it is at): its steps shown as an example.
  Lesson? get _example {
    final p = _plan;
    if (p != null && !_free) return p.current ?? p.lessons.lastOrNull;
    final parts = _parts;
    if (parts.isEmpty) return null;
    if (_pace == _Pace.pages) {
      final first = pageLessons(parts, min(_pagesPerDay, _chosenPages), _pageOf).firstOrNull;
      return first == null ? null : Lesson(0, first.sura, first.from, first.to);
    }
    final ayahs = parts.fold(0, (n, x) => n + x.ayahs);
    return lessonsOf(parts, _pace == _Pace.days ? perDayFor(ayahs, _days) : min(_perDay, _chosen)).firstOrNull;
  }

  /// The ways to choose from: the ready ones, the reader's own (changed or deleted here), the plan's own when it is
  /// none of them; a new one made (from the one chosen); the one chosen's steps on the plan's first lesson.
  Widget _ways() {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    final example = _example;
    bool chosen(Method m) => m.id == _method.id && m.sameSteps(_method);
    Future<void> make(Method from, {bool ready = false}) async {
      final m = await editWay(context, initial: from, index: _index, ready: ready);
      if (m != null && mounted) setState(() => _method = m);
    }

    Future<void> delete(Method m) async {
      final yes = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(t.wayDeleteAsk(wayName(t, m))),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
            TextButton(onPressed: () => Navigator.pop(context, true), child: Text(t.planDelete)),
          ],
        ),
      );
      if (yes == true) await s.plans.removeMethod(m.id);
    }

    return ListenableBuilder(
      listenable: s.plans,
      builder: (context, _) {
        final mine = s.plans.methods, ready = s.plans.readyWays;
        final listed = [...ready, ...mine];
        final own = !listed.any(chosen); // the plan's way is none of those listed (changed, or deleted)
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (own) _WayTile(key: const ValueKey('way-plan'), title: t.wayThisPlan, text: waySummary(t, _method), on: true),
          // the ready ways, each as the reader may have changed it (a pencil: changed)
          for (final m in ready)
            _WayTile(
              key: ValueKey('way-${m.id}'),
              title: wayName(t, m),
              text: wayHelp(t, m),
              on: chosen(m),
              onTap: () => setState(() => _method = m),
              actions: [
                IconButton(
                    key: ValueKey('way-edit-${m.id}'),
                    tooltip: t.wayEditOwn,
                    onPressed: () => make(m, ready: true),
                    icon: Icon(Icons.edit_rounded, size: 20, color: c.soft)),
              ],
            ),
          if (mine.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 10, 4, 4),
              child: Text(t.wayMine, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.soft)),
            ),
          for (final m in mine)
            _WayTile(
              key: ValueKey('way-${m.id}'),
              title: wayName(t, m),
              text: waySummary(t, m),
              on: chosen(m),
              onTap: () => setState(() => _method = m),
              actions: [
                IconButton(
                    tooltip: t.wayEditOwn, onPressed: () => make(m), icon: Icon(Icons.edit_rounded, size: 20, color: c.soft)),
                IconButton(
                    tooltip: t.planDelete,
                    onPressed: () => delete(m),
                    icon: Icon(Icons.delete_outline_rounded, size: 20, color: c.soft)),
              ],
            ),
          // the one chosen: its steps on the plan's first lesson (what they chose to memorize, as they change it),
          // right under the ways; a word when that lesson is too short to be cut as the way asks
          if (example != null) ...[
            const SizedBox(height: 6),
            WayExample(
                title: t.wayFirstLesson,
                lesson: lessonTitle(context, example),
                method: _method,
                index: _index,
                words: lessonWords(_index, example),
                most: 6,
                stepsKey: const ValueKey('way-steps')),
          ],
          const SizedBox(height: 10),
          // a new way of their own: from the one chosen, its numbers changed
          OutlinedButton.icon(
            key: const ValueKey('way-new'),
            onPressed: () => make(_method.copyWith(id: '', name: '')),
            icon: const Icon(Icons.add_rounded),
            label: Text(t.wayNew),
          ),
        ]);
      },
    );
  }

  /// [tiles] in rows: three in one, four two by two.
  static List<List<Widget>> _rows(List<Widget> tiles) =>
      tiles.length <= 3 ? [tiles] : [for (var i = 0; i < tiles.length; i += 2) tiles.sublist(i, min(i + 2, tiles.length))];

  /// A Mushaf to learn in: its icon and name, tinted with a green border when chosen; the text's in [script]'s dabt.
  Widget _mushafTile(MushafKind kind, IconData icon, String title, {String? script}) {
    final c = context.colors;
    final own = MushafKind.named(_mushaf) ?? MushafKind.font;
    // a plan's Mushaf not offered now: learned in the text
    final on = (own.offered ? own : MushafKind.font) == kind && (script == null || script == _script);
    return Material(
      color: on ? c.primarySoft : c.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: on ? c.primary : c.line, width: on ? 1.6 : 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => setState(() {
          final from = _index;
          _mushaf = kind.name;
          if (script != null) _script = script;
          // counted otherwise there (the Shathili Mushaf: Kufan): the same words, as its ayahs are numbered
          final to = _index;
          if (from != to) {
            final r = recount([Part(_sura, _ayahs.start.round(), _ayahs.end.round())], from, to).firstOrNull;
            if (r != null) _ayahs = RangeValues(r.from.toDouble(), r.to.toDouble());
          }
          final n = _count(_sura).toDouble();
          _ayahs = RangeValues(_ayahs.start.clamp(1, n), _ayahs.end.clamp(1, n));
        }),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 26, color: on ? c.primary : c.soft),
            const SizedBox(height: 6),
            Text(title,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: on ? c.primaryText : c.text, height: 1.35)),
            const SizedBox(height: 5),
            CountBadge(kind, on: on), // how its ayahs are counted (the plan's lessons so)
          ]),
        ),
      ),
    );
  }
}

/// A way to choose: its name and what it does in a line, a check and a green border when chosen; [actions] at its end
/// (the reader's own: change, delete).
class _WayTile extends StatelessWidget {
  final String title, text;
  final bool on;
  final VoidCallback? onTap;
  final List<Widget> actions;
  const _WayTile({super.key, required this.title, required this.text, required this.on, this.onTap, this.actions = const []});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: on ? c.primarySoft : c.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: on ? c.primary : c.line, width: on ? 1.6 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 4, 10),
            child: Row(children: [
              Icon(on ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                  size: 22, color: on ? c.primary : c.faint),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title,
                      style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: on ? c.primaryText : c.text)),
                  Text(text, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.45)),
                ]),
              ),
              ...actions,
            ]),
          ),
        ),
      ),
    );
  }
}

/// A part of the page folded (opened by a tap): an icon, its name, a line under it, and what it holds.
class FoldedCard extends StatelessWidget {
  final IconData icon;
  final int? step; // its number on a page of numbered steps (in place of its icon)
  final String title, subtitle;
  final List<Widget> children;
  final bool tinted; // apart from the steps (the ready plans): green-tinted, its icon in a filled circle
  final bool open; // open at first
  final ExpansibleController? controller; // ...folded or opened from outside (a «save» in it)
  const FoldedCard(
      {super.key,
      required this.icon,
      this.step,
      required this.title,
      required this.subtitle,
      required this.children,
      this.tinted = false,
      this.open = false,
      this.controller});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tile = Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        leading: step != null
            ? StepNumber(step!, size: 28)
            : tinted
                ? Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle),
                    child: Icon(icon, size: 20, color: c.onPrimary),
                  )
                : Icon(icon, color: c.primary),
        title: Text(title,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: tinted ? c.primaryText : c.text)),
        subtitle: Text(subtitle, style: TextStyle(fontSize: 12.5, color: c.soft)),
        iconColor: tinted ? c.primary : null,
        collapsedIconColor: tinted ? c.primary : null,
        childrenPadding: const EdgeInsets.fromLTRB(12, 0, 4, 12),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        initiallyExpanded: open,
        controller: controller,
        children: children,
      ),
    );
    if (!tinted) return SoftCard(padding: EdgeInsets.zero, child: tile);
    return Material(
      color: c.primarySoft,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: c.primary.withValues(alpha: 0.45)),
      ),
      clipBehavior: Clip.antiAlias,
      child: tile,
    );
  }
}

/// The days of the week for memorizing ([on]), for all the plans: a chip a day, and what they come to.
class MemorizeDays extends StatelessWidget {
  final Set<int> on;
  final ValueChanged<Set<int>> onChanged;
  const MemorizeDays({super.key, required this.on, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Wrap(spacing: 6, runSpacing: 6, children: [
        for (final d in weekOrder(context))
          FilterChip(
            key: ValueKey('memorizeDay$d'),
            label: Text(weekdayName(context, d)),
            selected: on.contains(d),
            showCheckmark: false,
            onSelected: (yes) => onChanged(yes ? {...on, d} : ({...on}..remove(d))),
          ),
      ]),
      if (on.isEmpty) ...[
        const SizedBox(height: 10),
        Note(kind: NoteKind.warn, child: Text(t.memDaysNone)),
      ],
    ]);
  }
}

/// The days for memorizing in a few words: every day, none, or their names.
String memorizeDaysText(BuildContext context, Set<int> on) {
  final t = AppLocalizations.of(context);
  if (on.length == 7) return t.memDaysAll;
  if (on.isEmpty) return t.memDaysNone;
  return [for (final d in weekOrder(context)) if (on.contains(d)) weekdayName(context, d)].join('، ');
}

/// A section of the plan pages: an icon (or, on a page of numbered steps, its number), a clear title, and a line under
/// it.
class PlanHeader extends StatelessWidget {
  final IconData icon;
  final int? step;
  final String title;
  final String? help; // behind a (?) beside the title (the page kept short), or under it when [inline]
  final bool inline; // a short instruction, or something to know now: shown
  const PlanHeader({super.key, required this.icon, this.step, required this.title, this.help, this.inline = false});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = AppLocalizations.of(context);
    final name = Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.text, height: 1.3));
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 22, 2, 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (step != null)
          StepNumber(step!, size: 30)
        else
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(color: c.primarySoft, shape: BoxShape.circle),
            child: Icon(icon, size: 18, color: c.primary),
          ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (help == null || inline)
              name
            else
              // its (?) right beside it
              Row(children: [
                Flexible(child: name),
                IconButton(
                  tooltip: t.whatIsThis,
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 28),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text(title),
                      content: Text(help!, style: const TextStyle(height: 1.6)),
                      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(t.howPlansOk))],
                    ),
                  ),
                  icon: Icon(Icons.help_outline_rounded, size: 20, color: c.soft),
                ),
              ]),
            if (help != null && inline) Text(help!, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
          ]),
        ),
      ]),
    );
  }
}

/// A number to choose, with minus and plus, or typed (more than [max] is [max]; less than [min], or nothing, goes
/// back to the number as it was once the field is left).
class PlanCount extends StatefulWidget {
  final String label;
  final int value, min, max;
  final ValueChanged<int> onChanged;
  const PlanCount(
      {super.key, required this.label, required this.value, required this.min, required this.max, required this.onChanged});

  @override
  State<PlanCount> createState() => _PlanCountState();
}

class _PlanCountState extends State<PlanCount> {
  late final _text = TextEditingController(text: '${widget.value}');
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (_focus.hasFocus) {
        _text.selection = TextSelection(baseOffset: 0, extentOffset: _text.text.length); // typing replaces it
      } else if (int.tryParse(_text.text) != widget.value) {
        _show(widget.value);
      }
    });
  }

  @override
  void didUpdateWidget(PlanCount old) {
    super.didUpdateWidget(old);
    // changed by minus or plus (or kept under a new maximum)
    if (old.value != widget.value && int.tryParse(_text.text) != widget.value) _show(widget.value);
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _show(int v) =>
      _text.value = TextEditingValue(text: '$v', selection: TextSelection.collapsed(offset: '$v'.length));

  void _typed(String v) {
    final n = int.tryParse(v);
    if (n == null) return;
    if (n > widget.max) {
      _show(widget.max);
      widget.onChanged(widget.max);
    } else if (n >= widget.min) {
      widget.onChanged(n);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final value = widget.value;
    final none = OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none);
    return Row(children: [
      Expanded(child: Text(widget.label, style: TextStyle(fontSize: 14, color: c.text))),
      IconButton(
          onPressed: value > widget.min ? () => widget.onChanged(value - 1) : null,
          icon: const Icon(Icons.remove_circle_outline_rounded)),
      SizedBox(
        width: 52,
        child: TextField(
          controller: _text,
          focusNode: _focus,
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: c.text),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: c.cardHigh,
            contentPadding: const EdgeInsets.symmetric(vertical: 9),
            border: none,
            enabledBorder: none,
            focusedBorder: none.copyWith(borderSide: BorderSide(color: c.primary, width: 1.5)),
          ),
          onChanged: _typed,
          onTapOutside: (_) => _focus.unfocus(),
        ),
      ),
      IconButton(
          onPressed: value < widget.max ? () => widget.onChanged(value + 1) : null,
          icon: const Icon(Icons.add_circle_outline_rounded)),
    ]);
  }
}
