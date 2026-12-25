// تحدّيات الحفظ: games that test what the reader memorized (from the Basic plan: Feature.challenges). All of them draw
// from "what I memorize" ([MemoRange]: surahs, juz, pages, or from an ayah to an ayah), set once on their page.
//   - hidden («اختبر حفظك»): a passage with its words hidden as the level says (easy: each ayah's first and last word
//     shown; medium: its first; hard: none); they show as the reader recites them, a word held shows at a cost.
//   - flash («اعرض ثم أخفِ»): a short passage shown for a few seconds, then hidden, then recited.
//   - pageStarts («أوائل الصفحات»): a page's number; the reader recites how it starts.
//   - nextAyah («اقرأ الآية التالية»): an ayah shown; the reader recites the one after it.
//   - finishAyah («أكمل الآية»): an ayah shown without its last words; the reader taps how it ends, among four
//     (easy: endings unlike it; medium: endings that rhyme with it; hard: its last two words, endings closest to them).
//   - similar («المتشابهات»): the ayah before one that has look-alikes (mutashabihat.dart); the reader recites the
//     right one (the tracker finds where they are: a look-alike recited is told as such).
//   - whereIs («أين هذه الآية؟»): an ayah shown; the reader taps its surah, juz or page (no microphone either).
// The answers come from what the tracker heard ([judge]), so they need no mistake detection; when it is back, its
// verdicts can add to the score. Records, weak spots (ayahs that needed help) and badges are kept
// for the account (shared prefs) and copied with it (sync.dart's "challenges" document, merged, never overwritten).
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'account.dart';
import 'library.dart';
import 'mutashabihat.dart';
import 'settings.dart';

enum Game { hidden, flash, pageStarts, nextAyah, finishAyah, similar, whereIs }

enum Level { easy, medium, hard }

/// The games that use the microphone (all but those answered by a tap).
bool usesVoice(Game g) => g != Game.whereIs && g != Game.finishAyah;

// ---------------------------------------------------------------------------------------------------------------------
// What the reader memorized

enum SpanKind { surah, juz, pages, ayahs, hizb } // kept by index: new ones at the end

/// A stretch of the Quran: a surah ([a]), a juz ([a]), a hizb ([a]), pages [a]..[b] (of the Mushaf being read), or from
/// ayah [a]:[b] to ayah [c]:[d], always as the text counts them (kept so: a Mushaf counting otherwise, the Warsh 6236
/// one's Kufan count, shows and takes them its way: [shownIn], [typedIn]).
class Span {
  final SpanKind kind;
  final int a, b, c, d;
  const Span(this.kind, this.a, [this.b = 0, this.c = 0, this.d = 0]);
  const Span.surah(int sura) : this(SpanKind.surah, sura);
  const Span.juz(int juz) : this(SpanKind.juz, juz);
  const Span.hizb(int hizb) : this(SpanKind.hizb, hizb);
  const Span.pages(int from, int to) : this(SpanKind.pages, from, to);
  const Span.ayahs(int s1, int a1, int s2, int a2) : this(SpanKind.ayahs, s1, a1, s2, a2);

  List<int> toJson() => [kind.index, a, b, c, d];
  static Span? fromJson(Object? j) {
    if (j is! List || j.length != 5 || j.any((x) => x is! int)) return null;
    final k = j[0] as int;
    if (k < 0 || k >= SpanKind.values.length) return null;
    return Span(SpanKind.values[k], j[1] as int, j[2] as int, j[3] as int, j[4] as int);
  }

  @override
  bool operator ==(Object other) =>
      other is Span && other.kind == kind && other.a == a && other.b == b && other.c == c && other.d == d;
  @override
  int get hashCode => Object.hash(kind, a, b, c, d);

  /// Its first and last word in [index] (null: not in this Mushaf, or empty). A surah starts at its basmala.
  (int, int)? words(QuranIndex index) {
    int? lastOf(int sura, int ayah) {
      final f = index.firstWord(sura, ayah);
      if (f == null) return null;
      return ayahEnd(index, f);
    }

    switch (kind) {
      case SpanKind.surah:
        if (a < 1 || a > index.surahCount) return null;
        final f = index.startWord(a, 1), l = lastOf(a, index.ayahCount(a));
        return f == null || l == null ? null : (f, l);
      case SpanKind.juz:
        if (a < 1 || a > 30) return null;
        final r = juzWords(index, a);
        return r;
      case SpanKind.hizb:
        final f = index.hizbFirsts;
        if (a < 1 || a > f.length) return null;
        return (f[a - 1], a < f.length ? f[a] - 1 : index.length - 1);
      case SpanKind.pages:
        final p = index.pages, from = min(a, b), to = max(a, b);
        if (from < 1 || to > p.pageCount) return null;
        return (p.pageFirst[from - 1], p.pageLast[to - 1]);
      case SpanKind.ayahs:
        final text = index.text;
        final f = text.firstWord(a, b), e = text.firstWord(c, d);
        if (f == null || e == null) return null;
        final l = ayahEnd(text, e);
        if (l < f) return null;
        return (f, l);
    }
  }

  /// Ayahs as [index] numbers them (the text's, kept, counted its way: from the ayah its first word is in to the one
  /// its last word is in); another kind as it is.
  Span shownIn(QuranIndex index) {
    if (kind != SpanKind.ayahs || !index.counted) return this;
    final w = words(index);
    if (w == null) return this;
    final q = index.q;
    return Span.ayahs(q.sura[w.$1], q.ayah[w.$1], q.sura[w.$2], q.ayah[w.$2]);
  }

  /// Ayahs typed as [index] numbers them, kept as the text counts them (the text's ayahs their words are in).
  Span typedIn(QuranIndex index) {
    if (kind != SpanKind.ayahs || !index.counted) return this;
    final f = index.firstWord(a, b), e = index.firstWord(c, d);
    if (f == null || e == null) return this;
    final l = ayahEnd(index, e), q = index.text.q;
    return Span.ayahs(q.sura[f], q.ayah[f], q.sura[l], q.ayah[l]);
  }
}

/// The last word of the ayah word [w] is in.
int ayahEnd(QuranIndex index, int w) {
  final q = index.q;
  var e = w;
  while (e + 1 < index.length && q.sura[e + 1] == q.sura[w] && q.ayah[e + 1] == q.ayah[w]) {
    e++;
  }
  return e;
}

