// The mutashabihat (mutashabihat.dart): a surah's ayahs that look like others, each with the ones like it, the words
// that differ marked; or one ayah's (held on the Quran page: [sura], [ayah]). A review mode hides the similar ones until
// asked for. A tap on an ayah opens it on the Quran page, its words boxed. The data is in the text's (Madani) count;
// the ayahs are numbered as the Mushaf read counts them (the Shathili's Kufan count). Where the data comes from, at the
// end.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app.dart' show quranAddress;
import '../../data/challenges.dart' show differingWords;
import '../../data/library.dart';
import '../../data/mutashabihat.dart';
import '../../l10n/app_localizations.dart';
import '../../recite/listen.dart';
import '../../services.dart';
import '../theme.dart';
import '../tour.dart';
import '../widgets/common.dart';
import '../widgets/sheet.dart';
import '../mushaf/strip.dart';

class MutashabihatScreen extends StatefulWidget {
  final int? sura, ayah; // one ayah's (held on the Quran page); else a surah's, chosen here
  final int? to; // ...ayahs ayah..to (the text's ayahs in one ayah of the Mushaf read)
  const MutashabihatScreen({super.key, this.sura, this.ayah, this.to});

  @override
  State<MutashabihatScreen> createState() => _MutashabihatScreenState();
}

class _MutashabihatScreenState extends State<MutashabihatScreen> {
  late final Mutashabihat _data = context.talqin.mutashabihat;
  Map<int, int>? _counts; // groups starting in each surah
  late int _sura = widget.sura ?? 2;
  late int? _ayah = widget.ayah; // one ayah's only
  late int? _to = widget.to; // ...to this one
  List<MutGroup>? _groups;
  int _cards = 0; // the cards shown: at first one more each frame (the first time, a card's text is slow to lay out)
  bool _review = false; // the similar ones hidden until asked for
  final _shown = <MutGroup>{}; // ...those asked for

  @override
  void initState() {
    super.initState();
    _data.counts().then((c) {
      if (!mounted) return;
      setState(() => _counts = c);
      if (widget.sura == null && !c.containsKey(_sura)) _choose(c.keys.reduce(min));
    });
    _load();
  }

  Future<void> _load() async {
    final a = _ayah;
    final List<MutGroup> g;
    if (a == null) {
      g = await _data.inSurah(_sura);
    } else {
      // each ayah's groups, once (a group may hold two of them), in order
      final seen = <MutGroup>{};
      g = [
        for (var x = a; x <= max(a, _to ?? a); x++)
          for (final group in await _data.of(_sura, x))
            if (seen.add(group)) group,
      ];
    }
    if (mounted) await slidIn(context);
    if (!mounted) return;
    setState(() {
      _groups = g;
      _cards = 0;
    });
    _oneMore();
  }

  void _oneMore() => WidgetsBinding.instance.addPostFrameCallback((_) {
        final g = _groups;
        if (!mounted || g == null || _cards >= g.length) return;
        setState(() => _cards = _cards < 6 ? _cards + 1 : g.length); // past the screen: the list builds them as seen
        _oneMore();
      });

  /// An ayah found (typed or recited, find_screen.dart): its mutashabihat.
  Future<void> _search() async {
    final w = await context.push<int>('/find?pick=1');
    if (w == null || !mounted) return;
    final s = context.talqin, index = s.mushafs.reading ?? s.library.index;
    if (index == null) return;
    final (sura, from, to) = textAyahsOf(index, w);
    setState(() {
      _sura = sura;
      _ayah = from;
      _to = to;
      _groups = null;
      _shown.clear();
    });
    _load();
  }

