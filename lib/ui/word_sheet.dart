// Tap a word: your own recitation of it, and for a mistake what was expected and what was heard (MistakePopup on the
// web page), in a sheet from the bottom.
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart' show DeviceFileSource, Source, UrlSource;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

import '../data/reciters.dart' show reciterOf;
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
    return MoreBelow(
      inSheet: true,
      builder: (scroll) => SingleChildScrollView(
        controller: scroll,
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
                Expanded(child: SaidBox(label: t.expected, text: exp, good: true, against: got)),
                const SizedBox(width: 12),
              ],
              Expanded(child: SaidBox(label: t.heardFromYou, text: got, good: false, against: exp)),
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
                clip: playable && t1 > t0
                    ? ReportClip(
                        recitation: r.id!,
                        a: clip.$1,
                        b: clip.$2,
                        t0: t0,
                        t1: t1,
                        sound: (a, b) => wav(r.clip(a, b)),
                        words: (a, b) => wordsIn(r.verdicts.values, r.extras, context.talqin.library.index!.q.text, a, b))
                    : null,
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
          // the reciter reading the word's ayah: how it is said (every word, the correct ones too). The whole ayah, not
          // the word alone: a word is said differently after a stop or without one
          if (popup is WordOf && v != null) ...[
            const SizedBox(height: 12),
            _ReciterButton(
                r: r,
                word: v.w,
                label: t.listenAyah,
                reciter: reciterOf(context.talqin.settings.reciter).name(Localizations.localeOf(context).languageCode)),
          ],
        ]),
      ),
    );
  }
}

/// The reciter (the Quran page's) reading the ayah of [word]: played as the reader's own voice is (one sound at a time,
/// stopped when the sheet closes, the microphone muted meanwhile); a spinner while its file comes (downloaded once,
/// then kept).
class _ReciterButton extends StatefulWidget {
  final Recitation r;
  final int word;
  final String label, reciter;
  const _ReciterButton({required this.r, required this.word, required this.label, required this.reciter});

  @override
  State<_ReciterButton> createState() => _ReciterButtonState();
}

class _ReciterButtonState extends State<_ReciterButton> {
  bool _loading = false;

  static const _id = 'sheet-reciter-ayah';

  Future<void> _play() async {
    final s = context.talqin;
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final route = ModalRoute.of(context);
    final index = s.library.index!, q = index.q, w = widget.word;
    final sura = q.sura[w], ayah = q.ayah[w], riwayah = s.library.riwayah, reciter = s.settings.reciter;
    setState(() => _loading = true);
    try {
      if (s.player.active) await s.player.stop(); // the Quran page's reciter: quiet
      final Source source = kIsWeb
          ? UrlSource(s.audio.address(riwayah, reciter, sura, ayah).toString())
          : DeviceFileSource((await s.audio.file(riwayah, reciter, sura, ayah)).path);
      if (!mounted || !(route?.isActive ?? false)) return; // the sheet closed meanwhile: nothing plays
      await widget.r.playback.playSource(_id, source);
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(t.reciterUnavailable)));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// "Listen to the ayah", the reciter's name under it (smaller).
  Widget _label(Color soft) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(widget.label, textAlign: TextAlign.center),
          Text(widget.reciter, textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w400, color: soft)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ListenableBuilder(
      listenable: widget.r.playback,
      builder: (context, _) {
        final p = widget.r.playback;
        if (p.key == _id && !_loading) {
          return FilledButton.tonal(
            onPressed: p.stop,
            style: FilledButton.styleFrom(backgroundColor: c.warnBg, foregroundColor: c.warnText, minimumSize: const Size(48, 48)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.stop_rounded),
              const SizedBox(width: 8),
              Flexible(child: _label(c.warnText)),
            ]),
          );
        }
        return OutlinedButton(
          onPressed: _loading ? null : _play,
          style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            _loading
                ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.headphones_rounded, size: 20),
            const SizedBox(width: 8),
            Flexible(child: _label(c.soft)),
          ]),
        );
      },
    );
  }
}