/// The first word of the ayah word [w] is in.
int ayahFirst(QuranIndex index, int w) {
  final q = index.q;
  var f = w;
  while (f > 0 && q.sura[f - 1] == q.sura[w] && q.ayah[f - 1] == q.ayah[w]) {
    f--;
  }
  return f;
}

/// Words [a] to [b] are a whole ayah, its first word to its last (not a basmala), as the text counts ayahs whatever the
/// Mushaf: the Warsh 6236 Mushaf's «يس» or «حم» alone (Kufan) is one word of the text's ayah, which the ear may not keep.
bool wholeAyah(QuranIndex index, int a, int b) {
  final text = index.text;
  return text.q.ayah[a] != 0 && ayahFirst(text, a) == a && ayahEnd(text, a) == b;
}

/// The words of juz [j] (the text's own juz: those of the printed Mushaf).
(int, int)? juzWords(QuranIndex index, int j) {
  final (first, last) = index.juzEnds;
  return first[j - 1] < 0 ? null : (first[j - 1], last[j - 1]);
}

/// What the reader memorized: its spans, and their words merged (in the Mushaf's order).
class MemoRange {
  final List<Span> spans;
  const MemoRange(this.spans);

  bool get isEmpty => spans.isEmpty;

  /// The word ranges, merged and sorted.
  List<(int, int)> words(QuranIndex index) => mergeWords([for (final s in spans) ?s.words(index)]);

  /// Word ranges merged and sorted.
  static List<(int, int)> mergeWords(List<(int, int)> ranges) {
    final rs = [...ranges]..sort((x, y) => x.$1.compareTo(y.$1));
    final out = <(int, int)>[];
    for (final r in rs) {
      if (out.isNotEmpty && r.$1 <= out.last.$2 + 1) {
        out[out.length - 1] = (out.last.$1, max(out.last.$2, r.$2));
      } else {
        out.add(r);
      }
    }
    return out;
  }

  /// Without the spans already inside the others (hizbs 1 and 2 beside juz 1; al-Fatiha beside page 1: the first
  /// kept): the bigger ones first, so a span stays only for words the bigger ones do not hold.
  MemoRange pruned(QuranIndex index) {
    int size(Span s) => switch (s.words(index)) { (final a, final b) => b - a, null => -1 };
    final order = [...spans]..sort((x, y) => size(y).compareTo(size(x))); // stable: ties keep their order
    final kept = <Span>[];
    for (final s in order) {
      if (!MemoRange(kept).holds(index, s)) kept.add(s);
    }
    return MemoRange([for (final s in spans) if (kept.contains(s)) s]);
  }

  /// All of [s]'s words are in these spans.
  bool holds(QuranIndex index, Span s) => rangesHold(words(index), s.words(index));
}

/// All the words of [w] are in [ranges] (merged, as [MemoRange.words] gives them).
bool rangesHold(List<(int, int)> ranges, (int, int)? w) =>
    w != null && ranges.any((r) => r.$1 <= w.$1 && w.$2 <= r.$2);

/// Word [w] is in [ranges].
bool inRanges(List<(int, int)> ranges, int w) => ranges.any((r) => w >= r.$1 && w <= r.$2);

/// The first word of every ayah (no basmala) wholly in [ranges], in order.
List<int> ayahsIn(QuranIndex index, List<(int, int)> ranges) {
  final q = index.q, out = <int>[];
  for (final (w0, w1) in ranges) {
    for (var w = w0; w <= w1; w++) {
      if (q.ayah[w] == 0) continue;
      final first = w == 0 || q.sura[w - 1] != q.sura[w] || q.ayah[w - 1] != q.ayah[w];
      if (first && ayahEnd(index, w) <= w1) out.add(w);
    }
  }
  return out;
}

// ---------------------------------------------------------------------------------------------------------------------
// Questions

/// A question to answer by reciting: [prompt] shown (the ayah before; none for a page's start), [target] to recite
/// to its end ([judge]); [need]: its start (past the words it shares with any look-alike; a hint shows its first);
/// [page] the page
/// asked (pageStarts); [alike]: the look-alikes' words (similar), told apart when one is recited.
class Question {
  final Game game;
  final (int, int)? prompt;
  final (int, int) target;
  final List<int> need;
  final int? page;
  final List<(int, int)> alike;
  final List<int> own; // look-alikes: the target's words none of them has (by their letters): what tells it apart
  const Question(this.game,
      {this.prompt, required this.target, required this.need, this.page, this.alike = const [], this.own = const []});

  /// The words shown on the screen: the prompt and the target (the target hidden until heard), or the page.
  (int, int) shown(QuranIndex index) {
    if (page != null) return (index.pages.pageFirst[page! - 1], index.pages.pageLast[page! - 1]);
    return (prompt?.$1 ?? target.$1, target.$2);
  }
}

/// An ayah to place by tapping: its words, the choices (surahs, juz or pages, by [level]) and the right one.
class WhereQuestion {
  final (int, int) ayah;
  final Level level;
  final List<int> choices;
  final int answer;
  const WhereQuestion(this.ayah, this.level, this.choices, this.answer);
}

/// An ayah to finish by tapping: its words, the last [hidden] of them hidden; the endings offered (runs of words, its
/// own among them) and which is right.
class FinishQuestion {
  final (int, int) ayah;
  final int hidden;
  final List<(int, int)> choices;
  final int answer; // in [choices]
  const FinishQuestion(this.ayah, this.hidden, this.choices, this.answer);

  /// The words hidden: its ending.
  (int, int) get ending => (ayah.$2 - hidden + 1, ayah.$2);
}

/// The words of [target] that must be heard: its first ones (four, or all of a shorter one), past the words it starts
/// with like each of [alike] (by their letters), and never a basmala's.
List<int> needOf(QuranIndex index, (int, int) target, [List<(int, int)> alike = const []]) {
  final q = index.q;
  final words = [for (var w = target.$1; w <= target.$2; w++) if (q.ayah[w] != 0) w];
  if (words.isEmpty) return [target.$1];
  var k = min(4, words.length);
  for (final (m0, m1) in alike) {
    var i = 0;
    while (i < words.length && m0 + i <= m1 && index.lettersOf(words[i]) == index.lettersOf(m0 + i)) {
      i++;
    }
    k = max(k, min(i + 2, words.length)); // to the first word that differs, and the one after it
  }
  return words.sublist(0, k);
}

