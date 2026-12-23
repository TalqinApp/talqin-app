// A way of memorizing (methods.dart) as the reader sees it: its name and what it does in a line, a lesson's steps by
// it (each one's title, its ayahs, how many times), numbered, the one the lesson is at marked; the lesson's steps in a
// sheet, a tap on one going to it.
import 'package:flutter/material.dart';

import '../data/library.dart';
import '../data/methods.dart';
import '../l10n/app_localizations.dart';
import '../services.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/sheet.dart';

/// Its name: a ready one's, or the reader's own (a default when left empty).
String wayName(AppLocalizations t, Method m) => switch (m.id) {
      'whole' => t.wayWhole,
      'parts' => t.wayParts,
      'linked' => t.wayLinked,
      'ayahs' => t.wayAyahs,
      _ => m.name.isNotEmpty ? m.name : t.wayNameDefault(1),
    };

/// What it does, in a line: a ready one's own words when it is as ready, else its numbers.
String wayHelp(AppLocalizations t, Method m) {
  final ready = readyMethods.where((r) => r.id == m.id).firstOrNull;
  if (ready != null && ready.sameSteps(m)) {
    return switch (m.id) {
      'whole' => t.wayWholeHelp,
      'parts' => t.wayPartsHelp,
      'linked' => t.wayLinkedHelp,
      _ => t.wayAyahsHelp,
    };
  }
  return waySummary(t, m);
}

/// Its numbers in a line: 3 parts · Listen 3 · Repeat 10 · Link ×5 · Whole ×10.
String waySummary(AppLocalizations t, Method m) => [
      if (m.split == CutBy.parts) t.waySumParts(m.size),
      if (m.split == CutBy.ayahs) m.size == 1 ? t.waySumAyah : t.waySumAyahs(m.size),
      if (m.cut && m.first > 0) t.waySumFirst(m.first),
      if (m.listen > 0) '${t.waySumListen(m.listen)}${m.ayahRepeats > 1 ? ' (×${m.ayahRepeats})' : ''}',
      if (m.repeat > 0) t.waySumRepeat(m.repeat),
      if (m.test > 0) t.waySumTest(m.test),
      if (m.cut && m.link != Link.none) t.waySumLink(m.linkRepeat),
      if (m.cut && m.whole > 0) t.waySumEnd(m.whole),
    ].join(' · ');

/// What a step asks: listen to part 2, repeat parts 1–2 together, recite the whole lesson from memory...
String stepTitle(AppLocalizations t, LessonStep s) => switch (s.kind) {
      StepKind.listen => s.whole ? t.stepListenWhole : t.stepListenPart(s.from),
      StepKind.repeat => s.whole
          ? t.stepRepeatWhole
          : (s.from == s.to ? t.stepRepeatPart(s.from) : t.stepRepeatParts(s.from, s.to)),
      StepKind.test => s.whole ? t.stepTestWhole : t.stepTestPart(s.from),
      StepKind.recite => t.stepReciteAll,
    };

/// A step's ayahs ([index]: as the plan's Mushaf counts them): ayahs 4–6, ayah 5, part of ayah 282 (cut at a pause);
/// over two surahs (a lesson of short surahs): their names ([surah]).
String stepAyahs(AppLocalizations t, QuranIndex index, LessonStep s, String Function(int sura) surah) {
  final q = index.q;
  if (q.sura[s.first] != q.sura[s.last]) return '${surah(q.sura[s.first])} – ${surah(q.sura[s.last])}';
  final a = q.ayah[s.first] == 0 ? 1 : q.ayah[s.first], b = q.ayah[s.last]; // from its basmala: from its first ayah
  final cutStart = s.first > 0 && q.sura[s.first - 1] == q.sura[s.first] && q.ayah[s.first - 1] == a;
  final cutEnd = s.last + 1 < index.length && q.sura[s.last + 1] == q.sura[s.last] && q.ayah[s.last + 1] == b;
  if (a == b) return cutStart || cutEnd ? t.stepAyahPart(a) : t.stepAyah(a);
  return cutStart || cutEnd ? t.stepAyahsFromTo(a, b) : t.stepAyahs(a, b);
}

