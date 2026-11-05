// The marker held steady. The tracker (on the phone or on the server) says several times a second where the reciter
// is, and is not always right at first: alike ayahs start the same, and the end of a word is sometimes heard again.
// Shown as it comes, the marker jumps to the alike place and back, and the page with it. So the marker steps on at
// once, but goes back or jumps only when the tracker says so twice, and far ahead only once the next phrase reads on
// from there. On 8 recorded recitations it went back 321 times; now 25, each where the reciter went back to repeat
// (where the words said are known).
import 'dart:math' as math;

/// Where the marker goes, from what the tracker says. A word here is the one the marker is on: the last word said,
/// or the next one when the reciter is about to say it (at the start, after a tap, after a guess).
class Steady {
  static const _on = 4; // a step on of up to this many words is shown at once
  static const _back = 2; // a step back of up to this many words is not shown
  static const _near = 2; // a second update agrees with the first when this close to it, or a few words on
  static const _far = 12; // this far past the furthest word reached: a jump that also needs the next phrase
  static const _past = 30; // a phrase placed while the marker is up to this far past its end leaves the marker there

  int? _top; // the furthest word the marker reached
  _Jump? _jump; // a move the tracker said once
  int _phrases = 0; // phrases ended so far

  /// A new recitation, or the reciter tapped a word.
  void reset() {
    _top = null;
    _jump = null;
    _phrases = 0;
  }

  /// The marker moved to word w.
  void moved(int w) {
    _jump = null;
    _top = math.max(_top ?? w, w);
  }

  /// A guess as the voice comes back after a pause: the word after [last] (the word the marker is on). A guess from
  /// further away comes from a place the marker did not take, and is not shown.
  bool guess(int? last, int next) => last != null && next - last > 0 && next - last <= 2;

  /// The tracker heard the reciter up to [word], at the word the marker is on [at]; [said] is the words just said,
  /// null when the tracker is not sure of the place. Returns the word the marker goes to (null: it stays), and the
  /// words said that can be shown now.
  (int?, List<(int, int)>) live(int? at, int word, (int, int)? said, {bool found = false}) {
    final now = [?said];
    if (at == null || found) {
      moved(word);
      return (word, now);
    }
    final d = word - at;
    if (d == 0 || (d > 0 && d <= _on)) {
      moved(word);
      return (word, now);
    }
    if (d < 0 && d >= -_back) {
      _jump = null;
      return (null, now);
    }
    if (said == null) return (null, const []);
    final j = _jump;
    if (j != null && _agrees(word)) {
      j.w = word;
      j.n++;
      j.said.add(said);
      if (j.n >= 2 && (!j.far || _phrases > j.since)) {
        moved(word);
        return (word, j.said);
      }
      return (null, const []);
    }
    _jump = _Jump(word, said: [said], far: _isFar(at, word), since: _phrases);
    return (null, const []);
  }

  /// A phrase ended (placed or not).
  void ended() => _phrases++;

  /// A phrase ended, placed up to word [w1]. Returns the word the marker goes to (null: it stays). The phrase is
  /// placed after the voice comes back, a long one later still: a marker already a little past its end stays there.
  int? placed(int? at, int w1, {bool found = false}) {
    ended();
    if (at == null || found || at == w1) {
      moved(w1);
      return w1;
    }
    if (at - w1 > 0 && at - w1 <= _past) {
      _jump = null;
      return null;
    }
    if (_isFar(at, w1)) {
      _jump = _Jump(w1, said: [], far: true, since: _phrases - 1); // the next phrase must read on from it
      return null;
    }
    moved(w1);
    return w1;
  }

  bool _isFar(int at, int w) => w - math.max(at, _top ?? at) > _far;

  bool _agrees(int w) {
    final j = _jump;
    return j != null && w - j.w >= -_near && w - j.w <= _on;
  }
}

class _Jump {
  int w; // where the marker would go
  int n = 1; // updates that said so
  final List<(int, int)> said; // their words said, shown once the marker goes there
  final bool far;
  final int since; // phrases ended when it was first said

  _Jump(this.w, {required this.said, required this.far, required this.since});
}