/// The questions of a round ([n] of them, [game]: pageStarts, nextAyah or similar), drawn with [seed]
/// from [ranges]. Fewer when the range has fewer (similar: those with look-alikes).
Future<List<Question>> questions(QuranIndex index, Mutashabihat? muts, List<(int, int)> ranges, Game game, int n,
    int seed) async {
  final rnd = Random(seed);
  final q = index.q;
  final ayahs = ayahsIn(index, ranges);

  List<Question> pageStarts(int k) {
    final pages = <int>{};
    for (final (w0, w1) in ranges) {
      for (var p = index.pageOf(w0); p <= index.pageOf(w1); p++) {
        pages.add(p);
      }
    }
    final usable = <int>[];
    for (final p in pages) {
      final first = _firstWords(index, p);
      if (first != null && inRanges(ranges, first.$1) && inRanges(ranges, first.$2)) usable.add(p);
    }
    usable.shuffle(rnd);
    return [
      for (final p in usable.take(k))
        () {
          final t = _firstWords(index, p)!;
          return Question(Game.pageStarts, target: t, need: needOf(index, t), page: p);
        }(),
    ];
  }

  List<Question> nextAyah(int k) {
    final pairs = <(int, int)>[]; // (the prompt ayah's first word, the next ayah's first word)
    for (var i = 0; i + 1 < ayahs.length; i++) {
      final a = ayahs[i], b = ayahs[i + 1];
      if (q.sura[a] == q.sura[b] && ayahEnd(index, a) + 1 == b) pairs.add((a, b));
    }
    pairs.shuffle(rnd);
    return [
      for (final (a, b) in pairs.take(k))
        () {
          final t = (b, ayahEnd(index, b));
          return Question(Game.nextAyah, prompt: (a, ayahEnd(index, a)), target: t, need: needOf(index, t));
        }(),
    ];
  }

  Future<List<Question>> similar(int k) async {
    if (muts == null) return [];
    final out = <Question>[];
    final groups = (await muts.all()).toList()..shuffle(rnd);
    final seen = <int>{};
    final text = index.text; // the look-alikes are the text's ayahs (counted as it does): their words
    for (final g in groups) {
      if (out.length >= k) break;
      final s = g.src.first, e = g.src.last;
      final t0 = text.firstWord(s.sura, s.ayah), t1Start = text.firstWord(e.sura, e.ayah);
      if (t0 == null || t1Start == null || t0 == 0 || !seen.add(t0)) continue;
      // the ayah before it, as [index] counts them (in its surah, not its basmala)
      final before = t0 - 1;
      if (q.sura[before] != q.sura[t0] || q.ayah[before] == 0) continue;
      final t = (t0, ayahEnd(text, t1Start)), p = (ayahFirst(index, before), before);
      if (!inRanges(ranges, p.$1) || !inRanges(ranges, t.$2)) continue;
      final alike = <(int, int)>[
        for (final m in g.muts)
          if (text.firstWord(m.first.sura, m.first.ayah) case final f? when text.firstWord(m.last.sura, m.last.ayah) != null)
            (f, ayahEnd(text, text.firstWord(m.last.sura, m.last.ayah)!)),
      ];
      // a look-alike written the same, word for word, cannot be told apart by what is recited: not asked; nor one with
      // fewer than two words of its own
      if (alike.isEmpty || alike.any((m) => _sameWords(index, t, m))) continue;
      final own = ownWords(index, t, alike);
      if (own.length < 2) continue;
      out.add(Question(Game.similar, prompt: p, target: t, need: needOf(index, t, alike), alike: alike, own: own));
    }
    return out;
  }

  switch (game) {
    case Game.pageStarts:
      return pageStarts(n);
    case Game.nextAyah:
      return nextAyah(n);
    case Game.similar:
      return similar(n);
    default:
      return [];
  }
}

/// How many different questions [game] can ask in [ranges]: the most a round of it can have there.
Future<int> questionCount(QuranIndex index, Mutashabihat? muts, List<(int, int)> ranges, Game game) async =>
    switch (game) {
      Game.whereIs => _placeable(index, ranges).length,
      Game.finishAyah => _finishable(index, ranges).length,
      _ => (await questions(index, muts, ranges, game, 1 << 30, 0)).length,
    };

/// The words of [a] not in [b] (by their letters: the longest run of words they share, in order, left out); a
/// basmala's never.
Set<int> differingWords(QuranIndex index, List<int> a, List<int> b) {
  final x = [for (final w in a) index.lettersOf(w)], y = [for (final w in b) index.lettersOf(w)];
  final n = x.length, m = y.length;
  final l = List.generate(n + 1, (_) => List<int>.filled(m + 1, 0));
  for (var i = n - 1; i >= 0; i--) {
    for (var j = m - 1; j >= 0; j--) {
      l[i][j] = x[i] == y[j] ? l[i + 1][j + 1] + 1 : max(l[i + 1][j], l[i][j + 1]);
    }
  }
  final same = <int>{};
  for (var i = 0, j = 0; i < n && j < m;) {
    if (x[i] == y[j]) {
      same.add(i);
      i++;
      j++;
    } else if (l[i + 1][j] >= l[i][j + 1]) {
      i++;
    } else {
      j++;
    }
  }
  return {for (var i = 0; i < n; i++) if (!same.contains(i) && index.q.ayah[a[i]] != 0) a[i]};
}

/// The words of [target] none of [alike] has (by their letters): what tells it apart from all of them.
List<int> ownWords(QuranIndex index, (int, int) target, List<(int, int)> alike) {
  final t = [for (var w = target.$1; w <= target.$2; w++) w];
  var own = {...t};
  for (final (m0, m1) in alike) {
    own = own.intersection(differingWords(index, t, [for (var w = m0; w <= m1; w++) w]));
  }
  return own.toList()..sort();
}

/// [a] and [b] are the same words (by their letters).
bool _sameWords(QuranIndex index, (int, int) a, (int, int) b) {
  if (a.$2 - a.$1 != b.$2 - b.$1) return false;
  for (var i = 0; i <= a.$2 - a.$1; i++) {
    if (index.lettersOf(a.$1 + i) != index.lettersOf(b.$1 + i)) return false;
  }
  return true;
}

/// A page's first words to recite: from its first word (a surah starting there: its first ayah, after the
/// basmala) to the end of that ayah, or the page's end; null when the page has none.
(int, int)? _firstWords(QuranIndex index, int page) {
  final q = index.q, p = index.pages;
  var w = p.pageFirst[page - 1];
  final last = p.pageLast[page - 1];
  if (w < 0) return null;
  while (w <= last && q.ayah[w] == 0) {
    w++;
  }
  if (w > last) return null;
  return (w, min(ayahEnd(index, w), last));
}

