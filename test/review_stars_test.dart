import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/ui/screens/lesson_screen.dart' show reviewStars;

void main() {
  test('a review\'s stars: all lost at 10 words or 3 ayahs shown, anything shown costs one', () {
    expect(reviewStars(0, 0), 3);
    expect([for (var w = 1; w <= 11; w++) reviewStars(w, 0)], [2, 2, 2, 2, 2, 2, 1, 1, 1, 0, 0]);
    expect([for (var a = 1; a <= 4; a++) reviewStars(0, a)], [2, 1, 0, 0]);
    expect(reviewStars(4, 1), 1); // 12 + 10 points
  });
}
