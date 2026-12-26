// The reader's memorization plans: which ayahs, in what order, how many a lesson (ayahs, or pages; or by which day),
// and each lesson's steps by its way of memorizing (methods.dart: the whole lesson, or in parts, linked): listen to a
// reciter, repeat with the text showing (the tracker counts each pass), then recite from memory with the text hidden
// (each word peeked at costs a star). The reader's own ways are kept with their plans. A lesson done comes back for
// review after 1, 3, 7, 14 and 30 days (the recent past), sooner when a review needed peeks, at most [reviewsADay] a
// day; then the distant past's round takes it (hifz.dart, with what the reader added as memorized: kept here too). Points (each step, each lesson and review, and each ayah recited whole), levels and badges come
// with them. A plan can be changed (edit): the lessons done stay as they were, the new pace counts from the next. Kept
// on the device: an account's in plans/<uid>.json, a guest's in plans/guest.json (joined to the account's when they
// sign in). A plan's ayahs are numbered as its Mushaf
// counts them ([Plans.countOf]: the Warsh 6236 one's own count is Kufan, the others the text's): its lessons are so many
// of that Mushaf's ayahs; another Mushaf chosen for it with another count, they are counted again ([recount]).
import 'dart:convert';
import 'dart:io' show Directory;
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../platform/store.dart';
import 'account.dart';
import 'hifz.dart';
import 'library.dart';
import 'methods.dart';
import 'stats.dart';

/// Ayahs [from]..[to] of [sura], memorized in this order.
class Part {
  final int sura, from, to;
  const Part(this.sura, this.from, this.to);

  int get ayahs => to - from + 1;
  List<int> toJson() => [sura, from, to];
  static Part fromJson(Object? j) => Part((j as List)[0] as int, j[1] as int, j[2] as int);
}

/// A lesson: ayahs [from]..[to] of [sura]; or (a plan by pages: short surahs on the same page) [joined], several
/// surahs' ayahs one after another in the Mushaf's order, [sura], [from] and [to] its first ones.
class Lesson {
  final int index, sura, from, to;
  final List<Part>? joined;
  const Lesson(this.index, this.sura, this.from, this.to, [this.joined]);

  /// Its ayahs, a part for each surah, in the Mushaf's order.
  List<Part> get pieces => joined ?? [Part(sura, from, to)];
  int get lastSura => pieces.last.sura;
  int get lastAyah => pieces.last.to;
  int get ayahs => pieces.fold(0, (n, p) => n + p.ayahs);

  /// The same ayahs as [o].
  bool sameAyahs(Lesson o) {
    final a = pieces, b = o.pieces;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if ((a[i].sura, a[i].from, a[i].to) != (b[i].sura, b[i].from, b[i].to)) return false;
    }
    return true;
  }
}

/// The lessons of [parts], [perDay] ayahs each: a surah's last few ayahs (under half a lesson) join the lesson before.
List<Lesson> lessonsOf(List<Part> parts, int perDay) {
  final out = <Lesson>[];
  for (final p in parts) {
    final start = out.length;
    for (var a = p.from; a <= p.to; a += perDay) {
      final to = min(a + perDay - 1, p.to);
      if (out.length > start && to - a + 1 < (perDay + 1) ~/ 2) {
        final last = out.removeLast();
        out.add(Lesson(last.index, last.sura, last.from, to));
      } else {
        out.add(Lesson(out.length, p.sura, a, to));
      }
    }
  }
  return out;
}

/// The ayahs of [parts] after their first [skip].
List<Part> after(List<Part> parts, int skip) {
  final out = <Part>[];
  for (final p in parts) {
    if (skip >= p.ayahs) {
      skip -= p.ayahs;
      continue;
    }
    out.add(Part(p.sura, p.from + skip, p.to));
    skip = 0;
  }
  return out;
}

/// What a plan of the reader's own learns: a surah's ayahs, a juz or a hizb, surahs, juzs or hizbs from one to another
/// (from a later one to an earlier: going back, the short surahs first, as Juz Amma is often learned), or pages from
/// one to another. Kept by name (new ones at the end).
enum Scope { surah, juz, surahs, juzs, pages, hizb, hizbs }

/// The page each ayah starts on, in the Mushaf whose pages [map] has (its first word's page).
int Function(int sura, int ayah) pagesOf(QuranIndex index, PageMap map) =>
    (sura, ayah) => map.wordPage[index.firstWord(sura, ayah) ?? 0];

/// The ayahs that start on pages [a] to [b] ([pageOf]), each surah's ayahs on them one part: back from [a] when it is
/// after [b] (each surah's ayahs still in order).
List<Part> pageParts(QuranIndex index, int Function(int sura, int ayah) pageOf, int a, int b) {
  final lo = min(a, b), hi = max(a, b);
  final out = <Part>[];
  for (var s = 1; s <= index.surahCount; s++) {
    final n = index.ayahCount(s);
    int? from;
    for (var ay = 1; ay <= n + 1; ay++) {
      final page = ay <= n ? pageOf(s, ay) : 0;
      final inside = page >= lo && page <= hi;
      if (inside && from == null) from = ay;
      if (!inside && from != null) {
        out.add(Part(s, from, ay - 1));
        from = null;
      }
    }
  }
  return a > b ? out.reversed.toList() : out;
}

/// The lessons of [parts], [pages] pages each ([pageOf]: the page an ayah starts on): a lesson's ayahs start on the
/// page of its first one or the [pages] - 1 after it, and never go past its surah (a lesson is one surah's ayahs: a
/// page with the end of one surah and the start of the next is two lessons).
List<Part> pageLessons(List<Part> parts, int pages, int Function(int sura, int ayah) pageOf) {
  final out = <Part>[];
  for (final p in parts) {
    var from = p.from;
    while (from <= p.to) {
      final last = pageOf(p.sura, from) + max(1, pages) - 1;
      var to = from;
      while (to < p.to && pageOf(p.sura, to + 1) <= last) {
        to++;
      }
      out.add(Part(p.sura, from, to));
      from = to + 1;
    }
  }
  return out;
}

/// [lessons] (a plan by pages: [pageLessons], each one surah's) joined where several surahs' ones are on the same
/// [pages] pages, one after another in the Mushaf (the short surahs on a page: one lesson, not one each): each join
/// (its first lesson's place, how many), as a plan keeps them. [index]: the surahs' ayahs, as the plan counts them.
List<(int, int)> pageJoins(List<Part> lessons, int pages, int Function(int sura, int ayah) pageOf, QuranIndex index) {
  final out = <(int, int)>[];
  bool whole(Part p, {bool start = false, bool end = false}) =>
      (!start || p.from == 1) && (!end || p.to == index.ayahCount(p.sura));
  var i = 0;
  while (i < lessons.length) {
    var lo = pageOf(lessons[i].sura, lessons[i].from), hi = pageOf(lessons[i].sura, lessons[i].to);
    var first = lessons[i], last = lessons[i]; // the group's first and last in the Mushaf
    var n = 1;
    while (i + n < lessons.length) {
      final next = lessons[i + n];
      // right after the group, or (going back, as Juz Amma) right before it, each whole where they meet
      final after = next.sura == last.sura + 1 && whole(last, end: true) && whole(next, start: true);
      final before = next.sura == first.sura - 1 && whole(next, end: true) && whole(first, start: true);
      if (!after && !before) break;
      final a = pageOf(next.sura, next.from), b = pageOf(next.sura, next.to);
      final lo2 = a < lo ? a : lo, hi2 = b > hi ? b : hi;
      if (hi2 - lo2 + 1 > pages) break; // on more pages than a lesson has
      (lo, hi) = (lo2, hi2);
      if (after) last = next;
      if (before) first = next;
      n++;
    }
    if (n > 1) out.add((i, n));
    i += n;
  }
  return out;
}

/// How many pages [parts] are on ([pageOf]: the page an ayah starts on).
int pageCountOf(List<Part> parts, int Function(int sura, int ayah) pageOf) =>
    {for (final p in parts) for (var a = p.from; a <= p.to; a++) pageOf(p.sura, a)}.length;

/// Whole surahs [a] to [b] (back from [a] when it is after [b]).
List<Part> surahParts(QuranIndex index, int a, int b) => [
      for (var s = a; a <= b ? s <= b : s >= b; s += a <= b ? 1 : -1) Part(s, 1, index.ayahCount(s)),
    ];

/// Juzs [a] to [b] as the riwayah's text divides them, each surah's ayahs in them one part: back from [a] when it is
/// after [b], or with [back] (a juz from its last surah; each surah's ayahs still in order).
List<Part> juzParts(QuranIndex index, int a, int b, {bool back = false}) =>
    _partsIn(index, (s, ay) => index.pageJuz(s, ay).$2, a, b, back);

/// Hizbs [a] to [b] (hizbs.dart), as [juzParts] takes juzs.
List<Part> hizbParts(QuranIndex index, int a, int b, {bool back = false}) =>
    _partsIn(index, (s, ay) => index.hizbOf(index.firstWord(s, ay) ?? 0), a, b, back);

/// The ayahs whose division ([of]: a juz or a hizb) is [a] to [b], each surah's ones a part.
List<Part> _partsIn(QuranIndex index, int Function(int sura, int ayah) of, int a, int b, bool back) {
  final lo = min(a, b), hi = max(a, b);
  final out = <Part>[];
  for (var s = 1; s <= index.surahCount; s++) {
    final n = index.ayahCount(s);
    int? from;
    for (var ay = 1; ay <= n + 1; ay++) {
      final j = ay <= n ? of(s, ay) : 0;
      final inside = j >= lo && j <= hi;
      if (inside && from == null) from = ay;
      if (!inside && from != null) {
        out.add(Part(s, from, ay - 1));
        from = null;
      }
    }
  }
  return a > b || back ? out.reversed.toList() : out;
}

