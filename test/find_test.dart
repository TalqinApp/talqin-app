// Finding an ayah by voice shows every place written with the words heard (QuranIndex.sameWords), on the real
// Mushaf text: يا أيها الذين آمنوا everywhere it is, a word with another ending too, never a basmala.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

void main() {
  final index = QuranIndex(QuranData.fromJson(
      jsonDecode(File('assets/riwayat/warsh/quran.json').readAsStringSync()) as Map<String, dynamic>));
  final q = index.q;

  test('every place of the words heard, in the Quran\'s order', () {
    final w = index.firstWord(2, 103)!; // يَٰٓأَيُّهَا اَ۬لذِينَ ءَامَنُواْ (Warsh counts the ayahs its own way)
    final places = index.sameWords(w, w + 2);
    expect(places.first, w); // its first place
    expect(places.length, 89); // as in every Mushaf (some places carry a direction mark: the same)
    expect(places, orderedEquals([...places]..sort()));
    expect(index.sameWords(w, w).length, 142); // يا أيها alone
    // a word after a hizb's sign (written with it) is the same word
    final hizb = [for (var x = 0; x < q.length; x++) if (q.text[x].startsWith('۞ ')) x].first;
    expect(index.sameWords(hizb, hizb).length, greaterThan(1));
  });

  test('a hamza written another way is the same word (أَلَمْ, اَلَمْ); a surah\'s opening letters are not (الٓمٓ)', () {
    final alam = [for (var x = 0; x < q.length; x++) if (q.text[x] == 'أَلَمْ') x].first;
    final places = index.sameWords(alam, alam);
    expect({for (final w in places) q.text[w].replaceAll('۞ ', '')}, containsAll(['أَلَمْ', 'اَلَمْ']));
    expect(places.length, 78);
    // الف لام ميم: the six surahs that open with it, and only them
    final opening = index.sameWords(index.firstWord(2, 1)!, index.firstWord(2, 1)!);
    expect([for (final w in opening) '${q.sura[w]}:${q.ayah[w]}'], ['2:1', '3:1', '29:1', '30:1', '31:1', '32:1']);
    final ha = index.firstWord(40, 1)!; // حمٓ: the seven surahs
    expect(index.sameWords(ha, ha).length, 7);
  });

  test('another ending is the same word; a basmala is never a place', () {
    final allah = index.firstWord(1, 0)! + 1; // ٱللَّهِ of the basmala
    final places = index.sameWords(allah, allah);
    expect(places, isNot(contains(allah)));
    expect(places.every((w) => q.ayah[w] != 0), isTrue);
    expect({for (final w in places) q.text[w]}.length, greaterThan(1)); // ٱللَّهِ, ٱللَّهُ, ٱللَّهَ...
  });
}