/// The ayahs «أين هذه الآية؟» asks in [ranges]: those at least four words long.
List<int> _placeable(QuranIndex index, List<(int, int)> ranges) =>
    [for (final a in ayahsIn(index, ranges)) if (ayahEnd(index, a) - a + 1 >= 4) a];

/// Ayah [a]'s answer at [level]: its surah (easy), juz (medium; its hizb with [hizb]) or page (hard).
int _placeOf(QuranIndex index, int a, Level level, bool hizb) => switch (level) {
      Level.easy => index.q.sura[a],
      Level.medium => hizb ? index.hizbOf(a) : index.juzOf(a),
      Level.hard => index.pageOf(a),
    };

/// How many different answers «أين هذه الآية؟» has in [ranges] at [level]: one (all in a surah, at the surah's
/// level) would ask what is known already.
int whereAnswers(QuranIndex index, List<(int, int)> ranges, Level level, {bool hizb = false}) =>
    {for (final a in _placeable(index, ranges)) _placeOf(index, a, level, hizb)}.length;

/// Ayahs to place by tapping ([n], drawn with [seed] from [ranges], each at least four words long): their surah
/// (easy), juz (medium; its hizb with [hizb]) or page (hard), among four choices. Drawn in turn from each answer
/// (a surah, a juz...), so a long one does not take every question.
List<WhereQuestion> whereQuestions(QuranIndex index, List<(int, int)> ranges, Level level, int n, int seed,
    {bool hizb = false}) {
  final rnd = Random(seed);
  final byAnswer = <int, List<int>>{};
  for (final a in _placeable(index, ranges)) {
    byAnswer.putIfAbsent(_placeOf(index, a, level, hizb), () => []).add(a);
  }
  final groups = byAnswer.values.toList()..shuffle(rnd);
  for (final g in groups) {
    g.shuffle(rnd);
  }
  final ayahs = <int>[];
  for (var i = 0; ayahs.length < n && groups.any((g) => i < g.length); i++) {
    for (final g in groups) {
      if (i < g.length && ayahs.length < n) ayahs.add(g[i]);
    }
  }
  final surahsIn = {for (final (w0, w1) in ranges) for (var s = index.q.sura[w0]; s <= index.q.sura[w1]; s++) s};
  final out = <WhereQuestion>[];
  for (final a in ayahs) {
    final answer = _placeOf(index, a, level, hizb);
    final (lo, hi) = switch (level) {
      Level.easy => (1, index.surahCount),
      Level.medium => (1, hizb ? 60 : 30),
      Level.hard => (1, index.pageCount),
    };
    final choices = <int>{answer};
    // others: near it (and, for surahs, among those memorized first), never the same
    final pool = <int>[
      if (level == Level.easy) ...(surahsIn.toList()..shuffle(rnd)),
      for (var d = 1; d <= 6; d++) ...[answer - d, answer + d],
    ];
    for (final c in pool) {
      if (choices.length >= 4) break;
      if (c >= lo && c <= hi) choices.add(c);
    }
    final list = choices.toList()..shuffle(rnd);
    out.add(WhereQuestion((a, ayahEnd(index, a)), level, list, answer));
  }
  return out;
}

/// The ayahs of [ranges] that can be finished: three words or more (two shown at least).
List<int> _finishable(QuranIndex index, List<(int, int)> ranges) =>
    [for (final a in ayahsIn(index, ranges)) if (ayahEnd(index, a) - a + 1 >= 3) a];

/// [n] ayahs of [ranges] to finish, drawn with [seed]: the last word hidden (hard: the last two, in an ayah of five
/// words or more), and three other endings of the Quran offered with it: on easy, unlike it (another last letter);
/// on medium, rhyming with it (its last two letters: the same surah's first); on hard, sharing a word with it, then
/// rhyming. Never an ending another ayah has after the same words (it would be right too), never two alike.
List<FinishQuestion> finishQuestions(QuranIndex index, List<(int, int)> ranges, Level level, int n, int seed) {
  final rnd = Random(seed);
  final q = index.q;
  String letters(int a, int b) => [for (var w = a; w <= b; w++) index.lettersOf(w)].join(' ');
  String rhyme(String s, int k) => s.length <= k ? s : s.substring(s.length - k);
  // without a word's و or ف before it: «ولا تظلمون» and «لا تظلمون» are not told apart by memory, only by a letter
  String bare(String s) => s.split(' ').map((x) => x.length > 2 && (x[0] == 'و' || x[0] == 'ف') ? x.substring(1) : x).join(' ');
  // every ayah of the Quran, by its first word, and its letters
  final starts = <int>[];
  for (var w = 0; w < index.length; w++) {
    if (q.ayah[w] != 0 && (w == 0 || q.sura[w - 1] != q.sura[w] || q.ayah[w - 1] != q.ayah[w])) starts.add(w);
  }
  final mine = {for (final a in ayahsIn(index, ranges)) a};
  // the endings of [k] words of every ayah longer than that (no surah's opening letters), by their letters
  final pools = <int, List<({int a, (int, int) words, String text})>>{};
  List<({int a, (int, int) words, String text})> pool(int k) => pools[k] ??= [
        for (final a in starts)
          if (ayahEnd(index, a) - a + 1 > k)
            if ((ayahEnd(index, a) - k + 1, ayahEnd(index, a)) case final e
                when !letters(e.$1, e.$2).contains('*'))
              (a: a, words: e, text: letters(e.$1, e.$2)),
      ];
  final ayahText = <int, String>{}; // an ayah's letters, by its first word
  String whole(int a) => ayahText[a] ??= letters(a, ayahEnd(index, a));

  final out = <FinishQuestion>[];
  for (final a in (_finishable(index, ranges)..shuffle(rnd)).take(n)) {
    final e = ayahEnd(index, a);
    final k = level == Level.hard && e - a + 1 >= 5 ? 2 : 1;
    final right = letters(e - k + 1, e), shown = letters(a, e - k);
    // those they memorize first, each part in a new order
    final mineFirst = [
      ...[for (final c in pool(k)) if (mine.contains(c.a)) c]..shuffle(rnd),
      ...[for (final c in pool(k)) if (!mine.contains(c.a)) c]..shuffle(rnd),
    ];
    final rightWords = right.split(' ').toSet();
    // the endings by how well they fit the level, best first
    final tiers = <bool Function(({int a, (int, int) words, String text}) c)>[
      if (level == Level.easy) (c) => rhyme(c.text, 1) != rhyme(right, 1),
      if (level == Level.medium) (c) => q.sura[c.a] == q.sura[a] && rhyme(c.text, 2) == rhyme(right, 2),
      if (level == Level.hard) (c) => rhyme(c.text, 1) == rhyme(right, 1) && c.text.split(' ').any(rightWords.contains),
      if (level == Level.hard) (c) => q.sura[c.a] == q.sura[a] && rhyme(c.text, 2) == rhyme(right, 2),
      if (level != Level.easy) (c) => rhyme(c.text, 2) == rhyme(right, 2),
      if (level != Level.easy) (c) => rhyme(c.text, 1) == rhyme(right, 1),
      (c) => true,
    ];
    final picked = <(int, int)>[];
    final seen = {right}, seenBare = {bare(right)};
    for (final fits in tiers) {
      for (final c in mineFirst) {
        if (picked.length >= 3) break;
        if (seen.contains(c.text) || seenBare.contains(bare(c.text)) || !fits(c)) continue;
        // another ayah reading so (the words shown, then this ending): right too, not offered
        final reads = '$shown ${c.text}';
        if (starts.any((b) => b != a && (whole(b) == reads || whole(b).endsWith(' $reads')))) continue;
        seen.add(c.text);
        seenBare.add(bare(c.text));
        picked.add(c.words);
      }
    }
    if (picked.length < 3) continue;
    final choices = [(e - k + 1, e), ...picked]..shuffle(rnd);
    out.add(FinishQuestion((a, e), k, choices, choices.indexOf((e - k + 1, e))));
  }
  return out;
}