/// The juzs of the riwayah's text: each one's first surah.
List<int> juzFirstSurahs(QuranIndex index) {
  final out = <int>[];
  for (var s = 1; s <= index.surahCount; s++) {
    for (var ay = 1; ay <= index.ayahCount(s); ay++) {
      if (index.pageJuz(s, ay).$2 > out.length) out.add(s);
    }
  }
  return out;
}

/// [scope] from [a] to [b] (a juz or hizb [back] from its last surah) as a plan keeps it: 'juz:30:30:back'.
String scopeText(Scope scope, int a, int b, {bool back = false}) => '${scope.name}:$a:$b${back ? ':back' : ''}';

/// What [parts] were chosen as (to show them, and change them as chosen): its scope, its first and last surah, juz,
/// hizb or page, and whether a juz or hizb goes back from its last surah; null: none of these. As [chosen] says
/// (scopeText) when it gives these parts (pages: of [pages], the plan's Mushaf's, or the text's own); else found from
/// them (a plan made before it was kept: "Al-Mulk to An-Nas" reads as juzs 29 to 30).
({Scope scope, int a, int b, bool back})? scopeOf(QuranIndex index, List<Part> parts, {String? chosen, PageMap? pages}) {
  if (parts.isEmpty) return null;
  bool same(List<Part> x) {
    if (x.length != parts.length) return false;
    for (var i = 0; i < x.length; i++) {
      if (x[i].sura != parts[i].sura || x[i].from != parts[i].from || x[i].to != parts[i].to) return false;
    }
    return true;
  }

  final c = chosen?.split(':') ?? const <String>[];
  final kept = c.length >= 3 ? Scope.values.asNameMap()[c[0]] : null;
  final ka = c.length >= 3 ? int.tryParse(c[1]) : null, kb = c.length >= 3 ? int.tryParse(c[2]) : null;
  if (kept != null && ka != null && kb != null && ka >= 1 && kb >= 1) {
    final back = c.length > 3 && c[3] == 'back';
    final fits = switch (kept) {
      Scope.surah => parts.length == 1 && parts.first.sura == ka,
      Scope.juz => same(juzParts(index, ka, ka, back: back)),
      Scope.surahs => kb <= index.surahCount && same(surahParts(index, ka, kb)),
      Scope.juzs => same(juzParts(index, ka, kb)),
      Scope.hizb => same(hizbParts(index, ka, ka, back: back)),
      Scope.hizbs => same(hizbParts(index, ka, kb)),
      Scope.pages => {pages, index.fontPages, index.pages}
          .any((map) => map != null && same(pageParts(index, pagesOf(index, map), ka, kb))),
    };
    if (fits) return (scope: kept, a: ka, b: kb, back: back);
  }

  final ja = index.pageJuz(parts.first.sura, parts.first.from).$2;
  final jb = index.pageJuz(parts.last.sura, parts.last.to).$2;
  for (final back in [false, if (ja == jb) true]) {
    if (same(juzParts(index, ja, jb, back: back))) {
      return (scope: ja == jb ? Scope.juz : Scope.juzs, a: ja, b: jb, back: back);
    }
  }
  final sa = parts.first.sura, sb = parts.last.sura;
  if (parts.length > 1 && same(surahParts(index, sa, sb))) return (scope: Scope.surahs, a: sa, b: sb, back: false);
  if (parts.length == 1) return (scope: Scope.surah, a: sa, b: sa, back: false);
  return null;
}

/// After a lesson, its reviews: so many days after the lesson, then after each review; past the last, every
/// [reviewDays.last] days for good (the Quran is reviewed for life).
const reviewDays = [1, 3, 7, 14, 30, 60, 90];

/// A lesson recited with no word peeked at (each one peeked at costs a star).
const fullStars = 3;

/// Reviews asked for in a day, at most, in a plan: the weakest first (fewest stars), then the most overdue; the rest
/// the next days (missed days do not all fall on one).
const reviewsADay = 10;

/// How much at most to review on a review day: so many pages, hizbs or juzs (a hizb ten pages, a juz twenty).
class ReviewCap {
  final int count;
  final String unit; // page, hizb, juz
  const ReviewCap([this.count = 1, this.unit = 'hizb']);

  static const units = {'page': 1, 'hizb': 10, 'juz': 20};
  int get pages => count * (units[unit] ?? 10);

  List<Object> toJson() => [count, unit];
  static ReviewCap fromJson(Object? j) => j is List && j.length == 2 && j[0] is int && units.containsKey(j[1])
      ? ReviewCap((j[0] as int).clamp(1, 60), j[1] as String)
      : const ReviewCap();

  @override
  bool operator ==(Object other) => other is ReviewCap && other.count == count && other.unit == unit;
  @override
  int get hashCode => Object.hash(count, unit);
}

class Plan {
  final String id;
  final String preset; // the ready plan it came from ('juz_amma', ...) or 'own'
  final List<Part> parts;
  final int perDay; // ayahs a lesson
  final String reciter;
  final Method method; // its way of memorizing (a copy of the one chosen): its lessons' steps
  final String started; // the day it began
  final int? days; // a challenge: the days to finish it in, counted from its first lesson begun (null: none)
  String? deadline; // a challenge begun: the day it must be done by (null: not a challenge, or not begun yet)
  final Map<int, (String, int)> done; // lesson -> (the day it was done, its stars)
  final Map<int, (int, String, int)> reviews; // lesson -> (the next review's stage in reviewDays, its day, the
  // stars of the last time it was recited)
  String? reviewDay; // the day reviews were last done in this plan, and how many that day ([reviewsADay])
  final Set<int> reviewWeekdays; // the days of the week for reviewing only (DateTime.weekday): no new lesson then
  final ReviewCap reviewCap; // ...and how much at most on such a day
  final Map<int, String> reviewedOn; // lesson -> the day it was last reviewed
  // lessons cut in parts by the reader (its way cuts them): the lesson's first word -> each part's last word but the
  // last part's (any not cut so, as the way cuts it)
  final Map<int, List<int>> cuts;
  int reviewedThatDay = 0;
  final List<Part> kept; // the plan changed: its first lessons as they were (each a part), the rest [perDay] each;
  // a plan by pages: all its lessons, as the pages fell when it was made or changed (an older app shows the same ones)
  final List<(int, int)> joins; // ...lessons of [kept] that are one (place, how many): short surahs on a page; an older
  // app shows them one by one
  final int pages; // pages a lesson (0: [perDay] ayahs)
  // the Mushaf its lessons are learned in: 'font' (the King Fahd text), 'maarifah', 'shathili' or 'warsh6236' (pages)
  String mushaf;
  final String? chosen; // the reader's own: what they chose (scopeText), else found from its parts (scopeOf)
  int stage = 0, count = 0; // the current lesson: its step (stepsOf), and the times it was done so far
  int updated = 0; // when it last changed (ms since 1970): of two phones' copies, the later one is kept
  late final List<Lesson> lessons = () {
    final out = <Lesson>[];
    final joined = {for (final (at, n) in joins) at: n};
    for (var i = 0; i < kept.length;) {
      final n = (joined[i] ?? 1).clamp(1, kept.length - i);
      if (n == 1) {
        out.add(Lesson(out.length, kept[i].sura, kept[i].from, kept[i].to));
      } else {
        final ps = kept.sublist(i, i + n)..sort((a, b) => a.sura.compareTo(b.sura)); // in the Mushaf's order
        out.add(Lesson(out.length, ps.first.sura, ps.first.from, ps.first.to, ps));
      }
      i += n;
    }
    for (final l in lessonsOf(after(parts, kept.fold(0, (n, k) => n + k.ayahs)), perDay)) {
      out.add(Lesson(out.length, l.sura, l.from, l.to));
    }
    return out;
  }();

  Plan({
    required this.id,
    required this.preset,
    required this.parts,
    required this.perDay,
    required this.reciter,
    Method? method,
    int listens = 3,
    int repeats = 10,
    int ayahRepeats = 1,
    required this.started,
    this.days,
    this.deadline,
    Map<int, (String, int)>? done,
    Map<int, (int, String, int)>? reviews,
    this.kept = const [],
    this.joins = const [],
    this.pages = 0,
    this.mushaf = 'font',
    this.chosen,
    Set<int>? reviewWeekdays,
    this.reviewCap = const ReviewCap(),
    Map<int, String>? reviewedOn,
    Map<int, List<int>>? cuts,
  })  : method = method ?? Method.classic(listens, ayahRepeats, repeats),
        cuts = cuts ?? {},
        reviewWeekdays = reviewWeekdays ?? {},
        reviewedOn = reviewedOn ?? {},
        done = done ?? {},
        reviews = reviews ?? {};

  // as an older app keeps them: each lesson's times to listen, each ayah's repeats, times to repeat with the text
  int get listens => method.listen;
  int get repeats => method.repeat;
  int get ayahRepeats => method.ayahRepeats;

  /// The parts of a lesson ([words]): as the reader cut it, else as its way cuts it.
  List<(int, int)> partsOf(QuranIndex index, (int, int) words) {
    final own = method.cut ? cuts[words.$1] : null;
    return (own == null ? null : partsAt(index, words, own)) ?? cutLesson(index, words, method);
  }

