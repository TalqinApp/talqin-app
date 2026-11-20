// A new memorization plan: the Mushaf its lessons are learned in (when the page images are offered), the ready plans
// on top (a tap starts one: ready_plans_screen.dart), or the reader's own plan: a surah and its ayahs, so many a day
// (never more than the ayahs chosen) or done by a day (a challenge); the practice (how many times to listen and to
// repeat in each lesson) folded at the bottom. The reciter is chosen in the lesson itself. The same page changes a plan
// ([NewPlanScreen.planId]): its Mushaf, its practice and its pace (from the next lesson), and the surah and ayahs of the
// reader's own plan while no lesson of it is done. The numbers can be typed too.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../data/mushafs.dart';
import '../../data/plans.dart';
import '../../data/stats.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'plans_screen.dart' show planTitle, showHowPlansWork;
import 'ready_plans_screen.dart';

class NewPlanScreen extends StatefulWidget {
  final String? planId; // a plan to change (else a new one)
  const NewPlanScreen({super.key, this.planId});

  @override
  State<NewPlanScreen> createState() => _NewPlanScreenState();
}

class _NewPlanScreenState extends State<NewPlanScreen> {
  late final Plan? _plan = widget.planId == null ? null : context.talqin.plans.byId(widget.planId!);
  int _listens = 3, _repeats = 5;
  int _sura = 67;
  late RangeValues _ayahs = RangeValues(1, _count(_sura).toDouble());
  bool _byDays = false;
  int _perDay = 5, _days = 7;
  late String _mushaf = _plan?.mushaf ?? context.talqin.mushafs.chosen.name; // its lessons' Mushaf

  @override
  void initState() {
    super.initState();
    final p = _plan;
    if (p == null) return;
    // as the plan is now: its pace, a challenge's days left (today too)
    _listens = p.listens;
    _repeats = p.repeats;
    if (p.parts.length == 1) {
      _sura = p.parts.first.sura;
      _ayahs = RangeValues(p.parts.first.from.toDouble(), p.parts.first.to.toDouble());
    }
    _perDay = p.perDay;
    _byDays = p.deadline != null;
    if (p.deadline != null) {
      _days = max(1, dateOf(p.deadline!).difference(dateOf(dayOf(DateTime.now()))).inDays + 1);
    }
  }

  int _count(int sura) => context.talqin.library.index!.ayahCount(sura);

  /// The surah and its ayahs can be chosen: a new plan, or the reader's own with no lesson done yet.
  bool get _free {
    final p = _plan;
    return p == null || (p.preset == 'own' && p.parts.length == 1 && p.through == 0);
  }

  /// Ayahs to learn (chosen, or left after the lessons kept): a lesson cannot have more.
  int get _chosen {
    final p = _plan;
    if (_free) return _ayahs.end.round() - _ayahs.start.round() + 1;
    return max(1, p!.ayahs - [for (final l in p.lessons.take(p.through)) l.ayahs].fold(0, (a, b) => a + b));
  }

  Future<void> _save() async {
    await context.talqin.plans.edit(
      _plan!,
      parts: _free ? [Part(_sura, _ayahs.start.round(), _ayahs.end.round())] : null,
      perDay: min(_perDay, _chosen),
      days: _byDays ? _days : null,
      listens: _listens,
      repeats: _repeats,
      mushaf: _mushaf,
    );
    if (mounted) context.pop();
  }

  Future<void> _create() async {
    final s = context.talqin;
    final p = await s.plans.add(
      preset: 'own',
      parts: [Part(_sura, _ayahs.start.round(), _ayahs.end.round())],
      perDay: min(_perDay, _chosen),
      days: _byDays ? _days : null,
      reciter: s.settings.reciter,
      listens: _listens,
      repeats: _repeats,
      mushaf: _mushaf,
    );
    if (p != null && mounted) context.go('/plans');
  }

