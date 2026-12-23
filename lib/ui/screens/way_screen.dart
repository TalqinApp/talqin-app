// A way of memorizing made or changed by the reader (methods.dart): its name, then in numbered parts: how the lesson
// is cut (whole, so many parts of about the same length, or so many ayahs a part), the whole lesson listened to first,
// each part's listening (each ayah's repeats), repeating and reciting from memory, the parts linked (with all before,
// or with the one before), the whole lesson repeated at the end; reciting it all from memory always last. Above Save,
// a button with how many steps: the lesson's steps as they will be, numbered, on a fixed example (Al-Mulk's first page
// cut in parts; its first five ayahs otherwise), changing as the numbers do. A
// guide (?). Saved, it is the reader's own, kept for their next plans, and the way the plan page gets back. A ready
// way changed ([WayScreen.ready]): its name the app's, kept as the reader's version of it (back to the original with a
// tap).
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../data/library.dart';
import '../../data/methods.dart';
import '../../data/plans.dart' show Lesson;
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../theme.dart';
import '../way_ui.dart';
import '../widgets/common.dart';
import '../widgets/lesson_text.dart' show lessonWords;
import '../widgets/sheet.dart';
import 'lesson_screen.dart' show lessonTitle;
import 'new_plan_screen.dart' show PlanCount, PlanHeader;

/// Makes or changes a way ([initial]: the reader's own is changed; a ready one, or one with no id, makes a new one of
/// theirs; with [ready], the ready one itself is changed), its steps shown on an example (in [index]'s count); the way
/// saved comes back (null: left unsaved).
Future<Method?> editWay(BuildContext context, {required Method initial, QuranIndex? index, bool ready = false}) =>
    Navigator.of(context).push<Method>(MaterialPageRoute(
        builder: (_) => WayScreen(initial: initial, index: index, ready: ready && initial.ready)));

class WayScreen extends StatefulWidget {
  final Method initial;
  final QuranIndex? index;
  final bool ready; // a ready way changed (its name the app's)
  const WayScreen({super.key, required this.initial, this.index, this.ready = false});

  @override
  State<WayScreen> createState() => _WayScreenState();
}

class _WayScreenState extends State<WayScreen> {
  late Method _m = widget.initial.fixed();
  late final bool _own = !widget.initial.ready && widget.initial.id.isNotEmpty;
  late final _name = TextEditingController(text: _own ? widget.initial.name : '');
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _set(Method m) => setState(() => _m = m.fixed());

  /// A new way's name: "my way n", the first n not taken.
  String _defaultName(AppLocalizations t) {
    final taken = {for (final m in context.talqin.plans.methods) m.name};
    var n = 1;
    while (taken.contains(t.wayNameDefault(n))) {
      n++;
    }
    return t.wayNameDefault(n);
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final t = AppLocalizations.of(context);
    final plans = context.talqin.plans;
    if (widget.ready) {
      final kept = await plans.saveMethod(_m.copyWith(id: widget.initial.id), ready: true);
      if (mounted) Navigator.of(context).pop(kept);
      return;
    }
    final name = _name.text.trim().isEmpty ? _defaultName(t) : _name.text.trim();
    final kept = await plans.saveMethod(_m.copyWith(id: _own ? widget.initial.id : '', name: name));
    if (mounted) Navigator.of(context).pop(kept);
  }

  /// A ready way as it comes (the original's numbers; saved, the reader's version of it goes).
  Method get _original => readyMethods.firstWhere((r) => r.id == widget.initial.id);