  /// A lesson's steps ([words]), in its parts ([partsOf]).
  List<LessonStep> stepsIn(QuranIndex index, (int, int) words) => stepsFor(method, partsOf(index, words));

  /// A lesson's steps as far as its way alone says (a whole lesson's: listen, repeat, recite; cut in parts, the steps
  /// of one part): [stepsOf] with the lesson's words says them all.
  List<LessonStep> get shape => stepsFor(method, const [(0, 0)]);

  /// The steps done so far as an older app counted them (the whole lesson: listened, then repeated); a lesson in parts,
  /// begun or not.
  int get listened {
    final st = shape, i = st.indexWhere((x) => x.kind == StepKind.listen);
    if (method.cut) return stage > 0 || count > 0 ? listens : 0;
    if (i < 0 || stage > i) return listens;
    return stage == i ? count : 0;
  }

  int get repeated {
    if (method.cut) return 0;
    final st = shape, i = st.indexWhere((x) => x.kind == StepKind.repeat);
    if (i < 0) return repeats;
    return stage > i ? repeats : (stage == i ? count : 0);
  }

  /// As an older app sets them (the whole lesson): listened so many times, repeated so many.
  set listened(int v) {
    final i = shape.indexWhere((x) => x.kind == StepKind.listen);
    if (i < 0) return;
    stage = v < listens ? i : i + 1;
    count = v < listens ? max(0, v) : 0;
  }

  set repeated(int v) {
    final i = shape.indexWhere((x) => x.kind == StepKind.repeat);
    if (i < 0 || stage < i) return; // still listening: the passes counted from the repeating
    stage = v < repeats ? i : i + 1;
    count = v < repeats ? max(0, v) : 0;
  }

  /// The next lesson to learn (null: the plan is done).
  Lesson? get current {
    for (final l in lessons) {
      if (!done.containsKey(l.index)) return l;
    }
    return null;
  }

  bool get finished => current == null;

  /// A lesson begun or done: a challenge's days count from then.
  bool get begun => done.isNotEmpty || stage > 0 || count > 0;

  /// The current lesson begun (a step done, or more than once).
  bool get inProgress => stage > 0 || count > 0;

  /// The reader began on [today]: a challenge not begun yet gets its last day.
  void begin(String today) {
    if (days != null && deadline == null) deadline = addDays(today, days! - 1);
  }

  /// The lessons up to the last one done: they stay as they are when the plan changes (Plans.edit).
  int get through => done.keys.fold(-1, (a, b) => a > b ? a : b) + 1;
  int get ayahs => parts.fold(0, (n, p) => n + p.ayahs);
  int get learnedAyahs => [for (final l in lessons) if (done.containsKey(l.index)) l.ayahs].fold(0, (a, b) => a + b);

  /// A lesson was done on [day] already (the day's lesson).
  bool learnedOn(String day) => done.values.any((d) => d.$1 == day);

  /// [day] is one of its review days, with something learned to review: no new lesson then.
  bool reviewsOn(String day) => reviewWeekdays.contains(dateOf(day).weekday) && done.isNotEmpty;

  /// [day] is not a day for memorizing (the reader's memorizing days): no new lesson.
  bool restsOn(String day) => reviewWeekdays.contains(dateOf(day).weekday);

  /// On a review day ([day]), the lessons to review: the lessons learned, in order, taken in shares of at most
  /// [reviewCap] pages ([pageOf]), each review day the share after the last one (after the last share, the first
  /// again): all of them reviewed in turn, however much is learned. The same on every device (counted from the day).
  List<Lesson> reviewShare(String day, int Function(int sura, int ayah) pageOf) {
    if (!reviewsOn(day)) return const [];
    final learned = [for (final l in lessons) if (done.containsKey(l.index)) l];
    final most = reviewCap.pages;
    final shares = <List<Lesson>>[];
    var pages = 0;
    for (final l in learned) {
      final n = pageCountOf(l.pieces, pageOf);
      if (shares.isEmpty || pages + n > most) {
        shares.add([l]);
        pages = n;
      } else {
        shares.last.add(l);
        pages += n;
      }
    }
    // the review days so far: from when it began (its first one 0)
    var turn = -1;
    for (var d = dateOf(started); !d.isAfter(dateOf(day)); d = d.add(const Duration(days: 1))) {
      if (reviewWeekdays.contains(d.weekday)) turn++;
    }
    return shares[max(0, turn) % shares.length];
  }

  /// The lessons to review on [day] (due then or before), in the recent past ([nearStages]: after them, the distant
  /// past's round reviews them): the weakest first (fewest stars), then the most overdue; no more than [reviewsADay] in
  /// the day (those reviewed already that day counted), the rest the next days.
  List<Lesson> due(String day) {
    final all = [
      for (final e in reviews.entries)
        if (e.value.$2.compareTo(day) <= 0 && e.key < lessons.length && e.value.$1 < nearStages) e
    ]
      ..sort((a, b) {
        final stars = a.value.$3.compareTo(b.value.$3);
        return stars != 0 ? stars : a.value.$2.compareTo(b.value.$2);
      });
    final left = max(0, reviewsADay - (reviewDay == day ? reviewedThatDay : 0));
    return [for (final e in all.take(left)) lessons[e.key]];
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'preset': preset,
        'parts': [for (final p in parts) p.toJson()],
        'perDay': perDay,
        'reciter': reciter,
        'listens': listens,
        'repeats': repeats,
        'started': started,
        if (days != null) 'days': days,
        'deadline': deadline,
        'done': {for (final e in done.entries) '${e.key}': [e.value.$1, e.value.$2]},
        'reviews': {for (final e in reviews.entries) '${e.key}': [e.value.$1, e.value.$2, e.value.$3]},
        if (reviewDay != null) 'reviewDay': reviewDay,
        if (reviewDay != null) 'reviewedThatDay': reviewedThatDay,
        if (reviewWeekdays.isNotEmpty) 'reviewWeekdays': [...reviewWeekdays]..sort(),
        if (reviewWeekdays.isNotEmpty) 'reviewCap': reviewCap.toJson(),
        if (reviewedOn.isNotEmpty) 'reviewedOn': {for (final e in reviewedOn.entries) '${e.key}': e.value},
        if (cuts.isNotEmpty) 'cuts': {for (final e in cuts.entries) '${e.key}': e.value},
        if (kept.isNotEmpty) 'kept': [for (final k in kept) k.toJson()],
        if (joins.isNotEmpty) 'joins': [for (final (at, n) in joins) [at, n]],
        if (pages > 0) 'pages': pages,
        'mushaf': mushaf,
        'ayahRepeats': ayahRepeats,
        if (chosen != null) 'chosen': chosen,
        'method': method.toJson(),
        'at': [stage, count],
        'listened': listened,
        'repeated': repeated,
        'updated': updated,
      };

  static Plan fromJson(Map<String, dynamic> j) {
    final plan = _fromJson(j);
    // a challenge made before its days counted from the first lesson: its days as it was made; not begun, it waits
    final d = plan.deadline;
    if (plan.days == null && d != null) {
      final days = dateOf(d).difference(dateOf(plan.started)).inDays + 1;
      return _fromJson({...j, 'days': max(1, days), if (!plan.begun) 'deadline': null});
    }
    return plan;
  }

  static Plan _fromJson(Map<String, dynamic> j) => Plan(
        id: j['id'] as String,
        preset: j['preset'] as String,
        parts: [for (final p in j['parts'] as List) Part.fromJson(p)],
        perDay: j['perDay'] as int,
        reciter: j['reciter'] as String,
        // its way; a plan of before there were ways (or kept by an older app): the whole lesson, its numbers
        method: Method.fromJson(j['method']) ??
            Method.classic(j['listens'] as int? ?? 3, j['ayahRepeats'] as int? ?? 1, j['repeats'] as int? ?? 10),
        started: j['started'] as String,
        days: j['days'] as int?,
        deadline: j['deadline'] as String?,
        done: {
          for (final e in (j['done'] as Map).entries) int.parse(e.key as String): ((e.value as List)[0] as String, e.value[1] as int)
        },
        reviews: {
          for (final e in (j['reviews'] as Map).entries)
            int.parse(e.key as String): (
              (e.value as List)[0] as int,
              e.value[1] as String,
              e.value.length > 2 ? e.value[2] as int : fullStars, // kept before the stars were: as recited well
            )
        },
        kept: [for (final k in j['kept'] as List? ?? const []) Part.fromJson(k)],
        joins: [
          for (final x in j['joins'] as List? ?? const [])
            if (x is List && x.length == 2 && x[0] is int && x[1] is int && (x[1] as int) > 1) (x[0] as int, x[1] as int),
        ],
        pages: j['pages'] as int? ?? 0,
        mushaf: j['mushaf'] as String? ?? 'font',
        chosen: j['chosen'] as String?,
        reviewWeekdays: {
          for (final d in j['reviewWeekdays'] as List? ?? const [])
            if (d is int && d >= 1 && d <= 7) d,
        },
        reviewCap: ReviewCap.fromJson(j['reviewCap']),
        reviewedOn: {
          for (final e in (j['reviewedOn'] as Map? ?? const {}).entries)
            if (int.tryParse('${e.key}') != null && e.value is String) int.parse('${e.key}'): e.value as String,
        },
        cuts: {
          for (final e in (j['cuts'] as Map? ?? const {}).entries)
            if (int.tryParse('${e.key}') != null && e.value is List && (e.value as List).every((x) => x is int))
              int.parse('${e.key}'): [...(e.value as List).cast<int>()],
        },
      )
        ..reviewDay = j['reviewDay'] as String?
        ..reviewedThatDay = j['reviewedThatDay'] as int? ?? 0
        ..updated = j['updated'] as int? ?? 0
        .._at(j);

