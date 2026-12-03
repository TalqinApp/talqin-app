// The ready plans (plans.dart's presets), each a row with what it is and its pace: on top of the new plan page, and on
// the plans page while there is none. One the reader already started shows how far they have come and takes them to
// their plans (never started twice); one they finished can be started again. A new one starts at once, in the Mushaf
// and with the practice chosen.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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

/// The ready plans, one row each; a tap starts one (in [mushaf], [listens] and [repeats] a lesson) or, started
/// already, goes to the reader's plans.
class ReadyPlans extends StatelessWidget {
  final String mushaf;
  final int listens, repeats, ayahRepeats;
  const ReadyPlans({super.key, required this.mushaf, this.listens = 3, this.repeats = 10, this.ayahRepeats = 1});

  Future<void> _start(BuildContext context, String id, List<Part> parts, int perDay, int? days) async {
    final s = context.talqin;
    final p = await s.plans.add(
      preset: id,
      parts: parts,
      perDay: perDay,
      days: days,
      reciter: s.settings.reciter,
      listens: listens,
      repeats: repeats,
      mushaf: mushaf,
      ayahRepeats: ayahRepeats,
    );
    if (p != null && context.mounted) context.go('/plans');
  }

  @override
  Widget build(BuildContext context) {
    final s = context.talqin;
    return ListenableBuilder(
      listenable: s.plans,
      builder: (context, _) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // as the plan's Mushaf counts the ayahs (the Shathili one: Kufan, «الم» an ayah of its own)
        for (final (i, (id, parts, perDay, days))
            in presets(s.plans.countOf?.call(mushaf) ?? s.library.index!).indexed) ...[
          if (i > 0) const SizedBox(height: 8),
          _row(context, id, parts, perDay, days),
        ],
      ]),
    );
  }

  Widget _row(BuildContext context, String id, List<Part> parts, int perDay, int? days) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    // the reader's plan from it: the one going on, else the last one finished
    final mine = s.plans.plans.where((p) => p.preset == id).toList();
    final going = mine.where((p) => !p.finished).firstOrNull;
    final finished = going == null && mine.isNotEmpty;
    final ayahs = parts.fold(0, (n, p) => n + p.ayahs);
    final challenge = days != null;
    return SoftCard(
      onTap: going != null ? () => context.go('/plans') : () => _start(context, id, parts, perDay, days),
      borderColor: going != null ? c.primary.withValues(alpha: 0.5) : null,
      padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
      child: Row(children: [
        TileIcon(challenge ? Icons.flag_rounded : Icons.school_rounded,
            background: challenge ? c.warnBg : null, color: challenge ? c.warnIcon : null),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(presetTitle(t, id), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text)),
            const SizedBox(height: 2),
            Text(presetAbout(t, id),
                maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
            Text([t.ayahCount(ayahs), challenge ? t.planInDays(days) : t.planPerDay(perDay)].join(' · '),
                style: TextStyle(fontSize: 12, color: c.faint)),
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
