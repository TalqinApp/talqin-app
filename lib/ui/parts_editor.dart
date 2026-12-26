// «عدّل المقاطع»: a lesson's parts, each in its own light colour with its number; a dot at each ayah's end and each
// pause sign, where a part may end: a tap cuts there (or joins again), + and − give more or fewer parts (cut evenly).
// Kept for that lesson only; the plan's way stays as it is.

import 'package:flutter/material.dart';

import '../data/library.dart';
import '../data/methods.dart';
import '../data/plans.dart';
import '../l10n/app_localizations.dart';
import '../services.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/sheet.dart';

/// The parts' colours, in turn.
const _tints = [Color(0xFF10B981), Color(0xFFF59E0B), Color(0xFF38BDF8), Color(0xFFA78BFA)];

/// Lesson [l] of [p] ([words] in [index], the plan's Mushaf) cut by the reader; saved when they say so.
Future<void> editParts(BuildContext context, Plan p, Lesson l, QuranIndex index, (int, int) words) =>
    showSheet<void>(context, builder: (context) => _PartsEditor(plan: p, lesson: l, index: index, words: words));

class _PartsEditor extends StatefulWidget {
  final Plan plan;
  final Lesson lesson;
  final QuranIndex index;
  final (int, int) words;
  const _PartsEditor({required this.plan, required this.lesson, required this.index, required this.words});

  @override
  State<_PartsEditor> createState() => _PartsEditorState();
}

class _PartsEditorState extends State<_PartsEditor> {
  late final Set<int> _points = cutPoints(widget.index, widget.words).toSet();
  late List<int> _cuts = _cutsOf(widget.plan.partsOf(widget.index, widget.words));
  late final List<int> _way = _cutsOf(cutLesson(widget.index, widget.words, widget.plan.method)); // as the way cuts

  static List<int> _cutsOf(List<(int, int)> parts) => [for (final (_, b) in parts.take(parts.length - 1)) b];

  int get _parts => _cuts.length + 1;

  /// So many parts, cut evenly (as a way of so many parts would).
  void _count(int n) {
    final m = widget.plan.method.copyWith(split: CutBy.parts, size: n);
    final cuts = n <= 1 ? <int>[] : _cutsOf(cutLesson(widget.index, widget.words, m));
    if (cuts.length + 1 != n) return; // no room for more
    setState(() => _cuts = cuts);
  }

  void _toggle(int w) => setState(() => _cuts = ([..._cuts.where((x) => x != w), if (!_cuts.contains(w)) w])..sort());

  Future<void> _save() async {
    final s = context.talqin;
    final same = _cuts.length == _way.length && Iterable.generate(_way.length).every((i) => _cuts[i] == _way[i]);
    await s.plans.setCuts(widget.plan, widget.lesson, widget.index, widget.words, same ? null : _cuts);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    final q = widget.index.q;
    final (first, last) = widget.words;
    final size = 22.0 * s.settings.quranSize / 27;
    final dark = Theme.of(context).brightness == Brightness.dark;
    // each word's part (0 the first)
    var part = 0;
    final children = <Widget>[];
    Color tint(int i) => _tints[i % _tints.length];
    Widget number(int i) => Container(
          key: ValueKey('part.$i'),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: tint(i), shape: BoxShape.circle),
          child: Text('${i + 1}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Colors.white)),
        );
    children.add(number(0));
    for (var w = first; w <= last; w++) {
      final bg = tint(part).withValues(alpha: dark ? 0.2 : 0.14);
      children.add(Container(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        margin: const EdgeInsets.symmetric(vertical: 2),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
        child: Text(q.text[w], style: TextStyle(fontFamily: mushafFont, fontSize: size, height: 1.8, color: c.quranText)),
      ));
      final ayah = q.ayah[w];
      if (ayah != 0 && (w == last || q.ayah[w + 1] != ayah || q.sura[w + 1] != q.sura[w])) {
        children.add(Padding(padding: const EdgeInsets.symmetric(horizontal: 2), child: NumberBadge(ayah, size: 26)));
      }
      if (_points.contains(w)) {
        final cut = _cuts.contains(w);
        children.add(Semantics(
          button: true,
          label: cut ? t.partsJoin : t.partsCut,
          child: InkResponse(
            key: ValueKey('cut.$w'),
            onTap: () => _toggle(w),
            radius: 20,
            child: SizedBox(
              width: 30,
              height: size * 1.8,
              child: Center(
                child: Container(
                  width: cut ? 16 : 12,
                  height: cut ? 16 : 12,
                  decoration: BoxDecoration(
                    color: cut ? c.primary : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(color: cut ? c.primary : c.soft, width: 1.6),
                  ),
                  child: cut ? Icon(Icons.content_cut_rounded, size: 10, color: c.onPrimary) : null,
                ),
              ),
            ),
          ),
        ));
        if (cut) {
          part++;
          children.add(number(part));
        }
      }
    }
    final started = widget.plan.current?.index == widget.lesson.index && (widget.plan.stage > 0 || widget.plan.count > 0);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
            child: Text(t.partsTitle, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: c.text)),
          ),
          // how many parts: fewer, more (cut evenly)
          IconButton.outlined(
            key: const ValueKey('parts.less'),
            tooltip: t.partsLess,
            onPressed: _parts > 1 ? () => _count(_parts - 1) : null,
            icon: const Icon(Icons.remove_rounded),
          ),
          SizedBox(
            width: 34,
            child: Text('$_parts',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: c.primaryText)),
          ),
          IconButton.outlined(
            key: const ValueKey('parts.more'),
            tooltip: t.partsMore,
            onPressed: _parts < maxParts && _parts <= _points.length ? () => _count(_parts + 1) : null,
            icon: const Icon(Icons.add_rounded),
          ),
        ]),
        const SizedBox(height: 4),
        Text(t.partsHelp, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.4)),
        const SizedBox(height: 10),
        Flexible(
          child: SoftCard(
            padding: const EdgeInsets.all(10),
            child: SingleChildScrollView(
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 2,
                  children: children,
                ),
              ),
            ),
          ),
        ),
        if (started) ...[
          const SizedBox(height: 8),
          Text(t.partsRestart, style: TextStyle(fontSize: 12, color: c.soft)),
        ],
        const SizedBox(height: 12),
        Row(children: [
          TextButton(
            key: const ValueKey('parts.way'),
            onPressed: () => setState(() => _cuts = [..._way]),
            child: Text(t.partsAsWay),
          ),
          const Spacer(),
          FilledButton.icon(
            key: const ValueKey('parts.save'),
            onPressed: _save,
            icon: const Icon(Icons.check_rounded),
            label: Text(t.partsSave),
          ),
        ]),
      ]),
    );
  }
}
