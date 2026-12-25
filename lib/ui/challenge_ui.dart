// What the challenges' screens share (challenges.dart): each game's name, help, icon and colour; "what I memorize"
// as text and its sheet; a stretch of the Quran picked (a surah, a juz, pages, from an ayah to an ayah); each game's
// sheet before it starts; the words of a passage or a question in the Mushaf being read (its page images, or the text);
// the result at the end (the points and any badge: badges.dart); and the dashboard's card.
import 'dart:math';

import 'package:flutter/foundation.dart' show listEquals, setEquals;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../data/challenges.dart';
import '../data/library.dart';
import '../data/hifz.dart' show addAyahs, partsOf;
import '../data/plans.dart' show Part;
import '../l10n/app_localizations.dart';
import '../services.dart';
import 'badges.dart';
import '../data/mushafs.dart' show MushafKind;
import 'mushaf/image_page.dart' show LessonImages;
import 'mushaf/strip.dart';
import 'mushaf/paper.dart' show PaperLook;
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/lesson_text.dart';
import 'widgets/sheet.dart';

/// A game's look: its name, what it is, its icon and colour.
({String name, String help, IconData icon, Color color}) gameLook(AppLocalizations t, Game g) => switch (g) {
      Game.hidden => (name: t.chHidden, help: t.chHiddenHelp, icon: Icons.visibility_off_rounded, color: const Color(0xFF0D9488)),
      Game.flash => (name: t.chFlash, help: t.chFlashHelp, icon: Icons.bolt_rounded, color: const Color(0xFFD97706)),
      Game.pageStarts =>
        (name: t.chPageStarts, help: t.chPageStartsHelp, icon: Icons.auto_stories_rounded, color: const Color(0xFF2563EB)),
      Game.nextAyah => (name: t.chNextAyah, help: t.chNextAyahHelp, icon: Icons.redo_rounded, color: const Color(0xFF7C3AED)),
      Game.finishAyah =>
        (name: t.chFinishAyah, help: t.chFinishAyahHelp, icon: Icons.short_text_rounded, color: const Color(0xFF65A30D)),
      Game.similar => (name: t.chSimilar, help: t.chSimilarHelp, icon: Icons.compare_arrows_rounded, color: const Color(0xFFDB2777)),
      Game.whereIs => (name: t.chWhereIs, help: t.chWhereIsHelp, icon: Icons.travel_explore_rounded, color: const Color(0xFF0891B2)),
    };

/// A game's colour as text and lines in this theme (lighter in the dark one).
Color gameTint(BuildContext context, Game g) {
  final color = gameLook(AppLocalizations.of(context), g).color;
  return Theme.of(context).brightness == Brightness.dark ? Color.lerp(color, Colors.white, 0.35)! : color;
}

/// A stretch of the Quran as text: سورة البقرة, الجزء 30, الصفحات 3–5, البقرة 1 – آل عمران 4.
String spanText(BuildContext context, Span s) {
  final t = AppLocalizations.of(context);
  final index = context.talqin.mushafs.reading;
  if (index != null) s = s.shownIn(index); // its ayahs as the Mushaf read numbers them
  return switch (s.kind) {
    SpanKind.surah => t.surahName(context.surahName(s.a)),
    SpanKind.juz => t.juzN(s.a),
    SpanKind.hizb => t.hizbN(s.a),
    SpanKind.pages => s.a == s.b ? t.pageN(s.a) : t.chPages(min(s.a, s.b), max(s.a, s.b)),
    SpanKind.ayahs => s.a == s.c
        ? (s.b == s.d ? '${context.surahName(s.a)} ${s.b}' : t.chAyahsIn(context.surahName(s.a), s.b, s.d))
        : t.chAyahsSpan(context.surahName(s.a), s.b, context.surahName(s.c), s.d),
  };
}

/// Hizb [h] to choose: its number and where it starts (its surah, and its ayah when not the first), as [index] counts.
String hizbChoice(BuildContext context, QuranIndex index, int h) {
  final w = index.hizbFirsts[h - 1], q = index.q;
  final s = q.sura[w], a = q.ayah[w];
  final at = a <= 1 ? context.surahName(s) : '${context.surahName(s)} $a';
  return '${AppLocalizations.of(context).hizbN(h)} · $at';
}

/// What the reader memorized, in a line, kind by kind: one (or two surahs) by name, more by how many: «سورة البقرة،
/// سورة الفاتحة، 5 أجزاء، 12 صفحة».
String rangeText(BuildContext context, MemoRange r) {
  final t = AppLocalizations.of(context);
  if (r.isEmpty) return t.chRangeNone;
  final parts = <String>[];
  for (final k in [SpanKind.surah, SpanKind.juz, SpanKind.hizb, SpanKind.pages, SpanKind.ayahs]) {
    final of = [for (final s in r.spans) if (s.kind == k) s];
    if (of.isEmpty) continue;
    if (of.length == 1 || (k == SpanKind.surah && of.length == 2)) {
      parts.addAll([for (final s in of) spanText(context, s)]);
      continue;
    }
    parts.add(switch (k) {
      SpanKind.surah => t.chSurahCount(of.length),
      SpanKind.juz => t.wirdJuzs(of.length),
      SpanKind.hizb => t.wirdHizbs(of.length),
      SpanKind.pages => t.wirdPages(of.fold(0, (n, s) => n + s.b - s.a + 1)),
      SpanKind.ayahs => t.chAyahStretches(of.length),
    });
  }
  return parts.join('، ');
}

// ---------------------------------------------------------------------------------------------------------------------
// Picking a stretch

/// Picks a stretch: its kind (surah, juz, pages, ayahs), then the surah, the juz, the pages, or the ayahs; [onChanged]
/// with it, or null while it is not a stretch of this Mushaf.
class SpanPicker extends StatefulWidget {
  final Span? initial;
  final ValueChanged<Span?> onChanged;
  const SpanPicker({super.key, this.initial, required this.onChanged});

  @override
  State<SpanPicker> createState() => _SpanPickerState();
}