  /// Where the current lesson is: as kept, else (an older app's) from its counts.
  void _at(Map<String, dynamic> j) {
    final at = j['at'];
    if (at is List && at.length == 2 && at[0] is int && at[1] is int) {
      stage = max(0, at[0] as int);
      count = max(0, at[1] as int);
    } else {
      listened = j['listened'] as int? ?? 0;
      repeated = j['repeated'] as int? ?? 0;
    }
  }
}

/// [parts], ayahs as [from] counts them, as [to] counts them: each the ayahs of [to] that begin in its words (a surah's
/// first ayah from its basmala: the Fatiha's is its first ayah in the Kufan count), at least the one its first word is
/// in.
List<Part> recount(List<Part> parts, QuranIndex from, QuranIndex to) {
  final out = <Part>[];
  for (final p in parts) {
    final w0 = (p.from == 1 ? from.startWord(p.sura, 1) : null) ?? from.firstWord(p.sura, p.from);
    var w1 = from.firstWord(p.sura, p.to);
    if (w0 == null || w1 == null) continue;
    final q = from.q;
    while (w1! + 1 < from.length && q.sura[w1 + 1] == p.sura && q.ayah[w1 + 1] == p.to) {
      w1++;
    }
    int? a, b;
    for (var w = w0; w <= w1; w++) {
      final ay = to.q.ayah[w];
      if (ay != 0 && to.firstWord(p.sura, ay) == w) {
        a ??= ay;
        b = ay;
      }
    }
    if (a == null) {
      var w = w0;
      while (w < w1 && to.q.ayah[w] == 0) {
        w++;
      }
      a = b = to.q.ayah[w] == 0 ? 1 : to.q.ayah[w];
    }
    out.add(Part(p.sura, a, b!));
  }
  return out;
}

/// Plan [p] learned in [mushaf], whose count is [to] (its own: [from]): its ayahs and all its lessons counted again
/// ([recount]), each lesson the same words as near as the counts allow; kept as they fall (what is done and the
/// reviews are the lessons', by their place in the plan).
Plan recountPlan(Plan p, String mushaf, QuranIndex from, QuranIndex to) {
  final (pieces, joins) = keptOf(p.lessons);
  final again = recount(pieces, from, to);
  final j = p.toJson()
    ..['parts'] = [for (final x in recount(p.parts, from, to)) x.toJson()]
    ..['kept'] = [for (final x in again) x.toJson()]
    ..['joins'] = again.length == pieces.length ? [for (final (at, n) in joins) [at, n]] : const []
    ..['mushaf'] = mushaf;
  return Plan.fromJson(jsonDecode(jsonEncode(j)) as Map<String, dynamic>);
}

/// [lessons] as a plan keeps them: each surah's part of each, one after another, and the lessons of several (their
/// first part's place, how many).
(List<Part>, List<(int, int)>) keptOf(Iterable<Lesson> lessons) {
  final pieces = <Part>[], joins = <(int, int)>[];
  for (final l in lessons) {
    if (l.pieces.length > 1) joins.add((pieces.length, l.pieces.length));
    pieces.addAll(l.pieces);
  }
  return (pieces, joins);
}

/// The ready plans (id, its parts): each a page a day (in its Mushaf's pages), its parts linked (the "linked" way).
/// Their ids are kept as they were when they had other paces (a plan keeps the id it was started from).
List<(String, List<Part>)> presets(QuranIndex index) {
  Part whole(int sura) => Part(sura, 1, index.ayahCount(sura));
  return [
    ('juz_amma', [for (var s = 114; s >= 78; s--) whole(s)]), // the short surahs first
    ('mulk_week', [whole(67)]),
    ('kahf_month', [whole(18)]),
    ('yasin_weeks', [whole(36)]),
    ('baqara', [whole(2)]),
  ];
}

/// Ayahs a lesson for [ayahs] in [days].
int perDayFor(int ayahs, int days) => max(1, (ayahs / max(1, days)).ceil());

/// Levels: level n needs 50 n (n - 1) points (0, 100, 300, 600, 1000, ...).
int levelOf(int points) {
  var n = 1;
  while (50 * (n + 1) * n <= points) {
    n++;
  }
  return n;
}

int pointsFor(int level) => 50 * level * (level - 1);

/// The badges, in the order shown.
const badgeIds = [
  'first_lesson', 'ten_lessons', 'first_surah', 'ayahs_100', 'reviewer', 'challenge', //
  'streak_7', 'streak_30', 'pages_100', 'khatma',
];

class Plans extends ChangeNotifier {
  final Account account;
  final Directory? dir; // the tests' folder (else the app's own)
  late final Store _store = dir != null ? Store.at(dir!) : Store.app('plans');
  String? _uid; // whose plans are loaded: an account's uid, or [guest]
  List<Plan> _plans = [];
  int _points = 0; // from steps, lessons and reviews (each ayah recited whole adds its point apart: stats)
  int _reviews = 0;
  Map<String, String> _badges = {}; // badge -> the day it was earned
  Map<String, int> _deleted = {}; // plans and ways deleted -> when (so another phone's copy is not brought back)
  Map<String, Method> _methods = {}; // the reader's own ways of memorizing, and the ready ones they changed, by id
  Hifz _hifz = Hifz(); // what they memorized and its review (hifz.dart)
  Future<void> _loading = Future.value();
  String? _loaded; // whose plans have been read (their badges and points are known)
  Future<void> _writing = Future.value(); // one write after another

  /// How the ayahs are counted in a Mushaf ('font', 'maarifah', 'shathili', 'warsh6236'): the text as that Mushaf counts
  /// it (the app's services set it; null, or none known: all count as the text does).
  QuranIndex? Function(String mushaf)? countOf;

  Plans(this.account, {this.dir}) {
    account.addListener(_follow);
    _follow();
  }

  /// Whose plans they are when not signed in.
  static const guest = 'guest';

  bool get on => _uid != null;
  Future<void> get ready => _loading;
  bool get loaded => _uid != null && _loaded == _uid;
  List<Plan> get plans => _plans;
  Map<String, String> get badges => _badges;

  /// The reader's own ways of memorizing, the last changed first.
  List<Method> get methods =>
      _methods.values.where((m) => !m.ready).toList()..sort((a, b) => b.updated.compareTo(a.updated));

  /// The ready ways, as the reader changed them (else as they come).
  List<Method> get readyWays => [for (final r in readyMethods) _methods[r.id] ?? r];

  /// All the points: the steps', lessons' and reviews', and one for each ayah recited whole ([stats]).
  int points(Stats? stats) => _points + (stats?.ayahs ?? 0);

  Plan? byId(String id) => _plans.where((p) => p.id == id).firstOrNull;

  void _follow() {
    final uid = account.uid ?? guest;
    if (uid == _uid) return;
    _uid = uid;
    _loaded = null;
    _plans = [];
    _points = _reviews = 0;
    _badges = {};
    _deleted = {};
    _methods = {};
    _hifz = Hifz();
    notifyListeners();
    _loading = _load(uid);
  }

  Future<Map<String, dynamic>?> _read(String uid) async {
    try {
      final text = await _store.read(_name(uid));
      return text == null ? null : jsonDecode(text) as Map<String, dynamic>;
    } on Object catch (e) {
      debugPrint('plans: could not read: $e');
      return null;
    }
  }

  Future<void> _load(String uid) async {
    var j = await _read(uid);
    if (_uid != uid) return; // signed out, or in as someone else, meanwhile
    final theirs = uid == guest ? null : await _read(guest);
    if (_uid != uid) return;
    if (theirs != null) {
      // signed in: the plans made as a guest join the account's (their points and reviews added), and the guest's go
      final mine = j ?? const <String, dynamic>{};
      j = mergePlanDocs(mine, theirs)
        ..['points'] = (mine['points'] as int? ?? 0) + (theirs['points'] as int? ?? 0)
        ..['reviews'] = (mine['reviews'] as int? ?? 0) + (theirs['reviews'] as int? ?? 0);
      try {
        await _store.write(_name(uid), jsonEncode(j));
        await _store.remove(_name(guest));
      } on Object catch (e) {
        debugPrint('plans: could not join the guest\'s: $e');
      }
      if (_uid != uid) return;
    }
    if (j != null) _take(j);
    _loaded = uid; // none kept yet counts too
    notifyListeners();
  }

  void _take(Map<String, dynamic> j) {
    _plans = [for (final p in j['plans'] as List? ?? const []) Plan.fromJson(p as Map<String, dynamic>)];
    // a lesson reviewed "for good" (as before, after its 30 days' review: 55 days after it was learned): reviewed
    // still, 60 days after that last review
    for (final p in _plans) {
      for (final e in p.done.entries) {
        if (!p.reviews.containsKey(e.key)) p.reviews[e.key] = (5, addDays(e.value.$1, 55 + 60), fullStars);
      }
    }
    _points = j['points'] as int? ?? 0;
    _reviews = j['reviews'] as int? ?? 0;
    _badges = (j['badges'] as Map? ?? {}).cast<String, String>();
    _deleted = (j['deleted'] as Map? ?? {}).cast<String, int>();
    // the reader's own, and the ready ones as they changed them (a ready one's id)
    _methods = {
      for (final x in [for (final m in j['methods'] as List? ?? const []) Method.fromJson(m)].nonNulls) x.id: x,
    };
    _hifz = Hifz.fromJson(j['hifz']);
    // the plans' days for reviewing only, from before they were one choice for all
    if (_hifz.updated == 0 && _hifz.weekdays.isEmpty) {
      _hifz.weekdays = {for (final p in _plans) ...p.reviewWeekdays};
    }
  }