  void _choose(int sura) {
    setState(() {
      _sura = sura;
      _ayah = null;
      _to = null;
      _groups = null;
      _shown.clear();
    });
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    final index = s.mushafs.reading ?? s.library.index; // as the Mushaf read counts its ayat
    final counts = _counts, groups = _groups;
    final suras = counts == null ? const <int>[] : (counts.keys.toList()..sort());
    String suraLabel(int sura) => '$sura · ${context.surahName(sura)} (${counts![sura]})';
    return PageTour(
      id: 'mutashabihat',
      steps: _tour,
      ready: () => groups != null && counts != null,
      child: Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(t.mutTitle), actions: const [HomeButton()]),
        body: index == null || counts == null || groups == null
            ? const Center(child: LoadingDot(size: 12))
            : MoreBelow.list(
                padding: EdgeInsets.fromLTRB(16, 4, 16, 28 + MediaQuery.paddingOf(context).bottom),
                children: [
                  Text(t.mutHelp, style: TextStyle(fontSize: 13.5, color: c.soft, height: 1.6)),
                  const SizedBox(height: 12),
                  // an ayah found by its words, typed or recited: its own
                  Material(
                    color: c.cardHigh,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      key: const ValueKey('mutSearch'),
                      borderRadius: BorderRadius.circular(16),
                      onTap: _search,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                        child: Row(children: [
                          Icon(Icons.search_rounded, color: c.primary),
                          const SizedBox(width: 10),
                          Expanded(child: Text(t.mutSearch, style: TextStyle(fontSize: 14.5, color: c.soft))),
                          Icon(Icons.mic_rounded, color: c.primary, size: 21),
                        ]),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // the surah, among those that have some (how many in each)
                  TourSpot('mut.surah', child: DropdownButtonFormField<int>(
                    key: ValueKey(_sura),
                    initialValue: counts.containsKey(_sura) ? _sura : null,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: t.mutSurah, prefixIcon: Icon(Icons.menu_book_rounded, color: c.primary)),
                    items: [
                      for (final sura in suras)
                        DropdownMenuItem(value: sura, child: Text(suraLabel(sura), overflow: TextOverflow.ellipsis)),
                    ],
                    // closed, only the chosen one laid out (else all 85, to size the field: slow the first time)
                    selectedItemBuilder: (_) => [
                      for (final sura in suras)
                        sura == _sura
                            ? Text(suraLabel(sura), overflow: TextOverflow.ellipsis)
                            : const SizedBox.shrink(),
                    ],
                    onChanged: (v) => v == null ? null : _choose(v),
                  )),
                  TourSpot('mut.review', child: SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                    title: Text(t.mutReview, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: c.text)),
                    subtitle: Text(t.mutReviewHelp, style: TextStyle(fontSize: 12.5, color: c.soft)),
                    value: _review,
                    onChanged: (v) => setState(() {
                      _review = v;
                      _shown.clear();
                    }),
                  )),
                  // one ayah's: and the way to the whole surah's
                  if (_ayah != null)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton.icon(
                        onPressed: () => _choose(_sura),
                        icon: const Icon(Icons.list_rounded, size: 19),
                        label: Text(t.mutWholeSurah(context.surahName(_sura))),
                      ),
                    ),
                  const SizedBox(height: 4),
                  if (groups.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 30),
                      child: Text(_ayah != null ? t.mutNoneAyah : t.mutNone,
                          textAlign: TextAlign.center, style: TextStyle(color: c.soft, fontSize: 14.5)),
                    ),
                  for (final g in groups.take(_cards)) ...[
                    TourSpot(g == groups.first ? 'mut.card' : 'mut.other', child: _GroupCard(
                      index: index,
                      group: g,
                      hidden: _review && !_shown.contains(g),
                      onShow: () => setState(() => _shown.add(g)),
                      onOpen: context.go,
                    )),
                    const SizedBox(height: 12),
                  ],
                  const SizedBox(height: 8),
                  Text(t.mutCredit, style: TextStyle(fontSize: 12, color: c.soft, height: 1.6)),
                ],
              ),
      ),
      ),
    );
  }

  /// The walk: a surah's, the review mode, an ayah and the ones like it.
  List<TourStep> _tour(BuildContext context) {
    final t = AppLocalizations.of(context);
    return [
      TourStep('mut.surah', t.mutSurah, t.tourMutSurahText),
      TourStep('mut.card', t.tourMutCard, t.tourMutCardText),
      TourStep('mut.review', t.mutReview, t.tourMutReviewText),
    ];
  }
}

/// The ayahs like the text's ayahs [from]..[to] of [sura] (one ayah of the Mushaf read), in a sheet, as the page shows
/// them. [leave]: a tap on an ayah opens it on the Quran page, and the whole surah's are a tap away; not in a lesson.
Future<void> showMutashabihat(BuildContext context,
        {required QuranIndex index, required int sura, required int from, int? to, bool leave = true}) =>
    showSheet<void>(context,
        builder: (_) => _MutSheet(index: index, sura: sura, from: from, to: to ?? from, leave: leave));