  void _guide() {
    final t = AppLocalizations.of(context);
    showSheet<void>(context, builder: (context) {
      final c = context.colors;
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.paddingOf(context).bottom),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(t.wayGuideTitle,
              textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: c.text)),
          const SizedBox(height: 12),
          Text(t.wayGuide, style: TextStyle(fontSize: 14.5, color: c.text, height: 1.7)),
          const SizedBox(height: 16),
          FilledButton(onPressed: () => Navigator.pop(context), child: Text(t.howPlansOk)),
        ]),
      );
    });
  }

  /// Changed since the page opened (its numbers or its name): leaving it asks first.
  late final String _opened = jsonEncode(widget.initial.fixed().toJson());
  bool get _changed => jsonEncode(_m.toJson()) != _opened || _name.text != (_own ? widget.initial.name : '');

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _name, // a name typed: changed too
        builder: (context, _) => UnsavedGuard(changed: !_saving && _changed, child: Builder(builder: _page)),
      );

  Widget _page(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    final m = _m;
    final index = widget.index ?? s.library.index!;
    // the example, the same whatever the plan: cut in parts, Al-Mulk's first page (in three parts, as the ready ways);
    // else its first five ayahs
    final example = m.split == CutBy.parts ? _firstPage(index, 67) : const Lesson(0, 67, 1, 5);
    final steps = stepsOf(m, index, lessonWords(index, example));
    final exampleName = m.split == CutBy.parts
        ? t.wayExamplePage(lessonTitle(context, example))
        : t.wayExample(lessonTitle(context, example));
    final cut = m.cut;
    Widget help(String text) => Padding(
          padding: const EdgeInsets.only(top: 2, bottom: 4),
          child: Text(text, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
        );
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(widget.ready
              ? t.wayEditReady(wayName(t, widget.initial))
              : (_own ? t.wayTitleEdit : t.wayTitleNew)),
          actions: [
            IconButton(tooltip: t.wayGuideTitle, onPressed: _guide, icon: const Icon(Icons.help_outline_rounded)),
          ],
        ),
        body: Column(children: [
          Expanded(
            child: MoreBelow(
              builder: (scroll) {
                // the parts numbered as shown (counted afresh each time the list is built)
                var n = 0;
                int next() => ++n;
                return ListView(
                controller: scroll,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: [
                  // a ready way keeps its name; changed from the original, a way back to it (its room kept from the
                  // start: the page below does not move under the finger at the first change)
                  if (!widget.ready)
                    TextField(
                      key: const ValueKey('wayName'),
                      controller: _name,
                      maxLength: 40,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(labelText: t.wayName, hintText: _defaultName(t), counterText: ''),
                      onTapOutside: (_) => FocusScope.of(context).unfocus(),
                    )
                  else
                    Visibility(
                      visible: !_original.sameWay(m),
                      maintainSize: true,
                      maintainAnimation: true,
                      maintainState: true,
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton.icon(
                          key: _original.sameWay(m) ? null : const ValueKey('wayRestore'),
                          onPressed: () => _set(_original),
                          icon: const Icon(Icons.restart_alt_rounded),
                          label: Text(t.wayRestore),
                        ),
                      ),
                    ),
                  // how the lesson is cut
                  PlanHeader(step: next(), icon: Icons.content_cut_rounded, title: t.wayCut),
                  SoftCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      SegmentedButton<CutBy>(
                        showSelectedIcon: false,
                        segments: [
                          for (final (v, label) in [
                            (CutBy.whole, t.wayCutWhole),
                            (CutBy.parts, t.wayCutParts),
                            (CutBy.ayahs, t.wayCutAyahs),
                          ])
                            ButtonSegment(
                                value: v,
                                label: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1, softWrap: false))),
                        ],
                        selected: {m.split},
                        onSelectionChanged: (v) => _set(m.copyWith(
                            split: v.first, size: switch (v.first) { CutBy.parts => 3, CutBy.ayahs => 1, _ => 1 })),
                      ),
                      const SizedBox(height: 6),
                      if (m.split == CutBy.parts)
                        PlanCount(
                            key: const ValueKey('size-parts'),
                            label: t.wayPartsCount,
                            value: m.size,
                            min: 2,
                            max: maxParts,
                            onChanged: (v) => _set(m.copyWith(size: v))),
                      if (m.split == CutBy.ayahs)
                        PlanCount(
                            key: const ValueKey('size-ayahs'),
                            label: t.wayAyahsAPart,
                            value: m.size,
                            min: 1,
                            max: maxAyahsAPart,
                            onChanged: (v) => _set(m.copyWith(size: v))),
                      help(switch (m.split) {
                        CutBy.whole => t.wayCutHelpWhole,
                        CutBy.parts => t.wayCutHelpParts,
                        CutBy.ayahs => t.wayCutHelpAyahs,
                      }),
                    ]),
                  ),
                  // the whole lesson listened to first (in parts)
                  if (cut) ...[
                    PlanHeader(step: next(), icon: Icons.headphones_rounded, title: t.wayFirst),
                    SoftCard(
                      child: PlanCount(
                          key: const ValueKey('first'),
                          label: t.wayListen,
                          value: m.first,
                          min: 0,
                          max: maxListens,
                          onChanged: (v) => _set(m.copyWith(first: v))),
                    ),
                  ],
                  // each part (or the lesson)
                  PlanHeader(step: next(), icon: Icons.repeat_rounded, title: cut ? t.wayEachPart : t.wayTheLesson),
                  SoftCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      PlanCount(
                          key: const ValueKey('listen'),
                          label: t.wayListen,
                          value: m.listen,
                          min: 0,
                          max: maxListens,
                          onChanged: (v) => _set(m.copyWith(listen: v))),
                      if (m.listen > 0)
                        PlanCount(
                            key: const ValueKey('ayahRepeats'),
                            label: t.planAyahRepeats,
                            value: m.ayahRepeats,
                            min: 1,
                            max: maxAyahRepeats,
                            onChanged: (v) => _set(m.copyWith(ayahRepeats: v))),
                      PlanCount(
                          key: const ValueKey('repeat'),
                          label: t.wayRepeat,
                          value: m.repeat,
                          min: 0,
                          max: maxRepeats,
                          onChanged: (v) => _set(m.copyWith(repeat: v))),
                      // repeating: the text hidden more each time (from the second)
                      if (m.repeat > 1)
                        _Toggle(
                            key: const ValueKey('fade'),
                            label: t.wayFadeOption,
                            on: m.fade,
                            onChanged: (v) => _set(m.copyWith(fade: v))),
                      PlanCount(
                          key: const ValueKey('test'),
                          label: t.wayTest,
                          value: m.test,
                          min: 0,
                          max: maxTests,
                          onChanged: (v) => _set(m.copyWith(test: v))),
                      // from memory: some words shown as hints, fewer each time
                      if (m.test > 0)
                        _Toggle(
                            key: const ValueKey('hints'),
                            label: t.wayHintsOption,
                            on: m.hints,
                            onChanged: (v) => _set(m.copyWith(hints: v))),
                    ]),
                  ),
                  // the parts linked as they come, then the whole lesson at the end
                  if (cut) ...[
                    PlanHeader(step: next(), icon: Icons.link_rounded, title: t.wayLink),
                    SoftCard(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        SegmentedButton<Link>(
                          showSelectedIcon: false,
                          segments: [
                            for (final (v, label) in [
                              (Link.none, t.wayLinkNone),
                              (Link.all, t.wayLinkAll),
                              (Link.previous, t.wayLinkPrevious),
                            ])
                              ButtonSegment(
                                  value: v,
                                  label:
                                      FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1, softWrap: false))),
                          ],
                          selected: {m.link},
                          onSelectionChanged: (v) => _set(m.copyWith(link: v.first)),
                        ),
                        if (m.link != Link.none) ...[
                          const SizedBox(height: 6),
                          PlanCount(
                              key: const ValueKey('linkRepeat'),
                              label: t.wayLinkRepeat,
                              value: m.linkRepeat,
                              min: 1,
                              max: maxRepeats,
                              onChanged: (v) => _set(m.copyWith(linkRepeat: v))),
                        ],
                      ]),
                    ),
                    PlanHeader(step: next(), icon: Icons.all_inclusive_rounded, title: t.wayEnd),
                    SoftCard(
                      child: PlanCount(
                          key: const ValueKey('whole'),
                          label: t.wayRepeat,
                          value: m.whole,
                          min: 0,
                          max: maxRepeats,
                          onChanged: (v) => _set(m.copyWith(whole: v))),
                    ),
                  ],
                  // always last: the whole lesson from memory
                  PlanHeader(step: next(), icon: Icons.star_rounded, title: t.stepReciteAll, help: t.wayLast),
                ],
              );
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 12 + MediaQuery.paddingOf(context).bottom),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              // the steps as they will be, on an example: always in sight, how many said on it (changing with the
              // numbers), all of them a tap away
              OutlinedButton(
                key: const ValueKey('preview'),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12)),
                onPressed: () => showSheet<void>(
                  context,
                  builder: (context) => SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.paddingOf(context).bottom),
                    child: WayExample(
                        title: t.waySteps,
                        lesson: exampleName,
                        method: m,
                        index: index,
                        words: lessonWords(index, example)),
                  ),
                ),
                child: Row(children: [
                  const Icon(Icons.format_list_numbered_rounded, size: 20),
                  const SizedBox(width: 8),
                  Expanded(child: Text(t.wayShowSteps, overflow: TextOverflow.ellipsis)),
                  Text(t.wayStepsCount(steps.length), style: TextStyle(fontSize: 12.5, color: c.soft)),
                ]),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: const Icon(Icons.check_rounded),
                  label: Text(t.waySave)),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Surah [sura]'s first page as a lesson: its ayahs on that page (as [index] counts and lays them out).
Lesson _firstPage(QuranIndex index, int sura) {
  final q = index.q, w = index.firstWord(sura, 1)!;
  final last = index.pages.pageLast[index.pageOf(w) - 1];
  final to = q.sura[last] == sura ? q.ayah[last] : index.ayahCount(sura);
  return Lesson(0, sura, 1, max(1, to));
}

/// A choice on or off in a line: its words, a switch at the end (a tap on the words too).
class _Toggle extends StatelessWidget {
  final String label;
  final bool on;
  final ValueChanged<bool> onChanged;
  const _Toggle({super.key, required this.label, required this.on, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => onChanged(!on),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(4, 2, 0, 2),
        child: Row(children: [
          Expanded(child: Text(label, style: TextStyle(fontSize: 14, color: c.text))),
          Switch(value: on, onChanged: onChanged),
        ]),
      ),
    );
  }
}
