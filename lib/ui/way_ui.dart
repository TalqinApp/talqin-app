// A way of memorizing (methods.dart) as the reader sees it: its name and what it does in a line, a lesson's steps by
// it (each one's title, its ayahs, how many times), numbered, the one the lesson is at marked; the lesson's steps in a
// sheet, a tap on one going to it.
import 'dart:math';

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
      'fade' => t.wayFade,
      'fadeParts' => t.wayFadeParts,
      _ => m.name.isNotEmpty ? m.name : t.wayNameDefault(1),
    };

/// Who a ready way suits, in a line (the reader's own: null).
String? wayFor(AppLocalizations t, Method m) => switch (m.id) {
      'whole' => t.wayForWhole,
      'parts' => t.wayForParts,
      'linked' => t.wayForLinked,
      'ayahs' => t.wayForAyahs,
      'fade' => t.wayForFade,
      'fadeParts' => t.wayForFadeParts,
      _ => null,
    };

/// Its icon: a ready one's own, the reader's a common one.
IconData wayIcon(Method m) => switch (m.id) {
      'whole' => Icons.menu_book_rounded,
      'parts' => Icons.view_agenda_rounded,
      'linked' => Icons.link_rounded,
      'ayahs' => Icons.format_list_numbered_rounded,
      'fade' => Icons.visibility_off_rounded,
      'fadeParts' => Icons.layers_rounded,
      _ => Icons.tune_rounded,
    };

/// What sets it apart, in a few words each: its parts, linked, the text fading, hints.
List<String> wayTags(AppLocalizations t, Method m) => [
      if (m.split == CutBy.parts) t.waySumParts(m.size),
      if (m.split == CutBy.ayahs) m.size == 1 ? t.waySumAyah : t.waySumAyahs(m.size),
      if (m.cut && m.link != Link.none) t.wayTagLink,
      if (m.fade && m.repeat > 1) t.wayTagFade,
      if (m.hints && m.test > 0) t.wayTagHints,
    ];

/// What it does, in a line: a ready one's own words when it is as ready, else its numbers.
String wayHelp(AppLocalizations t, Method m) {
  final ready = readyMethods.where((r) => r.id == m.id).firstOrNull;
  if (ready != null && ready.sameWay(m)) {
    return switch (m.id) {
      'whole' => t.wayWholeHelp,
      'parts' => t.wayPartsHelp,
      'linked' => t.wayLinkedHelp,
      'fade' => t.wayFadeHelp,
      'fadeParts' => t.wayFadePartsHelp,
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
      if (m.repeat > 1 && m.fade) t.wayTagFade,
      if (m.test > 0) t.waySumTest(m.test),
      if (m.test > 0 && m.hints) t.wayTagHints,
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
/// ([stage]: null, none) marked («you're here» on it when a tap goes to a step); a tap on one ([onTap]). At most
/// [most] (the rest behind a button that shows them); or only those from [from] to [to] (not included), numbered as
/// among them all.
/// What each part is (part 1: ayahs 1–4, ...), above the steps that name them: badges in a row (none: one part).
class WayParts extends StatelessWidget {
  final List<LessonStep> steps;
  final QuranIndex index;
  const WayParts({super.key, required this.steps, required this.index});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final parts = <int, LessonStep>{
      for (final s in steps)
        if (s.parts > 1 && s.from == s.to) s.from: s,
    };
    if (parts.length < 2) return const SizedBox.shrink();
    final keys = parts.keys.toList()..sort();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(key: const ValueKey('way-parts'), spacing: 6, runSpacing: 6, children: [
        for (final n in keys)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
                color: c.card, borderRadius: BorderRadius.circular(99), border: Border.all(color: c.primary.withValues(alpha: 0.35))),
            child: Text(t.wayPartIs(n, stepAyahs(t, index, parts[n]!, context.surahName)),
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: c.primaryText, height: 1.35)),
          ),
      ]),
    );
  }
}

class WaySteps extends StatefulWidget {
  final List<LessonStep> steps;
  final QuranIndex index;
  final int? stage;
  final ValueChanged<int>? onTap;
  final int? most;
  final int from;
  final int? to;
  const WaySteps(
      {super.key, required this.steps, required this.index, this.stage, this.onTap, this.most, this.from = 0, this.to});

  @override
  State<WaySteps> createState() => _WayStepsState();
}

