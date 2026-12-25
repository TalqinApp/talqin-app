// The ready plans (plans.dart's presets), each a row with what it is and its pace: on top of the new plan page, and on
// the plans page while there is none. One the reader already started shows how far they have come and takes them to
// their plans (never started twice); one they finished can be started again. A new one starts at once, in the Mushaf
// chosen: a page a day, its parts linked.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/library.dart';
import '../../data/methods.dart';
import '../../data/mushafs.dart';
import '../../data/plans.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// A ready plan's name.
String presetTitle(AppLocalizations t, String id) => switch (id) {
      'juz_amma' => t.presetJuzAmma,
      'mulk_week' => t.presetMulkWeek,
      'kahf_month' => t.presetKahfMonth,
      'yasin_weeks' => t.presetYasinWeeks,
      _ => t.presetBaqara,
    };

/// What a ready plan is.
String presetAbout(AppLocalizations t, String id) => switch (id) {
      'juz_amma' => t.presetJuzAmmaAbout,
      'mulk_week' => t.presetMulkAbout,
      'kahf_month' => t.presetKahfAbout,
      'yasin_weeks' => t.presetYasinAbout,
      _ => t.presetBaqaraAbout,
    };

/// The ready plans, one row each, a page a day memorized by the reader's linked way (how many days it takes, in
/// [mushaf]'s pages); a tap starts one or, started already, goes to the reader's plans.
class ReadyPlans extends StatelessWidget {
  final String mushaf;
  const ReadyPlans({super.key, required this.mushaf});

  /// The way the ready plans are memorized by: linked parts, as the reader may have changed it.
  static Method way(Services s) => s.plans.readyWays.firstWhere((m) => m.id == 'linked');

  /// The page each ayah starts on in [mushaf] ([index]: as it counts them; its page images' pages once read).
  static int Function(int, int) pageOf(Services s, String mushaf, QuranIndex index) {
    final kind = MushafKind.named(mushaf) ?? MushafKind.font;
    return pagesOf(index, (kind.images ? s.mushafs.boxesOf(kind)?.pages : null) ?? index.fontPages);
  }

  /// The days [parts] take, a page a day (short surahs on a page: one day).
  static int days(List<Part> parts, int Function(int, int) pageOf, QuranIndex index) {
    final lessons = pageLessons(parts, 1, pageOf);
    return lessons.length - pageJoins(lessons, 1, pageOf, index).fold(0, (n, j) => n + j.$2 - 1);
  }

  /// A plan being started (its Mushaf's pages read first, a while the first time): another tap meanwhile does nothing.
  static bool _starting = false;

  Future<void> _start(BuildContext context, String id, List<Part> parts) async {
    if (_starting) return;
    _starting = true;
    try {
      await _make(context, id, parts);
    } finally {
      _starting = false;
    }
  }

  Future<void> _make(BuildContext context, String id, List<Part> parts) async {
    final s = context.talqin;
    final index = s.plans.countOf?.call(mushaf) ?? s.library.index!;
    final kind = MushafKind.named(mushaf) ?? MushafKind.font;
    if (kind.images) await s.mushafs.loadBoxes(kind); // its own pages
    final p = await s.plans.add(
      preset: id,
      parts: parts,
      perDay: 5,
      pages: 1,
      pageOf: pageOf(s, mushaf, index),
      reciter: s.settings.reciter,
      method: way(s),
      mushaf: mushaf,
    );
    if (p != null && context.mounted) context.go('/plans');
  }

  @override
  Widget build(BuildContext context) {
    final s = context.talqin;
    final index = s.plans.countOf?.call(mushaf) ?? s.library.index!;
    return ListenableBuilder(
      listenable: Listenable.merge([s.plans, s.mushafs]),
      builder: (context, _) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // as the plan's Mushaf counts the ayahs (the Warsh 6236 one: Kufan, «الم» an ayah of its own)
        for (final (i, (id, parts)) in presets(index).indexed) ...[
          if (i > 0) const SizedBox(height: 8),
          _row(context, id, parts, days(parts, pageOf(s, mushaf, index), index)),
        ],
      ]),
    );
  }

  Widget _row(BuildContext context, String id, List<Part> parts, int days) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    // the reader's plan from it: the one going on, else the last one finished
    final mine = s.plans.plans.where((p) => p.preset == id).toList();
    final going = mine.where((p) => !p.finished).firstOrNull;
    final finished = going == null && mine.isNotEmpty;
    final ayahs = parts.fold(0, (n, p) => n + p.ayahs);
    return SoftCard(
      onTap: going != null ? () => context.go('/plans') : () => _start(context, id, parts),
      borderColor: going != null ? c.primary.withValues(alpha: 0.5) : null,
      padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
      child: Row(children: [
        const TileIcon(Icons.school_rounded),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(presetTitle(t, id), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text)),
            const SizedBox(height: 2),
            Text(presetAbout(t, id),
                maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
            Text([t.ayahCount(ayahs), t.planPageDays(days)].join(' · '), style: TextStyle(fontSize: 12, color: c.soft)),
          ]),
        ),
        if (going != null)
          Pill(
            background: c.primarySoft,
            foreground: c.primaryText,
            child: Text(t.planReadyStarted((100 * going.learnedAyahs / going.ayahs).floor()),
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
          )
        else if (finished)
          Pill(
            background: c.primarySoft,
            foreground: c.primaryText,
            leading: const Icon(Icons.check_rounded),
            child: Text(t.planReadyDone, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
          )
        else
          Icon(Icons.play_circle_fill_rounded, color: c.primary, size: 30),
      ]),
    );
  }
}
