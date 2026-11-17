// A report's sound (word_sheet.dart's reportSpan): the phrase the word was said in, whole when it is short; a long one
// cut to reportMaxS seconds around the word; with no phrase known, the word with a second either side.
import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/ui/word_sheet.dart';

void main() {
  test('the phrase, whole', () => expect(reportSpan((10.0, 14.0), 12, 12.5), (10.0, 14.0)));
  test('a long phrase: 25 s around the word', () {
    final (a, b) = reportSpan((0.0, 60.0), 40, 41);
    expect((a, b), (28.0, 53.0));
    expect(b - a, reportMaxS);
  });
  test('a long phrase, the word at its start: from the start', () => expect(reportSpan((5.0, 60.0), 5.2, 6), (5.0, 30.0)));
  test('a long phrase, the word at its end: up to the end', () => expect(reportSpan((0.0, 60.0), 59, 59.8), (35.0, 60.0)));
  test('no phrase known: the word and a second either side, never before the start', () {
    expect(reportSpan(null, 12, 12.5), (11.0, 13.5));
    expect(reportSpan(null, 0.3, 0.8), (0.0, 1.8));
  });
}