class _SpanPickerState extends State<SpanPicker> {
  late SpanKind _kind = widget.initial?.kind ?? SpanKind.surah;
  late int _sura = widget.initial?.kind == SpanKind.surah ? widget.initial!.a : 1;
  late int _juz = widget.initial?.kind == SpanKind.juz ? widget.initial!.a : 30;
  late int _hizb = widget.initial?.kind == SpanKind.hizb ? widget.initial!.a : 60;
  late final _p1 = TextEditingController(text: widget.initial?.kind == SpanKind.pages ? '${widget.initial!.a}' : '');
  late final _p2 = TextEditingController(text: widget.initial?.kind == SpanKind.pages ? '${widget.initial!.b}' : '');
  late int _s1 = widget.initial?.kind == SpanKind.ayahs ? widget.initial!.a : 1;
  late int _s2 = widget.initial?.kind == SpanKind.ayahs ? widget.initial!.c : 1;
  late final _a1 = TextEditingController(text: widget.initial?.kind == SpanKind.ayahs ? '${widget.initial!.b}' : '1');
  late final _a2 = TextEditingController(text: widget.initial?.kind == SpanKind.ayahs ? '${widget.initial!.d}' : '');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _tell());
  }

  @override
  void dispose() {
    for (final c in [_p1, _p2, _a1, _a2]) {
      c.dispose();
    }
    super.dispose();
  }

  Span? get _span {
    int? n(TextEditingController c) => int.tryParse(c.text.trim());
    return switch (_kind) {
      SpanKind.surah => Span.surah(_sura),
      SpanKind.juz => Span.juz(_juz),
      SpanKind.hizb => Span.hizb(_hizb),
      // both ends typed: a field left empty is no stretch yet (start stays off)
      SpanKind.pages => n(_p1) == null || n(_p2) == null ? null : Span.pages(n(_p1)!, n(_p2)!),
      SpanKind.ayahs => n(_a1) == null || n(_a2) == null
          ? null
          : Span.ayahs(_s1, n(_a1)!, _s2, n(_a2)!).typedIn(context.talqin.mushafs.reading!),
    };
  }

  void _tell() {
    final s = _span, index = context.talqin.mushafs.reading!;
    widget.onChanged(s != null && s.words(index) != null ? s : null);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final index = context.talqin.mushafs.reading!;
    Widget surahs(int value, ValueChanged<int> on, {String? label}) => DropdownButtonFormField<int>(
          key: ValueKey('$label$value'),
          initialValue: value,
          isExpanded: true,
          decoration: InputDecoration(labelText: label ?? t.chSurah),
          items: [
            for (var s = 1; s <= index.surahCount; s++)
              DropdownMenuItem(value: s, child: Text('$s · ${context.surahName(s)}', overflow: TextOverflow.ellipsis)),
          ],
          onChanged: (v) {
            if (v == null) return;
            setState(() => on(v));
            _tell();
          },
        );
    Widget number(TextEditingController c, String label) => TextField(
          controller: c,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          decoration: InputDecoration(labelText: label),
          onChanged: (_) => _tell(),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SegmentedButton<SpanKind>(
        showSelectedIcon: false,
        style: SegmentedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 2)),
        segments: [
          // each on one line: a narrow phone makes the word a little smaller, never cuts it in two
          for (final (k, label) in [
            (SpanKind.surah, t.chSurah),
            (SpanKind.juz, t.chJuz),
            (SpanKind.hizb, t.chHizb),
            (SpanKind.pages, t.chPagesKind),
            (SpanKind.ayahs, t.chAyahsKind),
          ])
            ButtonSegment(
                value: k, label: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1, softWrap: false))),
        ],
        selected: {_kind},
        onSelectionChanged: (v) {
          setState(() => _kind = v.first);
          _tell();
        },
      ),
      const SizedBox(height: 14),
      switch (_kind) {
        SpanKind.surah => surahs(_sura, (v) => _sura = v),
        SpanKind.juz => DropdownButtonFormField<int>(
            initialValue: _juz,
            isExpanded: true,
            decoration: InputDecoration(labelText: t.chJuz),
            items: [for (var j = 1; j <= 30; j++) DropdownMenuItem(value: j, child: Text(t.juzN(j)))],
            onChanged: (v) {
              if (v == null) return;
              setState(() => _juz = v);
              _tell();
            },
          ),
        SpanKind.hizb => DropdownButtonFormField<int>(
            initialValue: _hizb,
            isExpanded: true,
            decoration: InputDecoration(labelText: t.chHizb),
            items: [
              for (var h = 1; h <= index.hizbFirsts.length; h++)
                DropdownMenuItem(value: h, child: Text(hizbChoice(context, index, h), overflow: TextOverflow.ellipsis)),
            ],
            onChanged: (v) {
              if (v == null) return;
              setState(() => _hizb = v);
              _tell();
            },
          ),
        SpanKind.pages => Row(children: [
            Expanded(child: number(_p1, t.chFromPage)),
            const SizedBox(width: 12),
            Expanded(child: number(_p2, t.chToPage)),
          ]),
        SpanKind.ayahs => Column(children: [
            Row(children: [
              Expanded(flex: 3, child: surahs(_s1, (v) => _s1 = v, label: t.chFrom)),
              const SizedBox(width: 10),
              Expanded(flex: 2, child: number(_a1, t.chAyah)),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(flex: 3, child: surahs(_s2, (v) => _s2 = v, label: t.chTo)),
              const SizedBox(width: 10),
              Expanded(flex: 2, child: number(_a2, t.chAyah)),
            ]),
          ]),
      },
    ]);
  }
}

/// "What I memorize" for the challenges: surahs and juz ticked in a list (many at once; the surahs searched by name or
/// number), pages or ayahs typed, those of the memorization plans with a tap; one button saves it all. Then, if the
/// review lacks some of it, offered there too ([alsoSave]).
Future<void> showMemoRange(BuildContext context) async {
  final s = context.talqin;
  final r = await showSheet<(MemoRange, bool)>(context, builder: (_) => const _RangeSheet());
  if (r == null) return;
  s.challenges.range = r.$1;
  if (context.mounted) await syncReview(context);
}

/// More memorized, added to the review: the same sheet (what is memorized already faded), with when it was memorized.
/// Then the challenges made the same, if the reader wants.
Future<void> addMemorized(BuildContext context) async {
  final s = context.talqin;
  final r = await showSheet<(MemoRange, bool)>(context, builder: (_) => const _RangeSheet(review: true));
  if (r == null) return;
  await s.plans.addMemorized(memoParts(s, r.$1, without: s.plans.memorized(s.library.index!)), recent: r.$2);
  if (context.mounted) await syncChallenges(context);
}

/// The review changed (added to, or something taken off): the challenges' range made all that is memorized (the
/// plans' lessons and what was added), if it is not already and the reader wants.
Future<void> syncChallenges(BuildContext context) async {
  final s = context.talqin;
  final reading = s.mushafs.reading, text = s.library.index;
  if (reading == null || text == null) return;
  final mine = rangeFromLearned(reading.text, s.plans.memorized(reading.text)).pruned(reading);
  if (listEquals(mine.words(reading), s.challenges.range.words(reading))) return;
  if (await alsoSave(context, toReview: false)) s.challenges.range = mine;
}

/// The challenges' range saved: what was added to the review made the same, if it is not already and the reader
/// wants (the plans' lessons stay memorized).
Future<void> syncReview(BuildContext context) async {
  final s = context.talqin;
  final text = s.library.index;
  if (text == null) return;
  final want = <int, Set<int>>{};
  addAyahs(want, memoParts(s, s.challenges.range));
  final have = s.plans.memorized(text), learned = s.plans.learnedAyahs(text);
  final after = {for (final e in want.entries) e.key: {...e.value}};
  for (final e in learned.entries) {
    after.putIfAbsent(e.key, () => {}).addAll(e.value);
  }
  bool same(Map<int, Set<int>> a, Map<int, Set<int>> b) {
    final keys = {...a.keys, ...b.keys}.where((k) => (a[k]?.isNotEmpty ?? false) || (b[k]?.isNotEmpty ?? false));
    return keys.every((k) => setEquals(a[k] ?? const {}, b[k] ?? const {}));
  }

  if (same(after, have)) return;
  if (await alsoSave(context, toReview: true)) await s.plans.setMemorized(text, want);
}

