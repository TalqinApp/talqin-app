// A new memorization plan: its way of memorizing last (before the ready plans), folded (a ready one, the reader's own,
// or one made now: way_screen.dart; its steps shown on the plan's first lesson), the Mushaf its lessons are learned in
// (when the page images are offered: Dar Al-Maarifah first), the reader's own plan (a surah and its ayahs, a juz,
// surahs or juzs from one to another, or pages from one to another; so many ayahs a day, never more than the ayahs
// chosen, so many pages a day (in the plan's Mushaf's pages), or done by a day: a challenge), and the ready plans
// folded at the bottom (a tap starts one: ready_plans_screen.dart); its button stays at the bottom. The reciter is
// chosen in the lesson itself. The same page changes a plan ([NewPlanScreen.planId]): its Mushaf, its practice and its
// pace (from the next lesson), and what the reader's own plan learns while no lesson of it is done. The numbers can be
// typed too.
import 'dart:convert';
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
import 'plans_screen.dart' show partsName, planTitle, showHowPlansWork;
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
  // the most to review on each: the plan's, else the reader's rule. The first plan: none chosen yet (the reader
  // chooses them); later ones start from the days already chosen
  late final Set<int> _reviewDays = _plan == null && context.talqin.plans.plans.isEmpty
      ? {1, 2, 3, 4, 5, 6, 7}
      : context.talqin.plans.hifz.weekdays.toSet();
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
  // a new plan: nothing chosen at first, each step the reader's own choice (the days: none for memorizing yet); what
  // is left to choose, in red once the button was pressed, the page scrolled to the first
  late final Set<String> _unset = _plan != null
      ? {}
      : {'mushaf', 'scope', 'sura', 'juz', 'fromSura', 'toSura', 'fromJuz', 'toJuz', 'hizb', 'fromHizb', 'toHizb', 'pace', 'way'};
  bool _flag = false;
  final Map<String, GlobalKey> _spots = {for (final k in ['mushaf', 'what', 'pace', 'way', 'days']) k: GlobalKey()};
  final _wayFold = ExpansibleController();
  final _chosenWay = GlobalKey(); // the way chosen: shown from its top once chosen
  /// The text as the plan's Mushaf counts its ayahs (the Warsh 6236 one: Kufan): what it learns is chosen so.
  QuranIndex get _index => context.talqin.plans.countOf?.call(_mushaf) ?? context.talqin.library.index!;
  late final List<int> _juzFirsts = juzFirstSurahs(context.talqin.library.index!); // each juz's first surah
  _Pace _pace = _Pace.ayahs;
  int _perDay = 5, _days = 7, _pagesPerDay = 1;
  final Map<MushafKind, WordBoxes> _boxes = {}; // the page-image Mushafs', once read: their pages
  // its lessons' Mushaf: at first the one the reader reads (Dar Al-Maarifah's pages when offered and never chosen)
  late String _mushaf = _plan?.mushaf ?? context.talqin.mushafs.chosen.name;
  // the text's dabt (Maghribi, the font Mushaf's only one now): set as the plan is saved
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

  /// What to memorize, not all chosen yet: its kind, or what of it (a surah; a juz, hizb or surah to begin or end with).
  bool get _whatUnset =>
      _unset.contains('scope') ||
      switch (_scope) {
        Scope.surah => _unset.contains('sura'),
        Scope.juz => _unset.contains('juz'),
        Scope.surahs => _unset.contains('fromSura') || _unset.contains('toSura'),
        Scope.juzs => _unset.contains('fromJuz') || _unset.contains('toJuz'),
        Scope.hizb => _unset.contains('hizb'),
        Scope.hizbs => _unset.contains('fromHizb') || _unset.contains('toHizb'),
        Scope.pages => false,
      };

  /// The steps of a new plan still to choose, in the page's order (a day for memorizing at least).
  List<String> get _missing => [
        if (_unset.contains('mushaf')) 'mushaf',
        if (_free && _whatUnset) 'what',
        if (_unset.contains('pace')) 'pace',
        if (_unset.contains('way')) 'way',
        if (_plan == null && _reviewDays.length >= 7) 'days',
      ];

  /// A choice made: [key] no more to choose.
  void _set(String key) => _unset.remove(key);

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

  /// Saving or making the plan: a second tap meanwhile does nothing (no second plan, no second page closed).
  bool _busy = false;

  Future<void> _save() async {
    if (_busy) return;
    _busy = true;
    try {
      await _saving();
    } finally {
      _busy = false;
    }
  }

  Future<void> _saving() async {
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
    _keepReviewRule(context.talqin);
    if (mounted) context.pop();
  }

  /// Learned in the text: its dabt as chosen here, for the reader's text everywhere (one font for the app).
  void _keepScript(Services s) {
    final own = MushafKind.named(_mushaf) ?? MushafKind.font;
    if (!own.images && s.settings.quranScript != _script) s.settings.quranScript = _script;
  }

  Future<void> _create() async {
    // something left to choose: it in red, the page scrolled to the first (the way: opened)
    final missing = _missing;
    if (missing.isNotEmpty) {
      setState(() => _flag = true);
      if (missing.first == 'way') _wayFold.expand();
      final spot = _spots[missing.first]!.currentContext;
      if (spot != null) {
        await Scrollable.ensureVisible(spot,
            alignment: 0.02, duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic);
      }
      return;
    }
    if (_busy) return;
    _busy = true;
    try {
      await _make();
    } finally {
      _busy = false;
    }
  }

  Future<void> _make() async {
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
    if (p != null) _keepReviewRule(s);
    if (p != null && mounted) context.go('/plans');
  }

  /// The most to review on a review day: the reader's rule for their next plans.
  void _keepReviewRule(Services s) => s.settings.reviewMost = '${_reviewCap.count} ${_reviewCap.unit}';

  void _setAyahs(RangeValues v) => _choose(() => _ayahs = v);

  /// Another choice of what to learn: no more ayahs (or pages) a day than it has.
  void _choose(VoidCallback change) => setState(() {
        change();
        _perDay = min(_perDay, _chosen);
        _pagesPerDay = min(_pagesPerDay, _chosenPages);
      });

  /// A juz to choose: its number and its first surah.
  Widget _juzField(String label, String key, int value, ValueChanged<int> onChanged) => DropdownButtonFormField<int>(
        key: ValueKey(label),
        initialValue: _unset.contains(key) ? null : value,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: [
          for (var j = 1; j <= _juzFirsts.length; j++)
            DropdownMenuItem(
                value: j,
                child: Text('${AppLocalizations.of(context).juzN(j)} · ${context.surahName(_juzFirsts[j - 1])}')),
        ],
        onChanged: (v) {
          if (v != null) {
            _choose(() {
              _set(key);
              onChanged(v);
            });
          }
        },
      );

  /// A hizb to choose: its number and where it starts.
  Widget _hizbField(String label, String key, int value, ValueChanged<int> onChanged) => DropdownButtonFormField<int>(
        key: ValueKey(label),
        initialValue: _unset.contains(key) ? null : value,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: [
          for (var h = 1; h <= _index.hizbFirsts.length; h++)
            DropdownMenuItem(value: h, child: Text(hizbChoice(context, _index, h))),
        ],
        onChanged: (v) {
          if (v != null) {
            _choose(() {
              _set(key);
              onChanged(v);
            });
          }
        },
      );

  /// A surah to choose: its number and name.
  Widget _surahField(String label, String key, int value, ValueChanged<int> onChanged) => DropdownButtonFormField<int>(
        key: ValueKey(label),
        initialValue: _unset.contains(key) ? null : value,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: [
          for (var su = 1; su <= _index.surahCount; su++)
            DropdownMenuItem(value: su, child: Text('$su. ${context.surahName(su)}')),
        ],
        onChanged: (v) {
          if (v != null) {
            _choose(() {
              _set(key);
              onChanged(v);
            });
          }
        },
      );

  /// Everything chosen on the page, in a line: changed since it opened, leaving asks first.
  String _sig() => [
        _scope, _sura, _ayahs.start, _ayahs.end, _juz, _juzBack, _fromSura, _toSura, _fromJuz, _toJuz, _fromPage, //
        _toPage, _hizb, _hizbBack, _fromHizb, _toHizb, _pace, _perDay, _days, _pagesPerDay, jsonEncode(_method.toJson()),
        _mushaf, _script, (_reviewDays.toList()..sort()).join(','), _reviewCap.toJson().join(','), _unset.length,
      ].join(' ');
  late final String _opened = _sig();

  @override
  Widget build(BuildContext context) {
    _opened; // as it opened (its first frame)
    return UnsavedGuard(changed: !_busy && _sig() != _opened, child: Builder(builder: _page));
  }

  Widget _page(BuildContext context) {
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
    // a step left to choose, once the button was pressed: in red
    final missing = _flag ? _missing : const <String>[];
    bool red(String step) => missing.contains(step);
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
                  TourSpot('np.mushaf', child: Column(key: _spots['mushaf'], crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  PlanHeader(step: step('mushaf'), icon: Icons.menu_book_rounded, title: t.planMushaf, error: red('mushaf')),
                  // the page images, then the King Fahd text in its Maghribi dabt (as in a lesson's reading sheet):
                  // side by side
                  for (final (r, row) in _rows([
                    if (maarifahOn) _mushafTile(MushafKind.maarifah, Icons.menu_book_rounded, t.readingImages),
                    _mushafTile(MushafKind.warsh6236, Icons.chrome_reader_mode_rounded, t.mushafWarsh6236),
                    _mushafTile(MushafKind.kfqc, Icons.import_contacts_rounded, t.mushafKfqcShort),
                    if (shathiliOn) _mushafTile(MushafKind.shathili, Icons.auto_stories_rounded, t.mushafShathili),
                    _mushafTile(MushafKind.font, Icons.article_rounded, t.readingMaghribi, script: 'maghribi'),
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
                  if (_free) TourSpot('np.what', child: Column(key: _spots['what'], crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    PlanHeader(step: step('what'), icon: Icons.edit_note_rounded, title: t.planWhat, error: red('what')),
                    SoftCard(
                      borderColor: red('what') ? c.danger : null,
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
                            selected: {if (!_unset.contains('scope') && row.any((x) => x.$1 == _scope)) _scope},
                            onSelectionChanged: (v) {
                              if (v.isNotEmpty) {
                                _choose(() {
                                  _set('scope');
                                  _scope = v.first;
                                });
                              }
                            },
                          ),
                        ],
                        if (!_unset.contains('scope')) const SizedBox(height: 14),
                        if (!_unset.contains('scope'))
                        ...switch (_scope) {
                          Scope.surah => [
                              DropdownButtonFormField<int>(
                                initialValue: _unset.contains('sura') ? null : _sura,
                                isExpanded: true,
                                decoration: InputDecoration(labelText: t.planSurah),
                                items: [
                                  for (var su = 1; su <= index.surahCount; su++)
                                    DropdownMenuItem(value: su, child: Text('$su. ${context.surahName(su)}')),
                                ],
                                onChanged: (v) {
                                  if (v != null) _set('sura');
                                  _sura = v ?? _sura;
                                  _setAyahs(RangeValues(1, _count(_sura).toDouble()));
                                },
                              ),
                              if (!_unset.contains('sura')) ...[
                              const SizedBox(height: 12),
                              Text(t.planAyahsRange(_ayahs.start.round(), _ayahs.end.round()),
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.text)),
                              ],
                              if (!_unset.contains('sura') && _count(_sura) > 1)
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
                              _juzField(t.planJuz, 'juz', _juz, (v) => _juz = v),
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
                              _surahField(t.planFromSurah, 'fromSura', _fromSura, (v) => _fromSura = v),
                              const SizedBox(height: 12),
                              _surahField(t.planToSurah, 'toSura', _toSura, (v) => _toSura = v),
                            ],
                          Scope.juzs => [
                              _juzField(t.planFromJuz, 'fromJuz', _fromJuz, (v) => _fromJuz = v),
                              const SizedBox(height: 12),
                              _juzField(t.planToJuz, 'toJuz', _toJuz, (v) => _toJuz = v),
                            ],
                          Scope.hizb => [
                              _hizbField(t.planHizb, 'hizb', _hizb, (v) => _hizb = v),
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
                              _hizbField(t.planFromHizb, 'fromHizb', _fromHizb, (v) => _fromHizb = v),
                              const SizedBox(height: 12),
                              _hizbField(t.planToHizb, 'toHizb', _toHizb, (v) => _toHizb = v),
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
                        if (_scope != Scope.surah && !_whatUnset)
                          Padding(
                            padding: const EdgeInsets.only(top: 10, bottom: 6),
                            child: Text(
                                [t.ayahCount(_chosen), if (_scope == Scope.pages) t.mushafPages(_chosenPages)].join(' · '),
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.text)),
                          ),
                      ]),
                    ),
                  ])),
                  TourSpot('np.pace', child: Column(key: _spots['pace'], crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  PlanHeader(
                      error: red('pace'),
                      step: step('pace'),
                      icon: Icons.speed_rounded,
                      title: t.planHowMuch,
                      help: plan != null && plan.through > 0 ? t.planPaceKept : t.planHowMuchHelp,
                      inline: plan != null && plan.through > 0), // lessons done: what stays, said now
                  SoftCard(
                    borderColor: red('pace') ? c.danger : null,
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
                        emptySelectionAllowed: true,
                        selected: {if (!_unset.contains('pace')) _pace},
                        onSelectionChanged: (v) {
                          if (v.isNotEmpty) {
                            setState(() {
                              _set('pace');
                              _pace = v.first;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 6),
                      if (!_unset.contains('pace'))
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
                    anchor: _spots['way'],
                    step: step('way'),
                    icon: Icons.route_rounded,
                    title: t.planWay,
                    // none chosen yet: open, to choose one
                    subtitle: _unset.contains('way') ? t.chChooseOne : '${wayName(t, _method)} · ${waySummary(t, _method)}',
                    open: _unset.contains('way'),
                    controller: _wayFold,
                    error: red('way'),
                    children: [_ways()],
                  )),
                  // the days for memorizing, for all the plans: in sight, a tap changes them
                  TourSpot('np.days', child: Column(key: _spots['days'], crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  PlanHeader(
                      step: step('days'),
                      icon: Icons.event_available_rounded,
                      title: t.memDays,
                      help: t.memDaysHelp,
                      error: red('days')),
                  SoftCard(
                    borderColor: red('days') ? c.danger : null,
                    child: MemorizeDays(
                      warnNone: plan != null, // a new plan: none yet, to choose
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
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              // a new plan: what it will be, in a line (what, in how many lessons, done in about how many days)
              if (_summary(t) case final sum?)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(sum,
                      key: const ValueKey('planSummary'),
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.primaryText, height: 1.45)),
                ),
              // the last step's number on it
              TourSpot('np.go', child: FilledButton.icon(
                  onPressed: plan != null ? _save : _create,
                  icon: StepNumber(step('go'), size: 22, onColor: true),
                  label: Text(plan != null ? t.save : t.planCreate))),
            ]),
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

  /// A new plan in a line: what is memorized, in how many lessons, done in about how many days (from today, a lesson
  /// each memorizing day); a plan changed, or nothing chosen: null.
  String? _summary(AppLocalizations t) {
    if (_plan != null || _missing.isNotEmpty) return null;
    final parts = _parts;
    if (parts.isEmpty || _reviewDays.length >= 7) return null;
    final ayahs = parts.fold(0, (n, x) => n + x.ayahs);
    final lessons = _pace == _Pace.pages
        ? pageLessons(parts, min(_pagesPerDay, _chosenPages), _pageOf).length
        : lessonsOf(parts, _pace == _Pace.days ? perDayFor(ayahs, _days) : min(_perDay, _chosen)).length;
    if (lessons == 0) return null;
    var day = DateTime.now(), days = 0;
    for (var n = 0; n < lessons && days < 5000; days++, day = day.add(const Duration(days: 1))) {
      if (!_reviewDays.contains(day.weekday)) n++;
    }
    final what = partsName(context, parts, chosen: _chosenText, mushaf: _mushaf);
    return t.planSummary(what, t.planSumLessons(lessons), t.planSumDays(days));
  }

  /// The plan's first lesson as chosen now (a plan changed: the lesson it is at): its steps shown as an example.
  Lesson? get _example {
    final p = _plan;
    if (p != null && !_free) return p.current ?? p.lessons.lastOrNull;
    if (_whatUnset || _unset.contains('pace')) return null; // what, or how much a day, not chosen yet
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
    bool chosen(Method m) => !_unset.contains('way') && m.id == _method.id && m.sameWay(_method);
    // chosen: the page shows it from its top (the one open before it folded, it may have gone up)
    void choose(Method m) {
      setState(() {
        _set('way');
        _method = m;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final card = _chosenWay.currentContext;
        if (card != null && card.mounted) {
          Scrollable.ensureVisible(card, alignment: 0.02, duration: const Duration(milliseconds: 300), curve: Curves.easeOutCubic);
        }
      });
    }

    Future<void> make(Method from, {bool ready = false}) async {
      final m = await editWay(context, initial: from, index: _index, ready: ready);
      if (m != null && mounted) choose(m);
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
        // the plan's way is none of those listed (changed, or deleted)
        final own = !_unset.contains('way') && !listed.any(chosen);
        // the one chosen, opened: what it does, its steps on the plan's first lesson (what they chose to memorize, as
        // they change it; a word when that lesson is too short to be cut as the way asks), and its buttons
        Widget opened(Method m, List<Widget> buttons) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(wayHelp(t, m), style: TextStyle(fontSize: 13, color: c.text, height: 1.5)),
              if (example != null) ...[
                const SizedBox(height: 8),
                WayExample(
                    title: t.wayFirstLesson,
                    lesson: lessonTitle(context, example),
                    method: _method,
                    index: _index,
                    words: lessonWords(_index, example),
                    most: 6,
                    stepsKey: const ValueKey('way-steps')),
              ],
              Wrap(alignment: WrapAlignment.end, children: buttons),
            ]);
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (own)
            _WayCard(
              key: const ValueKey('way-plan'),
              anchor: _chosenWay,
              icon: wayIcon(_method),
              title: t.wayThisPlan,
              text: waySummary(t, _method),
              on: true,
              open: opened(_method, const []),
            ),
          // the ready ways, each as the reader may have changed it: who it suits, what sets it apart; the one chosen
          // opened (a change: from there)
          for (final m in ready)
            _WayCard(
              key: ValueKey('way-${m.id}'),
              icon: wayIcon(m),
              title: wayName(t, m),
              text: wayFor(t, m) ?? waySummary(t, m),
              tags: wayTags(t, m),
              on: chosen(m),
              anchor: chosen(m) ? _chosenWay : null,
              onTap: () => choose(m),
              open: opened(m, [
                TextButton.icon(
                    key: ValueKey('way-edit-${m.id}'),
                    onPressed: () => make(m, ready: true),
                    icon: const Icon(Icons.edit_rounded, size: 18),
                    label: Text(t.wayEditOwn)),
              ]),
            ),
          if (mine.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 10, 4, 4),
              child: Text(t.wayMine, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: c.text)),
            ),
          for (final m in mine)
            _WayCard(
              key: ValueKey('way-${m.id}'),
              icon: wayIcon(m),
              title: wayName(t, m),
              text: waySummary(t, m),
              on: chosen(m),
              anchor: chosen(m) ? _chosenWay : null,
              onTap: () => choose(m),
              open: opened(m, [
                TextButton.icon(
                    onPressed: () => make(m), icon: const Icon(Icons.edit_rounded, size: 18), label: Text(t.wayEditOwn)),
                TextButton.icon(
                    onPressed: () => delete(m),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: Text(t.planDelete)),
              ]),
            ),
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
    final on = !_unset.contains('mushaf') &&
        (own.offered ? own : MushafKind.warsh6236) == kind &&
        (script == null || script == _script);
    final red = _flag && _unset.contains('mushaf'); // left to choose, the button pressed
    return Material(
      color: on ? c.primarySoft : c.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: on ? c.primary : (red ? c.danger : c.line), width: on || red ? 1.6 : 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => setState(() {
          _set('mushaf');
          final from = _index;
          _mushaf = kind.name;
          if (script != null) _script = script;
          // counted otherwise there (the Warsh 6236 Mushaf: Kufan): the same words, as its ayahs are numbered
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
            if (kind == MushafKind.kfqc || kind == MushafKind.font) ...[
              const SizedBox(height: 4),
              CountBadge(kind, on: on, label: AppLocalizations.of(context).dabtMaghribi),
            ],
          ]),
        ),
      ),
    );
  }
}

