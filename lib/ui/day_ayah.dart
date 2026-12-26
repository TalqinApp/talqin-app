// آية اليوم: on the Today tab, one ayah a day (the same for everyone that day: chosen in the text's count, shown and
// numbered as the Mushaf read counts it), not a long one, as the Warsh 6236 Mushaf prints it (its lines' other words dimmed) under a gold line; its tafsir a tap away
// (tafsir_screen.dart, at that ayah).
import 'dart:math' show max;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/library.dart';
import '../l10n/app_localizations.dart';
import '../services.dart';
import 'learn_ui.dart' show indexOf;
import 'mushaf/mushaf_page.dart' show PageEnd, pageGold;
import 'mushaf/strip.dart';
import 'theme.dart';
import 'widgets/common.dart';

/// The ayahs offered in [index] (surah, ayah): 6 to 18 words (a few lines at most), not a basmala. Found once.
final _offered = Expando<List<(int, int)>>();
List<(int, int)> _ayahsOf(QuranIndex index) => _offered[index] ??= () {
      final q = index.q, out = <(int, int)>[];
      for (var w = 0; w < index.length;) {
        final s = q.sura[w], a = q.ayah[w];
        var e = w;
        while (e + 1 < index.length && q.sura[e + 1] == s && q.ayah[e + 1] == a) {
          e++;
        }
        if (a > 0 && e - w + 1 >= 6 && e - w + 1 <= 18) out.add((s, a));
        w = e + 1;
      }
      return out;
    }();

/// Today's ayah of [all]: the day's number spread over them (the next day far from this one).
(int, int) _today(List<(int, int)> all) {
  final now = DateTime.now();
  final day = DateTime.utc(now.year, now.month, now.day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
  return all[(day * 7919) % all.length];
}

class DayAyah extends StatelessWidget {
  const DayAyah({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.talqin;
    return ListenableBuilder(
      listenable: s.mushafs, // another Mushaf read: its count
      builder: (context, _) {
        final t = AppLocalizations.of(context);
        final c = context.colors;
        final text = s.library.index, index = indexOf(context);
        final all = text == null ? const <(int, int)>[] : _ayahsOf(text);
        if (all.isEmpty) return const SizedBox.shrink();
        final (sura, inText) = _today(all);
        final first = text!.firstWord(sura, inText);
        if (first == null) return const SizedBox.shrink();
        final ayah = max(1, index.q.ayah[first]); // its ayah in the Mushaf read (the same words)
        final words = QuranStrip.ayahs(index, sura, ayah);
        if (words == null) return const SizedBox.shrink();
        return SoftCard(
          borderColor: pageGold.withValues(alpha: 0.55),
          padding: const EdgeInsets.fromLTRB(12, 2, 12, 10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            PageEnd(t.dayAyahTitle, padding: const EdgeInsets.fromLTRB(4, 10, 4, 10)),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: QuranStrip(from: words.$1, to: words.$2, lines: 3),
            ),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: Text('${t.surahName(context.surahName(sura))} · ${t.ayahN(ayah)}',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.soft)),
              ),
              OutlinedButton.icon(
                onPressed: () => context.push('/tafsir?sura=$sura&ayah=$ayah'),
                icon: const Icon(Icons.menu_book_rounded, size: 18),
                label: Text(t.tafsirAction),
              ),
            ]),
          ]),
        );
      },
    );
  }
}
