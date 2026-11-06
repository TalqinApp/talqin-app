// A new memorization plan: the reciter to listen to, then a ready plan (Juz Amma, a surah in a week...) or the
// reader's own: a surah and its ayahs, so many a day or done by a day (a challenge), and how many times to listen
// and to repeat in each lesson.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/plans.dart';
import '../../data/reciters.dart';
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
  String _reciter = reciters.first.id;
  int _listens = 3, _repeats = 5;
  int _sura = 67;
  late RangeValues _ayahs = RangeValues(1, _count(_sura).toDouble());
  bool _byDays = false;
  int _perDay = 5, _days = 7;

  int _count(int sura) => context.talqin.library.index!.ayahCount(sura);

  Future<void> _create(String preset, List<Part> parts, {required int perDay, int? days}) async {
    final p = await context.talqin.plans.add(
      preset: preset,
      parts: parts,
      perDay: perDay,
      days: days,
      reciter: _reciter,
      listens: _listens,
      repeats: _repeats,
    );
    if (p != null && mounted) context.go('/plans');
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    final lang = Localizations.localeOf(context).languageCode;
    final index = s.library.index!;
    String presetName(String id) => switch (id) {
          'juz_amma' => t.presetJuzAmma,
          'mulk_week' => t.presetMulkWeek,
          'kahf_month' => t.presetKahfMonth,
          'yasin_weeks' => t.presetYasinWeeks,
          _ => t.presetBaqara,
        };
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(t.planNew)),
        body: ListView(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 28 + MediaQuery.paddingOf(context).bottom),
          children: [
            SectionLabel(t.planReciter),
            SoftCard(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                SegmentedButton<String>(
                  showSelectedIcon: false,
                  segments: [
                    for (final r in reciters) ButtonSegment(value: r.id, label: Text(r.name(lang), textAlign: TextAlign.center)),
                  ],
                  selected: {_reciter},
                  onSelectionChanged: (v) => setState(() => _reciter = v.first),
                ),
                const SizedBox(height: 10),
                _Count(label: t.planListens, value: _listens, min: 1, max: 10, onChanged: (v) => setState(() => _listens = v)),
                _Count(label: t.planRepeats, value: _repeats, min: 1, max: 20, onChanged: (v) => setState(() => _repeats = v)),
              ]),
            ),
            SectionLabel(t.planReady),
            for (final (id, parts, perDay, days) in presets(index)) ...[
              SoftCard(
                onTap: () => _create(id, parts, perDay: perDay, days: days),
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                        color: days != null ? c.warnBg : c.primarySoft, borderRadius: BorderRadius.circular(13)),
                    child: Icon(days != null ? Icons.flag_rounded : Icons.school_rounded,
                        color: days != null ? c.warnIcon : c.primary, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(presetName(id), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text)),
                      Text(
                          [
                            if (id == 'juz_amma') t.presetJuzAmmaHelp,
                            days != null ? t.planInDays(days) : t.planPerDay(perDay),
                          ].join(' · '),
                          style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
                    ]),
                  ),
                  Icon(Icons.chevron_right_rounded, color: c.faint),
                ]),
              ),
              const SizedBox(height: 10),
            ],
            SectionLabel(t.planOwn),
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
                  onChanged: (v) => setState(() {
                    _sura = v ?? _sura;
                    _ayahs = RangeValues(1, _count(_sura).toDouble());
                  }),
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
                    onChanged: (v) => setState(() => _ayahs = RangeValues(v.start.roundToDouble(), v.end.roundToDouble())),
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
                    : _Count(label: t.planAyahsLabel, value: _perDay, min: 1, max: 30, onChanged: (v) => setState(() => _perDay = v)),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => _create(
                    'own',
                    [Part(_sura, _ayahs.start.round(), _ayahs.end.round())],
                    perDay: _perDay,
                    days: _byDays ? _days : null,
                  ),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(t.planCreate),
                ),
              ]),
            ),
          ],
        ),
      ),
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
