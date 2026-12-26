// A way of memorizing a lesson (طريقة الحفظ): the lesson cut in parts (or kept whole), and for each part so many times
// listening, repeating with the text, and reciting it from memory; the parts linked as they come (repeated with all
// those before, or with the one before); the whole lesson repeated at the end; reciting it all from memory always last
// (its stars). Ready ones, or the reader's own (kept with their plans, on every device); a plan keeps a copy of the one
// it was made with. [stepsOf] makes a lesson's numbered steps from it, whatever its length: a lesson of fewer ayahs
// than parts is cut at the pauses inside its long ayahs (ۖ), or has fewer parts.
import 'dart:math';

import 'library.dart';

/// How a lesson is cut: whole, in so many parts of about the same length, or so many ayahs a part.
enum CutBy { whole, parts, ayahs }

/// After each new part (from the second): repeated with all the parts before it, with the one before it, or not.
enum Link { none, all, previous }

/// What a step asks: to listen to the reciter, to repeat with the text, to recite from memory (a part: as practice; the
/// whole lesson, last: its stars).
enum StepKind { listen, repeat, test, recite }

class Method {
  final String id; // a ready one's ([readyMethods]), or the reader's own (random)
  final String name; // the reader's name for their own ('': a ready one, named by the app)
  final CutBy split;
  final int size; // parts (CutBy.parts) or ayahs a part (CutBy.ayahs); unused whole
  final int first; // the whole lesson listened to first, so many times (with parts)
  final int listen; // each part listened to so many times
  final int ayahRepeats; // ...each ayah said so many times running
  final int repeat; // each part repeated with the text so many times
  final int test; // each part recited from memory so many times (practice: no stars)
  final Link link;
  final int linkRepeat; // the parts linked, repeated so many times
  final int whole; // the whole lesson repeated at the end so many times (with parts)
  final bool fade; // repeating with the text: each pass hides more of it ([hiddenIn])
  final bool hints; // a part from memory: some of it shown as hints, fewer each time ([hiddenIn])
  final int updated; // when the reader last changed it (ms since 1970): of two devices' copies, the later one is kept

  const Method({
    required this.id,
    this.name = '',
    this.split = CutBy.whole,
    this.size = 1,
    this.first = 0,
    this.listen = 3,
    this.ayahRepeats = 1,
    this.repeat = 10,
    this.test = 0,
    this.link = Link.none,
    this.linkRepeat = 5,
    this.whole = 0,
    this.fade = false,
    this.hints = false,
    this.updated = 0,
  });

  /// The way plans were before there were ways: the whole lesson, listened to and repeated so many times.
  factory Method.classic(int listens, int ayahRepeats, int repeats) =>
      Method(id: 'whole', listen: listens, ayahRepeats: ayahRepeats, repeat: repeats).fixed();

  /// A ready one (else the reader's own).
  bool get ready => readyMethods.any((m) => m.id == id);

  /// Cut in parts (not the whole lesson as one).
  bool get cut => split != CutBy.whole;

  /// Each number within what the pages offer (a copy from another device, or an older or newer app, may not be).
  Method fixed() => copyWith(
        size: split == CutBy.whole ? 1 : (split == CutBy.parts ? size.clamp(2, maxParts) : size.clamp(1, maxAyahsAPart)),
        first: first.clamp(0, maxListens),
        listen: listen.clamp(0, maxListens),
        ayahRepeats: ayahRepeats.clamp(1, maxAyahRepeats),
        repeat: repeat.clamp(0, maxRepeats),
        test: test.clamp(0, maxTests),
        linkRepeat: linkRepeat.clamp(1, maxRepeats),
        whole: whole.clamp(0, maxRepeats),
      );

