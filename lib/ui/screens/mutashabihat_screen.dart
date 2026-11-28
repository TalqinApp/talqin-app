// The mutashabihat (mutashabihat.dart): a surah's ayahs that look like others, each with the ones like it, the words
// that differ marked; or one ayah's (held on the Quran page: [sura], [ayah]). A review mode hides the similar ones until
// asked for. A tap on an ayah opens it on the Quran page. Where the data comes from, at the end.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app.dart' show quranAddress;
import '../../data/library.dart';
import '../../data/mutashabihat.dart';
import '../../l10n/app_localizations.dart';
import '../../recite/listen.dart';
import '../../services.dart';
import '../theme.dart';
import '../widgets/common.dart';

class MutashabihatScreen extends StatefulWidget {
  final int? sura, ayah; // one ayah's (held on the Quran page); else a surah's, chosen here
  const MutashabihatScreen({super.key, this.sura, this.ayah});

  @override
  State<MutashabihatScreen> createState() => _MutashabihatScreenState();
}

class _MutashabihatScreenState extends State<MutashabihatScreen> {
  late final Mutashabihat _data = context.talqin.mutashabihat;
  Map<int, int>? _counts; // groups starting in each surah
  late int _sura = widget.sura ?? 2;
  late int? _ayah = widget.ayah; // one ayah's only
  List<MutGroup>? _groups;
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
    final g = a != null ? await _data.of(_sura, a) : await _data.inSurah(_sura);
    if (mounted) setState(() => _groups = g);
  }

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
    final index = s.library.index;
    final counts = _counts, groups = _groups;
    return Backdrop(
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
                  DropdownButtonFormField<int>(
                    key: ValueKey(_sura),
                    initialValue: counts.containsKey(_sura) ? _sura : null,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: t.mutSurah, prefixIcon: Icon(Icons.menu_book_rounded, color: c.primary)),
                    items: [
                      for (final sura in counts.keys.toList()..sort())
                        DropdownMenuItem(
                          value: sura,
                          child: Text('$sura · ${context.surahName(sura)} (${counts[sura]})', overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (v) => v == null ? null : _choose(v),
                  ),
                  SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                    title: Text(t.mutReview, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: c.text)),
                    subtitle: Text(t.mutReviewHelp, style: TextStyle(fontSize: 12.5, color: c.soft)),
                    value: _review,
                    onChanged: (v) => setState(() {
                      _review = v;
                      _shown.clear();
                    }),
                  ),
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
                  for (final g in groups) ...[
                    _GroupCard(
                      index: index,
                      group: g,
                      hidden: _review && !_shown.contains(g),
                      onShow: () => setState(() => _shown.add(g)),
                    ),
                    const SizedBox(height: 12),
                  ],
                  const SizedBox(height: 8),
                  Text(t.mutCredit, style: TextStyle(fontSize: 12, color: c.faint, height: 1.6)),
                ],
              ),
      ),
    );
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

/// The words of [refs], in order.
List<int> _words(QuranIndex index, List<AyahRef> refs) =>
    [for (final r in refs) ...ReciterPlayer.wordsOf(index, r.sura, r.ayah)];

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
    final ayahs = first.ayah == last.ayah
        ? (first.ayah == 0 ? t.basmala : t.ayahN(first.ayah))
        : t.mutAyahRange(first.ayah, last.ayah);
    final differ = against == null ? const <int>{} : _differing(index, words, against!);
    // what follows: the next ayah's first words (the ayah after the last, in its surah)
    final after = ctx > 0 ? ReciterPlayer.wordsOf(index, last.sura, last.ayah + 1).take(4).toList() : const <int>[];
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => context.go(quranAddress(word: words.first, mark: true)),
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

/// The words of [a] not in [b], by their letters (the longest run of words they share, in order, left out).
Set<int> _differing(QuranIndex index, List<int> a, List<int> b) {
  final x = [for (final w in a) index.lettersOf(w)], y = [for (final w in b) index.lettersOf(w)];
  final n = x.length, m = y.length;
  final l = List.generate(n + 1, (_) => List<int>.filled(m + 1, 0));
  for (var i = n - 1; i >= 0; i--) {
    for (var j = m - 1; j >= 0; j--) {
      l[i][j] = x[i] == y[j] ? l[i + 1][j + 1] + 1 : max(l[i + 1][j], l[i][j + 1]);
    }
  }
  final same = <int>{};
  for (var i = 0, j = 0; i < n && j < m;) {
    if (x[i] == y[j]) {
      same.add(i);
      i++;
      j++;
    } else if (l[i + 1][j] >= l[i][j + 1]) {
      i++;
    } else {
      j++;
    }
  }
  return {for (var i = 0; i < n; i++) if (!same.contains(i)) a[i]};
}