class _WayStepsState extends State<WaySteps> {
  bool _all = false; // the rest shown (its button tapped)
  final _scroll = ScrollController(); // ...then scrolled in their box (its bar on it, not on the page)

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final WaySteps(:steps, :index, :stage, :onTap, :most, :from, :to) = widget;
    final end = to ?? steps.length;
    final shown = most == null || _all ? end : (from + most).clamp(from, end);
    final rows = <Widget>[
      for (var i = from; i < shown; i++)
        Builder(builder: (context) {
          final s = steps[i];
          final now = i == stage, done = stage != null && i < stage;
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
                  // its ayahs in a badge (part 1: ayahs 1–4), as the way's own badges
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                          color: now ? c.card : c.primarySoft, borderRadius: BorderRadius.circular(99)),
                      child: Text(stepAyahs(t, index, s, context.surahName),
                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: c.primaryText, height: 1.35)),
                    ),
                  ),
                ]),
              ),
              if (now && onTap != null)
                Container(
                  margin: const EdgeInsetsDirectional.only(end: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: c.primary, borderRadius: BorderRadius.circular(99)),
                  child: Text(t.stepsHere,
                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: c.onPrimary)),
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
              : InkWell(borderRadius: BorderRadius.circular(12), onTap: () => onTap(i), child: box);
        }),
    ];
    // all of them shown after the button: in their own box, as tall as those shown before, scrolled inside it (a long
    // way has 30 more)
    if (most != null && _all && end - from > most) {
      return ConstrainedBox(
        constraints: BoxConstraints(maxHeight: most * 62.0),
        child: Scrollbar(
          controller: _scroll,
          thumbVisibility: true,
          child: SingleChildScrollView(
            key: const ValueKey('way-all'),
            controller: _scroll,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows),
          ),
        ),
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      ...rows,
      if (shown < end)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: const ValueKey('way-more'),
            onPressed: () => setState(() => _all = true),
            icon: const Icon(Icons.expand_more_rounded, size: 20),
            label: Text(t.wayShowRest(end - shown)),
          ),
        ),
    ]);
  }
}

/// A lesson's steps in groups: those before its first part, each part's (from its first step to the one before the
/// next part's first), those after its last part. A lesson not cut in parts: none (null). Each: its first step and
/// the one after its last, and its part (0: before; parts + 1: after).
List<(int, int, int)>? stepGroups(List<LessonStep> steps) {
  final parts = steps.isEmpty ? 0 : steps.first.parts;
  if (parts < 2) return null;
  int key(LessonStep s) => s.whole ? -1 : s.to;
  final out = <(int, int, int)>[];
  var seen = 0; // the newest part met so far
  for (var i = 0; i < steps.length; i++) {
    final k = key(steps[i]);
    final part = k >= 0 ? k : (seen == 0 ? 0 : (seen >= parts ? parts + 1 : seen));
    if (k > seen) seen = k;
    if (out.isNotEmpty && out.last.$3 == part) {
      out.last = (out.last.$1, i + 1, part);
    } else {
      out.add((i, i + 1, part));
    }
  }
  return out;
}

/// Where a lesson stands, in a line: its part and the step it is at (a lesson in parts), or the step of all; null when
/// it has [steps] none.
String? lessonWhere(AppLocalizations t, List<LessonStep> steps, int stage) {
  if (steps.isEmpty) return null;
  return '${stepPlace(t, steps, stage)} · ${stepTitle(t, steps[stage.clamp(0, steps.length - 1)])}';
}

/// Where step [stage] is in the lesson: its part (a lesson in parts), or its number of all.
String stepPlace(AppLocalizations t, List<LessonStep> steps, int stage) {
  final i = stage.clamp(0, steps.length - 1), now = steps[i];
  final group = stepGroups(steps)?.where((g) => i >= g.$1 && i < g.$2).firstOrNull;
  return group != null && group.$3 >= 1 && group.$3 <= now.parts
      ? t.stepsPart(group.$3, now.parts)
      : t.stepOf(i + 1, steps.length);
}