/// A lesson's steps, numbered: each one's title, its ayahs, its times; those done checked, the one it is at
/// ([stage]: null, none) marked; a tap on one ([onTap]). At most [most] (the rest said in a line).
class WaySteps extends StatelessWidget {
  final List<LessonStep> steps;
  final QuranIndex index;
  final int? stage;
  final ValueChanged<int>? onTap;
  final int? most;
  const WaySteps({super.key, required this.steps, required this.index, this.stage, this.onTap, this.most});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final shown = most == null ? steps.length : steps.length.clamp(0, most!);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (var i = 0; i < shown; i++)
        Builder(builder: (context) {
          final s = steps[i];
          final now = i == stage, done = stage != null && i < stage!;
          final row = Padding(
            padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 6),
            child: Row(children: [
              if (done)
                Icon(Icons.check_circle_rounded, size: 24, color: c.primary)
              else
                StepNumber(i + 1, size: 24, muted: !now && stage != null),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(stepTitle(t, s),
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: now ? FontWeight.w700 : FontWeight.w600,
                          color: now ? c.primaryText : (done ? c.soft : c.text),
                          height: 1.35)),
                  Text(stepAyahs(t, index, s, context.surahName),
                      style: TextStyle(fontSize: 12, color: c.soft, height: 1.35)),
                ]),
              ),
              if (s.kind != StepKind.recite)
                Text('×${s.times}',
                    textDirection: TextDirection.ltr,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: now ? c.primaryText : c.soft)),
              if (s.kind == StepKind.recite) Icon(Icons.star_rounded, size: 18, color: Palette.amber400),
            ]),
          );
          final box = Container(
            margin: const EdgeInsets.only(bottom: 4),
            decoration: BoxDecoration(
              color: now ? c.primarySoft : null,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: now ? c.primary : Colors.transparent),
            ),
            child: row,
          );
          return onTap == null
              ? box
              : InkWell(borderRadius: BorderRadius.circular(12), onTap: () => onTap!(i), child: box);
        }),
      if (shown < steps.length)
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 40, top: 2),
          child: Text(t.wayMore(steps.length - shown), style: TextStyle(fontSize: 12.5, color: c.soft)),
        ),
    ]);
  }
}

/// The lesson's steps in a sheet, the one it is at marked: a tap on another goes to it ([onGo]).
Future<void> showLessonSteps(BuildContext context,
        {required List<LessonStep> steps, required QuranIndex index, required int stage, required ValueChanged<int> onGo}) =>
    showSheet<void>(context, builder: (context) {
      final t = AppLocalizations.of(context);
      final c = context.colors;
      return MoreBelow(
        inSheet: true,
        builder: (scroll) => SingleChildScrollView(
          controller: scroll,
          padding: EdgeInsets.fromLTRB(16, 0, 16, 20 + MediaQuery.paddingOf(context).bottom),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(t.stepsAll,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.text)),
            Text(t.stepsAllHelp, textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: c.soft)),
            const SizedBox(height: 12),
            WaySteps(
                steps: steps,
                index: index,
                stage: stage,
                onTap: (i) {
                  Navigator.pop(context);
                  if (i != stage) onGo(i);
                }),
          ]),
        ),
      );
    });

/// A lesson's steps by [method], in a card: [title] and how many steps; the lesson they are of ([lesson], in a pill);
/// a word when it is too short to be cut in the parts the way asks (one short ayah in three: kept whole); the steps
/// numbered (at most [most]).
class WayExample extends StatelessWidget {
  final String title, lesson;
  final Method method;
  final QuranIndex index;
  final (int, int) words;
  final int? most;
  final Key? stepsKey;
  const WayExample(
      {super.key,
      required this.title,
      required this.lesson,
      required this.method,
      required this.index,
      required this.words,
      this.most,
      this.stepsKey});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final steps = stepsOf(method, index, words);
    final parts = cutLesson(index, words, method).length;
    final short = method.split == CutBy.parts && parts < method.size;
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Icon(Icons.format_list_numbered_rounded, color: c.primary),
          const SizedBox(width: 8),
          Expanded(child: Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: c.text))),
          Text(t.wayStepsCount(steps.length), style: TextStyle(fontSize: 12.5, color: c.soft)),
        ]),
        const SizedBox(height: 10),
        // the lesson they are of
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(99)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.menu_book_rounded, size: 16, color: c.primaryText),
              const SizedBox(width: 6),
              Flexible(
                child: Text(lesson,
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: c.primaryText)),
              ),
            ]),
          ),
        ),
        if (short) ...[
          const SizedBox(height: 10),
          Container(
            key: const ValueKey('way-short'),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: Palette.amber500.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              const Icon(Icons.info_outline_rounded, size: 18, color: Palette.amber600),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(t.wayShort(parts), style: TextStyle(fontSize: 13, color: c.text, height: 1.45))),
            ]),
          ),
        ],
        const SizedBox(height: 8),
        WaySteps(key: stepsKey, steps: steps, index: index, most: most),
      ]),
    );
  }
}