  Method copyWith({
    String? id,
    String? name,
    CutBy? split,
    int? size,
    int? first,
    int? listen,
    int? ayahRepeats,
    int? repeat,
    int? test,
    Link? link,
    int? linkRepeat,
    int? whole,
    bool? fade,
    bool? hints,
    int? updated,
  }) =>
      Method(
        id: id ?? this.id,
        name: name ?? this.name,
        split: split ?? this.split,
        size: size ?? this.size,
        first: first ?? this.first,
        listen: listen ?? this.listen,
        ayahRepeats: ayahRepeats ?? this.ayahRepeats,
        repeat: repeat ?? this.repeat,
        test: test ?? this.test,
        link: link ?? this.link,
        linkRepeat: linkRepeat ?? this.linkRepeat,
        whole: whole ?? this.whole,
        fade: fade ?? this.fade,
        hints: hints ?? this.hints,
        updated: updated ?? this.updated,
      );

  /// The same steps (whatever its name, its id, or when it changed): a lesson's steps done so far still mean the same.
  bool sameSteps(Method o) =>
      split == o.split &&
      (split == CutBy.whole || size == o.size) &&
      (split == CutBy.whole || first == o.first) &&
      listen == o.listen &&
      ayahRepeats == o.ayahRepeats &&
      repeat == o.repeat &&
      test == o.test &&
      (split == CutBy.whole || (link == o.link && (link == Link.none || linkRepeat == o.linkRepeat))) &&
      (split == CutBy.whole || whole == o.whole);

  /// The same steps, the text hidden the same way in them too.
  bool sameWay(Method o) => sameSteps(o) && fade == o.fade && hints == o.hints;

  Map<String, dynamic> toJson() => {
        'id': id,
        if (name.isNotEmpty) 'name': name,
        'split': split.name,
        'size': size,
        'first': first,
        'listen': listen,
        'ayahRepeats': ayahRepeats,
        'repeat': repeat,
        'test': test,
        'link': link.name,
        'linkRepeat': linkRepeat,
        'whole': whole,
        if (fade) 'fade': true,
        if (hints) 'hints': true,
        'updated': updated,
      };

  /// As kept (null: not a way at all); every number brought within bounds, anything unknown as by default.
  static Method? fromJson(Object? j) {
    if (j is! Map || j['id'] is! String || (j['id'] as String).isEmpty) return null;
    int n(String k, int d) => j[k] is num ? (j[k] as num).toInt() : d;
    return Method(
      id: j['id'] as String,
      name: j['name'] is String ? (j['name'] as String).trim() : '',
      split: CutBy.values.asNameMap()[j['split']] ?? CutBy.whole,
      size: n('size', 1),
      first: n('first', 0),
      listen: n('listen', 3),
      ayahRepeats: n('ayahRepeats', 1),
      repeat: n('repeat', 10),
      test: n('test', 0),
      link: Link.values.asNameMap()[j['link']] ?? Link.none,
      linkRepeat: n('linkRepeat', 5),
      whole: n('whole', 0),
      fade: j['fade'] == true,
      hints: j['hints'] == true,
      updated: n('updated', 0),
    ).fixed();
  }
}

/// The most each number can be.
const maxParts = 10, maxAyahsAPart = 20, maxListens = 20, maxAyahRepeats = 10, maxRepeats = 50, maxTests = 10;

/// The ready ways: the whole lesson (as plans always were); in three parts, then the whole lesson; in three parts, each
/// linked to those before; ayah by ayah, each linked to those before; the whole lesson as its text fades, then hints;
/// in three parts so, each linked to those before.
const readyMethods = [
  Method(id: 'whole'),
  Method(id: 'parts', split: CutBy.parts, size: 3, whole: 10),
  Method(id: 'linked', split: CutBy.parts, size: 3, link: Link.all, linkRepeat: 5, whole: 10),
  Method(id: 'ayahs', split: CutBy.ayahs, size: 1, repeat: 5, link: Link.all, linkRepeat: 3),
  Method(id: 'fade', repeat: 8, fade: true, test: 3, hints: true),
  Method(
      id: 'fadeParts',
      split: CutBy.parts,
      size: 3,
      repeat: 6,
      fade: true,
      test: 2,
      hints: true,
      link: Link.all,
      linkRepeat: 3,
      whole: 5),
];