/// [r]'s ayahs as the review counts them (the library's text), those in [without] left out.
List<Part> memoParts(Services s, MemoRange r, {Map<int, Set<int>>? without}) {
  final reading = s.mushafs.reading, to = s.library.index;
  if (reading == null || to == null || reading.length != to.length) return const [];
  final ayahs = <(int, int)>[];
  for (final (a, b) in r.words(reading)) {
    for (var w = a; w <= b; w++) {
      final x = (to.q.sura[w], to.q.ayah[w]);
      if (x.$2 == 0 || (without?[x.$1]?.contains(x.$2) ?? false)) continue;
      if (ayahs.isEmpty || ayahs.last != x) ayahs.add(x); // each ayah once (its words one after another)
    }
  }
  return partsOf(ayahs);
}

/// Saved in one page (the review's memorized or the challenges' range): saved in the other too? Asked, with a tick to
/// keep the answer (Settings.memoSync); [toReview]: the other is the review.
Future<bool> alsoSave(BuildContext context, {required bool toReview}) async {
  final settings = context.talqin.settings;
  if (settings.memoSync case final kept?) return kept;
  final t = AppLocalizations.of(context);
  var keep = false;
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, set) => AlertDialog(
        title: Text(toReview ? t.memoAlsoReview : t.memoAlsoChallenges),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(toReview ? t.memoAlsoReviewText : t.memoAlsoChallengesText),
          const SizedBox(height: 8),
          CheckboxListTile(
            key: const ValueKey('memoKeep'),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: keep,
            onChanged: (v) => set(() => keep = v ?? false),
            title: Text(t.memoDontAsk),
          ),
        ]),
        actions: [
          TextButton(key: const ValueKey('memoNo'), onPressed: () => Navigator.pop(context, false), child: Text(t.memoNo)),
          FilledButton(key: const ValueKey('memoYes'), onPressed: () => Navigator.pop(context, true), child: Text(t.memoYes)),
        ],
      ),
    ),
  );
  if (yes == null) return false;
  if (keep) settings.memoSync = yes;
  return yes;
}

/// The sheet: the challenges' range (all of it, as saved before), more memorized for the review ([review]: nothing
/// ticked at first, when it was memorized asked, «add»), or a game's own stretches ([pick]: those chosen before).
class _RangeSheet extends StatefulWidget {
  final bool review;
  final List<Span>? pick;
  const _RangeSheet({this.review = false, this.pick});

  @override
  State<_RangeSheet> createState() => _RangeSheetState();
}

class _RangeSheetState extends State<_RangeSheet> {
  late final Services s = context.talqin;
  late final List<Span> _spans = [...?widget.pick ?? (widget.review ? null : s.challenges.range.spans)];
  bool? _recent; // the review's: memorized lately, or long ago (nothing chosen at first: the reader chooses)
  /// The review's: what is memorized already (the plans' and what was added), as words of the Mushaf read: shown
  /// ticked and faded, never added twice.
  late final List<(int, int)> _had = !widget.review
      ? const []
      : rangeFromLearned(s.mushafs.reading!.text, s.plans.memorized(s.mushafs.reading!.text)).words(s.mushafs.reading!);
  SpanKind _kind = SpanKind.surah;
  final _search = TextEditingController();
  final _p1 = TextEditingController(), _p2 = TextEditingController(); // pages: from, to
  final _a1 = TextEditingController(), _a2 = TextEditingController(); // ayahs: from, to
  int _s1 = 1, _s2 = 1; // ...in these surahs

  @override
  void dispose() {
    for (final c in [_search, _p1, _p2, _a1, _a2]) {
      c.dispose();
    }
    super.dispose();
  }

  /// The pages and the ayahs typed (null: none typed; [_bad]: typed, not in this Mushaf).
  (Span?, Span?) get _typed {
    int? n(TextEditingController c) => int.tryParse(c.text.trim());
    final index = s.mushafs.reading!;
    Span? ok(Span? x) => x != null && x.words(index) != null ? x : null;
    return (
      n(_p1) == null || n(_p2) == null ? null : ok(Span.pages(n(_p1)!, n(_p2)!)),
      n(_a1) == null || n(_a2) == null ? null : ok(Span.ayahs(_s1, n(_a1)!, _s2, n(_a2)!).typedIn(index)),
    );
  }

  static bool _filled(TextEditingController c) => c.text.trim().isNotEmpty;

  /// Pages or ayahs typed that are not in this Mushaf.
  bool get _bad {
    final (pages, ayahs) = _typed;
    return (_filled(_p1) && _filled(_p2) && pages == null) || (_filled(_a1) && _filled(_a2) && ayahs == null);
  }

  /// Only one end typed: nothing to add yet, so not saved.
  bool get _half => _filled(_p1) != _filled(_p2) || _filled(_a1) != _filled(_a2);

  void _toggle(Span x) => setState(() => _spans.contains(x) ? _spans.remove(x) : _spans.add(x));

  /// Something of the kind shown is faded: inside what is chosen.
  bool _insideAny() {
    final (n, span) = switch (_kind) {
      SpanKind.surah => (s.mushafs.reading!.surahCount, Span.surah),
      SpanKind.juz => (30, Span.juz),
      SpanKind.hizb => (60, Span.hizb),
      _ => (0, Span.surah),
    };
    for (var x = 1; x <= n; x++) {
      if (_inside(span(x))) return true;
    }
    return false;
  }

  /// What is chosen, without what is inside something bigger chosen too.
  MemoRange get _kept => MemoRange(_spans).pruned(s.mushafs.reading!);

  /// [x], not ticked, is already inside what is (a hizb in a juz, a juz in surahs): shown ticked, faded, not tapped.
  /// One they ticked stays theirs to untick (and is left out on saving when inside a bigger one).
  bool _inside(Span x) => !_spans.contains(x) && rangesHold(_held, x.words(s.mushafs.reading!));

  /// The words of what is chosen, merged: worked out once a build (each row and chip is checked against it).
  List<(int, int)> _held = const [];