/// The lesson's steps in a sheet, the one it is at marked: a tap on another goes to it ([onGo]). A lesson in parts:
/// by part (each with how far it has come, the one it is at open, the others a tap away); a button to go on.
Future<void> showLessonSteps(BuildContext context,
        {required List<LessonStep> steps,
        required QuranIndex index,
        required int stage,
        int count = 0,
        required ValueChanged<int> onGo}) =>
    showSheet<void>(context, builder: (context) {
      final t = AppLocalizations.of(context);
      final c = context.colors;
      void go(int i) {
        Navigator.pop(context);
        if (i != stage) onGo(i);
      }

      final groups = stepGroups(steps);
      return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Flexible(
          child: MoreBelow(
            inSheet: true,
            builder: (scroll) => SingleChildScrollView(
              controller: scroll,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(t.stepsAll,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.text)),
                Text(t.stepsAllHelp, textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: c.soft)),
                Center(child: WayParts(steps: steps, index: index)),
                const SizedBox(height: 12),
                if (groups == null)
                  WaySteps(steps: steps, index: index, stage: stage, onTap: go)
                else
                  for (final g in groups)
                    _StepGroup(
                        key: ValueKey('stepGroup${g.$3}'),
                        steps: steps,
                        group: g,
                        index: index,
                        stage: stage,
                        count: count,
                        onTap: go),
              ]),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + MediaQuery.paddingOf(context).bottom),
          child: SizedBox(
            height: 52,
            child: FilledButton(
                key: const ValueKey('stepsGoOn'),
                onPressed: () => Navigator.pop(context),
                child: Text(t.planContinue)),
          ),
        ),
      ]);
    });

/// A group of a lesson's steps ([stepGroups]): its name (a part: which, of how many, and its ayahs), a check when all
/// are done, else a bar of how far it has come; its steps under it: all open (a dozen steps or fewer), else only where
/// the lesson is (a tap on a name opens or closes it).
class _StepGroup extends StatefulWidget {
  final List<LessonStep> steps;
  final (int, int, int) group;
  final QuranIndex index;
  final int stage, count;
  final ValueChanged<int> onTap;
  const _StepGroup(
      {super.key,
      required this.steps,
      required this.group,
      required this.index,
      required this.stage,
      required this.count,
      required this.onTap});

  @override
  State<_StepGroup> createState() => _StepGroupState();
}

class _StepGroupState extends State<_StepGroup> {
  late bool _open = _here || widget.steps.length <= 12;

  bool get _here => widget.stage >= widget.group.$1 && widget.stage < widget.group.$2;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final (from, to, part) = widget.group;
    final steps = widget.steps, stage = widget.stage, parts = steps.first.parts;
    // how far it has come: each step by its times (the one it is at: those done of them)
    var all = 0, done = 0;
    for (var i = from; i < to; i++) {
      all += steps[i].times;
      done += i < stage ? steps[i].times : (i == stage ? min(widget.count, steps[i].times) : 0);
    }
    final finished = stage >= to;
    // a part's ayahs: as its own steps (its listening or repeating alone) say them
    final own = steps.sublist(from, to).where((s) => s.from == part && s.to == part).firstOrNull;
    final name = part == 0 ? t.stepsBefore : (part > parts ? t.stepsEnd : t.stepsPart(part, parts));
    final ayahs = own == null ? null : stepAyahs(t, widget.index, own, context.surahName);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _here ? c.primary : c.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        InkWell(
          onTap: () => setState(() => _open = !_open),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text.rich(
                    TextSpan(children: [
                      TextSpan(text: name),
                      if (ayahs != null)
                        TextSpan(text: ' · $ayahs', style: TextStyle(fontWeight: FontWeight.w400, color: c.soft)),
                    ]),
                    style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: c.text),
                  ),
                  if (!finished) ...[
                    const SizedBox(height: 7),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                          value: all == 0 ? 0 : done / all, minHeight: 5, backgroundColor: c.line, color: c.primary),
                    ),
                  ],
                ]),
              ),
              const SizedBox(width: 8),
              if (finished) Icon(Icons.check_circle_rounded, size: 22, color: c.primary),
              Icon(_open ? Icons.expand_less_rounded : Icons.expand_more_rounded, color: c.soft),
            ]),
          ),
        ),
        if (_open)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
            child: WaySteps(
                steps: steps, index: widget.index, stage: stage, onTap: widget.onTap, from: from, to: to),
          ),
      ]),
    );
  }
}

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
        WayParts(steps: steps, index: index),
        const SizedBox(height: 8),
        WaySteps(key: stepsKey, steps: steps, index: index, most: most),
      ]),
    );
  }
}