/// A way to choose: its icon, its name, who it suits (or its numbers) and what sets it apart; a check and a green
/// border when chosen, and then [open] under it (what it does, its steps, its buttons).
class _WayCard extends StatelessWidget {
  final IconData icon;
  final String title, text;
  final List<String> tags;
  final bool on;
  final VoidCallback? onTap;
  final Widget? open;
  final Key? anchor; // the one chosen: found to be scrolled to
  const _WayCard(
      {super.key,
      this.anchor,
      required this.icon,
      required this.title,
      required this.text,
      this.tags = const [],
      required this.on,
      this.onTap,
      this.open});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      key: anchor,
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: on ? c.primarySoft : c.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: on ? c.primary : c.line, width: on ? 1.6 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 12, 12),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: on ? c.primary : c.primarySoft, shape: BoxShape.circle),
                  child: Icon(icon, size: 21, color: on ? c.onPrimary : c.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(title,
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: on ? c.primaryText : c.text)),
                    const SizedBox(height: 2),
                    Text(text, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.45)),
                    if (tags.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(spacing: 6, runSpacing: 4, children: [
                        for (final tag in tags)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: on ? c.card : c.primarySoft,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(tag,
                                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: c.primaryText)),
                          ),
                      ]),
                    ],
                  ]),
                ),
                const SizedBox(width: 6),
                Icon(on ? Icons.check_circle_rounded : Icons.radio_button_off_rounded,
                    size: 22, color: on ? c.primary : c.faint),
              ]),
            ),
          ),
          if (on && open != null)
            Padding(padding: const EdgeInsets.fromLTRB(12, 0, 12, 4), child: open!),
        ]),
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
  final bool error; // left to choose: in red
  final Key? anchor; // found from outside (to be scrolled to)
  const FoldedCard(
      {super.key,
      this.error = false,
      this.anchor,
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
            style: TextStyle(
                fontSize: 15, fontWeight: FontWeight.w700, color: error ? c.danger : (tinted ? c.primaryText : c.text))),
        subtitle: Text(subtitle, style: TextStyle(fontSize: 12.5, color: error ? c.danger : c.soft)),
        iconColor: tinted ? c.primary : null,
        collapsedIconColor: tinted ? c.primary : null,
        childrenPadding: const EdgeInsets.fromLTRB(12, 0, 4, 12),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        initiallyExpanded: open,
        controller: controller,
        children: children,
      ),
    );
    if (!tinted) return SoftCard(key: anchor, padding: EdgeInsets.zero, borderColor: error ? c.danger : null, child: tile);
    return Material(
      key: anchor,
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
  final bool warnNone; // none: said (a new plan's are to choose: not)
  const MemorizeDays({super.key, required this.on, required this.onChanged, this.warnNone = true});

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
      if (on.isEmpty && warnNone) ...[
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
  final bool error; // left to choose: in red
  const PlanHeader(
      {super.key, required this.icon, this.step, required this.title, this.help, this.inline = false, this.error = false});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = AppLocalizations.of(context);
    final name =
        Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: error ? c.danger : c.text, height: 1.3));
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