  /// Juz or hizbs to tick: their numbers, 1 to [n].
  Widget _numbers(int n, Span Function(int) span, String Function(int) name) {
    final cs = Theme.of(context).colorScheme;
    return Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
      for (var j = 1; j <= n; j++)
        SizedBox(
          width: 52,
          child: FilterChip(
            showCheckmark: false,
            // inside what is chosen: the ticked colour, faded
            selectedColor: _inside(span(j)) ? cs.secondaryContainer.withValues(alpha: 0.6) : null,
            label: SizedBox(
                width: double.infinity,
                child: Text('$j',
                    textAlign: TextAlign.center,
                    style: _inside(span(j))
                        ? TextStyle(color: cs.onSecondaryContainer.withValues(alpha: 0.85))
                        : null)),
            selected: _spans.contains(span(j)) || _inside(span(j)),
            onSelected: _inside(span(j)) ? null : (_) => _toggle(span(j)),
            tooltip: name(j),
          ),
        ),
    ]);
  }

  /// What is chosen and typed, without what is inside something bigger.
  MemoRange get _all {
    final (pages, ayahs) = _typed;
    final all = [..._spans];
    for (final x in [?pages, ?ayahs]) {
      if (!all.contains(x)) all.add(x);
    }
    return MemoRange(all).pruned(s.mushafs.reading!);
  }

  void _save() => Navigator.pop(context, (_all, _recent ?? false));

  /// The review's: something chosen that is not memorized already.
  bool get _new {
    final index = s.mushafs.reading!;
    return _all.spans.any((x) => !rangesHold(_had, x.words(index)));
  }

  /// The whole Quran: its thirty juz.
  static final _whole = [for (var j = 1; j <= 30; j++) Span.juz(j)];

  /// A name as typed when searched: no harakat nor the Mushaf's signs, one alif, ة as ه, ى as ي.
  static String _plain(String x) => x
      .replaceAll(RegExp('[\u064B-\u065F\u0670\u0640\u06D6-\u06ED]'), '')
      .replaceAll(RegExp('[أإآٱ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      .toLowerCase()
      .trim();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final index = s.mushafs.reading!;
    final learned = rangeFromLearned(index.text, s.plans.learnedAyahs(index.text)); // kept as the text counts
    final (pages, ayahs) = _typed;
    final kept = _kept;
    _held = _had.isEmpty ? kept.words(index) : MemoRange.mergeWords([...kept.words(index), ..._had]);
    final ranges = [for (final x in _spans) if (x.kind == SpanKind.pages || x.kind == SpanKind.ayahs) x];
    Widget number(TextEditingController ctl, String label) => TextField(
          controller: ctl,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          decoration: InputDecoration(labelText: label),
          onChanged: (_) => setState(() {}),
        );
    Widget surahField(int value, ValueChanged<int> on, String label) => DropdownButtonFormField<int>(
          key: ValueKey('$label$value'),
          initialValue: value,
          isExpanded: true,
          decoration: InputDecoration(labelText: label),
          items: [
            for (var x = 1; x <= index.surahCount; x++)
              DropdownMenuItem(value: x, child: Text('$x · ${context.surahName(x)}', overflow: TextOverflow.ellipsis)),
          ],
          onChanged: (v) => v == null ? null : setState(() => on(v)),
        );
    // the surahs found by what is typed (a name, part of one, or a number)
    final q = _plain(_search.text);
    final found = [
      for (var x = 1; x <= index.surahCount; x++)
        if (q.isEmpty || '$x' == q || _plain(context.surahName(x)).contains(q) || _plain(index.surahName(x)).contains(q)) x,
    ];
    final listHeight = (MediaQuery.sizeOf(context).height * 0.38).clamp(220.0, 420.0);
    // the questions scroll (the arrow says when there is more below); the button stays in sight under them
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Flexible(
        child: MoreBelow(
          inSheet: true,
          builder: (scroll) => SingleChildScrollView(
            controller: scroll,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(widget.review ? t.revAddTitle : widget.pick != null ? t.chOneStretch : t.chRangeTitle,
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: c.text)),
              const SizedBox(height: 4),
              Text(widget.review ? t.memoPickHelp : widget.pick != null ? t.chPickHelp : t.chRangeHelp,
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: c.soft, height: 1.6)),
              const SizedBox(height: 10),
              // what is chosen now, in a line (or nothing yet; the review's: nothing while nothing is), and a way to start
              // again
              if (!widget.review || _spans.isNotEmpty) Row(children: [
                Expanded(
                  child: Text(_spans.isEmpty ? t.chRangeNone : rangeText(context, kept),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 13.5, fontWeight: FontWeight.w700, color: _spans.isEmpty ? c.faint : c.primaryText)),
                ),
                if (_spans.isNotEmpty)
                  TextButton(onPressed: () => setState(_spans.clear), child: Text(t.chClearAll)),
              ]),
              // at once: the whole Quran; those of the plans (the challenges': the review counts the plans already)
              const SizedBox(height: 6),
              Wrap(spacing: 8, runSpacing: 6, children: [
                if (!_whole.every((x) => _spans.contains(x) || _inside(x)))
                  OutlinedButton.icon(
                    key: const ValueKey('memoWhole'),
                    onPressed: () => setState(() => _spans
                      ..clear()
                      ..addAll(_whole)),
                    icon: const Icon(Icons.menu_book_rounded, size: 19),
                    label: Text(t.revAddWhole),
                  ),
                if (!widget.review && learned.spans.isNotEmpty && !learned.spans.every(_spans.contains))
                  OutlinedButton.icon(
                    onPressed: () => setState(() {
                      for (final x in learned.spans) {
                        if (!_spans.contains(x)) _spans.add(x);
                      }
                    }),
                    icon: const Icon(Icons.school_rounded, size: 19),
                    label: Text(t.chFromPlans),
                  ),
              ]),
              const SizedBox(height: 12),
              SegmentedButton<SpanKind>(
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 2)),
                segments: [
                  for (final (k, label) in [
                    (SpanKind.surah, t.chSurah),
                    (SpanKind.juz, t.chJuz),
                    (SpanKind.hizb, t.chHizb),
                    (SpanKind.pages, t.chPagesKind),
                    (SpanKind.ayahs, t.chAyahsKind),
                  ])
                    ButtonSegment(
                        value: k, label: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1, softWrap: false))),
                ],
                selected: {_kind},
                onSelectionChanged: (v) => setState(() => _kind = v.first),
              ),
              // those inside what is chosen: why they are faded
              if (_insideAny()) ...[
                const SizedBox(height: 8),
                Text(widget.review && _had.isNotEmpty ? t.memoHadFaded : t.chInsideChosen, textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: c.soft)),
              ],
              const SizedBox(height: 12),
              ...switch (_kind) {
                // the surahs: searched, ticked (as many as they like)
                SpanKind.surah => [
                    TextField(
                      controller: _search,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search_rounded),
                        hintText: t.chSearchSurah,
                        isDense: true,
                        suffixIcon: _search.text.isEmpty
                            ? null
                            : IconButton(
                                onPressed: () => setState(_search.clear), icon: const Icon(Icons.close_rounded, size: 18)),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      height: listHeight,
                      child: found.isEmpty
                          ? Center(child: Text(t.chNoSurahFound, style: TextStyle(color: c.soft)))
                          : ListView.builder(
                              itemCount: found.length,
                              itemBuilder: (context, i) {
                                final x = found[i], sp = Span.surah(found[i]);
                                return CheckboxListTile(
                                  dense: true,
                                  contentPadding: const EdgeInsetsDirectional.only(start: 4, end: 0),
                                  controlAffinity: ListTileControlAffinity.leading,
                                  value: _spans.contains(sp) || _inside(sp),
                                  onChanged: _inside(sp) ? null : (_) => _toggle(sp),
                                  title: Text('$x · ${context.surahName(x)}', style: const TextStyle(fontSize: 15)),
                                );
                              },
                            ),
                    ),
                  ],
                // the juz: thirty to tick; the hizbs: sixty
                SpanKind.juz => [_numbers(30, Span.juz, t.juzN)],
                SpanKind.hizb => [
                    SizedBox(
                        height: listHeight, child: SingleChildScrollView(child: _numbers(60, Span.hizb, t.hizbN))),
                  ],
                // pages and ayahs: typed (added as the sheet is saved)
                SpanKind.pages => [
                    Row(children: [
                      Expanded(child: number(_p1, t.chFromPage)),
                      const SizedBox(width: 12),
                      Expanded(child: number(_p2, t.chToPage)),
                    ]),
                  ],
                SpanKind.ayahs => [
                    Row(children: [
                      Expanded(flex: 3, child: surahField(_s1, (v) => _s1 = v, t.chFrom)),
                      const SizedBox(width: 10),
                      Expanded(flex: 2, child: number(_a1, t.chAyah)),
                    ]),
                    const SizedBox(height: 10),
                    Row(children: [
                      Expanded(flex: 3, child: surahField(_s2, (v) => _s2 = v, t.chTo)),
                      const SizedBox(width: 10),
                      Expanded(flex: 2, child: number(_a2, t.chAyah)),
                    ]),
                  ],
              },
              // pages and ayahs chosen before: each can be removed; those typed now: added on saving
              if (_kind == SpanKind.pages || _kind == SpanKind.ayahs) ...[
                const SizedBox(height: 10),
                if (_bad)
                  Text(t.chNotHere, style: const TextStyle(fontSize: 12.5, color: Palette.red500))
                else if ((_kind == SpanKind.pages ? pages : ayahs) case final x?)
                  Text(t.chWillAdd(spanText(context, x)), style: TextStyle(fontSize: 12.5, color: c.primaryText)),
                if (ranges.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for (final x in ranges)
                      InputChip(
                        label: Text(spanText(context, x)),
                        onDeleted: () => setState(() => _spans.remove(x)),
                        deleteButtonTooltipMessage: t.chRemove,
                      ),
                  ]),
                ],
              ],
              // the review's: chosen, all memorized already (nothing to add): said
              if (widget.review && !_all.isEmpty && !_new) ...[
                const SizedBox(height: 10),
                Text(t.memoHadAll, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: c.soft)),
              ],
              // the review's: when it was memorized (lately: the recent past first)
              if (widget.review) ...[
                const SizedBox(height: 18),
                Text(t.revAddWhen, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.text)),
                RadioGroup<bool>(
                  groupValue: _recent,
                  onChanged: (v) => setState(() => _recent = v),
                  child: Column(children: [
                    RadioListTile<bool>(
                      key: const ValueKey('addLong'),
                      value: false,
                      contentPadding: EdgeInsets.zero,
                      title: Text(t.revMineLong),
                      subtitle: Text(t.revAddLongHelp),
                    ),
                    RadioListTile<bool>(
                      key: const ValueKey('addRecent'),
                      value: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(t.revMineRecent),
                      subtitle: Text(t.revAddRecentHelp),
                    ),
                  ]),
                ),
              ],
            ]),
          ),
        ),
      ),
      Padding(
        padding: EdgeInsets.fromLTRB(20, 8, 20, 16 + MediaQuery.paddingOf(context).bottom),
        child: SizedBox(
            height: 52,
            child: FilledButton(
              key: ValueKey(widget.review ? 'addDone' : widget.pick != null ? 'pickDone' : 'memoSave'),
              // the review's: something to add, and when it was memorized; a game's: something chosen
              onPressed: _bad || _half || (widget.review && (!_new || _recent == null)) || (widget.pick != null && _all.isEmpty)
                  ? null
                  : _save,
              child: Text(widget.review ? t.revAddButton : widget.pick != null ? t.done : t.save),
            ),
          ),
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------------------------------------------------
// Before a game

/// How a game is played: the stretch (a passage: one; the others: the memorized range, or one stretch), the level, how
/// many questions.
class GameSetup {
  final Game game;
  final Level level;
  final int count;
  final List<Span> spans; // the stretch(es) played in
  final int? seed; // the questions drawn the same way each time (the tests); else a new draw
  final bool hizb; // «أين هذه الآية؟» on the medium level: its hizb, not its juz
  const GameSetup(this.game, this.level, this.count, this.spans, {this.seed, this.hizb = false});

  /// The play page's address (app.dart).
  String get address => Uri(path: '/challenges/play', queryParameters: {
        'g': game.name,
        'l': '${level.index}',
        'n': '$count',
        'r': [for (final s in spans) s.toJson().join('.')].join(','),
        if (seed != null) 's': '$seed',
        if (hizb) 'h': '1',
      }).toString();

  static GameSetup? parse(Map<String, String> p) {
    final g = Game.values.where((g) => g.name == p['g']).firstOrNull;
    if (g == null) return null;
    final l = int.tryParse(p['l'] ?? '') ?? 1;
    final spans = <Span>[
      for (final part in (p['r'] ?? '').split(','))
        if (part.isNotEmpty) ?Span.fromJson([for (final x in part.split('.')) int.tryParse(x)].nonNulls.toList()),
    ];
    return GameSetup(g, Level.values[l.clamp(0, 2)], (int.tryParse(p['n'] ?? '') ?? 5).clamp(1, 30), spans,
        seed: int.tryParse(p['s'] ?? ''), hizb: p['h'] == '1');
  }
}

/// A game's sheet: what it is, its stretch (a passage: picked; the others: what I memorize, or a stretch picked), its
/// level, how many questions; Start opens it.
Future<void> showGameSetup(BuildContext context, Game game) =>
    showSheet<void>(context, builder: (_) => _SetupSheet(game: game));

class _SetupSheet extends StatefulWidget {
  final Game game;
  const _SetupSheet({required this.game});

  @override
  State<_SetupSheet> createState() => _SetupSheetState();
}

class _SetupSheetState extends State<_SetupSheet> {
  late final Services s = context.talqin;
  Level _level = Level.medium;
  bool _hizb = false; // «أين هذه الآية؟»: its hizb (a level between the juz and the page)
  int _count = 5;
  bool _custom = false; // a number of their own (else 5, 10 or 20)
  int _wanted = 5; // what the reader chose: [_count] again once the stretch has that many
  bool _wantedOwn = false;
  final _typed = TextEditingController();
  bool _own = false; // stretches of their own, not all they memorize
  late Span? _span = s.challenges.range.spans.firstOrNull; // a passage's
  List<Span> _ownSpans = []; // the others': as many surahs, juz, hizbs, pages or ayahs as they like
  // nothing chosen the first time (each one red if Start is pressed without it); then as last started
  bool _ownSet = false, _levelSet = false, _countSet = false;
  bool _tried = false; // Start pressed with something not chosen: those shown in red
  final _needs = [GlobalKey(), GlobalKey(), GlobalKey()]; // where, level, count: the first not chosen scrolled to

  @override
  void initState() {
    super.initState();
    final last = s.settings.challengeSetup(widget.game.name);
    if (last == null) return;
    if (last['own'] case final bool own) {
      _own = own;
      _ownSet = true;
    }
    if (last['spans'] case final List spans) {
      _ownSpans = [for (final x in spans) ?Span.fromJson(x)];
    }
    if (last['level'] case final int l when l >= 0 && l < Level.values.length) {
      _level = Level.values[l];
      _hizb = last['hizb'] == true;
      _levelSet = true;
    }
    if (last['count'] case final int n when n > 0) {
      _count = _wanted = n;
      _custom = _wantedOwn = last['custom'] == true;
      if (_custom) _typed.text = '$n';
      _countSet = true;
    }
  }
  String? _countedFor; // the stretch [_most] was counted for
  int? _most; // the most questions it can ask there (null: being counted)
  Map<(Level, bool), int>? _answers; // «أين هذه الآية؟»: how many different answers each level has there

  /// The numbers of questions offered when there are [most]: 5, 10, 20 (those fewer), and all of them when fewer
  /// than 20; five or fewer: each number up to them.
  static List<int> _choices(int? most) {
    if (most == null || most > 20) return const [5, 10, 20];
    if (most <= 5) return [for (var n = 1; n <= most; n++) n];
    return [for (final n in const [5, 10]) if (n < most) n, most];
  }

  /// «أين هذه الآية؟»'s levels: surah, juz, hizb, page.
  static const _whereLevels = [(Level.easy, false), (Level.medium, false), (Level.medium, true), (Level.hard, false)];

  /// A level of «أين هذه الآية؟» that can ask (two answers or more there; not counted yet: yes).
  bool _canAsk((Level, bool) v) => (_answers?[v] ?? 2) >= 2;

  static const _roundMost = 100; // a round is never longer

  bool get _passage => widget.game == Game.hidden;
  bool get _counts => widget.game != Game.hidden && widget.game != Game.flash;

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  /// How many different questions the game can ask in [spans] (counted again when they change).
  void _countFor(List<Span> spans) {
    final key = spans.map((x) => x.toJson()).toString();
    if (key == _countedFor) return;
    _countedFor = key;
    _most = null;
    _answers = null;
    final index = s.mushafs.reading;
    if (index == null) return;
    // after this frame: the sheet first
    Future<void>.delayed(Duration.zero, () async {
      final ranges = MemoRange(spans).words(index);
      var n = await questionCount(index, s.mutashabihat, ranges, widget.game);
      final answers = widget.game != Game.whereIs
          ? null
          : {for (final v in _whereLevels) v: whereAnswers(index, ranges, v.$1, hizb: v.$2)};
      // no level with two answers: nothing to ask
      if (answers != null && answers.values.every((a) => a < 2)) n = 0;
      if (!mounted || key != _countedFor) return;
      setState(() {
        _answers = answers;
        // the level kept is one that cannot ask there: chosen again
        if (answers != null && _levelSet && !_canAsk((_level, _hizb && _level == Level.medium))) _levelSet = false;
        final most = _most = min(n, _roundMost);
        if (most == 0) return;
        final choices = _choices(most);
        // what they chose, or all there are when it is more; as one of the numbers offered when it is one
        _count = min(_wanted, most);
        _custom = _wantedOwn && !choices.contains(_count);
        if (_custom && _typed.text != '$_count') _typed.text = '$_count';
        // a single number offered: chosen
        if (choices.length == 1) _countSet = true;
      });
    });
  }

  /// Their own stretches chosen, in the sheet of what they memorize (ticked as there, nothing saved but here).
  Future<void> _pickOwn() async {
    final r = await showSheet<(MemoRange, bool)>(context, builder: (_) => _RangeSheet(pick: _ownSpans));
    if (r == null || !mounted) return;
    setState(() => _ownSpans = r.$1.spans);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final look = gameLook(t, widget.game);
    final g = widget.game;
    final levels = switch (g) {
      Game.whereIs => [t.chLevelSurah, t.chLevelJuz, t.chLevelPage],
      Game.flash => [t.chFlashLong, t.chFlashMid, t.chFlashShort],
      _ => [t.chEasy, t.chMedium, t.chHard],
    };
    final levelHelp = switch (g) {
      Game.hidden => [t.chEasyHelp, t.chMediumHelp, t.chHardHelp][_level.index],
      Game.finishAyah => [t.chFinishEasyHelp, t.chFinishMediumHelp, t.chFinishHardHelp][_level.index],
      _ => null,
    };
    final memo = s.challenges.range;
    final spans = _passage ? [?_span] : _own ? _ownSpans : memo.spans;
    if (_counts && spans.isNotEmpty) {
      _countFor(spans);
    } else {
      // no stretch yet (a field left empty): nothing counted, so no choice is held back by an earlier one
      _countedFor = null;
      _most = null;
    }
    final most = _counts ? _most : null;
    // Start: off only for a stretch that is not one, or one with no question (a choice not made: pressed, shown in red)
    final ok = (_passage
            ? _span != null
            : _ownSet && _own
                ? _ownSpans.isNotEmpty
                : !_ownSet || !memo.isEmpty) &&
        most != 0;
    final choices = _choices(most);
    final needWhere = !_passage, needLevel = g != Game.pageStarts && g != Game.nextAyah && g != Game.similar;
    final needCount = _counts;
    // a choice not made, after Start: its title and its box in red, a word under it
    Widget need(int i, bool set, String title, Widget child) {
      final red = _tried && !set;
      return Column(key: _needs[i], crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: red ? c.danger : c.text)),
        const SizedBox(height: 8),
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: red ? c.danger : Colors.transparent, width: 1.5),
          ),
          child: Padding(padding: const EdgeInsets.all(2), child: child),
        ),
        if (red) ...[
          const SizedBox(height: 4),
          Text(t.chChooseOne, textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: c.danger)),
        ],
      ]);
    }

    // the questions scroll (the arrow says when there is more below); the button stays in sight under them
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Flexible(
        child: MoreBelow(
          inSheet: true,
          builder: (scroll) => SingleChildScrollView(
            controller: scroll,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Center(child: TileIcon(look.icon, background: look.color.withValues(alpha: 0.14), color: gameTint(context, g))),
              const SizedBox(height: 10),
              Text(look.name, textAlign: TextAlign.center, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: c.text)),
              const SizedBox(height: 4),
              Text(look.help, textAlign: TextAlign.center, style: TextStyle(fontSize: 13.5, color: c.soft, height: 1.6)),
              const SizedBox(height: 18),
              // the stretch: a passage always picks one; the others play in what they memorize, or one picked
              if (_passage) ...[
                Text(t.chWhichPassage, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.text)),
                const SizedBox(height: 10),
                SpanPicker(initial: _span, onChanged: (sp) => setState(() => _span = sp)),
              ] else ...[
                need(
                  0,
                  _ownSet,
                  t.chPlayIn,
                  RadioGroup<bool>(
                    groupValue: _ownSet ? _own : null,
                    onChanged: (v) {
                      setState(() {
                        _own = v ?? false;
                        _ownSet = true;
                      });
                      // their own, none chosen yet: chosen at once
                      if (_own && _ownSpans.isEmpty) _pickOwn();
                    },
                    child: Column(children: [
                      RadioListTile<bool>(
                        contentPadding: const EdgeInsetsDirectional.only(start: 8),
                        value: false,
                        title: Text(t.chAllMemorized),
                        subtitle: Text(rangeText(context, memo), maxLines: 2, overflow: TextOverflow.ellipsis),
                      ),
                      RadioListTile<bool>(
                          contentPadding: const EdgeInsetsDirectional.only(start: 8),
                          value: true,
                          title: Text(t.chOneStretch)),
                    ]),
                  ),
                ),
                // their own: what is chosen, in a line; a tap changes it (surahs, juz, hizbs ticked, pages or ayahs typed)
                if (_own && _ownSet)
                  SoftCard(
                    key: const ValueKey('ownSpans'),
                    onTap: _pickOwn,
                    padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                    child: Row(children: [
                      Expanded(
                        child: Text(rangeText(context, MemoRange(_ownSpans)),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: _ownSpans.isEmpty ? c.primaryText : c.text)),
                      ),
                      Icon(_ownSpans.isEmpty ? Icons.add_circle_rounded : Icons.edit_rounded, color: c.primary),
                    ]),
                  ),
              ],
              if (needLevel) ...[
                const SizedBox(height: 18),
                need(
                  1,
                  _levelSet,
                  t.chLevel,
                  // its surah, juz, hizb or page: the hizb is the medium level, asked by its hizb
                  g == Game.whereIs
                  ? SegmentedButton<(Level, bool)>(
                    showSelectedIcon: false,
                    style: SegmentedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 2)),
                    segments: [
                      for (final (v, label) in [
                        ((Level.easy, false), t.chLevelSurah),
                        ((Level.medium, false), t.chLevelJuz),
                        ((Level.medium, true), t.chLevelHizb),
                        ((Level.hard, false), t.chLevelPage),
                      ])
                        ButtonSegment(
                            value: v,
                            // one answer there (all in one surah, at the surah's level): it would ask what is known
                            enabled: _canAsk(v),
                            label: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1, softWrap: false))),
                    ],
                    emptySelectionAllowed: true,
                    selected: {if (_levelSet) (_level, _hizb && _level == Level.medium)},
                    onSelectionChanged: (v) => setState(() {
                      if (v.isEmpty) return;
                      _level = v.first.$1;
                      _hizb = v.first.$2;
                      _levelSet = true;
                    }),
                  )
                  : SegmentedButton<Level>(
                    showSelectedIcon: false,
                    segments: [for (final l in Level.values) ButtonSegment(value: l, label: Text(levels[l.index]))],
                    emptySelectionAllowed: true,
                    selected: {if (_levelSet) _level},
                    onSelectionChanged: (v) => setState(() {
                      if (v.isEmpty) return;
                      _level = v.first;
                      _levelSet = true;
                    }),
                  ),
                ),
                if (levelHelp != null && _levelSet) ...[
                  const SizedBox(height: 6),
                  Text(levelHelp, textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: c.soft)),
                ],
                if (g == Game.whereIs && most != 0 && !_whereLevels.every(_canAsk)) ...[
                  const SizedBox(height: 6),
                  Text(t.chLevelOneAnswer, textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: c.soft)),
                ],
              ],
              if (needCount && most != 0) ...[
                const SizedBox(height: 18),
                // the numbers there are (5, 10, 20, all of them; a few: each), or a number of their own up to what it has
                need(
                  2,
                  _countSet,
                  t.chQuestions,
                  SegmentedButton<int>(
                  showSelectedIcon: false,
                  segments: [
                    for (final n in choices) ButtonSegment(value: n, label: Text('$n')),
                    // a few: each is offered already
                    if (most == null || most > 5)
                      ButtonSegment(value: 0, label: Text(t.chCountOther, maxLines: 1, overflow: TextOverflow.ellipsis)),
                  ],
                  emptySelectionAllowed: true,
                  selected: {if (_countSet) _custom ? 0 : _count},
                  onSelectionChanged: (v) => setState(() {
                    if (v.isEmpty) return;
                    _countSet = true;
                    _custom = v.first == 0;
                    if (_custom) {
                      _typed.text = '$_count';
                    } else {
                      _count = v.first;
                    }
                    _wanted = _count;
                    _wantedOwn = _custom;
                  }),
                ),
                ),
                if (_custom && _countSet) ...[
                  const SizedBox(height: 10),
                  TextField(
                    controller: _typed,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(
                      labelText: t.chQuestions,
                      helperText: most == null ? null : t.chCountRange(most),
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (v) {
                      final n = int.tryParse(v);
                      if (n == null) return;
                      final top = most ?? _roundMost;
                      setState(() {
                        _count = _wanted = n.clamp(1, max(1, top));
                        _wantedOwn = true;
                      });
                      // more than there is: put back to the most (the reader sees it)
                      if (n > top || n < 1) {
                        _typed.value = TextEditingValue(
                            text: '$_count', selection: TextSelection.collapsed(offset: '$_count'.length));
                      }
                    },
                  ),
                ],
              ],
              if (needCount) ...[
                // how many there are (a number of their own: said under its field)
                if (most != null && !_custom) ...[
                  const SizedBox(height: 6),
                  Text(t.chCountUpTo(most),
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12.5, color: most == 0 ? c.missingText : c.soft)),
                ],
              ],
            ]),
          ),
        ),
      ),
      Padding(
        padding: EdgeInsets.fromLTRB(20, 8, 20, 16 + MediaQuery.paddingOf(context).bottom),
        child: SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: !ok
                  ? null
                  : () {
                      final missing = [needWhere && !_ownSet, needLevel && !_levelSet, needCount && !_countSet];
                      if (missing.contains(true)) {
                        setState(() => _tried = true);
                        final first = _needs[missing.indexOf(true)].currentContext;
                        if (first != null) {
                          Scrollable.ensureVisible(first,
                              alignment: 0.2, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
                        }
                        return;
                      }
                      s.settings.setChallengeSetup(g.name, {
                        if (needWhere) 'own': _own,
                        if (needWhere) 'spans': [for (final x in _ownSpans) x.toJson()],
                        if (needLevel) ...{'level': _level.index, 'hizb': _hizb},
                        if (needCount) ...{'count': _wanted, 'custom': _wantedOwn},
                      });
                      final setup = GameSetup(g, _level, min(_count, most ?? _count), spans,
                          hizb: g == Game.whereIs && _level == Level.medium && _hizb);
                      final go = GoRouter.of(context);
                      Navigator.pop(context);
                      go.push(setup.address);
                    },
              icon: Icon(usesVoice(g) ? Icons.mic_rounded : Icons.touch_app_rounded),
              label: Text(t.chStart),
            ),
          ),
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------------------------------------------------
// The words on the screen

