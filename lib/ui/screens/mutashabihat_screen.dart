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
        for (var x = a; x <= max(a, widget.to ?? a); x++)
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

  void _choose(int sura) {
    setState(() {
      _sura = sura;
      _ayah = null;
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
                      child: Text(t.mutNone, textAlign: TextAlign.center, style: TextStyle(color: c.soft, fontSize: 14.5)),
                    ),
                  for (final g in groups.take(_cards)) ...[
                    TourSpot(g == groups.first ? 'mut.card' : 'mut.other', child: _GroupCard(
                      index: index,
                      group: g,
                      hidden: _review && !_shown.contains(g),
                      onShow: () => setState(() => _shown.add(g)),
                    )),
                    const SizedBox(height: 12),
                  ],
                  const SizedBox(height: 8),
                  Text(t.mutCredit, style: TextStyle(fontSize: 12, color: c.faint, height: 1.6)),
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

/// An ayah (or a run of ayahs) and the ones like it, the words that differ from it marked in each.
class _GroupCard extends StatelessWidget {
  final QuranIndex index;
  final MutGroup group;
  final bool hidden; // review: the similar ones asked for first
  final VoidCallback onShow;
  const _GroupCard({required this.index, required this.group, required this.hidden, required this.onShow});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final src = _words(index, group.src);
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _Ayahs(index: index, refs: group.src, words: src, ctx: group.ctx),
        const SizedBox(height: 8),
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
                child: _Ayahs(index: index, refs: m, words: _words(index, m), against: src, ctx: group.ctx),
              ),
            ),
          ],
      ]),
    );
  }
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

/// Ayahs: where they are (the surah, the ayahs, the page) and their text in the Mushaf's script; the words not in
/// [against] marked (what tells them apart), [ctx]: the next ayah's first words, faded. A tap opens them on the Quran
/// page.
class _Ayahs extends StatelessWidget {
  final QuranIndex index;
  final List<AyahRef> refs;
  final List<int> words;
  final List<int>? against;
  final int ctx;
  const _Ayahs({required this.index, required this.refs, required this.words, this.against, this.ctx = 0});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final q = index.q;
    if (words.isEmpty) return const SizedBox.shrink();
    final first = refs.first, last = refs.last;
    final ayahs = ayahsOf(t, index, words.first, words.last);
    final differ = against == null ? const <int>{} : differingWords(index, words, against!);
    // what follows: the next ayah's first words (the text's ayah after the last, in its surah)
    final after =
        ctx > 0 ? ReciterPlayer.wordsOf(index.text, last.sura, last.ayah + 1).take(4).toList() : const <int>[];
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => context.go(quranAddress(word: words.first, mark: true, to: words.last)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
            child: Text('${t.surahName(context.surahName(first.sura))} · $ayahs',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.primaryText)),
          ),
          Text(t.pageN(index.pageOf(words.first)), style: TextStyle(fontSize: 12, color: c.soft)),
        ]),
        const SizedBox(height: 2),
        Directionality(
          textDirection: TextDirection.rtl,
          child: Text.rich(
            TextSpan(children: [
              for (final w in words)
                TextSpan(
                  text: '${q.text[w]} ',
                  style: differ.contains(w)
                      ? TextStyle(color: c.warnText, backgroundColor: c.warnBg)
                      : null,
                ),
              if (after.isNotEmpty)
                TextSpan(text: '${[for (final w in after) q.text[w]].join(' ')} …', style: TextStyle(color: c.faint)),
            ]),
            style: TextStyle(fontFamily: quranFont, fontSize: 22, height: 1.95, color: c.quranText),
          ),
        ),
      ]),
    );
  }
}
