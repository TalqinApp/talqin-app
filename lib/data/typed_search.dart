// Finding an ayah by typing its words. What people type is spelled as Arabic is usually written (الصلاة, الرحمن,
// يا أيها), not as the Mushaf writes it (الصلوٰة, الرحمٰن, يٰأيها), often without hamzas and with slips. So both are
// reduced to their letters alone (letters): no vowels or marks, no alef or hamza on its own line, ؤ ئ ى ے ة as و ي ي ي ه,
// no spaces; the Mushaf's ya that only carries a small alef inside a word (اَت۪يٰكَ, هَد۪يٰكُمْ) as an alef (typed أتاك,
// هداكم), at a word's end as ى (عَلَىٰ: على). Then the typed letters are looked for anywhere in the text's, a few wrong,
// missing or extra ones allowed (Myers' bit-parallel edit distance: the whole Quran, about 272,000 letters, in a few
// milliseconds). A place starting inside a word (not after و ف ب ك س or ال) only when none starts at a word's start.
import 'dart:math';
import 'dart:typed_data';

import 'package:talqin_tracker/talqin_tracker.dart';

/// A place found: its first and last word, and how many letters differ from what was typed.
typedef TypedPlace = ({int w0, int w1, int wrong});

/// The letters of a text, as compared ([TypedSearch]): each a code from 1, in order.
List<int> typedLetters(String text) {
  final out = <int>[];
  final rs = text.runes.toList();
  for (var i = 0; i < rs.length; i++) {
    final c = _letter(rs[i]);
    if (c == 0) continue;
    if ((rs[i] == 0x064A || rs[i] == 0x0649) && i + 1 < rs.length && rs[i + 1] == 0x0670 && _moreLetters(rs, i + 2)) {
      continue; // a ya with a small alef and no vowel of its own, inside the word: an alef (اَت۪يٰكَ: أتاك)
    }
    out.add(c);
  }
  return out;
}

/// A letter compared after [from] in the same word.
bool _moreLetters(List<int> rs, int from) {
  for (var i = from; i < rs.length && rs[i] != 0x20; i++) {
    if (_letter(rs[i]) != 0) return true;
  }
  return false;
}

/// What may come before a word's letters (و ف ب ك ل س, وال بال...): a place starting after them starts a word.
bool _prefix(List<int> p) => switch (p) {
      [] => true,
      [final a] => const [0x0648, 0x0641, 0x0628, 0x0643, 0x0644, 0x0633].contains(a), // و ف ب ك ل س
      [final a, 0x0644] => const [0x0648, 0x0641, 0x0628, 0x0643].contains(a), // ال after و ف ب ك
      [0x0648 || 0x0641, final b] => const [0x0628, 0x0643, 0x0633].contains(b), // وب فك وس...
      [0x0648 || 0x0641, 0x0628 || 0x0643, 0x0644] => true, // وبال فكال
      _ => false,
    };

/// The letter [r] is compared as (0: not compared: a vowel, a mark, a space, an alef or a hamza alone, not Arabic).
int _letter(int r) {
  switch (r) {
    case 0x0621 || 0x0622 || 0x0623 || 0x0625 || 0x0627 || 0x0671: // ء آ أ إ ا ٱ
      return 0;
    case 0x0624: // ؤ
      return 0x0648;
    case 0x0626 || 0x0649 || 0x06D2 || 0x06CC: // ئ ى ے ی
      return 0x064A;
    case 0x0629: // ة
      return 0x0647;
    case 0x06A9: // ک
      return 0x0643;
  }
  return (r >= 0x0628 && r <= 0x063A) || (r >= 0x0641 && r <= 0x064A) ? r : 0;
}

/// How many letters may differ for [m] typed: none in a word or two of three letters, then about one in five.
int typedSlips(int m) => m <= 3 ? 0 : m <= 6 ? 1 : m <= 10 ? 2 : min(m ~/ 5, 12);

/// The fewest letters typed that are looked for.
const typedLeast = 2;