/// Words [words] of the Mushaf being read: its page images (the lines of these words, with the reader's page look), or
/// the text. [look] tells each word's (hidden, shown, heard...), [marker] where the reader is; [onPeek] a hidden word
/// held; [text] the text whatever Mushaf is read (a page's look would tell the answer: its number, its surah): the
/// Warsh 6236 Mushaf's lines alone (QuranStrip), or the text Mushaf's when it is the one read.
class ChallengeWords extends StatelessWidget {
  final (int, int) words;
  final WordLook Function(int w) look;
  final int? marker;
  final bool guess, text;
  final void Function(int w)? onPeek;
  final VoidCallback? onTapPage; // a tap on the page (not a word held): the bars hidden or shown
  final bool two; // on its side: two pages side by side (the page images)
  final bool titles; // the text: a surah's title and basmala where it starts (false: the surah not told)
  final (int, int)? boxed; // no marker: these words in the ayah's box (the ayah to recite: where to look)
  const ChallengeWords(
      {super.key,
      required this.words,
      required this.look,
      this.marker,
      this.guess = false,
      this.text = false,
      this.onPeek,
      this.onTapPage,
      this.two = false,
      this.titles = true,
      this.boxed});

  @override
  Widget build(BuildContext context) {
    final s = context.talqin;
    final index = s.mushafs.reading!;
    final boxes = s.mushafs.boxes;
    if (!text && boxes != null) {
      return LessonImages(
        index: index,
        boxes: boxes,
        first: words.$1,
        last: words.$2,
        look: look,
        marker: marker,
        guess: guess,
        onPeek: onPeek,
        onTapPage: onTapPage,
        two: two,
        paper: PaperLook.of(s.settings),
        boxed: boxed,
      );
    }
    if (s.mushafs.current != MushafKind.font) {
      // the text alone (no page, no surah told), as the Warsh 6236 Mushaf prints it: its lines; their other words dimmed
      // ([text]: a question on these words alone, so the reader does not look for them), or not seen at all (a
      // recitation: not asked); each word as [look] says, the marker's on a green band
      final hidden = <int>{}, tints = <int, Color>{};
      for (var w = words.$1; w <= words.$2; w++) {
        switch (look(w)) {
          case WordLook.hidden || WordLook.blank:
            hidden.add(w);
          case WordLook.skipped || WordLook.letter:
            tints[w] = stripRed;
          case WordLook.tashkeel || WordLook.unsure:
            tints[w] = stripAmber;
          default:
        }
      }
      if (marker != null) tints[marker!] = stripGreen;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTapPage,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: QuranStrip(
              from: words.$1,
              to: words.$2,
              hidden: hidden,
              tints: tints,
              others: text ? 0.72 : 1,
              onHold: onPeek == null ? null : (w) => hidden.contains(w) ? onPeek!(w) : null,
            ),
          ),
        ),
      );
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTapPage,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: LessonText(
            index: index,
        words: words,
        look: look,
        marker: marker,
        guess: guess,
        onPeek: onPeek,
        titles: titles,
        boxed: boxed),
      ),
    );
  }
}

