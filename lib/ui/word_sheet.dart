// Tap a word: your own recitation of it, and for a mistake what was expected and what was heard (MistakePopup on the
// web page), in a sheet from the bottom.
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

import '../data/subscription.dart';
import '../l10n/app_localizations.dart';
import '../recite/recitation.dart';
import '../recite/audio.dart' show wav;
import '../services.dart';
import 'report_sheet.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/sheet.dart';

sealed class WordPopup {
  const WordPopup();
}

class WordOf extends WordPopup {
  final WordVerdict v;
  final String text;
  const WordOf(this.v, this.text);
}

class ExtraOf extends WordPopup {
  final Extra x;
  const ExtraOf(this.x);
}

/// [playable]: the recitation's audio is still there to play the word from (a lesson's earlier recitation: no).
/// While it is open the recitation hears nothing (Recitation.deafen: the voice played back, or the word said to
/// oneself, is never taken as recited; nothing to hear when not reciting); closed in any way (its button, a drag, a
/// tap beside it, back), it hears again and goes on as it was.
Future<void> showWordSheet(BuildContext context, Recitation r, WordPopup popup, {bool playable = true}) async {
  final hear = r.deafen();
  try {
    await showSheet<void>(context, builder: (_) => _WordSheet(r: r, popup: popup, playable: playable));
    await r.playback.stop(); // closing the sheet stops what it was playing
  } finally {
    hear();
  }
}