class _MutSheet extends StatefulWidget {
  final QuranIndex index;
  final int sura, from, to;
  final bool leave;
  const _MutSheet({required this.index, required this.sura, required this.from, required this.to, required this.leave});

  @override
  State<_MutSheet> createState() => _MutSheetState();
}

class _MutSheetState extends State<_MutSheet> {
  // each ayah's groups, once (a group may hold two of them), in order
  late final Future<List<MutGroup>> _groups = () async {
    final m = context.talqin.mutashabihat, seen = <MutGroup>{};
    return [
      for (var a = widget.from; a <= widget.to; a++)
        for (final g in await m.of(widget.sura, a))
          if (seen.add(g)) g,
    ];
  }();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final go = GoRouter.of(context);
    void open(String address) {
      Navigator.pop(context);
      go.go(address);
    }

    return SizedBox(
      height: double.infinity, // the whole screen, as the tafsir's
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // the name in the middle; close at the line's end
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(children: [
            const SizedBox(width: 48),
            Expanded(
              child: Text(t.mutTitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.soft)),
            ),
            IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded)),
          ]),
        ),
        Expanded(
          child: FutureBuilder<List<MutGroup>>(
            future: _groups,
            builder: (context, got) {
              final groups = got.data;
              if (groups == null) return const Center(child: LoadingDot(size: 12));
              return MoreBelow(
                inSheet: true,
                builder: (scroll) => SingleChildScrollView(
                  controller: scroll,
                  padding: EdgeInsets.fromLTRB(16, 4, 16, 20 + MediaQuery.paddingOf(context).bottom),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    if (groups.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 30),
                        child: Text(t.mutNone,
                            textAlign: TextAlign.center, style: TextStyle(color: c.soft, fontSize: 14.5)),
                      ),
                    for (final g in groups) ...[
                      _GroupCard(
                          index: widget.index,
                          group: g,
                          hidden: false,
                          onShow: () {},
                          onOpen: widget.leave ? open : null),
                      const SizedBox(height: 12),
                    ],
                    // the whole surah's, on their page
                    if (widget.leave)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton.icon(
                          key: const ValueKey('mutWholeSurah'),
                          onPressed: () {
                            Navigator.pop(context);
                            go.push('/mutashabihat?sura=${widget.sura}');
                          },
                          icon: const Icon(Icons.list_rounded, size: 19),
                          label: Text(t.mutWholeSurah(context.surahName(widget.sura))),
                        ),
                      ),
                    const SizedBox(height: 8),
                    Text(t.mutCredit, style: TextStyle(fontSize: 12, color: c.soft, height: 1.6)),
                  ]),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }
}

/// An ayah (or a run of ayahs) and the ones like it, the words that differ from it marked in each.
class _GroupCard extends StatelessWidget {
  final QuranIndex index;
  final MutGroup group;
  final bool hidden; // review: the similar ones asked for first
  final VoidCallback onShow;
  final void Function(String address)? onOpen;
  const _GroupCard(
      {required this.index, required this.group, required this.hidden, required this.onShow, this.onOpen});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final src = _words(index, group.src);
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // the ayah itself, on its own tint (as the tafsir's)
        Container(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
          decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(16)),
          child: _Ayahs(index: index, refs: group.src, words: src, ctx: group.ctx, onOpen: onOpen, main: true),
        ),
        const SizedBox(height: 12),
        // then the ones like it, and what the colour on them says
        Row(children: [
          Icon(Icons.compare_arrows_rounded, size: 18, color: c.primaryText),
          const SizedBox(width: 6),
          Expanded(
            child: Text(t.mutLikeIt(group.muts.length),
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.text)),
          ),
        ]),
        if (!hidden) ...[
          const SizedBox(height: 4),
          Row(children: [
            Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(color: stripAmber, borderRadius: BorderRadius.circular(4))),
            const SizedBox(width: 8),
            Expanded(child: Text(t.mutDiffer, style: TextStyle(fontSize: 12.5, color: c.soft))),
          ]),
        ],
        const SizedBox(height: 4),
        if (hidden)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              onPressed: onShow,
              icon: const Icon(Icons.visibility_rounded, size: 19),
              label: Text(t.mutShow(group.muts.length)),
            ),
          )
        else
          for (final m in group.muts) ...[
            const SizedBox(height: 6),
            DecoratedBox(
              decoration: BoxDecoration(color: c.cardHigh, borderRadius: BorderRadius.circular(14)),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: _Ayahs(
                    index: index, refs: m, words: _words(index, m), against: src, ctx: group.ctx, onOpen: onOpen),
              ),
            ),
          ],
      ]),
    );
  }
}

