// Stopping a recitation nobody is reciting in: the microphone left on in silence, or hearing talk, a television,
// noise. What counts is the Quran heard: words the tracker followed or placed (here, or in another surah), the place
// found, or a likely ayah while the place is still unknown (a basmala, ألم... said again and again). With fewer than
// [minWords] such words in the last [windowS] seconds, the recitation stops and the reader is told why. A word or two
// the tracker matches now and then in talk or noise is not enough to keep it going; a reader who recites, however
// slowly, with pauses, going back to repeat, or finding the place, always has more (talqin-api's recordings, see
// test/quiet_test.dart).
import 'package:talqin_tracker/talqin_tracker.dart';

class QuietWatch {
  static const double windowS = 25;
  static const int minWords = 3;
  static const double sureScore = 0.7; // a likely ayah this sure (the place still unknown) is the Quran heard

  double window = windowS; // seconds with (almost) none of the Quran before it stops: longer in the challenges
  final List<(double, int, int)> _heard = []; // when (seconds of the recitation), first word, last word
  double _from = 0; // counted from here: the start, or when the reader came back from looking at a word

  void reset([double from = 0]) {
    _heard.clear();
    _from = from;
  }

  /// What the tracker (the phone's or the server's) said at [t] seconds of the recitation.
  void take(Message m, double t) {
    final words = wordsOf(m);
    if (words != null) _heard.add((t, words.$1, words.$2));
  }

  /// The words of the Quran a message tells were heard (null: none).
  static (int, int)? wordsOf(Message m) => switch (m) {
      Interim(:final said?) => said,
      Interim(:final elsewhere?) => (elsewhere.w0, elsewhere.w1),
      Interim(:final candidates?) when candidates.isNotEmpty && candidates.first.score >= sureScore =>
        (candidates.first.w0, candidates.first.w1),
      Piece(:final w0?, :final w1?) => (w0, w1),
      Piece(:final elsewhere?) => (elsewhere.w0, elsewhere.w1),
      Piece(:final candidates?) when candidates.isNotEmpty && candidates.first.score >= sureScore =>
        (candidates.first.w0, candidates.first.w1),
      PlaceMessage(:final w0, :final w1) => (w0, w1),
      _ => null,
    };

  /// At [t] seconds: the last [window] seconds had (almost) none of the Quran.
  bool quiet(double t) {
    if (t - _from < window) return false;
    _heard.removeWhere((h) => h.$1 <= t - window);
    final words = <int>{};
    for (final (_, w0, w1) in _heard) {
      for (var w = w0; w <= w1 && words.length < minWords; w++) {
        words.add(w);
      }
      if (words.length >= minWords) return false;
    }
    return true;
  }
}