/// What is written (good) or what was heard, in its box: green or red (the word's sheet; the first run's example).
/// A letter's mark (a vowel, sukun, shadda, madd, small letters of the Mushaf): it goes with the letter before it.
bool _mark(int c) =>
    (c >= 0x0610 && c <= 0x061A) || (c >= 0x064B && c <= 0x065F) || c == 0x0670 || (c >= 0x06D6 && c <= 0x06ED) ||
    (c >= 0x08D3 && c <= 0x08FF);

/// Where [text] differs from [other]: the letters (with their marks) between what both begin with and what both end
/// with; null when they are the same, or differ almost all through (another word: nothing to point at).
(int, int)? differsAt(String text, String other) {
  if (text == other) return null;
  var a = 0;
  while (a < text.length && a < other.length && text.codeUnitAt(a) == other.codeUnitAt(a)) {
    a++;
  }
  var z = 0;
  while (z < text.length - a && z < other.length - a &&
      text.codeUnitAt(text.length - 1 - z) == other.codeUnitAt(other.length - 1 - z)) {
    z++;
  }
  var b = text.length - z;
  while (a > 0 && (a == text.length || _mark(text.codeUnitAt(a)))) {
    a--; // back to the letter the changed mark is on
  }
  while (b < text.length && _mark(text.codeUnitAt(b))) {
    b++; // ...and all its marks
  }
  if (b <= a) b = (a + 1).clamp(0, text.length); // a letter left out of the other: the one before it
  return (b - a) * 3 > text.length * 2 ? null : (a, b);
}

class SaidBox extends StatelessWidget {
  final String label, text;
  final bool good;
  final String? against; // the other writing: where they differ is drawn strong, the rest faint
  const SaidBox({super.key, required this.label, required this.text, required this.good, this.against});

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
        // in the Mushaf's font: its marks (and a waqf sign) are drawn, not left as boxes; where the two differ (a
        // vowel said wrong) strong, the rest faint, so the eye goes to it
        Builder(builder: (context) {
          final at = against == null ? null : differsAt(text, against!);
          final style = TextStyle(fontFamily: quranFont, fontSize: 28, color: fg, height: 1.8);
          if (at == null) return Text(text, textDirection: TextDirection.rtl, textAlign: TextAlign.center, style: style);
          final faint = style.copyWith(color: fg.withValues(alpha: 0.45));
          return Text.rich(
            TextSpan(children: [
              TextSpan(text: text.substring(0, at.$1), style: faint),
              TextSpan(text: text.substring(at.$1, at.$2), style: style),
              TextSpan(text: text.substring(at.$2), style: faint),
            ]),
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
          );
        }),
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

/// The words said in the stretch [a]..[b] of a recitation (seconds), in the order said, with their times in it (from
/// [a]): sent with a report, so the team sees the whole phrase and which word was reported. Extra words too (heard,
/// not in the Mushaf: `got` and the word they came `after`).
List<Map<String, Object?>> wordsIn(Iterable<WordVerdict> verdicts, List<Extra> extras, List<String> text, double a, double b) {
  double at(double t) => double.parse((t.clamp(a, b) - a).toStringAsFixed(2));
  final said = <(double, double, Map<String, Object?>)>[
    for (final v in verdicts)
      if (v.t1 >= a && v.t0 <= b && v.w < text.length)
        (v.t0, v.w.toDouble(), {'w': v.w, 'text': text[v.w], 'v': v.v.name, 't0': at(v.t0), 't1': at(v.t1)}),
    for (final x in extras)
      if (x.t1 >= a && x.t0 <= b) (x.t0, x.after + 0.5, {'after': x.after, 'got': x.got, 't0': at(x.t0), 't1': at(x.t1)}),
  ]..sort((p, q) => p.$1 != q.$1 ? p.$1.compareTo(q.$1) : p.$2.compareTo(q.$2));
  return [for (final x in said.take(150)) x.$3];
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