/// Letters at once in the bit-parallel search: 30 bits, so it works the same where integers are 32 bits (the web).
const _bits = 30;

class TypedSearch {
  final Uint8List _text; // the text's letters, as small codes (0: none)
  final Int32List _word; // each letter's word
  final Map<int, int> _code; // a letter -> its small code
  final Int32List _first, _last; // each word's first and last letter (-1: it has none)
  late final Map<int, int> _letterOf = {for (final MapEntry(:key, :value) in _code.entries) value: key};

  TypedSearch._(this._text, this._word, this._code, this._first, this._last);

  static final _made = Expando<TypedSearch>();

  /// The search over [q]'s words (made once for it).
  factory TypedSearch.of(QuranData q) => _made[q] ??= TypedSearch._make(q.text);

  factory TypedSearch._make(List<String> words) {
    final code = <int, int>{};
    final letters = <int>[], word = <int>[];
    final first = Int32List(words.length)..fillRange(0, words.length, -1);
    final last = Int32List(words.length)..fillRange(0, words.length, -1);
    for (final (w, text) in words.indexed) {
      for (final c in typedLetters(text)) {
        if (first[w] < 0) first[w] = letters.length;
        last[w] = letters.length;
        letters.add(code.putIfAbsent(c, () => code.length + 1));
        word.add(w);
      }
    }
    return TypedSearch._(Uint8List.fromList(letters), Int32List.fromList(word), code, first, last);
  }

  /// The places [typed] is written at: the fewest letters different first (and those as good but one, for six letters
  /// or more), then whole words before parts of words, then in the Quran's order. At most [most].
  List<TypedPlace> find(String typed, {int most = 1000}) {
    final q = [for (final c in typedLetters(typed)) _code[c] ?? 0]; // a letter not in the text: matches nothing
    final m = q.length;
    if (m < typedLeast) return const [];
    final k = typedSlips(m);
    // first the places of its first letters (all of them when few), then each measured with all of them
    final m1 = min(m, _bits), k1 = typedSlips(m1);
    // each place as one number, to sort by: (wrong, cut words, first word, last word); multiplied, not shifted, so it
    // stays exact where integers are 53 bits (the web). A short word has thousands of places: numbers sort fast. Cut:
    // its start after a word's prefix (و، ال...) 1, inside a word 2 (×2); its end inside a word 1.
    const word = 1 << 17; // more than the words of the Quran
    var whole = false; // a place starts at a word's start (or after its prefix)
    int key(int d, int s, int e) {
      final w0 = _word[s], w1 = _word[e];
      final start = _first[w0] == s
          ? 0
          : _prefix([for (var i = _first[w0]; i < s; i++) _letterOf[_text[i]]!])
          ? 1
          : 2;
      if (start < 2) whole = true;
      final cut = start * 2 + (_last[w1] == e ? 0 : 1);
      return ((d * 8 + cut) * word + w0) * word + w1;
    }

    final keys = <int>[];
    final seen = <int>{};
    final work = _Work(m);
    for (final end in _ends(q.sublist(0, m1), k1)) {
      if (k1 == 0 && m == m1) { // exact: it starts m letters back (most short words: thousands of places, no measuring)
        keys.add(key(0, end - m + 1, end));
        continue;
      }
      final lo = max(0, end - m1 - k1 + 1), hi = min(_text.length, end + (m - m1) + k + 1);
      final (d, s, e) = _align(q, lo, hi, work);
      if (d <= k && seen.add(e)) keys.add(key(d, s, e));
    }
    // places starting inside a word, when others start at a word's start: «هل أتاك» is not in «الله لا تكلف»
    if (whole) keys.removeWhere((x) => x ~/ (word * word) % 8 >= 4);
    if (keys.isEmpty) return const [];
    keys.sort();
    final best = keys.first ~/ (8 * word * word);
    final out = <TypedPlace>[];
    final taken = <int>{};
    for (final x in keys) {
      final d = x ~/ (8 * word * word);
      if (d > best + (m >= 6 ? 1 : 0) || out.length >= most) break;
      final words = x % (word * word); // w0 * word + w1
      if (!taken.add(words)) continue; // the same words, found twice
      out.add((w0: words ~/ word, w1: words % word, wrong: d));
    }
    return out;
  }