  /// All of it, as kept on the phone and on the server (sync.dart).
  Map<String, dynamic> toDoc() => {
        'plans': [for (final p in _plans) p.toJson()],
        'points': _points,
        'reviews': _reviews,
        'badges': _badges,
        'deleted': _deleted,
        'methods': [for (final m in _methods.values) m.toJson()],
        'hifz': _hifz.toJson(),
      };

  /// What the server had, merged with this phone's (sync.dart): kept as this phone's.
  Future<void> applyDoc(Map<String, dynamic> doc) async {
    if (_uid == null) return;
    await _loading;
    _take(doc);
    await _save();
  }

  /// Kept on the phone, after any write going on (each writes all there is then).
  Future<void> _save() {
    notifyListeners();
    return _writing = _writing.then((_) => _write());
  }

  Future<void> _write() async {
    await _loading; // never over plans not read yet
    final uid = _uid;
    if (uid == null) return;
    try {
      await _store.write(_name(uid), jsonEncode(toDoc())); // whole or not at all
    } on Object catch (e) {
      debugPrint('plans: could not keep: $e');
    }
  }

  String _name(String uid) => '${safeName(uid)}.json';

  /// A new plan: [perDay] ayahs a lesson, or [pages] pages ([pageOf]: the page an ayah starts on, in
  /// the plan's Mushaf), or all its ayahs in [days].
  Future<Plan?> add({
    required String preset,
    required List<Part> parts,
    required int perDay,
    int pages = 0,
    int Function(int sura, int ayah)? pageOf,
    required String reciter,
    Method? method,
    int listens = 3,
    int repeats = 10,
    int? days,
    String mushaf = 'font',
    int ayahRepeats = 1,
    String? chosen,
    Set<int>? reviewWeekdays,
    ReviewCap reviewCap = const ReviewCap(),
    DateTime? now,
  }) async {
    if (_uid == null || parts.isEmpty) return null;
    await _loading;
    final today = dayOf(now ?? DateTime.now());
    final ayahs = parts.fold(0, (n, p) => n + p.ayahs);
    final byPages = days == null && pages > 0 && pageOf != null;
    // by pages: the short surahs on a page one lesson (as its Mushaf counts the ayahs)
    final kept = byPages ? pageLessons(parts, pages, pageOf) : const <Part>[];
    final count = countOf?.call(mushaf);
    final joins = byPages && count != null ? pageJoins(kept, pages, pageOf, count) : const <(int, int)>[];
    final r = Random.secure();
    final p = Plan(
      id: [for (var i = 0; i < 8; i++) r.nextInt(256).toRadixString(16).padLeft(2, '0')].join(),
      preset: preset,
      parts: parts,
      perDay: days != null ? perDayFor(ayahs, days) : max(1, perDay),
      reciter: reciter,
      method: (method ?? Method.classic(listens, ayahRepeats, repeats)).fixed(),
      started: today,
      days: days, // its days count from its first lesson begun (begin)
      kept: kept,
      joins: joins,
      pages: byPages ? pages : 0,
      mushaf: mushaf,
      chosen: chosen,
      reviewWeekdays: reviewWeekdays ?? {..._hifz.weekdays}, // the review page's days with no new lesson
      reviewCap: reviewCap,
    )..updated = _now();
    _plans = [..._plans, p];
    await _save();
    return p;
  }

  static int _now() => DateTime.now().millisecondsSinceEpoch;

  /// Plan [p] changed: its way of memorizing ([method]; else how many times to listen and repeat), its pace ([perDay]
  /// ayahs a lesson, [pages] pages a lesson ([pageOf]: the page an ayah starts on, in its Mushaf), or the ayahs left in
  /// [days] from today), its ayahs ([parts]) while no lesson is done, and its Mushaf. The lessons done (up to the last)
  /// stay as they were, with their reviews; the new pace counts from the next lesson.
  Future<Plan?> edit(
    Plan p, {
    List<Part>? parts,
    required int perDay,
    int pages = 0,
    int Function(int sura, int ayah)? pageOf,
    int? days,
    Method? method,
    int? listens,
    int? repeats,
    String? mushaf,
    int? ayahRepeats,
    String? chosen, // with [parts]: what they were chosen as
    Set<int>? reviewWeekdays,
    ReviewCap? reviewCap,
    DateTime? now,
  }) async {
    final i = _plans.indexWhere((x) => x.id == p.id);
    if (i < 0) return null;
    // another Mushaf counting its ayahs otherwise, its ayahs not chosen again: the plan as it would count them there
    final from = countOf?.call(p.mushaf), to = mushaf == null ? null : countOf?.call(mushaf);
    if (from != null && to != null && from != to && (p.through > 0 || parts == null || parts.isEmpty)) {
      p = recountPlan(p, mushaf!, from, to);
    }
    final today = dayOf(now ?? DateTime.now());
    final learned = p.through;
    final (kept, joins) = keptOf(p.lessons.take(learned));
    final changed = learned == 0 && parts != null && parts.isNotEmpty;
    final all = changed ? parts : p.parts;
    final keptAyahs = kept.fold<int>(0, (n, k) => n + k.ayahs);
    final left = all.fold<int>(0, (n, x) => n + x.ayahs) - keptAyahs;
    // by pages: the lessons left as the pages fall, kept with the ones done
    final byPages = days == null && pages > 0 && pageOf != null;
    if (byPages) {
      final more = pageLessons(after(all, keptAyahs), pages, pageOf), count = countOf?.call(mushaf ?? p.mushaf);
      if (count != null) joins.addAll([for (final (at, n) in pageJoins(more, pages, pageOf, count)) (kept.length + at, n)]);
      kept.addAll(more);
    }
    final q = Plan(
      id: p.id,
      preset: p.preset,
      parts: all,
      perDay: days != null ? perDayFor(left, days) : max(1, perDay),
      reciter: p.reciter,
      method: (method ??
              p.method.copyWith(listen: listens, repeat: repeats, ayahRepeats: ayahRepeats))
          .fixed(),
      started: p.started,
      days: days,
      // a challenge begun: its days left from today; not begun yet, they count from its first lesson
      deadline: days != null && p.begun ? addDays(today, days - 1) : null,
      done: p.done,
      reviews: p.reviews,
      kept: kept,
      joins: joins,
      pages: byPages ? pages : 0,
      mushaf: mushaf ?? p.mushaf,
      chosen: changed ? chosen : p.chosen,
      reviewWeekdays: reviewWeekdays ?? p.reviewWeekdays,
      reviewCap: reviewCap ?? p.reviewCap,
      reviewedOn: p.reviewedOn,
      // the reader's own parts, while the way cuts as it did
      cuts: (method ?? p.method).split == p.method.split && (method ?? p.method).size == p.method.size ? p.cuts : null,
    );
    // the lesson being learned is another now, or its steps are others: its steps start again
    final (was, will) = (p.current, q.current);
    final same = was != null && will != null && was.sameAyahs(will) && q.method.sameSteps(p.method);
    q
      ..stage = same ? p.stage : 0
      ..count = same ? p.count : 0
      ..updated = _now();
    _plans = [for (final x in _plans) x.id == p.id ? q : x];
    await _save();
    return q;
  }

  Future<void> remove(String id) async {
    _plans = [for (final p in _plans) if (p.id != id) p];
    _deleted = {..._deleted, id: _now()};
    await _save();
  }

  /// The Mushaf its lessons are learned in, changed from a lesson: its ayahs counted again if it counts them otherwise
  /// ([recountPlan]); the plan as it is now comes back.
  Future<Plan> setMushaf(Plan p, String mushaf) async {
    if (p.mushaf == mushaf) return p;
    final from = countOf?.call(p.mushaf), to = countOf?.call(mushaf);
    if (from != null && to != null && from != to) {
      final q = recountPlan(p, mushaf, from, to)..updated = _now();
      _plans = [for (final x in _plans) x.id == p.id ? q : x];
      await _save();
      return q;
    }
    p.mushaf = mushaf;
    p.updated = _now();
    await _save();
    return p;
  }

  /// Lesson [l] of [p] ([words]) cut by the reader after each of [cuts] (null: as its way cuts it). Its parts others:
  /// the lesson being learned starts its steps again.
  Future<void> setCuts(Plan p, Lesson l, QuranIndex index, (int, int) words, List<int>? cuts) async {
    final before = p.partsOf(index, words);
    if (cuts == null) {
      p.cuts.remove(words.$1);
    } else {
      p.cuts[words.$1] = [...cuts];
    }
    if (p.current?.index == l.index && !listEquals(before, p.partsOf(index, words))) {
      p.stage = 0;
      p.count = 0;
    }
    p.updated = _now();
    await _save();
  }

