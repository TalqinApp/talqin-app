// A few ayahs in the Mushaf's font, drawn as on the Quran page (the basmala on its own line, each ayah's number in its
// ornament), each word in the look the caller gives it: for the first-run steps and the Mushaf's look in the settings.
import 'package:flutter/material.dart';

import '../data/library.dart';
import 'mushaf/words_block.dart';
import 'theme.dart';

class QuranLines extends StatelessWidget {
  final QuranIndex index;
  final int from, to; // the first and the last word
  final double size;
  final Run Function(int w, String text)? look; // a word's look (null: the text's colour)

  const QuranLines({super.key, required this.index, required this.from, required this.to, required this.size, this.look});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final q = index.q;
    final base = TextStyle(
      fontFamily: quranFont,
      fontSize: size,
      height: 2.05,
      leadingDistribution: TextLeadingDistribution.even,
      color: c.quranText,
    );
    final blocks = <List<Run>>[];
    var block = <Run>[];
    for (var w = from; w <= to && w < index.length; w++) {
      final sura = q.sura[w], ayah = q.ayah[w];
      if (w > from && (ayah == 0) != (q.ayah[w - 1] == 0) && block.isNotEmpty) {
        blocks.add(block); // the basmala is a line of its own
        block = [];
      }
      block.add(look?.call(w, q.text[w]) ?? Run(q.text[w], TextStyle(color: c.quranText), word: w));
      final last = w == to || q.ayah[w + 1] != ayah || q.sura[w + 1] != sura;
      if (ayah != 0 && last) {
        block.add(const Run(' ', TextStyle()));
        block.add(Run.ayahEnd(ayah, c.ayahMark, q.markers['$sura:$ayah'] ?? '   ', endOf: w));
      }
      block.add(const Run(' ', TextStyle()));
    }
    if (block.isNotEmpty) blocks.add(block);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (final runs in blocks) WordsBlock(runs: runs, base: base)],
      ),
    );
  }
}