/// A step of a lesson: what to do ([kind]), with which words ([first]..[last]: parts [from]..[to] of [parts]), so
/// many [times].
class LessonStep {
  final StepKind kind;
  final int first, last;
  final int from, to, parts;
  final int times;
  final bool fade; // repeating: the text fades pass by pass; from memory: hints, fewer each time ([hiddenIn])
  const LessonStep(this.kind, this.first, this.last, this.from, this.to, this.parts, this.times, {this.fade = false});

  /// The whole lesson (all its parts).
  bool get whole => from == 1 && to == parts;

  @override
  String toString() => '${kind.name} $from-$to/$parts ×$times ($first-$last)';
}

/// A word ending in a pause sign of the text (ۖ in the Warsh text; the others in case): a part may end there.
final _pause = RegExp('[ۖ-ۛ]');

/// [words] (a lesson's first and last word) cut as [m] says: each part its first and last word. Never more parts than
/// there can be: a lesson of one short ayah is one part.
List<(int, int)> cutLesson(QuranIndex index, (int, int) words, Method m) {
  final (first, last) = words;
  if (m.split == CutBy.whole || last <= first) return [(first, last)];
  final q = index.q;
  // each ayah's last word (the lesson's last word the end); a surah's basmala goes with its first ayah (a lesson of
  // short surahs)
  final ends = <int>[
    for (var w = first; w < last; w++)
      if ((q.sura[w + 1] != q.sura[w] || q.ayah[w + 1] != q.ayah[w]) && q.ayah[w] != 0) w,
  ];
  if (m.split == CutBy.ayahs) {
    final k = max(1, m.size);
    final out = <(int, int)>[];
    var from = first;
    var n = 0; // ayahs in this part so far
    for (final e in [...ends, last]) {
      n++;
      if (n == k || e == last) {
        // a last part of under half the ayahs a part joins the one before
        if (e == last && out.isNotEmpty && n < (k + 1) ~/ 2) {
          out.last = (out.last.$1, last);
        } else {
          out.add((from, e));
        }
        from = e + 1;
        n = 0;
      }
    }
    return out;
  }
  // so many parts of about the same number of words, cut at ayahs' ends; an ayah's pause instead when no ayah ends
  // near (a lesson of a few long ayahs)
  final total = last - first + 1, parts = max(1, m.size);
  final size = total / parts;
  final pauses = <int>[
    for (var w = first; w < last; w++)
      if (_pause.hasMatch(q.text[w]) && !ends.contains(w)) w,
  ];
  final cuts = <int>[];
  var before = first - 1;
  for (var i = 1; i < parts; i++) {
    final aim = first - 1 + i * size; // the word this part would end on, were all parts the same
    int? nearest(List<int> at) {
      int? best;
      for (final e in at) {
        if (e <= before || e >= last) continue;
        if (best == null || (e - aim).abs() < (best - aim).abs()) best = e;
      }
      return best;
    }

    var cut = nearest(ends);
    if (cut == null || (cut - aim).abs() > size / 2) {
      final p = nearest(pauses);
      if (p != null && (cut == null || (p - aim).abs() < (cut - aim).abs())) cut = p;
    }
    if (cut == null) break;
    // a part of a few words (no ayah ends nearer): none here, the next one longer
    if (cut - before < max(1, size / 4)) continue;
    cuts.add(cut);
    before = cut;
  }
  // the last part not a sliver: its cut taken back
  while (cuts.isNotEmpty && last - cuts.last < max(1, size / 4)) {
    cuts.removeLast();
  }
  final out = <(int, int)>[];
  var from = first;
  for (final c in cuts) {
    out.add((from, c));
    from = c + 1;
  }
  out.add((from, last));
  return out;
}

