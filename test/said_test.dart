// Where what was heard differs from the Mushaf's word: the letter with the changed vowel, its marks with it.
import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/ui/word_sheet.dart' show differsAt;

void main() {
  test('the vowel said wrong, with its letter', () {
    const word = 'وَمَلَٰٓئِكَتَهُۥ', said = 'وَمَلَٰٓئِكَتُهُۥ';
    final (a, b) = differsAt(word, said)!;
    expect(word.substring(a, b), 'تَ');
    final (c, d) = differsAt(said, word)!;
    expect(said.substring(c, d), 'تُ');
  });

  test('nothing to point at: the same word, or another word', () {
    expect(differsAt('ٱللَّهَ', 'ٱللَّهَ'), isNull);
    expect(differsAt('يُصَلُّونَ', 'كِتَٰبٌ'), isNull);
  });
}
