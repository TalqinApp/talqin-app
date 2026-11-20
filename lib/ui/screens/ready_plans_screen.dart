// The ready plans (plans.dart's presets), each a card with what it is and its pace. One the reader already started
// shows how far they have come and takes them to their plans (never started twice); one they finished can be started
// again. A new one starts with the practice settings chosen on the new plan page.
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

class ReadyPlansScreen extends StatelessWidget {
  final (int, int)? practice; // times to listen and to repeat in each lesson (the new plan page's)
  const ReadyPlansScreen({super.key, this.practice});

  Future<void> _start(BuildContext context, String id, List<Part> parts, int perDay, int? days) async {
    final s = context.talqin;
    final (listens, repeats) = practice ?? (3, 5);
    final p = await s.plans.add(
      preset: id,
      parts: parts,
      perDay: perDay,
      days: days,
      reciter: s.settings.reciter,
      listens: listens,
      repeats: repeats,
    );
    if (p != null && context.mounted) context.go('/plans');
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    final index = s.library.index!;
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(t.planReady), actions: const [HomeButton()]),
        body: ListenableBuilder(
          listenable: s.plans,
          builder: (context, _) => ListView(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 28 + MediaQuery.paddingOf(context).bottom),
            children: [
              for (final (id, parts, perDay, days) in presets(index)) ...[
                () {
                  // the reader's plan from it: the one going on, else the last one finished
                  final mine = s.plans.plans.where((p) => p.preset == id).toList();
                  final going = mine.where((p) => !p.finished).firstOrNull;
                  final finished = going == null && mine.isNotEmpty;
                  final ayahs = parts.fold(0, (n, p) => n + p.ayahs);
                  return SoftCard(
                    onTap: going != null ? () => context.go('/plans') : () => _start(context, id, parts, perDay, days),
                    borderColor: going != null ? c.primary.withValues(alpha: 0.5) : null,
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                              color: days != null ? c.warnBg : c.primarySoft, borderRadius: BorderRadius.circular(14)),
                          child: Icon(days != null ? Icons.flag_rounded : Icons.school_rounded,
                              color: days != null ? c.warnIcon : c.primary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(presetTitle(t, id),
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: c.text)),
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
                          ),
                      ]),
                      const SizedBox(height: 10),
                      Text(presetAbout(t, id), style: TextStyle(fontSize: 13.5, color: c.text, height: 1.6)),
                      const SizedBox(height: 8),
                      Text(
                        [t.ayahCount(ayahs), days != null ? t.planInDays(days) : t.planPerDay(perDay)].join(' · '),
                        style: TextStyle(fontSize: 12.5, color: c.soft),
                      ),
                      if (going != null) ...[
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: going.learnedAyahs / going.ayahs,
                            minHeight: 6,
                            backgroundColor: c.line,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(t.planReadyContinue,
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: c.primaryText)),
                      ],
                    ]),
                  );
                }(),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