/// Where a part of a lesson ([words]) may end: each ayah's end and each pause sign in it (never its last word; a
/// surah's basmala goes with its first ayah).
List<int> cutPoints(QuranIndex index, (int, int) words) {
  final (first, last) = words;
  final q = index.q;
  return [
    for (var w = first; w < last; w++)
      if (q.ayah[w] != 0 && ((q.sura[w + 1] != q.sura[w] || q.ayah[w + 1] != q.ayah[w]) || _pause.hasMatch(q.text[w]))) w,
  ];
}

/// A lesson ([words]) cut after each of [cuts] (each a part's last word), when they are cut points in order; else null.
List<(int, int)>? partsAt(QuranIndex index, (int, int) words, List<int> cuts) {
  final points = cutPoints(index, words).toSet();
  for (var i = 0; i < cuts.length; i++) {
    if (!points.contains(cuts[i]) || (i > 0 && cuts[i] <= cuts[i - 1])) return null;
  }
  final out = <(int, int)>[];
  var from = words.$1;
  for (final c in cuts) {
    out.add((from, c));
    from = c + 1;
  }
  out.add((from, words.$2));
  return out;
}

/// The steps of a lesson ([words]) by [m], in order; reciting the whole lesson from memory always last.
List<LessonStep> stepsOf(Method m, QuranIndex index, (int, int) words) => stepsFor(m, cutLesson(index, words, m));

/// The steps by [m] of a lesson cut in [parts] (each its first and last word).
List<LessonStep> stepsFor(Method m, List<(int, int)> parts) {
  final n = parts.length;
  final out = <LessonStep>[];
  void add(StepKind kind, int a, int b, int times) {
    final fade = (kind == StepKind.repeat && m.fade) || (kind == StepKind.test && m.hints);
    if (times > 0) out.add(LessonStep(kind, parts[a - 1].$1, parts[b - 1].$2, a, b, n, times, fade: fade));
  }

  if (n > 1) add(StepKind.listen, 1, n, m.first);
  for (var i = 1; i <= n; i++) {
    add(StepKind.listen, i, i, m.listen);
    add(StepKind.repeat, i, i, m.repeat);
    add(StepKind.test, i, i, m.test);
    if (i > 1 && m.link != Link.none) {
      final a = m.link == Link.all ? 1 : i - 1;
      // the whole lesson so: not twice over, when it is repeated whole at the end
      if (!(a == 1 && i == n && m.whole > 0)) add(StepKind.repeat, a, i, m.linkRepeat);
    }
  }
  if (n > 1) add(StepKind.repeat, 1, n, m.whole);
  out.add(LessonStep(StepKind.recite, parts.first.$1, parts.last.$2, 1, n, n, 1));
  return out;
}

/// The words of step [s] hidden in its pass [pass] (0: the first), when it hides them pass by pass ([LessonStep.fade];
/// else none). Each ayah's words in the step on their own: repeating, the end of each hidden more and more (a
/// quarter, a half... as the passes go), its first word always shown; from memory, half of each shown as a hint, then
/// its first word, then none (once only: its first word).
Set<int> hiddenIn(QuranIndex index, LessonStep s, int pass) {
  if (!s.fade || (s.kind != StepKind.repeat && s.kind != StepKind.test)) return const {};
  final q = index.q, k = pass.clamp(0, max(0, s.times - 1));
  // how many of an ayah's [n] words stay shown
  int shown(int n) {
    if (s.kind == StepKind.repeat) return n - min(n - 1, (n * k / s.times).round());
    if (s.times == 1) return 1;
    return switch (k) { 0 => (n / 2).ceil(), 1 => 1, _ => 0 };
  }

  final out = <int>{};
  var from = s.first;
  for (var w = s.first; w <= s.last + 1; w++) {
    if (w <= s.last && q.sura[w] == q.sura[from] && q.ayah[w] == q.ayah[from]) continue;
    final n = w - from, keep = shown(n);
    for (var x = from + keep; x < w; x++) {
      out.add(x);
    }
    from = w;
  }
  return out;
}