class _WordSheet extends StatelessWidget {
  final Recitation r;
  final WordPopup popup;
  final bool playable;
  const _WordSheet({required this.r, required this.popup, this.playable = true});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final v = popup is WordOf ? (popup as WordOf).v : null;
    final x = popup is ExtraOf ? (popup as ExtraOf).x : null;
    final kind = v == null ? null : (v.v == Verdict.unsure ? (v.kind ?? Verdict.unsure) : v.v);
    final (title, help) = switch (kind) {
      null => (t.verdictExtra, t.helpExtra),
      Verdict.ok => (t.verdictOk, ''),
      Verdict.tashkeel => (t.verdictTashkeel, t.helpTashkeel),
      Verdict.letter => (t.verdictLetter, t.helpLetter),
      Verdict.missing => (t.verdictMissing, t.helpMissing),
      Verdict.unsure => (t.verdictUnsure, ''),
    };
    final ok = v?.v == Verdict.ok; // nothing to compare: only your recitation
    final t0 = v?.t0 ?? x?.t0 ?? 0, t1 = v?.t1 ?? x?.t1 ?? 0;
    final exp = (v?.exp?.isNotEmpty ?? false) ? v!.exp! : '—';
    final got = ((v != null ? v.got : x?.got) ?? '').isNotEmpty ? (v != null ? v.got! : x!.got) : '—';
    final (chipBg, chipFg) = ok
        ? (c.primarySoft, c.primaryText)
        : kind == Verdict.unsure
            ? (c.warnBg, c.warnText)
            : (c.dangerBg, c.dangerText);
    // a close button too: with many ways to say a word, the sheet can fill the screen (nothing beside it to tap)
    return Stack(children: [
      _content(context, t, c, v, x, kind, title, help, ok, t0, t1, exp, got, chipBg, chipFg),
      PositionedDirectional(
        top: -14,
        end: 6,
        child: IconButton(
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(Icons.close_rounded, color: c.soft),
        ),
      ),
    ]);
  }

  Widget _content(BuildContext context, AppLocalizations t, TalqinColors c, WordVerdict? v, Extra? x, Verdict? kind,
      String title, String help, bool ok, double t0, double t1, String exp, String got, Color chipBg, Color chipFg) {
    final clip = reportSpan(v?.piece, t0, t1);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.paddingOf(context).bottom),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (popup is WordOf)
          Directionality(
            textDirection: TextDirection.rtl,
            child: Text((popup as WordOf).text,
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: quranFont, fontSize: 52, height: 1.9, color: c.quranText)),
          ),
        Center(
          child: Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, children: [
            Pill(
              background: chipBg,
              foreground: chipFg,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              child: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            ),
            if (v?.v == Verdict.unsure && kind != Verdict.unsure)
              Text('(${t.modelUnsure})', style: TextStyle(fontSize: 13, color: c.warnText)),
          ]),
        ),
        const SizedBox(height: 12),
        if (v?.why != null && v!.why!.isNotEmpty)
          Note(kind: NoteKind.info, child: QuranWords(v.why!))
        else if (help.isNotEmpty)
          Text(help, textAlign: TextAlign.center, style: TextStyle(color: c.soft, fontSize: 14)),
        if (!ok) ...[
          const SizedBox(height: 16),
          Row(children: [
            if (popup is WordOf) ...[
              Expanded(child: _Said(label: t.expected, text: exp, good: true)),
              const SizedBox(width: 12),
            ],
            Expanded(child: _Said(label: t.heardFromYou, text: got, good: false)),
          ]),
        ],
        if ((v?.ways?.length ?? 0) > 1) ...[
          const SizedBox(height: 14),
          SoftCard(
            padding: const EdgeInsets.all(14),
            borderColor: c.primary.withValues(alpha: 0.2),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.correctWays, style: TextStyle(fontWeight: FontWeight.w700, color: c.primaryText)),
              const SizedBox(height: 6),
              for (final w in v!.ways!)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                    Text(w.got,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(fontFamily: quranFont, fontSize: 26, height: 1.7, color: c.primaryText)),
                    const SizedBox(width: 12),
                    Expanded(child: QuranWords(w.when, style: TextStyle(fontSize: 12.5, color: c.soft))),
                  ]),
                ),
            ]),
          ),
        ],
        if (v?.conf != null) ...[
          const SizedBox(height: 10),
          Text(t.confidence('${v!.conf}'), textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: c.soft)),
        ],
        if (!ok) ...[
          const SizedBox(height: 14),
          Note(kind: NoteKind.warn, child: Text(t.disclaimer)),
        ],
        // judged wrong (or judged correct, said wrong), the reader thinks: reported with its sound and all the judge
        // said (Medium and Pro)
        if (v != null && popup is WordOf && r.id != null && context.talqin.subscription.has(Feature.voiceSession))
          Center(
            child: ReportButton(
              reportKey: '${r.id}:${v.w}',
              text: (popup as WordOf).text,
              correct: ok,
              sound: playable && t1 > t0 ? () => wav(r.clip(clip.$1, clip.$2)) : null,
              data: {
                'word': v.w,
                'verdict': v.v.name,
                'kind': v.kind?.name,
                'expected': v.exp,
                'heard': v.got,
                'conf': v.conf,
                'session': '${r.id}:${v.w}',
                'details': {
                  'why': v.why,
                  'ways': [for (final w in v.ways ?? const <Way>[]) {'got': w.got, 'when': w.when}],
                  't0': t0,
                  't1': t1,
                  'clip': [clip.$1, clip.$2], // the sound sent: the phrase (seconds of the recitation)
                  'word_at': double.parse((t0 - clip.$1).toStringAsFixed(2)), // where the word starts in it
                  'mode': r.mode.name,
                  'where': '${context.talqin.library.index!.q.sura[v.w]}:${context.talqin.library.index!.q.ayah[v.w]}',
                },
              },
            ),
          ),
        const SizedBox(height: 16),
        // your own voice: from Medium (signed in: as the plan says; a guest: none)
        if (!playable)
          const SizedBox.shrink()
        else if (!context.talqin.subscription.has(Feature.voiceSession))
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              GoRouter.of(context).push('/plan');
            },
            icon: const Icon(Icons.lock_rounded, size: 18),
            label: Text(t.lockedVoice),
          )
        else ...[
          if (t1 > t0) _PlayButton(r: r, id: 'sheet-word', label: t.playWord, main: true, clip: () => r.clip(t0 - 0.15, t1 + 0.1)),
          if (v?.piece != null) ...[
            const SizedBox(height: 10),
            _PlayButton(r: r, id: 'sheet-piece', label: t.playPhrase, clip: () => r.clip(v!.piece!.$1, v.piece!.$2)),
          ],
        ],
      ]),
    );
  }
}

