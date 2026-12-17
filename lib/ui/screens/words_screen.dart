// معاني الكلمات: a surah's ayahs, from the one chosen, each with the meanings of its words under it; a tap on any word of
// an ayah shows its meaning. The known words (grammar, the most repeated) and the meanings already given in the surah are
// shown only when tapped. The meanings are Tafsir Center's, made on Hafs (tool/make_learn.py).
import 'package:flutter/material.dart';

import '../../data/learn.dart';
import '../../data/library.dart';
import '../../l10n/app_localizations.dart';
import '../../recite/listen.dart' show ReciterPlayer;
import '../../services.dart';
import '../learn_ui.dart';
import '../theme.dart';
import '../widgets/common.dart';

class WordsScreen extends StatelessWidget {
  const WordsScreen({super.key});

  @override
  Widget build(BuildContext context) => LearnPage<List<SurahWords>>(
        title: (_) => AppLocalizations.of(context).wordsTitle,
        data: (context) => context.talqin.learn.words,
        body: (context, all) => _Words(all),
      );
}

class _Words extends StatefulWidget {
  final List<SurahWords> all;
  const _Words(this.all);

  @override
  State<_Words> createState() => _WordsState();
}

class _WordsState extends State<_Words> {
  int _sura = 1, _from = 1; // the surah, and the ayah the list starts at (the text's count)
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _go(int sura, int from) {
    setState(() {
      _sura = sura;
      _from = from;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final index = indexOf(context), text = index.text;
    final ayahs = text.ayahCount(_sura);
    // an ayah as the Mushaf read numbers it
    int shown(int a) => index.q.ayah[text.firstWord(_sura, a)!];
    return MoreBelow(
      controller: _scroll,
      end: learnPadding(context).bottom,
      builder: (scroll) => ListView.builder(
        controller: scroll,
        padding: learnPadding(context),
        itemCount: ayahs - _from + 3,
        itemBuilder: (context, i) {
          if (i == 0) {
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              LearnIntro(t.wordsNote),
              Row(children: [
                Expanded(
                  flex: 3,
                  child: ChooseField<int>(
                    name: t.mutSurah,
                    icon: Icons.menu_book_rounded,
                    items: [for (var s = 1; s <= text.surahCount; s++) s],
                    value: _sura,
                    label: (s) => '$s · ${context.surahName(s)}',
                    onChanged: (s) => _go(s, 1),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: ChooseField<int>(
                    name: t.learnAyah,
                    items: [for (var a = 1; a <= ayahs; a++) a],
                    value: _from,
                    label: (a) => '${shown(a)}',
                    onChanged: (a) => _go(_sura, a),
                  ),
                ),
              ]),
              const SizedBox(height: 14),
            ]);
          }
          final a = _from + i - 1;
          if (a > ayahs) return LearnCredit(t.tafsirSource);
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _AyahCard(key: ValueKey((_sura, a)), index: index, words: widget.all[_sura - 1], sura: _sura, ayah: a),
          );
        },
      ),
    );
  }
}

class _AyahCard extends StatefulWidget {
  final QuranIndex index;
  final SurahWords words;
  final int sura, ayah;
  const _AyahCard({super.key, required this.index, required this.words, required this.sura, required this.ayah});

  @override
  State<_AyahCard> createState() => _AyahCardState();
}

class _AyahCardState extends State<_AyahCard> {
  int? _tapped;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final index = widget.index, w = widget.words;
    final first = index.text.firstWord(widget.sura, 1)!; // the meanings are counted from it
    final words = ReciterPlayer.wordsOf(index.text, widget.sura, widget.ayah);
    final tapped = _tapped;
    final listed = [for (final x in words) if (x != tapped && w.listed.contains(x - first)) x];
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AyahsHead(index: index, words: words, surah: false),
        QuranWords(
          index: index,
          words: words,
          chosen: tapped,
          onWord: (x) => setState(() => _tapped = x == _tapped ? null : x),
        ),
        if (tapped != null) ...[
          const SizedBox(height: 4),
          DecoratedBox(
            decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
              child: _Meaning(index.q.text[tapped], w.meaning(tapped - first), other: w.otherWord[tapped - first], whole: true),
            ),
          ),
        ],
        const SizedBox(height: 6),
        if (listed.isEmpty && tapped == null)
          Text(t.wordsNothing, style: TextStyle(fontSize: 12.5, color: c.faint, height: 1.5)),
        for (final (i, x) in listed.indexed) ...[
          if (i > 0) Divider(color: c.line, thickness: 1, height: 9),
          _Meaning(index.q.text[x], w.meaning(x - first), other: w.otherWord[x - first]),
        ],
      ]),
    );
  }
}

/// A word and its meaning: two lines of it, all of it at a tap.
class _Meaning extends StatefulWidget {
  final String word;
  final String? meaning, other; // other: Hafs's word, when it is another
  final bool whole;
  const _Meaning(this.word, this.meaning, {this.other, this.whole = false});

  @override
  State<_Meaning> createState() => _MeaningState();
}

class _MeaningState extends State<_Meaning> {
  late bool _whole = widget.whole;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final all = _whole || widget.whole;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: widget.whole ? null : () => setState(() => _whole = !_whole),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text.rich(
            TextSpan(children: [
              TextSpan(text: widget.word, style: TextStyle(fontFamily: quranFont, fontSize: 19, color: c.primaryText)),
              TextSpan(text: '   ${widget.meaning ?? t.wordsNone}'),
            ]),
            maxLines: all ? null : 2,
            overflow: all ? null : TextOverflow.ellipsis,
            style: TextStyle(fontSize: 14.5, color: c.text, height: 1.75),
          ),
          if (widget.other != null)
            Text(t.wordsOther(widget.other!), style: TextStyle(fontSize: 12.5, color: c.warnText, height: 1.5)),
        ]),
      ),
    );
  }
}
