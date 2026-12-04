// What the challenges' screens share (challenges.dart): each game's name, help, icon and colour; "what I memorize"
// as text and its sheet; a stretch of the Quran picked (a surah, a juz, pages, from an ayah to an ayah); each game's
// sheet before it starts; the words of a passage or a question in the Mushaf being read (its page images, or the text);
// the result at the end (the points and any badge: badges.dart); and the dashboard's card.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../data/challenges.dart';
import '../data/library.dart';
import '../data/subscription.dart';
import '../l10n/app_localizations.dart';
import '../services.dart';
import 'badges.dart';
import 'mushaf/image_page.dart' show LessonImages;
import 'mushaf/paper.dart' show PaperLook;
import 'plan_ui.dart';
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
Color gameTint(BuildContext context, Game g) => planTint(context, gameLook(AppLocalizations.of(context), g).color);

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

/// What the reader memorized, in a line: its first spans, and how many more.
String rangeText(BuildContext context, MemoRange r) {
  final t = AppLocalizations.of(context);
  if (r.isEmpty) return t.chRangeNone;
  final shown = [for (final s in r.spans.take(3)) spanText(context, s)].join('، ');
  return r.spans.length > 3 ? t.chRangeMore(shown, r.spans.length - 3) : shown;
}

/// The plan opens the challenges (signed in; the plan not known yet: open, the server decides).
bool challengesOpen(Services s) =>
    s.account.signedIn && (!s.subscription.known || s.subscription.has(Feature.challenges));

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
      SpanKind.pages => n(_p1) == null ? null : Span.pages(n(_p1)!, n(_p2) ?? n(_p1)!),
      SpanKind.ayahs => n(_a1) == null
          ? null
          : Span.ayahs(_s1, n(_a1)!, _s2, n(_a2) ?? n(_a1)!).typedIn(context.talqin.mushafs.reading!),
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

/// "What I memorize": surahs and juz ticked in a list (many at once; the surahs searched by name or number), pages or
/// ayahs typed, those of the memorization plans with a tap; one button saves it all.
Future<void> showMemoRange(BuildContext context) =>
    showSheet<void>(context, builder: (_) => const _RangeSheet());

class _RangeSheet extends StatefulWidget {
  const _RangeSheet();

  @override
  State<_RangeSheet> createState() => _RangeSheetState();
}