class _Said extends StatelessWidget {
  final String label, text;
  final bool good;
  const _Said({required this.label, required this.text, required this.good});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg) = good ? (c.primarySoft, c.primaryText) : (c.dangerBg, c.dangerText);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(18)),
      child: Column(children: [
        Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg)),
        const SizedBox(height: 4),
        // in the Mushaf's font: its marks (and a waqf sign) are drawn, not left as boxes
        Text(text,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: quranFont, fontSize: 28, color: fg, height: 1.8)),
      ]),
    );
  }
}

/// Play a stretch of the recording; while it plays: pause / go on, and stop.
class _PlayButton extends StatelessWidget {
  final Recitation r;
  final String id, label;
  final bool main;
  final Int16List Function() clip;

  const _PlayButton({required this.r, required this.id, required this.label, required this.clip, this.main = false});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return ListenableBuilder(
      listenable: r.playback,
      builder: (context, _) {
        final p = r.playback;
        if (p.key != id) {
          final child = Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.play_arrow_rounded),
            const SizedBox(width: 6),
            Flexible(child: Text(label)),
          ]);
          return main
              ? FilledButton(onPressed: () => p.play(id, clip()), child: child)
              : OutlinedButton(onPressed: () => p.play(id, clip()), child: child);
        }
        return Row(children: [
          Expanded(
            child: FilledButton.tonal(
              onPressed: p.paused ? p.resume : p.pause,
              style: FilledButton.styleFrom(
                  backgroundColor: c.warnBg, foregroundColor: c.warnText, minimumSize: const Size(48, 52)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(p.paused ? Icons.play_arrow_rounded : Icons.pause_rounded),
                const SizedBox(width: 6),
                Text(p.paused ? t.resume : t.pause),
              ]),
            ),
          ),
          const SizedBox(width: 10),
          FilledButton.tonal(
            onPressed: p.stop,
            style: FilledButton.styleFrom(backgroundColor: c.dangerBg, foregroundColor: c.dangerText, minimumSize: const Size(52, 52)),
            child: const Icon(Icons.stop_rounded),
          ),
        ]);
      },
    );
  }
}

/// A line of the checker's (why a word may be right, after what a way of reading it is right): the Quran's words in
/// it, between «», in the Mushaf's font (a little larger, as the Mushaf's letters are smaller than the app's).
class QuranWords extends StatelessWidget {
  final String text;
  final TextStyle? style;
  const QuranWords(this.text, {super.key, this.style});

  @override
  Widget build(BuildContext context) {
    final size = style?.fontSize ?? DefaultTextStyle.of(context).style.fontSize ?? 14;
    final quran = TextStyle(fontFamily: quranFont, fontSize: size * 1.35);
    final spans = <InlineSpan>[];
    var at = 0;
    for (final m in RegExp('«([^»]+)»').allMatches(text)) {
      spans.add(TextSpan(text: '${text.substring(at, m.start)}«'));
      spans.add(TextSpan(text: m[1], style: quran));
      spans.add(const TextSpan(text: '»'));
      at = m.end;
    }
    spans.add(TextSpan(text: text.substring(at)));
    return Text.rich(TextSpan(style: style, children: spans));
  }
}

/// A report's sound longest: the phrase, around the word, up to this (core takes about a minute).
const reportMaxS = 25.0;

/// The stretch of the recitation a report sends (seconds): the phrase the word was said in (the word alone is often
/// not enough to judge), never the whole recitation; a phrase longer than [reportMaxS], that much around the word;
/// no phrase known, the word with a second either side.
(double, double) reportSpan((double, double)? piece, double t0, double t1) {
  var a = math.min(piece?.$1 ?? t0 - 1, t0 - 0.15), b = math.max(piece?.$2 ?? t1 + 1, t1 + 0.1);
  if (b - a > reportMaxS) {
    final lo = a, hi = b, pad = math.max(0.0, (reportMaxS - (t1 - t0)) / 2);
    a = math.max(lo, t0 - pad);
    b = math.min(hi, a + reportMaxS);
    a = math.max(lo, b - reportMaxS);
  }
  return (math.max(0.0, a), b);
}