  /// Step [stage] of the current lesson ([steps]: stepsOf) done once more (a round listened to, a pass repeated or
  /// recited from memory): on to the next step once done its times. Not the step the lesson is at now (gone on or back
  /// meanwhile): nothing.
  Future<void> stepDone(Plan p, List<LessonStep> steps, int stage) async {
    if (stage != p.stage || stage >= steps.length - 1) return; // reciting it all: done by [learned]
    p.begin(dayOf(DateTime.now()));
    p.count++;
    if (p.count >= steps[stage].times) {
      p.stage = stage + 1;
      p.count = 0;
    }
    p.updated = _now();
    _points += steps[stage].kind == StepKind.listen ? 1 : 2;
    await _save();
  }

  /// To step [stage] of the current lesson ([steps]), from its start: on (the reader knows it already) or back (to do
  /// one again).
  Future<void> goStep(Plan p, List<LessonStep> steps, int stage) async {
    final to = stage.clamp(0, steps.length - 1);
    if (to == p.stage && p.count == 0) return;
    if (to > p.stage) p.begin(dayOf(DateTime.now()));
    p.stage = to;
    p.count = 0;
    p.updated = _now();
    await _save();
  }

  // The same, the steps as the plan's way alone says them (a whole lesson's: listen, repeat, recite).

  /// The current lesson was listened to once more (while listening).
  Future<void> listened(Plan p) async {
    if (p.stage < p.shape.length && p.shape[p.stage].kind == StepKind.listen) await stepDone(p, p.shape, p.stage);
  }

  /// The current lesson was repeated once more, with the text (while repeating).
  Future<void> repeated(Plan p) async {
    if (p.stage < p.shape.length && p.shape[p.stage].kind == StepKind.repeat) await stepDone(p, p.shape, p.stage);
  }

  /// The lesson's next step at once (the reader knows the ayahs already).
  Future<void> nextStep(Plan p, [List<LessonStep>? steps]) => goStep(p, steps ?? p.shape, p.stage + 1);

  /// Back to the lesson's step before, to do it again (the first: from its start).
  Future<void> previousStep(Plan p, [List<LessonStep>? steps]) => goStep(p, steps ?? p.shape, max(0, p.stage - 1));

  /// The steps before reciting it all from memory are skipped (the reader knows the ayahs already).
  Future<void> skipSteps(Plan p, [List<LessonStep>? steps]) {
    final all = steps ?? p.shape;
    return goStep(p, all, all.length - 1);
  }

  /// A way of the reader's own kept ([m]; a ready one, or one with no id: kept as a new one of theirs), for their next
  /// plans; the way as kept comes back. [ready]: a ready way changed, kept as it (its name the app's); changed back to
  /// as it comes, kept no more.
  Future<Method> saveMethod(Method m, {bool ready = false}) async {
    await _loading;
    if (ready && m.ready) {
      final original = readyMethods.firstWhere((r) => r.id == m.id);
      if (original.sameWay(m)) {
        await removeMethod(m.id);
        return original;
      }
      final kept = m.copyWith(name: '', updated: _now()).fixed();
      _methods = {..._methods, m.id: kept};
      await _save();
      return kept;
    }
    final r = Random.secure();
    final id = m.ready || m.id.isEmpty
        ? [for (var i = 0; i < 8; i++) r.nextInt(256).toRadixString(16).padLeft(2, '0')].join()
        : m.id;
    final kept = m.copyWith(id: id, name: m.name.trim(), updated: _now()).fixed();
    _methods = {..._methods, id: kept};
    await _save();
    return kept;
  }

  /// A way of the reader's own deleted, or a ready one changed back to as it comes (the plans made with it keep their
  /// copy).
  Future<void> removeMethod(String id) async {
    if (!_methods.containsKey(id)) return;
    _methods = {..._methods}..remove(id);
    _deleted = {..._deleted, id: _now()};
    await _save();
  }

  /// The lesson was recited from memory with [stars] (0 to 3): done, its first review tomorrow. The badges earned by
  /// it come back.
  Future<List<String>> learned(Plan p, Lesson l, int stars, {required QuranIndex index, Stats? stats, DateTime? now}) async {
    final today = dayOf(now ?? DateTime.now());
    p.begin(today);
    p.done[l.index] = (today, stars);
    p.reviews[l.index] = (0, addDays(today, reviewDays[0]), stars);
    p.stage = p.count = 0; // the next lesson from its first step
    p.updated = _now();
    _points += 20 + 5 * stars;
    final earned = _award(index, stats, today);
    await _save();
    return earned;
  }

  /// A review of lesson [l] with [stars], the next one as it went: recited with no peek, after a longer while (past the
  /// last, every [reviewDays.last] days for good); a peek or two, after the same while again; forgotten (no star left),
  /// tomorrow, the reviews begun again.
  Future<List<String>> reviewed(Plan p, Lesson l, int stars,
      {required QuranIndex index, Stats? stats, DateTime? now, bool manual = false}) async {
    final today = dayOf(now ?? DateTime.now());
    final was = p.reviews[l.index]?.$1 ?? 0;
    final stage = stars >= fullStars ? min(was + 1, reviewDays.length - 1) : (stars > 0 ? was : 0);
    p.reviews[l.index] = (stage, addDays(today, reviewDays[stage]), stars);
    p.reviewedOn[l.index] = today;
    p.reviewedThatDay = p.reviewDay == today ? p.reviewedThatDay + 1 : 1;
    p.reviewDay = today;
    p.updated = _now();
    _reviews++;
    _points += manual ? 10 : 10 + 2 * stars; // reviewed by the reader alone (with a teacher, in prayer): no stars
    final earned = _award(index, stats, today);
    await _save();
    return earned;
  }

  /// What the reader memorized and its review (hifz.dart).
  Hifz get hifz => _hifz;

  /// The parts of lesson [l] of [p] as [text] counts them.
  List<Part> _inText(Plan p, Lesson l, QuranIndex text) {
    final own = countOf?.call(p.mushaf);
    return own == null || own == text ? l.pieces : recount(l.pieces, own, text);
  }

  /// All the reader memorized: the plans' lessons learned and what they added (sura -> its ayahs, as [text] counts).
  Map<int, Set<int>> memorized(QuranIndex text) {
    final out = learnedAyahs(text);
    for (final p in _hifz.portions) {
      addAyahs(out, p.parts);
    }
    return out;
  }

  /// What the reader memorized, by how firm it is (its map, hifz_map.dart): all of it; what was memorized lately (the
  /// recent past); what is to review (recited with peeks, or due on [day] and not reviewed yet); of it, what today's
  /// review has (a part recited with peeks comes back the next day). As [text] counts.
  ({Map<int, Set<int>> all, Map<int, Set<int>> fresh, Map<int, Set<int>> weak, Map<int, Set<int>> today}) firmness(
      QuranIndex text, String day) {
    final d = reviewDay(text, day);
    final weak = <int, Set<int>>{};
    final today = <int, Set<int>>{};
    for (final w in _hifz.weak) {
      addAyahs(weak, w.parts);
    }
    for (final i in d.near) {
      if (i.done) continue;
      final parts = i.plan != null && i.lesson != null ? _inText(i.plan!, i.lesson!, text) : i.parts;
      addAyahs(weak, parts);
      addAyahs(today, parts);
    }
    return (all: d.memorized, fresh: withoutAyahs(d.memorized, d.farAyahs), weak: weak, today: today);
  }

  /// Today's review ([day]): the recent past (the plans' lessons and the parts added as memorized lately, as they come
  /// due; the parts to make firm) and the distant past's share.
  ReviewDay reviewDay(QuranIndex text, String day) {
    final all = memorized(text);
    final near = <int, Set<int>>{};
    final items = <ReviewItem>[];
    for (final p in _plans) {
      for (final l in p.lessons) {
        final r = p.reviews[l.index];
        if (p.done.containsKey(l.index) && r != null && r.$1 < nearStages) addAyahs(near, _inText(p, l, text));
      }
      for (final l in p.due(day)) {
        items.add(ReviewItem('lesson', '${p.id}/${l.index}', l.pieces, due: p.reviews[l.index]?.$2, plan: p, lesson: l));
      }
    }
    // parts added as memorized lately: no more than [reviewsADay] a day, the most overdue first
    final dueParts = <Portion>[];
    for (final x in _hifz.portions) {
      if (!x.near) continue;
      addAyahs(near, x.parts);
      if ((x.review?.$2 ?? day).compareTo(day) <= 0) dueParts.add(x);
    }
    dueParts.sort((a, b) => (a.review?.$2 ?? day).compareTo(b.review?.$2 ?? day));
    for (final x in dueParts.take(reviewsADay)) {
      items.add(ReviewItem('portion', x.id, x.parts, due: x.review?.$2 ?? day));
    }
    for (final w in _hifz.weak) {
      if (w.day.compareTo(day) <= 0) items.add(ReviewItem('weak', w.key, w.parts, due: w.day, weak: true));
    }
    final far = withoutAyahs(all, near);
    // not a day for reviewing: nothing due (the recent past's wait, the round stays where it is)
    if (!reviewsToday(day)) {
      return ReviewDay(
          memorized: all, farAyahs: far, near: const [], far: const [], farDone: false, rest: true,
          roundDays: _roundDays(text, far), farWords: wordsOf(text, far));
    }
    final done = _hifz.farDay == day;
    final share = farItems(text, far);
    // more today, if they wish: the next share, without what today's had (little memorized: the round comes back to it)
    final had = {for (final r in done ? _hifz.farLast : const <List<Part>>[]) partsKey(r)};
    return ReviewDay(
      memorized: all,
      farAyahs: far,
      near: items,
      far: done
          ? [for (final r in _hifz.farLast) ReviewItem('far', partsKey(r), r, done: true)]
          : [for (final r in share) ReviewItem('far', partsKey(r), r, done: _hifz.marks.contains(partsKey(r)))],
      more: done
          ? [
              for (final r in share)
                if (!had.contains(partsKey(r))) ReviewItem('far', partsKey(r), r, done: _hifz.marks.contains(partsKey(r))),
            ]
          : const [],
      farDone: done,
      roundDays: _roundDays(text, far),
      farWords: wordsOf(text, far),
    );
  }