/// What the reader recited, as the screen saw it: the words heard (live, and those of the phrases placed: the words
/// said while the place was still looked for are there only), those of the phrases placed alone (confirmed at a
/// pause: the live marker may run ahead on words it only guesses), where the marker is (null: no place yet), and a
/// place offered in another surah (Recitation.elsewhere).
typedef Heard = ({Set<int> said, Set<int> placed, int? at, (int, int)? elsewhere});

/// The words a recitation heard: said live, or in its phrases placed ([placed]: each word's verdict, recited or left
/// out), less those left out.
Set<int> heardWords(Set<int> said, Map<int, bool> placed) =>
    {...said, for (final e in placed.entries) if (e.value) e.key}..removeAll([for (final e in placed.entries) if (!e.value) e.key]);

/// What [said] and the phrases [placed] tell, for [judge].
Heard heardOf(Set<int> said, Map<int, bool> placed, {int? at, (int, int)? elsewhere}) => (
      said: heardWords(said, placed),
      placed: {for (final e in placed.entries) if (e.value) e.key},
      at: at,
      elsewhere: elsewhere,
    );

enum Outcome { pending, right, wrong }

/// The answer to [q] so far ([h]: what was heard), checked on readers' own recordings:
/// - right: the target recited to its end: its last word heard, and most of its words (seven in ten; all of one of
///   four words or fewer), wherever in it (the first ones may have been said while the place was still looked for):
///   its first words alone are not the answer; with look-alikes, two of its own words in a phrase placed too (the
///   words it shares with them prove nothing: the search near the question places them there whichever was
///   recited; and a noisy voice can lead the live marker on along them);
/// - wrong: another surah offered; two of a look-alike's own words; four words or more heard outside the prompt, the
///   target and the ayah after it (going on reciting is no mistake);
/// - [past]: heard just after the target (in the three ayahs after it), the target not heard to its end: gone past
///   it (a noisy voice, or skipped): the reader is asked to recite it (not judged wrong).
/// [place]: where the reader was, for a wrong one (or gone past).
({Outcome outcome, int? place, bool past}) judge(QuranIndex index, Question q, Heard h) {
  final said = h.said, qq = index.q;
  final target = [for (var w = q.target.$1; w <= q.target.$2; w++) if (qq.ayah[w] != 0) w];
  final hits = target.where(said.contains).length;
  final told = q.alike.isEmpty || q.own.where(h.placed.contains).length >= min(2, q.own.length);
  final most = target.length <= 4 ? target.length : max(4, (target.length * 0.7).ceil());
  if (target.isNotEmpty && said.contains(target.last) && hits >= most && told) {
    return (outcome: Outcome.right, place: null, past: false);
  }
  if (h.elsewhere case final e?) return (outcome: Outcome.wrong, place: e.$1, past: false);
  // a look-alike's own words (not those it shares with the target)
  for (final (m0, m1) in q.alike) {
    final own = [for (var w = m0; w <= m1; w++) if (said.contains(w)) w];
    if (own.length >= 2) return (outcome: Outcome.wrong, place: m0, past: false);
  }
  final lo = q.prompt?.$1 ?? q.target.$1;
  int afterAyahs(int n) {
    var e = q.target.$2;
    for (var i = 0; i < n && e + 1 < index.length && qq.sura[e + 1] == qq.sura[q.target.$2]; i++) {
      e = ayahEnd(index, e + 1);
    }
    return e;
  }

  final hi = afterAyahs(1), ahead = afterAyahs(3);
  final out = [for (final w in said) if ((w < lo || w > hi) && qq.ayah[w] != 0) w]..sort();
  if (out.length >= 4) {
    // just after the target, the target not heard to its end: gone past it (asked again, not wrong)
    if (out.first > q.target.$2 && out.last <= ahead) {
      return (outcome: Outcome.pending, place: out.first, past: true);
    }
    return (outcome: Outcome.wrong, place: out.first, past: false);
  }
  return (outcome: Outcome.pending, place: null, past: false);
}

/// How a question was answered: right alone, with a hint (its first word shown), shown (the reader asked for the
/// answer), wrong.
enum Answered { right, hinted, shown, wrong }

/// Points for each answer (a round's score: their share of the most it could have).
int pointsOf(Answered a) => switch (a) { Answered.right => 10, Answered.hinted => 5, Answered.shown => 0, Answered.wrong => 0 };

/// Stars (0 to 3) for a score out of 100.
int starsOf(int score) => score >= 95 ? 3 : score >= 75 ? 2 : score >= 40 ? 1 : 0;

