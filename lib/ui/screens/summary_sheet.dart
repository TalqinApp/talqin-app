// After mistake detection: how many words were heard, how many were right, and every word to look at again.
import 'package:flutter/material.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

import '../../l10n/app_localizations.dart';
import '../../recite/recitation.dart';
import '../../services.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/sheet.dart';
import '../word_sheet.dart';
import '../mushaf/strip.dart';

Future<void> showSummary(BuildContext context, Recitation r, {required VoidCallback onAgain}) => showSheet<void>(
      context,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        shouldCloseOnMinExtent: false,
        initialChildSize: 0.62,
        maxChildSize: 0.94,
        minChildSize: 0.4,
        builder: (context, scroll) => MoreBelow(
            controller: scroll, inSheet: true, builder: (scroll) => _Summary(r: r, scroll: scroll, onAgain: onAgain)),
      ),
    );

class _Summary extends StatelessWidget {
  final Recitation r;
  final ScrollController scroll;
  final VoidCallback onAgain;
  const _Summary({required this.r, required this.scroll, required this.onAgain});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final q = (context.talqin.mushafs.reading ?? context.talqin.library.index!).q;
    final n = <Verdict, int>{};
    for (final v in r.verdicts.values) {
      n[v.v] = (n[v.v] ?? 0) + 1;
    }
    final total = r.verdicts.length;
    final flagged = [for (final v in r.verdicts.values) if (v.v != Verdict.ok) v]..sort((a, b) => a.w - b.w);
    final ok = n[Verdict.ok] ?? 0;
    return ListView(controller: scroll, padding: EdgeInsets.fromLTRB(20, 0, 20, 24 + MediaQuery.paddingOf(context).bottom), children: [
      Text(t.summaryTitle, textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: c.text)),
      const SizedBox(height: 4),
      Text(t.summaryWords(total), textAlign: TextAlign.center, style: TextStyle(color: c.soft)),
      const SizedBox(height: 18),
      Center(
        child: SizedBox.square(
          dimension: 132,
          child: Stack(fit: StackFit.expand, children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: total == 0 ? 0 : ok / total),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (context, v, _) => CircularProgressIndicator(
                value: v,
                strokeWidth: 10,
                strokeCap: StrokeCap.round,
                backgroundColor: c.cardHigh,
                color: c.primary,
              ),
            ),
            Center(
              child: Text(total == 0 ? '—' : '${(100 * ok / total).round()}%',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: c.primaryText)),
            ),
          ]),
        ),
      ),
      const SizedBox(height: 18),
      Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
        _Count(t.countOk, ok, c.primarySoft, c.primaryText),
        _Count(t.countTashkeel, n[Verdict.tashkeel] ?? 0, c.tashkeelBg, c.tashkeelText),
        _Count(t.countLetter, n[Verdict.letter] ?? 0, c.letterBg, c.letterText),
        _Count(t.countMissing, n[Verdict.missing] ?? 0, c.missingBg, c.missingText),
        _Count(t.countUnsure, n[Verdict.unsure] ?? 0, c.unsureBg, c.unsureText),
        _Count(t.countExtra, r.extras.length, Palette.orange50, Palette.orange800),
      ]),
      const SizedBox(height: 20),
      if (total == 0)
        Text(t.summaryNothing, textAlign: TextAlign.center, style: TextStyle(color: c.soft))
      else if (flagged.isEmpty)
        Note(kind: NoteKind.success, icon: Icons.celebration_rounded, child: Text(t.summaryNoMistakes))
      else ...[
        SectionLabel(t.summaryMistakes),
        for (final v in flagged) _MistakeRow(r: r, v: v, text: q.text[v.w], sura: q.sura[v.w], ayah: q.ayah[v.w]),
      ],
      const SizedBox(height: 18),
      Row(children: [
        Expanded(
          child: OutlinedButton(onPressed: () => Navigator.pop(context), child: Text(t.done)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton.icon(
            onPressed: () {
              Navigator.pop(context);
              onAgain();
            },
            icon: const Icon(Icons.replay_rounded),
            label: Text(t.newRecitation),
          ),
        ),
      ]),
    ]);
  }
}

class _Count extends StatelessWidget {
  final String label;
  final int n;
  final Color bg, fg;
  const _Count(this.label, this.n, this.bg, this.fg);

  @override
  Widget build(BuildContext context) => Container(
        width: 96,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
        child: Column(children: [
          Text('$n', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: fg)),
          Text(label, style: TextStyle(fontSize: 12, color: fg)),
        ]),
      );
}

class _MistakeRow extends StatelessWidget {
  final Recitation r;
  final WordVerdict v;
  final String text;
  final int sura, ayah;
  const _MistakeRow({required this.r, required this.v, required this.text, required this.sura, required this.ayah});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final kind = v.v == Verdict.unsure ? (v.kind ?? Verdict.unsure) : v.v;
    final (label, bg, fg) = switch (kind) {
      Verdict.tashkeel => (t.verdictTashkeel, c.tashkeelBg, c.tashkeelText),
      Verdict.letter => (t.verdictLetter, c.letterBg, c.letterText),
      Verdict.missing => (t.verdictMissing, c.missingBg, c.missingText),
      Verdict.unsure => (t.verdictUnsure, c.unsureBg, c.unsureText),
      Verdict.ok => (t.verdictOk, c.primarySoft, c.primaryText),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SoftCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        onTap: () => showWordSheet(context, r, WordOf(v, text)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Pill(background: bg, foreground: fg, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3), child: Text(label)),
            const SizedBox(width: 8),
            Expanded(
              child: Text('${t.surahName(context.surahName(sura))} · ${ayah == 0 ? t.basmala : t.ayahN(ayah)}',
                  style: TextStyle(fontSize: 12, color: c.soft)),
            ),
            Icon(Icons.chevron_right_rounded, color: c.faint),
          ]),
          // the word on its line as the Warsh 6236 Mushaf prints it, on a band of its verdict's colour
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 4),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: QuranStrip(
                  from: v.w, to: v.w, tints: {v.w: kind == Verdict.unsure || kind == Verdict.tashkeel ? stripAmber : stripRed}),
            ),
          ),
        ]),
      ),
    );
  }
}
