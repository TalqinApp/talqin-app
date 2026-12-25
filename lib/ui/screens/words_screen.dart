// معاني الكلمات: a surah's ayahs, from the one chosen, each with the meanings of its words under it. All of it is in the
// reading of Hafs, in its count, and the page says so: the meanings (Tafsir Center's) were made on it, and some words are
// others in Warsh (tool/make_learn.py). The known words (grammar, the most repeated) are shown when asked for.
import 'package:flutter/material.dart';

import '../../data/learn.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../learn_ui.dart';
import '../theme.dart';
import '../widgets/common.dart';

class WordsScreen extends StatelessWidget {
  const WordsScreen({super.key});

  @override
  Widget build(BuildContext context) => LearnPage<HafsWords>(
        title: (_) => AppLocalizations.of(context).wordsTitle,
        actions: [AboutButton(AppLocalizations.of(context).wordsNote, icon: Icons.lightbulb_outline_rounded)],
        data: (context) => context.talqin.learn.words,
        body: (context, all) => _Words(all),
      );
}

class _Words extends StatefulWidget {
  final HafsWords all;
  const _Words(this.all);

  @override
  State<_Words> createState() => _WordsState();
}

class _WordsState extends State<_Words> {
  int _sura = 1, _from = 1; // the surah, and the ayah the list starts at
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
    final ayahs = widget.all.ayahs(_sura);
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
              Row(children: [
                Expanded(
                  flex: 3,
                  child: ChooseField<int>(
                    name: t.mutSurah,
                    icon: Icons.menu_book_rounded,
                    items: [for (var s = 1; s <= 114; s++) s],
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
                    label: (a) => '$a',
                    onChanged: (a) => _go(_sura, a),
                  ),
                ),
              ]),
              const SizedBox(height: 14),
            ]);
          }
          final a = _from + i - 1;
          if (a > ayahs) return LearnCredit(t.wordsCredit);
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _AyahCard(
                key: ValueKey((_sura, a)), ayah: a, text: widget.all.text(_sura, a), words: widget.all.words(_sura, a)),
          );
        },
      ),
    );
  }
}

class _AyahCard extends StatefulWidget {
  final int ayah;
  final String text;
  final List<WordMeaning> words;
  const _AyahCard({super.key, required this.ayah, required this.text, required this.words});

  @override
  State<_AyahCard> createState() => _AyahCardState();
}

class _AyahCardState extends State<_AyahCard> {
  late final _onlyKnown = widget.words.every((w) => w.known);
  late bool _all = _onlyKnown; // its known words too

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final shown = [for (final w in widget.words) if (_all || !w.known) w];
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(t.wordsAyah(widget.ayah), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.primaryText)),
        const SizedBox(height: 4),
        // in the Complex's Hafs font: Almarai has none of the Quran's stop marks (ۚ ۖ ۗ ۛ ۞ ۩...)
        ArabicText(forHafsFont(widget.text), style: TextStyle(fontFamily: hafsFont, fontSize: 23, height: 2, color: c.quranText)),
        const SizedBox(height: 6),
        for (final w in shown) ...[
          Divider(color: c.line, thickness: 1, height: 9),
          _Meaning(w),
        ],
        if (!_onlyKnown && widget.words.any((w) => w.known)) ...[
          Divider(color: c.line, thickness: 1, height: 9),
          MoreButton(open: _all, label: t.wordsAll, less: t.wordsFewer, onTap: () => setState(() => _all = !_all)),
        ],
      ]),
    );
  }
}

/// A word and its meaning: two lines of it; a longer one has an arrow at its end, and opens at a tap.
class _Meaning extends StatefulWidget {
  final WordMeaning of;
  const _Meaning(this.of);

  @override
  State<_Meaning> createState() => _MeaningState();
}

class _MeaningState extends State<_Meaning> {
  static const _lines = 2;
  bool _whole = false;

  /// The meaning takes more than its two lines at this width.
  bool _long(InlineSpan text, double width) {
    final p = TextPainter(
        text: text, textDirection: TextDirection.rtl, maxLines: _lines, textScaler: MediaQuery.textScalerOf(context))
      ..layout(maxWidth: width);
    final long = p.didExceedMaxLines;
    p.dispose();
    return long;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final text = TextSpan(
      style: DefaultTextStyle.of(context).style.merge(TextStyle(fontSize: 14.5, color: c.text, height: 1.75)),
      children: [
        TextSpan(text: widget.of.word, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: c.primaryText)),
        TextSpan(text: '   ${widget.of.meaning}'),
      ],
    );
    return LayoutBuilder(builder: (context, box) {
      final long = _long(text, box.maxWidth);
      void turn() => setState(() => _whole = !_whole);
      return InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: long ? turn : null,
        child: Row(textDirection: TextDirection.rtl, crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child: Text.rich(text,
                textDirection: TextDirection.rtl,
                maxLines: _whole ? null : _lines,
                overflow: _whole ? null : TextOverflow.ellipsis),
          ),
          if (long)
            Icon(_whole ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                size: 26, color: c.primary, semanticLabel: _whole ? t.learnLess : t.learnMore),
        ]),
      );
    });
  }
}