/// The page-image Mushaf is the one read now.
bool readsImages(Services s) => s.mushafs.boxes != null;

/// A passage cut for the screen: the page images' pages (the passage's words on each), else (the text) runs of whole
/// ayahs of about [words] words each, so that each fits the screen.
List<(int, int)> sheetsOf(QuranIndex index, (int, int) passage, {required bool images, int words = 45}) {
  final out = <(int, int)>[];
  if (images) {
    final p = index.pages;
    for (var page = index.pageOf(passage.$1); page <= index.pageOf(passage.$2); page++) {
      final a = max(passage.$1, p.pageFirst[page - 1]), b = min(passage.$2, p.pageLast[page - 1]);
      if (a <= b) out.add((a, b));
    }
    return out;
  }
  var from = passage.$1;
  while (from <= passage.$2) {
    var to = min(ayahEnd(index, from), passage.$2);
    while (to < passage.$2) {
      final next = min(ayahEnd(index, to + 1), passage.$2);
      if (next - from + 1 > words) break;
      to = next;
    }
    out.add((from, to));
    from = to + 1;
  }
  return out;
}

// ---------------------------------------------------------------------------------------------------------------------
// The end

/// What the end shows: stars, the score, a line of details, the ayahs that needed help, badges earned; Again or
/// Done (true: again).
Future<bool> showChallengeResult(BuildContext context,
    {required Game game,
    required int score,
    required String details,
    List<int> weak = const [],
    List<String> badges = const []}) async {
  final again = await showSheet<bool>(context,
      mustAnswer: true,
      builder: (_) => _Result(game: game, score: score, details: details, weak: weak, badges: badges));
  return again ?? false;
}