  /// [day] is one of the reader's days for reviewing.
  bool reviewsToday(String day) => _hifz.reviewOn.contains(dateOf(day).weekday);

  /// About how many days the distant past's round takes (in days of the week, the reviewing ones counted).
  int _roundDays(QuranIndex text, Map<int, Set<int>> far) {
    final n = roundDays(text, far, _hifz.amount), a = _hifz.reviewOn.length;
    return a == 0 || a == 7 ? n : (n * 7 / a).ceil();
  }

  /// The distant past's share from where the round is: each part at most a hizb (a recitation each).
  List<List<Part>> farItems(QuranIndex text, Map<int, Set<int>> far) =>
      [for (final run in shareOf(text, far, _hifz.at, _hifz.amount)) ...byHizb(run)];

  /// The ayahs of a part to review (as [text] counts them): a portion's, or those its name says.
  List<Part>? reviewParts(String kind, String key) {
    if (kind == 'portion') return _hifz.portions.where((p) => p.id == key).firstOrNull?.parts;
    final out = <Part>[];
    for (final x in key.split(',')) {
      final m = RegExp(r'^(\d+):(\d+)-(\d+)$').firstMatch(x);
      if (m == null) return null;
      out.add(Part(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!)));
    }
    return out.isEmpty ? null : out;
  }

  /// A plan's lesson ([key]: the plan's id and the lesson's), recited for review in another Mushaf than its plan's.
  (Plan, Lesson)? planLesson(String key) {
    final i = key.lastIndexOf('/');
    final p = i < 0 ? null : byId(key.substring(0, i));
    final n = int.tryParse(key.substring(i + 1));
    if (p == null || n == null || n < 0 || n >= p.lessons.length) return null;
    return (p, p.lessons[n]);
  }

  /// A part to review as a plan of one lesson, for the lesson page (not kept): its ayahs as [mushaf] counts them.
  Plan? reviewPlan(String kind, String key, {required QuranIndex text, required String mushaf, required String reciter}) {
    final lesson = kind == 'lesson' ? planLesson(key) : null;
    final parts = lesson != null ? _inText(lesson.$1, lesson.$2, text) : reviewParts(kind, key);
    if (parts == null) return null;
    final own = countOf?.call(mushaf);
    final pieces = own == null || own == text ? parts : recount(parts, text, own);
    if (pieces.isEmpty) return null;
    return Plan(
      id: 'review',
      preset: 'review',
      parts: pieces,
      perDay: 1 << 30,
      reciter: reciter,
      started: dayOf(DateTime.now()),
      kept: pieces,
      joins: pieces.length > 1 ? [(0, pieces.length)] : const [],
      mushaf: mushaf,
    );
  }

  /// A part of the review recited with [stars] (or reviewed by the reader alone: [manual]): a portion's next review as
  /// a lesson's; a part to make firm, gone once recited with no peek (else again tomorrow); a part of the distant past's
  /// share, marked (with peeks: back tomorrow to be made firm), the share done once all are (the round goes on after
  /// it). The day it is next due (null: none).
  Future<(List<String>, String?)> reviewedPart(String kind, String key, int stars,
      {required QuranIndex index, Stats? stats, bool manual = false, DateTime? now}) async {
    final today = dayOf(now ?? DateTime.now());
    final h = _hifz;
    String? next;
    switch (kind) {
      case 'portion':
        final x = h.portions.where((p) => p.id == key).firstOrNull;
        if (x == null) return (const <String>[], null);
        final was = x.review?.$1 ?? 0;
        final stage = stars >= fullStars ? min(was + 1, reviewDays.length - 1) : (stars > 0 ? was : 0);
        x.review = (stage, addDays(today, reviewDays[stage]), stars);
        if (stage < nearStages) next = x.review!.$2;
      case 'weak':
        final w = h.weak.where((w) => w.key == key).firstOrNull;
        if (stars >= fullStars) {
          h.weak.removeWhere((w) => w.key == key);
        } else if (w != null) {
          w
            ..day = addDays(today, 1)
            ..stars = stars;
          next = w.day;
        }
      case 'far':
        final parts = reviewParts(kind, key);
        if (parts == null) return (const <String>[], null);
        h.marks.add(key);
        if (stars < fullStars && !h.weak.any((w) => w.key == key)) {
          h.weak.add(Weak(parts, addDays(today, 1), stars));
          next = addDays(today, 1);
        }
        final text = index.text;
        final share = farItems(text, reviewDay(text, today).farAyahs);
        if (share.isNotEmpty && share.every((r) => h.marks.contains(partsKey(r)))) {
          final last = share.last.last;
          h
            ..farLast = h.farDay == today ? [...h.farLast, ...share] : share
            ..farDay = today
            ..at = ayahAfter(text, last.sura, last.to)
            ..marks = {};
        }
    }
    h.updated = _now();
    _reviews++;
    _points += manual ? 10 : 10 + 2 * stars;
    final earned = _award(index, stats, today);
    await _save();
    return (earned, next);
  }

  /// The distant past's parts reviewed today that can be taken back ([unreviewFar]): those marked of a share not done
  /// yet, and those of the last share done (an earlier one only once it is taken back: the round goes back in order).
  Set<String> undoableFar(QuranIndex text, String day) {
    final h = _hifz;
    final out = {...h.marks};
    final k = h.farDay == day ? _lastShare(text, day) : null;
    if (k != null) out.addAll([for (final r in h.farLast.sublist(k)) partsKey(r)]);
    return out;
  }

  /// Where the last share done on [day] begins in farLast: the share from its first part is the parts after it (null:
  /// none such, the memorized changed since).
  int? _lastShare(QuranIndex text, String day) {
    final h = _hifz, last = h.farLast, at = h.at;
    if (last.isEmpty) return null;
    final far = reviewDay(text, day).farAyahs;
    try {
      for (var k = last.length - 1; k >= 0; k--) {
        h.at = (last[k].first.sura, last[k].first.from);
        final share = [for (final r in farItems(text, far)) partsKey(r)];
        final done = [for (final r in last.sublist(k)) partsKey(r)];
        if (share.length == done.length && share.indexed.every((e) => e.$2 == done[e.$1])) return k;
      }
      return null;
    } finally {
      h.at = at;
    }
  }

  /// A part of the distant past reviewed today ([key]) taken back: as it was before (its share not done again, the
  /// round back at it; with peeks, not back tomorrow). False: it cannot be ([undoableFar]).
  Future<bool> unreviewFar(String key, {required QuranIndex index, DateTime? now}) async {
    final today = dayOf(now ?? DateTime.now());
    final h = _hifz;
    if (!h.marks.remove(key)) {
      final k = h.farDay == today ? _lastShare(index.text, today) : null;
      if (k == null) return false;
      final share = h.farLast.sublist(k);
      if (!share.any((r) => partsKey(r) == key)) return false;
      h
        ..at = (share.first.first.sura, share.first.first.from)
        ..marks = {...h.marks, for (final r in share) if (partsKey(r) != key) partsKey(r)}
        ..farLast = h.farLast.sublist(0, k);
      if (k == 0) h.farDay = null;
    }
    h.weak.removeWhere((w) => w.key == key && w.day == addDays(today, 1));
    h.updated = _now();
    _reviews = max(0, _reviews - 1);
    _points = max(0, _points - 10);
    await _save();
    return true;
  }

  /// Ayahs memorized added ([recent]: lately, reviewed in the recent past first, a hizb at a time).
  Future<void> addMemorized(List<Part> parts, {required bool recent, DateTime? now}) async {
    if (parts.isEmpty) return;
    final today = dayOf(now ?? DateTime.now());
    final id = 'h${_now()}';
    if (!recent) {
      _hifz.portions.add(Portion(id, parts, today));
    } else {
      final cut = byHizb(parts);
      for (var i = 0; i < cut.length; i++) {
        _hifz.portions.add(Portion(i == 0 ? id : '$id-$i', cut[i], today,
            recent: true, group: cut.length > 1 ? id : null, review: (0, addDays(today, reviewDays[0]), fullStars)));
      }
    }
    _hifz.updated = _now();
    await _save();
  }

  /// What was added as memorized made [want] (sura -> ayahs, as [text] counts; the plans' lessons stay): each part
  /// kept to its ayahs in [want] (none left: taken off), the rest of [want] added as memorized long ago.
  Future<void> setMemorized(QuranIndex text, Map<int, Set<int>> want, {DateTime? now}) async {
    final have = learnedAyahs(text), kept = <Portion>[];
    for (final p in _hifz.portions) {
      final ayahs = [
        for (final x in p.parts)
          for (var a = x.from; a <= x.to; a++)
            if (want[x.sura]?.contains(a) ?? false) (x.sura, a),
      ];
      if (ayahs.isEmpty) {
        _hifz.deleted[p.id] = _now();
        continue;
      }
      final parts = partsOf(ayahs);
      final same = parts.length == p.parts.length &&
          [for (var i = 0; i < parts.length; i++) parts[i].sura == p.parts[i].sura && parts[i].from == p.parts[i].from && parts[i].to == p.parts[i].to]
              .every((x) => x);
      kept.add(same ? p : Portion(p.id, parts, p.added, recent: p.recent, group: p.group, review: p.review));
      addAyahs(have, parts);
    }
    _hifz.portions
      ..clear()
      ..addAll(kept);
    final more = [
      for (final sura in want.keys.toList()..sort())
        for (final a in want[sura]!.toList()..sort())
          if (!(have[sura]?.contains(a) ?? false)) (sura, a),
    ];
    if (more.isNotEmpty) _hifz.portions.add(Portion('h${_now()}', partsOf(more), dayOf(now ?? DateTime.now())));
    _hifz.updated = _now();
    await _save();
  }

  /// A part added as memorized, taken back (with all it was added with).
  Future<void> removeMemorized(String id) async {
    for (final p in _hifz.portions.where((p) => p.together == id)) {
      _hifz.deleted[p.id] = _now();
    }
    _hifz.portions.removeWhere((p) => p.together == id);
    _hifz.updated = _now();
    await _save();
  }

  /// How much of the distant past a day.
  Future<void> setReviewAmount(ReviewAmount a) async {
    if (_hifz.amount == a) return;
    _hifz
      ..amount = a
      ..marks = {} // the share is another now
      ..updated = _now();
    await _save();
  }

  /// The days of the week for reviewing (none: nothing comes back to review).
  Future<void> setReviewOn(Set<int> days) async {
    _hifz
      ..reviewOn = {...days}
      ..updated = _now();
    await _save();
  }

  /// The days of the week for memorizing: no new lesson in any plan on the others (each plan keeps those as its days
  /// for reviewing only, as an older app reads them).
  Future<void> setMemorizeOn(Set<int> days) => setReviewWeekdays({for (var d = 1; d <= 7; d++) if (!days.contains(d)) d});

  /// The days of the week with no new lesson in any plan.
  Future<void> setReviewWeekdays(Set<int> days) async {
    _hifz
      ..weekdays = {...days}
      ..updated = _now();
    for (final p in _plans) {
      if (p.reviewWeekdays.length == days.length && p.reviewWeekdays.containsAll(days)) continue;
      p.reviewWeekdays
        ..clear()
        ..addAll(days);
      p.updated = _now();
    }
    await _save();
  }

  /// The ayahs learned in all the plans: sura -> its ayahs, as [text] counts them (a plan counting its ayahs otherwise,
  /// the Warsh 6236 Mushaf's: the ayahs of [text] its lessons' words are in).
  Map<int, Set<int>> learnedAyahs([QuranIndex? text]) {
    final out = <int, Set<int>>{};
    for (final p in _plans) {
      final own = text == null ? null : countOf?.call(p.mushaf);
      for (final l in p.lessons) {
        if (!p.done.containsKey(l.index)) continue;
        if (own == null || own == text) {
          for (final x in l.pieces) {
            out.putIfAbsent(x.sura, () => {}).addAll([for (var a = x.from; a <= x.to; a++) a]);
          }
          continue;
        }
        for (final x in recount(l.pieces, own, text!)) {
          out.putIfAbsent(x.sura, () => {}).addAll([for (var a = x.from; a <= x.to; a++) a]);
        }
      }
    }
    return out;
  }

  /// The badges earned now and not before (kept with the day). [stats]: the reciting ones.
  List<String> _award(QuranIndex index, Stats? stats, String today) {
    final learned = learnedAyahs(index.text);
    bool whole(int sura) => (learned[sura]?.length ?? 0) >= index.text.ayahCount(sura);
    final lessons = _plans.fold(0, (n, p) => n + p.done.length);
    final have = {
      if (lessons >= 1) 'first_lesson',
      if (lessons >= 10) 'ten_lessons',
      if (learned.keys.any(whole)) 'first_surah',
      // a hundred ayahs learned in the lessons (what the reader knew before the app is no matter)
      if (learned.values.fold(0, (n, a) => n + a.length) >= 100) 'ayahs_100',
      if (_reviews >= 10) 'reviewer',
      if (_plans.any((p) => p.deadline != null && p.finished && p.done.values.every((d) => d.$1.compareTo(p.deadline!) <= 0)))
        'challenge',
      if (stats != null && stats.best >= 7) 'streak_7',
      if (stats != null && stats.best >= 30) 'streak_30',
      if (stats != null && stats.pages >= 100) 'pages_100',
      if (stats != null && stats.coverage >= 0.999) 'khatma',
    };
    final earned = [for (final b in badgeIds) if (have.contains(b) && !_badges.containsKey(b)) b];
    for (final b in earned) {
      _badges[b] = today;
    }
    return earned;
  }

  /// Badges earned by reciting alone (a streak, pages), kept when seen (never before the plans are read: saving then
  /// would lose them).
  Future<void> check(QuranIndex index, Stats? stats) async {
    final uid = _uid;
    if (uid == null) return;
    await _loading;
    if (_uid != uid) return;
    if (_award(index, stats, dayOf(DateTime.now())).isNotEmpty) await _save();
  }

  /// The account [uid] was deleted: its plans on this phone go too.
  Future<void> forget(String uid) async {
    try {
      await _store.remove(_name(uid));
    } on Object catch (e) {
      debugPrint('plans: could not delete: $e');
    }
    if (_uid == uid) {
      _plans = [];
      _points = _reviews = 0;
      _badges = {};
      _deleted = {};
      _methods = {};
      notifyListeners();
    }
  }

  @override
  void dispose() {
    account.removeListener(_follow);
    super.dispose();
  }
}