  /// The last letters of the places [q] (at most 30 letters) fits with at most [k] different: the best of each run of
  /// nearby ones (Myers' bit-parallel algorithm, all values within [q]'s bits).
  List<int> _ends(List<int> q, int k) {
    final m = q.length, mask = (1 << m) - 1, top = 1 << (m - 1);
    final peq = <int, int>{};
    for (var i = 0; i < m; i++) {
      peq[q[i]] = (peq[q[i]] ?? 0) | (1 << i);
    }
    final eqOf = Int32List(_code.length + 2);
    peq.forEach((c, bits) => eqOf[c] = bits);
    var pv = mask, mv = 0, score = m;
    final ends = <int>[];
    var bestAt = -1, bestScore = 0;
    final text = _text;
    for (var j = 0; j < text.length; j++) {
      final eq = eqOf[text[j]];
      final xv = eq | mv;
      final xh = ((((eq & pv) + pv) & mask) ^ pv) | eq;
      var ph = (mv | ~(xh | pv)) & mask;
      var mh = pv & xh;
      if (ph & top != 0) {
        score++;
      } else if (mh & top != 0) {
        score--;
      }
      ph = (ph << 1) & mask;
      mh = (mh << 1) & mask;
      pv = (mh | ~(xv | ph)) & mask;
      mv = ph & xv;
      if (score <= k) {
        if (bestAt >= 0 && j - bestAt <= m) {
          if (score < bestScore) {
            bestAt = j;
            bestScore = score;
          }
        } else {
          if (bestAt >= 0) ends.add(bestAt);
          bestAt = j;
          bestScore = score;
        }
      }
    }
    if (bestAt >= 0) ends.add(bestAt);
    return ends;
  }

  /// The best fit of all of [q] in the text's letters [lo, hi): (letters different, first letter, last letter). Of
  /// fits as good, the one that ends first, and of those the shortest.
  (int, int, int) _align(List<int> q, int lo, int hi, _Work work) {
    final m = q.length, n = hi - lo;
    var prev = work.a, cur = work.b, pStart = work.c, cStart = work.d;
    for (var i = 0; i <= m; i++) {
      prev[i] = i;
      pStart[i] = lo;
    }
    var best = m + 1, bs = lo, be = lo;
    for (var j = 0; j < n; j++) {
      final t = _text[lo + j];
      cur[0] = 0; // a fit may start anywhere
      cStart[0] = lo + j + 1;
      for (var i = 1; i <= m; i++) {
        var v = prev[i - 1] + (q[i - 1] == t ? 0 : 1), s = pStart[i - 1];
        if (cur[i - 1] + 1 < v || (cur[i - 1] + 1 == v && cStart[i - 1] > s)) {
          v = cur[i - 1] + 1;
          s = cStart[i - 1];
        }
        if (prev[i] + 1 < v || (prev[i] + 1 == v && pStart[i] > s)) {
          v = prev[i] + 1;
          s = pStart[i];
        }
        cur[i] = v;
        cStart[i] = s;
      }
      if (cur[m] < best) {
        best = cur[m];
        bs = cStart[m];
        be = lo + j;
      }
      final a = prev, b = pStart;
      prev = cur;
      pStart = cStart;
      cur = a;
      cStart = b;
    }
    return (best, min(bs, be), be);
  }
}

/// [TypedSearch._align]'s rows, made once for a search.
class _Work {
  final Int32List a, b, c, d;
  _Work(int m)
      : a = Int32List(m + 1),
        b = Int32List(m + 1),
        c = Int32List(m + 1),
        d = Int32List(m + 1);
}