class _Result extends StatelessWidget {
  final Game game;
  final int score;
  final String details;
  final List<int> weak;
  final List<String> badges;
  const _Result({required this.game, required this.score, required this.details, required this.weak, required this.badges});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final index = context.talqin.mushafs.reading!;
    final q = index.q;
    final stars = starsOf(score);
    final title = switch (stars) { 3 => t.chResult3, 2 => t.chResult2, 1 => t.chResult1, _ => t.chResult0 };
    return MoreBelow(
      inSheet: true,
      builder: (scroll) => SingleChildScrollView(
        controller: scroll,
        padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + MediaQuery.paddingOf(context).bottom),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < 3; i++)
              Padding(
                padding: EdgeInsets.only(bottom: i == 1 ? 12 : 0),
                child: Icon(i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
                    size: i == 1 ? 58 : 46, color: i < stars ? Palette.amber500 : c.faint),
              ),
          ]),
          Text(title, textAlign: TextAlign.center, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700, color: c.text)),
          const SizedBox(height: 4),
          Text(t.chScore(score), textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: c.primaryText, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(details, textAlign: TextAlign.center, style: TextStyle(fontSize: 13.5, color: c.soft, height: 1.6)),
          // recited: followed, not judged (a wrong word may pass): said under the count
          if (usesVoice(game))
            Text(t.chNoMistakesYet, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: c.soft, height: 1.5)),
          // the points it brought to the reader's level, and any badge (with the lessons', achievements_screen.dart)
          const SizedBox(height: 10),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(99)),
              child: Text('+${t.pointsN(challengePoints(score))}',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.primaryText)),
            ),
          ),
          for (final b in badges) ...[
            const SizedBox(height: 12),
            Row(children: [
              BadgeIcon('ch:$b', size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t.badgeNew, style: TextStyle(fontSize: 12, color: c.soft)),
                  Text(badgeName(t, 'ch:$b'), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text)),
                ]),
              ),
            ]),
          ],
          if (weak.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(t.chResultWeak, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.text)),
            const SizedBox(height: 6),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final w in weak.take(12))
                Chip(
                  visualDensity: VisualDensity.compact,
                  label: Text('${context.surahName(q.sura[w])} ${q.ayah[w]}', style: const TextStyle(fontSize: 12.5)),
                ),
              if (weak.length > 12) Chip(visualDensity: VisualDensity.compact, label: Text('+${weak.length - 12}')),
            ]),
            const SizedBox(height: 4),
            Text(t.chResultWeakHelp, style: TextStyle(fontSize: 12, color: c.soft)),
          ],
          const SizedBox(height: 20),
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: () => Navigator.pop(context, true),
              icon: const Icon(Icons.replay_rounded),
              label: Text(t.chAgain),
            ),
          ),
          const SizedBox(height: 6),
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.chBackToChallenges)),
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------------
// The dashboard's card

/// On the dashboard: the challenges, with the ayahs waiting to be reviewed (signed out: the page asks to sign in).
class ChallengesCard extends StatelessWidget {
  const ChallengesCard({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.talqin;
    return ListenableBuilder(
      listenable: Listenable.merge([s.account, s.challenges]),
      builder: (context, _) {
        final weak = s.challenges.weakSpots.length;
        return DashTile(
          leading: const TileIcon(Icons.emoji_events_rounded),
          title: t.chTitle,
          subtitle: Text(weak > 0 ? '${t.chWeakTitle}: $weak' : t.chCardHelp),
          onTap: () => context.push('/challenges'),
        );
      },
    );
  }
}