/// A round's score out of 100.
int roundScore(List<Answered> answers) =>
    answers.isEmpty ? 0 : (100 * answers.map(pointsOf).fold(0, (a, b) => a + b) / (10 * answers.length)).round();

// ---------------------------------------------------------------------------------------------------------------------
// The passage games (hidden, flash)

/// The words of a passage the level shows from the start (a cue): each ayah's first and last word (easy), its first
/// (medium), none (hard). A basmala is always shown (not recited from memory).
Set<int> cuesOf(QuranIndex index, (int, int) words, Level level) {
  final q = index.q, out = <int>{};
  for (var w = words.$1; w <= words.$2; w++) {
    if (q.ayah[w] == 0) {
      out.add(w);
      continue;
    }
    if (level == Level.hard) continue;
    final first = w == words.$1 || q.ayah[w - 1] != q.ayah[w] || q.sura[w - 1] != q.sura[w];
    final last = w == words.$2 || q.ayah[w + 1] != q.ayah[w] || q.sura[w + 1] != q.sura[w];
    if (first || (level == Level.easy && last)) out.add(w);
  }
  return out;
}

/// A passage recited from memory: what was heard, held to be seen (peeked), left out (skipped), how far the reader
/// got; the score and the ayahs that needed help. The screen feeds it what the tracker heard.
class Passage {
  final QuranIndex index;
  final (int, int) words;
  final Level level;
  late final Set<int> cues = cuesOf(index, words, level);
  final Set<int> heard = {}, peeked = {}, skipped = {};
  int reach;

  Passage(this.index, this.words, this.level) : reach = words.$1 - 1;

  int get first => words.$1;
  int get last => words.$2;

  /// The words to recite (not shown at the start).
  late final int toRecite = (last - first + 1) - cues.length;

  bool shown(int w) => cues.contains(w) || heard.contains(w) || peeked.contains(w);

  /// What the tracker heard: [said] (words said), [missing] (left out of a phrase: never said, even when the phrase
  /// made it look said a moment), the marker at [at].
  /// [unsaid]: words shown said on a guess and taken back (Recitation.unsaid): not heard, unless in [said].
  void take(Iterable<int> said, Iterable<int> missing, int? at, {Iterable<int> unsaid = const []}) {
    final out = missing.toSet(), now = said.toSet();
    for (final w in unsaid) {
      if (!now.contains(w)) heard.remove(w);
    }
    for (final w in out) {
      if (w < first || w > last || cues.contains(w)) continue;
      heard.remove(w);
      skipped.add(w);
    }
    for (final w in said) {
      if (w < first || w > last || out.contains(w)) continue;
      heard.add(w);
      skipped.remove(w);
    }
    if (at != null && at >= first && at > reach) reach = min(at, last);
  }

  /// Word [w] held: shown (counted).
  bool peek(int w) {
    if (shown(w) || w < first || w > last) return false;
    peeked.add(w);
    return true;
  }

  /// Stretches of three words or more neither heard, shown nor peeked at, before [upTo], or a whole ayah however
  /// short (on hard: «والضحى» skipped, not missed): an ayah skipped.
  List<(int, int)> gaps([int? upTo]) {
    final end = min(upTo ?? last, last);
    final out = <(int, int)>[];
    int? from;
    for (var w = first; w <= end + 1; w++) {
      final open = w <= end && !shown(w);
      if (open) {
        from ??= w;
      } else if (from != null) {
        if (w - from >= 3 || wholeAyah(index, from, w - 1)) out.add((from, w - 1));
        from = null;
      }
    }
    return out;
  }

  /// Done: the end reached with nothing left out.
  bool get done => reach >= last && gaps().isEmpty && skipped.isEmpty;

  /// Where the microphone goes on after a pause: the first stretch left out before the furthest point, a word left
  /// out, else the word after the furthest one heard.
  int get resumeAt {
    final gap = gaps(reach).firstOrNull?.$1;
    final skip = skipped.isEmpty ? null : skipped.reduce(min);
    final from = [?gap, ?skip];
    return from.isEmpty ? min(reach + 1, last) : from.reduce(min);
  }

  /// The words recited unaided (not shown, not peeked, not left out), out of those to recite.
  int get unaided => [
        for (var w = first; w <= last; w++)
          if (!cues.contains(w) && heard.contains(w) && !peeked.contains(w) && !skipped.contains(w)) w
      ].length;

  /// The score out of 100: the words recited unaided (all of them when there were none to recite).
  int get score => toRecite <= 0 ? 100 : (100 * unaided / toRecite).round().clamp(0, 100);

  /// The ayahs with a word peeked at, left out, or never heard: by their first word.
  List<int> weakAyahs() {
    final out = <int>{};
    for (var w = first; w <= last; w++) {
      if (cues.contains(w)) continue;
      if (peeked.contains(w) || skipped.contains(w) || !heard.contains(w)) out.add(ayahFirst(index, w));
    }
    return out.toList()..sort();
  }
}

// ---------------------------------------------------------------------------------------------------------------------
// Records, weak spots, badges, the daily streak

class GameRecord {
  final int plays, best, stars, at; // games played, the best score and stars, when last played (ms)
  const GameRecord(this.plays, this.best, this.stars, this.at);
  Map<String, dynamic> toJson() => {'plays': plays, 'best': best, 'stars': stars, 'at': at};
  static GameRecord of(Object? j) {
    final m = j is Map ? j : const {};
    int i(String k) => m[k] is int ? m[k] as int : 0;
    return GameRecord(i('plays'), i('best'), i('stars'), i('at'));
  }

  GameRecord merge(GameRecord o) =>
      GameRecord(max(plays, o.plays), max(best, o.best), max(stars, o.stars), max(at, o.at));
}

/// An ayah that needed help: how many times, when last; fixed (recited unaided since) when [fixedAt] > [at].
class WeakSpot {
  final int sura, ayah, misses, at, fixedAt;
  const WeakSpot(this.sura, this.ayah, this.misses, this.at, [this.fixedAt = 0]);
  String get key => '$sura:$ayah';
  bool get open => at > fixedAt;
  Map<String, dynamic> toJson() => {'s': sura, 'a': ayah, 'n': misses, 'at': at, 'fixed': fixedAt};
  static WeakSpot? of(Object? j) {
    if (j is! Map || j['s'] is! int || j['a'] is! int) return null;
    int i(String k) => j[k] is int ? j[k] as int : 0;
    return WeakSpot(j['s'] as int, j['a'] as int, i('n'), i('at'), i('fixed'));
  }
}

