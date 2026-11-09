// A new memorization plan: the practice settings (how many times to listen and to repeat in each lesson), the ready
// plans (on a page of their own: ready_plans_screen.dart), or the reader's own plan: a surah and its ayahs, so many a
// day (never more than the ayahs chosen) or done by a day (a challenge). The reciter is chosen in the lesson itself.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/plans.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../theme.dart';
import '../widgets/common.dart';

class NewPlanScreen extends StatefulWidget {
  const NewPlanScreen({super.key});

  @override
  State<NewPlanScreen> createState() => _NewPlanScreenState();
}

class _NewPlanScreenState extends State<NewPlanScreen> {
  int _listens = 3, _repeats = 5;
  int _sura = 67;
  late RangeValues _ayahs = RangeValues(1, _count(_sura).toDouble());
  bool _byDays = false;
  int _perDay = 5, _days = 7;

  int _count(int sura) => context.talqin.library.index!.ayahCount(sura);

  /// Ayahs chosen: a lesson cannot have more.
  int get _chosen => _ayahs.end.round() - _ayahs.start.round() + 1;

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
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(t.planNew)),
        body: ListView(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 28 + MediaQuery.paddingOf(context).bottom),
          children: [
            PlanHeader(icon: Icons.tune_rounded, title: t.planPractice, help: t.planPracticeHelp),
            SoftCard(
              padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
              child: Column(children: [
                _Count(label: t.planListens, value: _listens, min: 1, max: 10, onChanged: (v) => setState(() => _listens = v)),
                _Count(label: t.planRepeats, value: _repeats, min: 1, max: 20, onChanged: (v) => setState(() => _repeats = v)),
              ]),
            ),
            PlanHeader(icon: Icons.auto_awesome_rounded, title: t.planReady, help: t.planReadyHelp),
            SoftCard(
              onTap: () => context.push('/plans/new/ready', extra: (_listens, _repeats)),
              padding: const EdgeInsets.all(14),
              child: Row(children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(15)),
                  child: Icon(Icons.school_rounded, color: c.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(t.planReadyOpen, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: c.text)),
                    const SizedBox(height: 2),
                    Text(t.planReadyList, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
                  ]),
                ),
                Icon(Icons.chevron_right_rounded, color: c.faint),
              ]),
            ),
            PlanHeader(icon: Icons.edit_note_rounded, title: t.planOwn, help: t.planOwnHelp),
            SoftCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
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
                FilledButton.icon(onPressed: _create, icon: const Icon(Icons.play_arrow_rounded), label: Text(t.planCreate)),
              ]),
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

/// A number to choose, with minus and plus.
class _Count extends StatelessWidget {
  final String label;
  final int value, min, max;
  final ValueChanged<int> onChanged;
  const _Count({required this.label, required this.value, required this.min, required this.max, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(children: [
      Expanded(child: Text(label, style: TextStyle(fontSize: 14, color: c.text))),
      IconButton(
          onPressed: value > min ? () => onChanged(value - 1) : null, icon: const Icon(Icons.remove_circle_outline_rounded)),
      SizedBox(
        width: 34,
        child: Text('$value',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: c.text)),
      ),
      IconButton(onPressed: value < max ? () => onChanged(value + 1) : null, icon: const Icon(Icons.add_circle_outline_rounded)),
    ]);
  }
}