class _RangeSheetState extends State<_RangeSheet> {
  late final Services s = context.talqin;
  late final List<Span> _spans = [...s.challenges.range.spans];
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
      n(_p1) == null ? null : ok(Span.pages(n(_p1)!, n(_p2) ?? n(_p1)!)),
      n(_a1) == null ? null : ok(Span.ayahs(_s1, n(_a1)!, _s2, n(_a2) ?? n(_a1)!).typedIn(index)),
    );
  }

  bool get _bad {
    final (pages, ayahs) = _typed;
    return (_p1.text.trim().isNotEmpty && pages == null) || (_a1.text.trim().isNotEmpty && ayahs == null);
  }

  void _toggle(Span x) => setState(() => _spans.contains(x) ? _spans.remove(x) : _spans.add(x));

  /// Juz or hizbs to tick: their numbers, 1 to [n].
  Widget _numbers(int n, Span Function(int) span, String Function(int) name) =>
      Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
        for (var j = 1; j <= n; j++)
          SizedBox(
            width: 52,
            child: FilterChip(
              showCheckmark: false,
              label: SizedBox(width: double.infinity, child: Text('$j', textAlign: TextAlign.center)),
              selected: _spans.contains(span(j)),
              onSelected: (_) => _toggle(span(j)),
              tooltip: name(j),
            ),
          ),
      ]);

  void _save() {
    final (pages, ayahs) = _typed;
    final all = [..._spans];
    for (final x in [?pages, ?ayahs]) {
      if (!all.contains(x)) all.add(x);
    }
    s.challenges.range = MemoRange(all);
    Navigator.pop(context);
  }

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
    int count(SpanKind k) => _spans.where((x) => x.kind == k).length;
    String withCount(String label, SpanKind k) => count(k) > 0 ? '$label · ${count(k)}' : label;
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
    return MoreBelow(
      inSheet: true,
      builder: (scroll) => SingleChildScrollView(
        controller: scroll,
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.paddingOf(context).bottom),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(t.chRangeTitle,
              textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: c.text)),
          const SizedBox(height: 4),
          Text(t.chRangeHelp, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: c.soft, height: 1.6)),
          const SizedBox(height: 10),
          // what is chosen now, in a line (or nothing yet), and a way to start again
          Row(children: [
            Expanded(
              child: Text(_spans.isEmpty ? t.chRangeNone : rangeText(context, MemoRange(_spans)),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 13.5, fontWeight: FontWeight.w700, color: _spans.isEmpty ? c.faint : c.primaryText)),
            ),
            if (_spans.isNotEmpty)
              TextButton(onPressed: () => setState(_spans.clear), child: Text(t.chClearAll)),
          ]),
          if (learned.spans.isNotEmpty && !learned.spans.every(_spans.contains)) ...[
            const SizedBox(height: 6),
            OutlinedButton.icon(
              onPressed: () => setState(() {
                for (final x in learned.spans) {
                  if (!_spans.contains(x)) _spans.add(x);
                }
              }),
              icon: const Icon(Icons.school_rounded, size: 19),
              label: Text(t.chFromPlans),
            ),
          ],
          const SizedBox(height: 12),
          SegmentedButton<SpanKind>(
            showSelectedIcon: false,
            style: SegmentedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 2)),
            segments: [
              for (final (k, label) in [
                (SpanKind.surah, withCount(t.chSurah, SpanKind.surah)),
                (SpanKind.juz, withCount(t.chJuz, SpanKind.juz)),
                (SpanKind.hizb, withCount(t.chHizb, SpanKind.hizb)),
                (SpanKind.pages, withCount(t.chPagesKind, SpanKind.pages)),
                (SpanKind.ayahs, withCount(t.chAyahsKind, SpanKind.ayahs)),
              ])
                ButtonSegment(
                    value: k, label: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1, softWrap: false))),
            ],
            selected: {_kind},
            onSelectionChanged: (v) => setState(() => _kind = v.first),
          ),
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
                      ? Center(child: Text(t.chNoSurahFound, style: TextStyle(color: c.faint)))
                      : ListView.builder(
                          itemCount: found.length,
                          itemBuilder: (context, i) {
                            final x = found[i], sp = Span.surah(found[i]);
                            return CheckboxListTile(
                              dense: true,
                              contentPadding: const EdgeInsetsDirectional.only(start: 4, end: 0),
                              controlAffinity: ListTileControlAffinity.leading,
                              value: _spans.contains(sp),
                              onChanged: (_) => _toggle(sp),
                              title: Text('$x · ${context.surahName(x)}', style: const TextStyle(fontSize: 15)),
                            );
                          },
                        ),
                ),
              ],
            // the juz: thirty to tick; the hizbs: sixty
            SpanKind.juz => [_numbers(30, Span.juz, t.juzN)],
            SpanKind.hizb => [
                SizedBox(height: listHeight, child: SingleChildScrollView(child: _numbers(60, Span.hizb, t.hizbN))),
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
          const SizedBox(height: 18),
          SizedBox(height: 52, child: FilledButton(onPressed: _bad ? null : _save, child: Text(t.save))),
        ]),
      ),
    );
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
  final _typed = TextEditingController();
  bool _own = false; // a stretch of their own, not all they memorize
  late Span? _span = s.challenges.range.spans.firstOrNull;
  String? _countedFor; // the stretch [_most] was counted for
  int? _most; // the most questions it can ask there (null: being counted)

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
    final index = s.mushafs.reading;
    if (index == null) return;
    // after this frame: the sheet first
    Future<void>.delayed(Duration.zero, () async {
      final n = await questionCount(index, s.mutashabihat, MemoRange(spans).words(index), widget.game);
      if (!mounted || key != _countedFor) return;
      setState(() {
        _most = min(n, _roundMost);
        if (_count > _most! && _most! > 0) {
          // more than there is: the most there is (as a number of their own when no choice fits)
          _custom = ![5, 10, 20].any((x) => x <= _most!);
          _count = _custom ? _most! : [5, 10, 20].lastWhere((x) => x <= _most!);
          if (_custom) _typed.text = '$_count';
        }
      });
    });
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
    final spans = _passage || _own ? [?_span] : memo.spans;
    if (_counts && spans.isNotEmpty) _countFor(spans);
    final most = _counts ? _most : null;
    final ok = (_passage || _own ? _span != null : !memo.isEmpty) && most != 0;
    return MoreBelow(
      inSheet: true,
      builder: (scroll) => SingleChildScrollView(
        controller: scroll,
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.paddingOf(context).bottom),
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
            Text(t.chPlayIn, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.text)),
            RadioGroup<bool>(
              groupValue: _own,
              onChanged: (v) => setState(() => _own = v ?? false),
              child: Column(children: [
                RadioListTile<bool>(
                  contentPadding: EdgeInsets.zero,
                  value: false,
                  title: Text(t.chAllMemorized),
                  subtitle: Text(rangeText(context, memo), maxLines: 2, overflow: TextOverflow.ellipsis),
                ),
                RadioListTile<bool>(contentPadding: EdgeInsets.zero, value: true, title: Text(t.chOneStretch)),
              ]),
            ),
            if (_own) SpanPicker(initial: _span, onChanged: (sp) => setState(() => _span = sp)),
          ],
          if (g != Game.pageStarts && g != Game.nextAyah && g != Game.similar) ...[
            const SizedBox(height: 18),
            Text(t.chLevel, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.text)),
            const SizedBox(height: 8),
            if (g == Game.whereIs)
              // its surah, juz, hizb or page: the hizb is the medium level, asked by its hizb
              SegmentedButton<(Level, bool)>(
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
                        label: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1, softWrap: false))),
                ],
                selected: {(_level, _hizb && _level == Level.medium)},
                onSelectionChanged: (v) => setState(() {
                  _level = v.first.$1;
                  _hizb = v.first.$2;
                }),
              )
            else
              SegmentedButton<Level>(
                showSelectedIcon: false,
                segments: [for (final l in Level.values) ButtonSegment(value: l, label: Text(levels[l.index]))],
                selected: {_level},
                onSelectionChanged: (v) => setState(() => _level = v.first),
              ),
            if (levelHelp != null) ...[
              const SizedBox(height: 6),
              Text(levelHelp, textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: c.soft)),
            ],
          ],
          if (g != Game.hidden && g != Game.flash) ...[
            const SizedBox(height: 18),
            Text(t.chQuestions, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.text)),
            const SizedBox(height: 8),
            // 5, 10, 20 (those more than the stretch has: off), or a number of their own up to what it has
            SegmentedButton<int>(
              showSelectedIcon: false,
              segments: [
                for (final n in const [5, 10, 20])
                  ButtonSegment(value: n, label: Text('$n'), enabled: most == null || n <= most),
                ButtonSegment(
                    value: 0,
                    label: Text(t.chCountOther, maxLines: 1, overflow: TextOverflow.ellipsis),
                    enabled: most != 0),
              ],
              selected: {_custom ? 0 : _count},
              onSelectionChanged: (v) => setState(() {
                _custom = v.first == 0;
                if (_custom) {
                  _typed.text = '$_count';
                } else {
                  _count = v.first;
                }
              }),
            ),
            if (_custom) ...[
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
                  setState(() => _count = n.clamp(1, max(1, top)));
                  // more than there is: put back to the most (the reader sees it)
                  if (n > top || n < 1) {
                    _typed.value = TextEditingValue(
                        text: '$_count', selection: TextSelection.collapsed(offset: '$_count'.length));
                  }
                },
              ),
            ],
            // how many there are (a number of their own: said under its field)
            if (most != null && !_custom) ...[
              const SizedBox(height: 6),
              Text(t.chCountUpTo(most),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: most == 0 ? c.missingText : c.soft)),
            ],
          ],
          const SizedBox(height: 22),
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: !ok
                  ? null
                  : () {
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
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------------
// The words on the screen

/// Words [words] of the Mushaf being read: its page images (the lines of these words, with the reader's page look), or
/// the text. [look] tells each word's (hidden, shown, heard...), [marker] where the reader is; [onPeek] a hidden word
/// held; [text] the text whatever Mushaf is read (a page's look would tell the answer: its number, its surah).
class ChallengeWords extends StatelessWidget {
  final (int, int) words;
  final WordLook Function(int w) look;
  final int? marker;
  final bool guess, text;
  final void Function(int w)? onPeek;
  final VoidCallback? onTapPage; // a tap on the page (not a word held): the bars hidden or shown
  final bool two; // on its side: two pages side by side (the page images)
  final bool titles; // the text: a surah's title and basmala where it starts (false: the surah not told)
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
      this.titles = true});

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
      );
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTapPage,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: LessonText(
            index: index, words: words, look: look, marker: marker, guess: guess, onPeek: onPeek, titles: titles),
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

/// On the dashboard: the challenges, with the ayahs waiting to be reviewed (locked for Free, and signed out).
class ChallengesCard extends StatelessWidget {
  const ChallengesCard({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.talqin;
    return ListenableBuilder(
      listenable: Listenable.merge([s.account, s.subscription, s.challenges]),
      builder: (context, _) {
        if (!challengesOpen(s)) {
          return LockedCard(icon: Icons.emoji_events_rounded, title: t.chTitle, help: t.chCardHelp);
        }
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