  void _setAyahs(RangeValues v) => setState(() {
        _ayahs = v;
        _perDay = min(_perDay, _chosen);
      });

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
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(plan != null ? t.planEdit : t.planNew), actions: [
          IconButton(
              tooltip: t.howPlansTitle,
              onPressed: () => showHowPlansWork(context),
              icon: const Icon(Icons.help_outline_rounded)),
          const HomeButton(),
        ]),
        body: ListView(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 28 + MediaQuery.paddingOf(context).bottom),
          children: [
            // the Mushaf its lessons are learned in: for a ready plan too, so it comes first
            if (maarifahOn) ...[
              const SizedBox(height: 12),
              Text(t.planMushaf, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: c.soft)),
              const SizedBox(height: 6),
              SegmentedButton<String>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                      value: MushafKind.maarifah.name,
                      icon: const Icon(Icons.menu_book_rounded, size: 18),
                      label: Text(t.readingImages, overflow: TextOverflow.ellipsis)),
                  ButtonSegment(
                      value: MushafKind.font.name,
                      icon: const Icon(Icons.article_rounded, size: 18),
                      label: Text(t.readingText, overflow: TextOverflow.ellipsis)),
                ],
                selected: {_mushaf},
                onSelectionChanged: (v) => setState(() => _mushaf = v.first),
              ),
            ],
            if (plan == null) ...[
              PlanHeader(icon: Icons.auto_awesome_rounded, title: t.planReady, help: t.planReadyHelp),
              ReadyPlans(mushaf: _mushaf, listens: _listens, repeats: _repeats),
            ],
            plan == null
                ? PlanHeader(icon: Icons.edit_note_rounded, title: t.planOwn, help: t.planOwnHelp)
                : PlanHeader(
                    icon: Icons.edit_note_rounded,
                    title: t.planPace,
                    help: plan.through > 0 ? t.planPaceKept : t.planPaceHelp),
            SoftCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                if (!_free) ...[
                  // a ready plan, or lessons done: its ayahs stay
                  Text(planTitle(context, plan!),
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.text)),
                  const SizedBox(height: 8),
                ] else ...[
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
                      onChanged: (v) => _setAyahs(RangeValues(v.start.roundToDouble(), v.end.roundToDouble())),
                    ),
                ],
                const SizedBox(height: 4),
                SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: false, label: Text(t.planByAyahs)),
                    ButtonSegment(value: true, label: Text(t.planByDays)),
                  ],
                  selected: {_byDays},
                  onSelectionChanged: (v) => setState(() => _byDays = v.first),
                ),
                const SizedBox(height: 6),
                _byDays
                    ? _Count(label: t.planDaysLabel, value: _days, min: 1, max: 365, onChanged: (v) => setState(() => _days = v))
                    // no more ayahs a day than the ayahs chosen
                    : _Count(
                        label: t.planAyahsLabel,
                        value: min(_perDay, _chosen),
                        min: 1,
                        max: min(30, _chosen),
                        onChanged: (v) => setState(() => _perDay = v)),
                const SizedBox(height: 12),
                plan != null
                    ? FilledButton.icon(onPressed: _save, icon: const Icon(Icons.check_rounded), label: Text(t.save))
                    : FilledButton.icon(
                        onPressed: _create, icon: const Icon(Icons.play_arrow_rounded), label: Text(t.planCreate)),
              ]),
            ),
            // the practice: as most readers keep it, folded (for every plan made here)
            const SizedBox(height: 16),
            SoftCard(
              padding: EdgeInsets.zero,
              child: Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  key: const ValueKey('practice'),
                  shape: const Border(),
                  leading: Icon(Icons.tune_rounded, color: c.primary),
                  title: Text(t.planPractice, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text)),
                  subtitle: Text(t.planPracticeNow(_listens, _repeats), style: TextStyle(fontSize: 12.5, color: c.soft)),
                  childrenPadding: const EdgeInsets.fromLTRB(14, 0, 4, 8),
                  children: [
                    Text(t.planPracticeHelp, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
                    _Count(
                        key: const ValueKey('listens'),
                        label: t.planListens,
                        value: _listens,
                        min: 1,
                        max: 10,
                        onChanged: (v) => setState(() => _listens = v)),
                    _Count(
                        key: const ValueKey('repeats'),
                        label: t.planRepeats,
                        value: _repeats,
                        min: 1,
                        max: 20,
                        onChanged: (v) => setState(() => _repeats = v)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A section of the plan pages: an icon, a clear title, and a line under it.
class PlanHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? help;
  const PlanHeader({super.key, required this.icon, required this.title, this.help});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 22, 2, 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(color: c.primarySoft, shape: BoxShape.circle),
          child: Icon(icon, size: 18, color: c.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.text, height: 1.3)),
            if (help != null) Text(help!, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
          ]),
        ),
      ]),
    );
  }
}

/// A number to choose, with minus and plus, or typed (more than [max] is [max]; less than [min], or nothing, goes
/// back to the number as it was once the field is left).
class _Count extends StatefulWidget {
  final String label;
  final int value, min, max;
  final ValueChanged<int> onChanged;
  const _Count(
      {super.key, required this.label, required this.value, required this.min, required this.max, required this.onChanged});

  @override
  State<_Count> createState() => _CountState();
}

class _CountState extends State<_Count> {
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
  void didUpdateWidget(_Count old) {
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