/// The points a game brings to the reader's level: 5, and 2 for each star (a lesson brings 20 and 5 for each).
int challengePoints(int score) => 5 + 2 * starsOf(score);

/// The badges of the challenges (their names: the screens'), in the order shown.
const challengeBadges = ['first', 'allGames', 'right100', 'similar25', 'hardPage', 'hardHizb', 'hardJuz'];

/// ...and those no longer given (a daily challenge and its streak): shown to whoever earned them.
const retiredChallengeBadges = ['daily7', 'daily30'];

/// The challenges' record for the reader: their range, each game's record, the weak spots, badges and some totals. Kept
/// on the device for the account (shared prefs) and copied with it (sync.dart); a guest's joined to the account's when
/// they sign in.
class Challenges extends ChangeNotifier {
  final Settings settings;
  final Account account;
  String? _uid;

  List<Span> _range = [];
  int _rangeAt = 0;
  Map<Game, GameRecord> _records = {};
  Map<String, WeakSpot> _weak = {};
  Map<String, int> _badges = {};
  // today's challenge's day and streak (removed in 1.4): kept as they were and copied on, for the older versions
  String _dailyDay = '';
  int _streak = 0, _bestStreak = 0;
  int _right = 0, _asked = 0, _similarRight = 0; // answers right, questions answered, look-alikes told apart
  int _points = 0; // the games' points, for the reader's level (achievements_screen.dart)
  int _updated = 0;
  static const _maxWeak = 200;

  Challenges(this.settings, this.account) {
    account.addListener(_follow);
    _follow();
  }

  /// Whose record it is when not signed in.
  static const guest = 'guest';

  bool get on => _uid != null;
  MemoRange get range => MemoRange(_range);
  GameRecord record(Game g) => _records[g] ?? const GameRecord(0, 0, 0, 0);
  List<WeakSpot> get weakSpots => [for (final w in _weak.values) if (w.open) w]..sort((a, b) => b.at.compareTo(a.at));
  Map<String, int> get badges => Map.unmodifiable(_badges);
  int get rightAnswers => _right;
  int get questionsAnswered => _asked;
  int get points => _points;

  set range(MemoRange r) {
    _range = [...r.spans];
    _rangeAt = DateTime.now().millisecondsSinceEpoch;
    _save();
  }

  void _follow() {
    final uid = account.uid ?? guest;
    if (uid == _uid) return;
    _uid = uid;
    _reset();
    final saved = _read(uid);
    if (saved != null) _take(saved);
    final theirs = uid == guest ? null : _read(guest);
    if (theirs != null) {
      // signed in: what was played as a guest joins the account's (the totals added), and the guest's goes
      final mine = toDoc(), merged = mergeChallengeDocs(mine, theirs);
      final a = mine['totals'] as Map, b = theirs['totals'] as Map? ?? const {};
      merged['totals'] = {for (final k in a.keys) k: (a[k] as int) + (b[k] as int? ?? 0)};
      _take(merged);
      settings.setChallengesOf(uid, jsonEncode(toDoc()));
      settings.setChallengesOf(guest, null);
    }
    notifyListeners();
  }

  Map<String, dynamic>? _read(String uid) {
    final saved = settings.challengesOf(uid);
    if (saved == null) return null;
    try {
      return jsonDecode(saved) as Map<String, dynamic>;
    } on Object catch (e) {
      debugPrint('challenges: not read ($e)');
      return null;
    }
  }

  void _reset() {
    _range = [];
    _rangeAt = 0;
    _records = {};
    _weak = {};
    _badges = {};
    _dailyDay = '';
    _streak = _bestStreak = _right = _asked = _similarRight = _points = _updated = 0;
  }

  void _take(Map<String, dynamic> d) {
    _range = [for (final s in (d['range'] as List? ?? const [])) ?Span.fromJson(s)];
    _rangeAt = d['rangeAt'] as int? ?? 0;
    final rec = d['records'] as Map? ?? const {};
    _records = {
      for (final g in Game.values)
        if (rec[g.name] != null) g: GameRecord.of(rec[g.name]),
    };
    _weak = {};
    for (final j in (d['weak'] as List? ?? const [])) {
      final w = WeakSpot.of(j);
      if (w != null) _weak[w.key] = w;
    }
    _badges = {
      for (final e in (d['badges'] as Map? ?? const {}).entries)
        if (e.value is int) '${e.key}': e.value as int,
    };
    final daily = d['daily'] as Map? ?? const {};
    _dailyDay = daily['day'] as String? ?? '';
    _streak = daily['streak'] as int? ?? 0;
    _bestStreak = daily['best'] as int? ?? 0;
    final t = d['totals'] as Map? ?? const {};
    _right = t['right'] as int? ?? 0;
    _asked = t['asked'] as int? ?? 0;
    _similarRight = t['similar'] as int? ?? 0;
    _points = t['points'] as int? ?? 0;
    _updated = d['updated'] as int? ?? 0;
  }

  Map<String, dynamic> toDoc() => {
        'range': [for (final s in _range) s.toJson()],
        'rangeAt': _rangeAt,
        'records': {for (final e in _records.entries) e.key.name: e.value.toJson()},
        'weak': [for (final w in _weak.values) w.toJson()],
        'badges': _badges,
        'daily': {'day': _dailyDay, 'streak': _streak, 'best': _bestStreak},
        'totals': {'right': _right, 'asked': _asked, 'similar': _similarRight, 'points': _points},
        'updated': _updated,
      };

  /// The account's copy, merged into this phone's (sync.dart): nothing played on either phone is lost.
  void applyDoc(Map<String, dynamic> doc) {
    final uid = _uid;
    if (uid == null) return;
    final merged = mergeChallengeDocs(toDoc(), doc);
    _take(merged);
    settings.setChallengesOf(uid, jsonEncode(toDoc()));
    notifyListeners();
  }

  void _save() {
    final uid = _uid;
    if (uid == null) return;
    // the weak spots: the open ones and the latest fixed ones, at most [_maxWeak]
    if (_weak.length > _maxWeak) {
      final keep = _weak.values.toList()..sort((a, b) => max(b.at, b.fixedAt).compareTo(max(a.at, a.fixedAt)));
      _weak = {for (final w in keep.take(_maxWeak)) w.key: w};
    }
    _updated = DateTime.now().millisecondsSinceEpoch;
    settings.setChallengesOf(uid, jsonEncode(toDoc()));
    notifyListeners();
  }