/// The ayah [word] is in (as [index] counts them) in the text's count, the mutashabihat's: the surah, the first and last
/// of the text's ayahs it holds (one ayah of the Kufan count may be two of the text's, or part of one).
(int, int, int) textAyahsOf(QuranIndex index, int word) {
  final q = index.q, text = index.text.q;
  final words = ReciterPlayer.wordsOf(index, q.sura[word], q.ayah[word]);
  if (words.isEmpty) return (text.sura[word], text.ayah[word], text.ayah[word]);
  final ayahs = [for (final w in words) if (text.ayah[w] != 0) text.ayah[w]];
  final first = ayahs.isEmpty ? text.ayah[words.first] : ayahs.first;
  return (text.sura[words.first], first, ayahs.isEmpty ? first : ayahs.last);
}

/// The words of [refs] (the text's count), in order.
List<int> _words(QuranIndex index, List<AyahRef> refs) =>
    [for (final r in refs) ...ReciterPlayer.wordsOf(index.text, r.sura, r.ayah)];

/// Where words [first]..[last] are, as [index] counts the ayat: an ayah, ayahs, or part of them (the text's ayah is
/// part of one of the Mushaf's, or runs into the next).
String ayahsOf(AppLocalizations t, QuranIndex index, int first, int last) {
  final q = index.q;
  final a = q.ayah[first], b = q.ayah[last];
  if (a == 0 && b == 0) return t.basmala;
  bool sameAyah(int x, int y) => q.sura[x] == q.sura[y] && q.ayah[x] == q.ayah[y];
  final part = (first > 0 && sameAyah(first - 1, first)) || (last + 1 < index.length && sameAyah(last + 1, last));
  final from = a == 0 ? 1 : a;
  if (from == b) return part ? t.mutAyahPart(b) : t.ayahN(b);
  return part ? t.mutAyahRangePart(from, b) : t.mutAyahRange(from, b);
}

/// Ayahs: where they are (the surah, the ayahs, the page) and their text as the Shathili Mushaf prints it; the words not in
/// [against] marked (what tells them apart), [ctx]: the next ayah's first words, faded. A tap opens them on the Quran
/// page.
class _Ayahs extends StatelessWidget {
  final QuranIndex index;
  final List<AyahRef> refs;
  final List<int> words;
  final List<int>? against;
  final int ctx;
  final void Function(String address)? onOpen; // a tap: to the Quran page (null: nothing)
  final bool main; // the ayah the others are like: its name with a book before it
  const _Ayahs(
      {required this.index,
      required this.refs,
      required this.words,
      this.against,
      this.ctx = 0,
      this.onOpen,
      this.main = false});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    if (words.isEmpty) return const SizedBox.shrink();
    final first = refs.first, last = refs.last;
    final ayahs = ayahsOf(t, index, words.first, words.last);
    final differ = against == null ? const <int>{} : differingWords(index, words, against!);
    // what follows: the next ayah's first words (the text's ayah after the last, in its surah)
    final after =
        ctx > 0 ? ReciterPlayer.wordsOf(index.text, last.sura, last.ayah + 1).take(4).toList() : const <int>[];
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onOpen == null ? null : () => onOpen!(quranAddress(word: words.first, mark: true, to: words.last)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          if (main) ...[Icon(Icons.menu_book_rounded, size: 17, color: c.primaryText), const SizedBox(width: 6)],
          Expanded(
            child: Text('${t.surahName(context.surahName(first.sura))} · $ayahs',
                style: TextStyle(
                    fontSize: main ? 14.5 : 13, fontWeight: FontWeight.w700, color: main ? c.text : c.primaryText)),
          ),
          Text(t.pageN(index.pageOf(words.first)), style: TextStyle(fontSize: 12, color: c.soft)),
        ]),
        const SizedBox(height: 4),
        // as the Shathili Mushaf prints them: what tells them apart on an amber band, what follows fainter
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: QuranStrip(
            from: words.first,
            to: after.isNotEmpty ? after.last : words.last,
            tints: {for (final w in differ) w: stripAmber},
            faded: after.toSet(),
            lines: 4,
            focus: differ.isEmpty ? null : differ.reduce((a, b) => a < b ? a : b),
          ),
        ),
      ]),
    );
  }
}