/// Two copies of one plan as one: the lessons learned on either phone (each on its first day), each review as it was
/// last done (the later day it was set from: its day less its while), and the rest (the current lesson's steps, the
/// day's reviews) from the later changed.
Map<String, dynamic> _mergePlan(Map<String, dynamic> a, Map<String, dynamic> b) {
  final later = (b['updated'] as int? ?? 0) > (a['updated'] as int? ?? 0) ? b : a;
  final done = <String, List>{};
  for (final m in [a['done'], b['done']]) {
    for (final e in (m as Map? ?? {}).entries) {
      final was = done[e.key];
      if (was == null || ((e.value as List)[0] as String).compareTo(was[0] as String) < 0) done[e.key as String] = e.value as List;
    }
  }
  // the day a review was set from: the last review (or the lesson), its day less its while
  String from(List r) => addDays(r[1] as String, -reviewDays[min(r[0] as int, reviewDays.length - 1)]);
  final reviews = <String, List>{};
  for (final m in [a['reviews'], b['reviews']]) {
    for (final e in (m as Map? ?? {}).entries) {
      final was = reviews[e.key], r = e.value as List;
      final c = was == null ? 1 : from(r).compareTo(from(was));
      if (c > 0 || (c == 0 && (r[0] as int) > (was![0] as int))) reviews[e.key as String] = r;
    }
  }
  return {
    ...later,
    'done': done,
    'reviews': reviews,
    'updated': max(a['updated'] as int? ?? 0, b['updated'] as int? ?? 0),
  };
}

/// Two copies of a reader's plans (this phone's and the server's) as one: each plan merged (a deleted one stays
/// deleted unless changed after), each of their own ways as last changed (the same), the badges of both (each on its
/// first day), the most points and reviews (each phone only adds to them).
Map<String, dynamic> mergePlanDocs(Map<String, dynamic> a, Map<String, dynamic>? b) {
  if (b == null) return a;
  final deleted = <String, int>{};
  for (final d in [a['deleted'], b['deleted']]) {
    for (final e in (d as Map? ?? {}).entries) {
      deleted[e.key as String] = max(deleted[e.key] ?? 0, e.value as int);
    }
  }
  final plans = <String, Map<String, dynamic>>{};
  for (final list in [a['plans'], b['plans']]) {
    for (final p in (list as List? ?? const []).cast<Map<String, dynamic>>()) {
      final id = p['id'] as String, now = plans[id];
      plans[id] = now == null ? p : _mergePlan(now, p);
    }
  }
  plans.removeWhere((id, p) => (deleted[id] ?? -1) >= (p['updated'] as int? ?? 0));
  final methods = <String, Map>{};
  for (final list in [a['methods'], b['methods']]) {
    for (final m in (list as List? ?? const []).whereType<Map>()) {
      final id = m['id'], was = methods[id];
      if (id is! String) continue;
      if (was == null || (m['updated'] as num? ?? 0) > (was['updated'] as num? ?? 0)) methods[id] = m;
    }
  }
  methods.removeWhere((id, m) => (deleted[id] ?? -1) >= (m['updated'] as num? ?? 0));
  final badges = <String, String>{};
  for (final m in [a['badges'], b['badges']]) {
    for (final e in (m as Map? ?? {}).entries) {
      final day = e.value as String, was = badges[e.key];
      if (was == null || day.compareTo(was) < 0) badges[e.key as String] = day;
    }
  }
  return {
    'plans': plans.values.toList(),
    'points': max(a['points'] as int? ?? 0, b['points'] as int? ?? 0),
    'reviews': max(a['reviews'] as int? ?? 0, b['reviews'] as int? ?? 0),
    'badges': badges,
    'deleted': deleted,
    'methods': methods.values.toList(),
    'hifz': ?mergeHifz(a['hifz'], b['hifz']),
  };
}