  /// A game finished with [score] (out of 100): its record; [weak] ayahs that needed help (by sura and ayah), [fixed]
  /// those recited unaided; [answers] a round's; [hardWords] the words of a passage recited on hard (null: not
  /// hard), [juz] or [hizb] when that passage was a whole juz or hizb. Returns the badges earned by it.
  List<String> played(Game game, int score,
      {List<(int, int)> weak = const [],
      List<(int, int)> fixed = const [],
      List<Answered> answers = const [],
      int similarRight = 0,
      int? hardWords,
      bool juz = false,
      bool hizb = false,
      DateTime? now}) {
    final t = now ?? DateTime.now();
    final ms = t.millisecondsSinceEpoch;
    final stars = starsOf(score);
    final old = record(game);
    _records[game] = GameRecord(old.plays + 1, max(old.best, score), max(old.stars, stars), ms);
    // a fix comes after the miss it fixes, and a miss after the fix before it (even within the same millisecond)
    for (final (s, a) in fixed) {
      final w = _weak['$s:$a'];
      if (w != null && w.open) _weak[w.key] = WeakSpot(s, a, w.misses, w.at, max(ms, w.at));
    }
    for (final (s, a) in weak) {
      final w = _weak['$s:$a'];
      _weak['$s:$a'] = WeakSpot(s, a, (w?.misses ?? 0) + 1, max(ms, (w?.fixedAt ?? 0) + 1), w?.fixedAt ?? 0);
    }
    _asked += answers.length;
    _right += answers.where((a) => a == Answered.right).length;
    _similarRight += similarRight;
    _points += challengePoints(score);
    final earned = <String>[];
    void award(String id, bool ok) {
      if (ok && !_badges.containsKey(id)) {
        _badges[id] = ms;
        earned.add(id);
      }
    }

    award('first', true);
    award('allGames', Game.values.every((g) => record(g).plays > 0));
    award('right100', _right >= 100);
    award('similar25', _similarRight >= 25);
    award('hardPage', hardWords != null && hardWords >= 100 && score >= 100);
    award('hardHizb', hardWords != null && (hizb || juz) && score >= 90); // a juz is two hizbs
    award('hardJuz', hardWords != null && juz && score >= 90);
    _save();
    return earned;
  }

  /// The account was deleted: its challenges go from this phone.
  void forget(String uid) {
    settings.setChallengesOf(uid, null);
    if (_uid == uid) {
      _reset();
      notifyListeners();
    }
  }

  /// A weak spot put aside by the reader (as fixed).
  void dismiss(WeakSpot w) {
    _weak[w.key] = WeakSpot(w.sura, w.ayah, w.misses, w.at, max(DateTime.now().millisecondsSinceEpoch, w.at));
    _save();
  }
}

/// Two copies of the challenges (this phone's and the account's) as one: the later range, each game's best, every
/// weak spot (the later news of each), every badge (when first earned), the later daily day and the best streak,
/// the larger totals.
Map<String, dynamic> mergeChallengeDocs(Map<String, dynamic> mine, Map<String, dynamic>? server) {
  if (server == null) return mine;
  int ofI(Map m, String k) => m[k] is int ? m[k] as int : 0;
  final rangeMine = ofI(mine, 'rangeAt') >= ofI(server, 'rangeAt');
  final records = <String, dynamic>{};
  final rm = mine['records'] as Map? ?? const {}, rs = server['records'] as Map? ?? const {};
  for (final k in {...rm.keys, ...rs.keys}) {
    records['$k'] = GameRecord.of(rm[k]).merge(GameRecord.of(rs[k])).toJson();
  }
  final weak = <String, WeakSpot>{};
  for (final j in [...(server['weak'] as List? ?? const []), ...(mine['weak'] as List? ?? const [])]) {
    final w = WeakSpot.of(j);
    if (w == null) continue;
    final had = weak[w.key];
    weak[w.key] = had == null
        ? w
        : WeakSpot(w.sura, w.ayah, max(had.misses, w.misses), max(had.at, w.at), max(had.fixedAt, w.fixedAt));
  }
  final badges = <String, int>{};
  for (final m in [server['badges'] as Map? ?? const {}, mine['badges'] as Map? ?? const {}]) {
    for (final e in m.entries) {
      if (e.value is! int) continue;
      final had = badges['${e.key}'];
      badges['${e.key}'] = had == null ? e.value as int : min(had, e.value as int);
    }
  }
  final dm = mine['daily'] as Map? ?? const {}, ds = server['daily'] as Map? ?? const {};
  final dayM = dm['day'] as String? ?? '', dayS = ds['day'] as String? ?? '';
  final later = dayM.compareTo(dayS) >= 0 ? dm : ds;
  final tm = mine['totals'] as Map? ?? const {}, ts = server['totals'] as Map? ?? const {};
  return {
    'range': rangeMine ? mine['range'] : server['range'],
    'rangeAt': max(ofI(mine, 'rangeAt'), ofI(server, 'rangeAt')),
    'records': records,
    'weak': [for (final w in weak.values) w.toJson()],
    'badges': badges,
    'daily': {
      'day': later['day'] ?? '',
      'streak': dayM == dayS ? max(ofI(dm, 'streak'), ofI(ds, 'streak')) : ofI(later, 'streak'),
      'best': max(ofI(dm, 'best'), ofI(ds, 'best')),
    },
    'totals': {
      for (final k in ['right', 'asked', 'similar', 'points']) k: max(ofI(tm, k), ofI(ts, k)),
    },
    'updated': max(ofI(mine, 'updated'), ofI(server, 'updated')),
  };
}

/// What the reader memorized, from their memorization plans (the ayahs learned): a span for each run of them (a whole
/// surah as the surah). Empty without any.
MemoRange rangeFromLearned(QuranIndex index, Map<int, Set<int>> learned) {
  final spans = <Span>[];
  for (final sura in learned.keys.toList()..sort()) {
    final ayahs = learned[sura]!.toList()..sort();
    if (ayahs.length == index.ayahCount(sura)) {
      spans.add(Span.surah(sura));
      continue;
    }
    var from = ayahs.first, prev = ayahs.first;
    for (final a in [...ayahs.skip(1), -1]) {
      if (a == prev + 1) {
        prev = a;
        continue;
      }
      spans.add(Span.ayahs(sura, from, sura, prev));
      from = prev = a;
    }
  }
  return MemoRange(spans);
}
