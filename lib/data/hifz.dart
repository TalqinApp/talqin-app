// The review of what the reader has memorized, as a hafiz reviews (review_screen.dart):
// - what they memorized: the plans' lessons learned, and what they add (the whole Quran, juzs, hizbs or surahs), each
//   memorized lately or long ago;
// - the recent past: a lesson, or a part added as memorized lately, comes back after 1, 3, 7, 14 and 30 days (the
//   first [nearStages] of plans.dart's reviewDays), sooner when it was recited with peeks;
// - the distant past: all the rest, in a round: every day a share of the amount chosen (a quarter of a hizb to juzs),
//   from where the last share ended, back to the start after the last; a part recited with peeks comes back the next
//   day to be made firm.
// Kept with the plans (plans.dart's document, "hifz"); the ayahs as the text counts them (the Madani count).
import 'dart:math';

import 'hizbs.dart';
import 'library.dart';
import 'plans.dart';

/// The recent past: the reviews after 1, 3, 7, 14 and 30 days; after them, the distant past's round.
const nearStages = 5;

/// How much of the distant past a day: so many quarters of a hizb, pages, hizbs or juzs.
class ReviewAmount {
  final int count;
  final String unit; // quarter, page, hizb, juz
  const ReviewAmount([this.count = 1, this.unit = 'hizb']);

  static const units = {'quarter': 0.25, 'page': 0.1, 'hizb': 1.0, 'juz': 2.0};
  static const most = {'quarter': 8, 'page': 600, 'hizb': 60, 'juz': 30};

  /// The amounts offered first: a quarter of a hizb, half a hizb, a hizb, a juz, two and three.
  static const presets = [
    ReviewAmount(1, 'quarter'), ReviewAmount(2, 'quarter'), ReviewAmount(1, 'hizb'), //
    ReviewAmount(1, 'juz'), ReviewAmount(2, 'juz'), ReviewAmount(3, 'juz'),
  ];

  /// In hizbs (a hizb about ten pages).
  double get hizbs => count * (units[unit] ?? 1);

  /// Whole hizbs or juzs: a share ends where a hizb begins.
  bool get whole => unit == 'hizb' || unit == 'juz';

  List<Object> toJson() => [count, unit];
  static ReviewAmount fromJson(Object? j) => j is List && j.length == 2 && j[0] is int && units.containsKey(j[1])
      ? ReviewAmount((j[0] as int).clamp(1, most[j[1]]!), j[1] as String)
      : const ReviewAmount();

  @override
  bool operator ==(Object other) => other is ReviewAmount && other.count == count && other.unit == unit;
  @override
  int get hashCode => Object.hash(count, unit);
}

/// Ayahs the reader added as memorized: lately ([recent]: reviewed in the recent past first), or long ago.
class Portion {
  final String id;
  final List<Part> parts;
  final String added; // the day
  final bool recent;
  final String? group; // added together (memorized lately: a hizb each, as each is reviewed alone): the first's id
  (int, String, int)? review; // memorized lately: the next review's stage, its day, the last time's stars
  Portion(this.id, this.parts, this.added, {this.recent = false, this.group, this.review});

  /// What it was added with.
  String get together => group ?? id;

  /// Still in the recent past.
  bool get near => recent && (review?.$1 ?? 0) < nearStages;

  Map<String, dynamic> toJson() => {
        'id': id,
        'parts': [for (final p in parts) p.toJson()],
        'added': added,
        if (recent) 'recent': true,
        'group': ?group,
        if (review != null) 'review': [review!.$1, review!.$2, review!.$3],
      };

  static Portion? fromJson(Object? j) {
    if (j is! Map) return null;
    try {
      final r = j['review'] as List?;
      return Portion(j['id'] as String, [for (final p in j['parts'] as List) Part.fromJson(p)], j['added'] as String,
          recent: j['recent'] == true, group: j['group'] as String?, review: r == null ? null : (r[0] as int, r[1] as String, r[2] as int));
    } on Object {
      return null;
    }
  }
}

/// A part of the distant past recited with peeks: back on [day] until recited with none.
class Weak {
  final List<Part> parts;
  String day;
  int stars;
  Weak(this.parts, this.day, this.stars);

  String get key => partsKey(parts);
  Map<String, dynamic> toJson() => {'parts': [for (final p in parts) p.toJson()], 'day': day, 'stars': stars};
  static Weak? fromJson(Object? j) {
    if (j is! Map) return null;
    try {
      return Weak([for (final p in j['parts'] as List) Part.fromJson(p)], j['day'] as String, j['stars'] as int);
    } on Object {
      return null;
    }
  }
}

/// Some ayahs as a name: "sura:from-to" for each part.
String partsKey(List<Part> parts) => [for (final p in parts) '${p.sura}:${p.from}-${p.to}'].join(',');

/// The review's state: what was added, the amount a day, where the round is, the parts to make firm, the days for
/// reviewing only.
class Hifz {
  List<Portion> portions;
  ReviewAmount amount;
  (int, int) at; // the distant past: where the next share begins (sura, ayah)
  Set<String> marks; // ...its parts reviewed so far (the share done: all of them)
  String? farDay; // the day the last share was done
  List<List<Part>> farLast; // ...its parts (shown as done that day)
  List<Weak> weak;
  Set<int> weekdays; // the days of the week with no new lesson in the plans (DateTime.weekday): the others, memorizing
  Set<int> reviewOn; // the days of the week for reviewing (all of them at first); none: nothing comes back
  Map<String, int> deleted; // portions removed -> when (another phone's copy is not brought back)
  int updated; // when it last changed (ms since 1970): of two phones' copies, the later one's choices are kept

  Hifz({
    List<Portion>? portions,
    this.amount = const ReviewAmount(),
    this.at = (1, 1),
    Set<String>? marks,
    this.farDay,
    List<List<Part>>? farLast,
    List<Weak>? weak,
    Set<int>? weekdays,
    Set<int>? reviewOn,
    Map<String, int>? deleted,
    this.updated = 0,
  })  : portions = portions ?? [],
        marks = marks ?? {},
        farLast = farLast ?? [],
        weak = weak ?? [],
        weekdays = weekdays ?? {},
        reviewOn = reviewOn ?? {1, 2, 3, 4, 5, 6, 7},
        deleted = deleted ?? {};

  Map<String, dynamic> toJson() => {
        'portions': [for (final p in portions) p.toJson()],
        'amount': amount.toJson(),
        'at': [at.$1, at.$2],
        'marks': marks.toList(),
        if (farDay != null) 'farDay': farDay,
        'farLast': [for (final r in farLast) [for (final p in r) p.toJson()]],
        'weak': [for (final w in weak) w.toJson()],
        'weekdays': weekdays.toList()..sort(),
        'reviewOn': reviewOn.toList()..sort(),
        'deleted': deleted,
        'updated': updated,
      };

  static Hifz fromJson(Object? j) {
    if (j is! Map) return Hifz();
    try {
      final at = j['at'] as List?;
      return Hifz(
        portions: [for (final p in j['portions'] as List? ?? const []) Portion.fromJson(p)].nonNulls.toList(),
        amount: ReviewAmount.fromJson(j['amount']),
        at: at == null ? (1, 1) : (at[0] as int, at[1] as int),
        marks: {...(j['marks'] as List? ?? const []).whereType<String>()},
        farDay: j['farDay'] as String?,
        farLast: [
          for (final r in j['farLast'] as List? ?? const []) [for (final p in r as List) Part.fromJson(p)],
        ],
        weak: [for (final w in j['weak'] as List? ?? const []) Weak.fromJson(w)].nonNulls.toList(),
        weekdays: {...(j['weekdays'] as List? ?? const []).whereType<int>().where((d) => d >= 1 && d <= 7)},
        reviewOn: j['reviewOn'] is List
            ? {...(j['reviewOn'] as List).whereType<int>().where((d) => d >= 1 && d <= 7)}
            : null,
        deleted: (j['deleted'] as Map? ?? {}).cast<String, int>(),
        updated: j['updated'] as int? ?? 0,
      );
    } on Object {
      return Hifz();
    }
  }
}

/// Two copies of the review (two phones, or a guest's joined to an account's): the later one's choices and round; the
/// portions of both (unless removed after).
Map<String, dynamic>? mergeHifz(Object? a, Object? b) {
  if (a is! Map) return b is Map ? b.cast<String, dynamic>() : null;
  if (b is! Map) return a.cast<String, dynamic>();
  final later = (b['updated'] as int? ?? 0) > (a['updated'] as int? ?? 0) ? b : a;
  final deleted = <String, int>{};
  for (final d in [a['deleted'], b['deleted']]) {
    for (final e in (d as Map? ?? {}).entries) {
      deleted[e.key as String] = max(deleted[e.key] ?? 0, e.value as int);
    }
  }
  final portions = <String, Object?>{};
  for (final list in [(later == a ? b : a)['portions'], later['portions']]) {
    for (final p in list as List? ?? const []) {
      if (p is Map && p['id'] is String && !deleted.containsKey(p['id'])) portions[p['id'] as String] = p;
    }
  }
  return {...later.cast<String, dynamic>(), 'portions': portions.values.toList(), 'deleted': deleted};
}

/// Each ayah of the text in order: its surah, number and words (a surah's basmala counted with its first ayah).
List<(int, int, int)> ayahsOf(QuranIndex text) => _ayahs[text] ??= () {
      final out = <(int, int, int)>[];
      for (var s = 1; s <= text.surahCount; s++) {
        final n = text.ayahCount(s);
        for (var a = 1; a <= n; a++) {
          final w0 = text.startWord(s, a) ?? 0;
          final w1 = a < n ? text.firstWord(s, a + 1) ?? w0 : (s < text.surahCount ? text.startWord(s + 1, 1) ?? w0 : text.length);
          out.add((s, a, max(1, w1 - w0)));
        }
      }
      return out;
    }();
final _ayahs = Expando<List<(int, int, int)>>();

/// The words of [ayahs] (sura -> its ayahs).
int wordsOf(QuranIndex text, Map<int, Set<int>> ayahs) =>
    ayahsOf(text).fold(0, (n, x) => ayahs[x.$1]?.contains(x.$2) ?? false ? n + x.$3 : n);

/// The ayah after [sura]:[ayah] (after the last, the first).
(int, int) ayahAfter(QuranIndex text, int sura, int ayah) {
  if (ayah < text.ayahCount(sura)) return (sura, ayah + 1);
  return sura < text.surahCount ? (sura + 1, 1) : (1, 1);
}

/// Consecutive ayahs as parts (one a surah).
List<Part> partsOf(List<(int, int)> ayahs) {
  final out = <Part>[];
  for (final (s, a) in ayahs) {
    if (out.isNotEmpty && out.last.sura == s && out.last.to == a - 1) {
      out[out.length - 1] = Part(s, out.last.from, a);
    } else {
      out.add(Part(s, a, a));
    }
  }
  return out;
}

final _hizbStart = hizbStarts.toSet();

/// The distant past's share from [at]: the ayahs of [far] after it, in order, as much as [amount] (whole hizbs or juzs:
/// up to where the next one begins; else to the ayah where it is reached), each run of ayahs one after another a part
/// of the share. After the last ayah, from the first; all of [far] when it is less.
List<List<Part>> shareOf(QuranIndex text, Map<int, Set<int>> far, (int, int) at, ReviewAmount amount) {
  final all = ayahsOf(text);
  if (all.isEmpty) return const [];
  final total = all.fold(0, (n, x) => n + x.$3);
  final target = total * amount.hizbs / 60;
  final hizbs = amount.whole ? amount.hizbs.round() : 0;
  var i = all.indexWhere((x) => x.$1 == at.$1 && x.$2 == at.$2);
  if (i < 0) i = 0;
  final runs = <List<(int, int)>>[];
  var words = 0, passed = 0;
  var gap = true;
  for (var k = 0; k < all.length; k++) {
    final j = (i + k) % all.length;
    final (s, a, w) = all[j];
    if (!(far[s]?.contains(a) ?? false)) {
      gap = true;
      continue;
    }
    if (words > 0) {
      if (amount.whole && _hizbStart.contains((s, a)) && ++passed >= hizbs) break; // the next hizb begins
      if (!amount.whole && words >= target) break;
      if (words >= target * 1.5) break; // no hizb begins near: at an ayah's end
    }
    if (gap || (j == 0 && k > 0)) {
      runs.add([]); // after ayahs not memorized, or from the start again
      gap = false;
    }
    runs.last.add((s, a));
    words += w;
  }
  return [for (final r in runs) if (r.isNotEmpty) partsOf(r)];
}

/// About how many days the distant past's round takes, at [amount] a day.
int roundDays(QuranIndex text, Map<int, Set<int>> far, ReviewAmount amount) {
  final total = ayahsOf(text).fold(0, (n, x) => n + x.$3);
  final words = wordsOf(text, far);
  if (words == 0) return 0;
  return max(1, (words / (total * amount.hizbs / 60)).round());
}

/// The ayahs of [parts] (sura -> its ayahs) added to [into].
void addAyahs(Map<int, Set<int>> into, Iterable<Part> parts) {
  for (final p in parts) {
    into.putIfAbsent(p.sura, () => {}).addAll([for (var a = p.from; a <= p.to; a++) a]);
  }
}

/// [a] without [b].
Map<int, Set<int>> withoutAyahs(Map<int, Set<int>> a, Map<int, Set<int>> b) => {
      for (final e in a.entries)
        if (e.value.difference(b[e.key] ?? const {}).isNotEmpty) e.key: e.value.difference(b[e.key] ?? const {}),
    };

/// Each juz's share memorized (0 to 1), by its words.
List<double> juzShares(QuranIndex text, Map<int, Set<int>> ayahs) {
  final have = List<int>.filled(30, 0), all = List<int>.filled(30, 0);
  for (final (s, a, w) in ayahsOf(text)) {
    final word = text.firstWord(s, a);
    if (word == null) continue;
    final j = (text.juzOf(word) - 1).clamp(0, 29);
    all[j] += w;
    if (ayahs[s]?.contains(a) ?? false) have[j] += w;
  }
  return [for (var j = 0; j < 30; j++) all[j] == 0 ? 0 : have[j] / all[j]];
}

/// Each hizb's first ayah.
Set<(int, int)> get hizbStartSet => _hizbStart;

/// [parts] cut where each hizb begins (a recitation each).
List<List<Part>> byHizb(List<Part> parts) {
  final out = <List<Part>>[];
  var cur = <(int, int)>[];
  for (final p in parts) {
    for (var a = p.from; a <= p.to; a++) {
      if (cur.isNotEmpty && _hizbStart.contains((p.sura, a))) {
        out.add(partsOf(cur));
        cur = [];
      }
      cur.add((p.sura, a));
    }
  }
  if (cur.isNotEmpty) out.add(partsOf(cur));
  return out;
}

/// A part to review today (review_screen.dart): a plan's lesson ([plan], [lesson]), a part added as memorized lately,
/// a part to make firm, or a part of the distant past's share.
class ReviewItem {
  final String kind; // lesson, portion, weak, far
  final String key; // the plan's id and the lesson's, the portion's id, or its ayahs (partsKey)
  final List<Part> parts; // a lesson's: as its plan's Mushaf counts them; the others' as the text does
  final String? due; // the day it was due (the recent past)
  final bool done, weak;
  final Plan? plan;
  final Lesson? lesson;
  const ReviewItem(this.kind, this.key, this.parts,
      {this.due, this.done = false, this.weak = false, this.plan, this.lesson});
}

/// Today's review.
class ReviewDay {
  final Map<int, Set<int>> memorized; // all of it
  final Map<int, Set<int>> farAyahs; // ...but the recent past: the round's
  final List<ReviewItem> near, far; // the recent past's due, the distant past's share
  final List<ReviewItem> more; // the share done: the next one, for more today
  final bool farDone;
  final bool rest; // not a day for reviewing: nothing due (what came due waits for the next one)
  final int roundDays, farWords;
  const ReviewDay(
      {required this.memorized,
      required this.farAyahs,
      required this.near,
      required this.far,
      this.more = const [],
      required this.farDone,
      this.rest = false,
      required this.roundDays,
      required this.farWords});

  /// Parts still to review today.
  int get left => near.where((i) => !i.done).length + (farDone ? 0 : far.where((i) => !i.done).length);
  bool get empty => memorized.isEmpty;

  /// Nothing to review today, nor reviewed (a part added today: its first review is tomorrow).
  bool get nothing => near.isEmpty && far.isEmpty;
}

/// Words memorized of a stretch (a juz, or a surah in it): so many firm (the distant past), fresh (memorized lately:
/// the recent past) and to review (recited with peeks, or due), of all its words.
class HifzShare {
  int firm = 0, fresh = 0, weak = 0, all = 0;
  int ayahs = 0, ayahsMemorized = 0; // its ayahs, and those memorized

  int get memorized => firm + fresh + weak;
}

/// What the reader memorized ([memorized]: sura -> its ayahs, as [text] counts them) juz by juz (a share each, the
/// first juz first), and each juz's surahs (juz -> its surahs in order, a share each): an ayah in [weak] is to review,
/// else in [fresh] memorized lately, else firm. [count]: the ayahs counted as this Mushaf numbers them (the Warsh 6236
/// one's, Kufan: an ayah memorized once all its words are), as its plans say them.
({List<HifzShare> juzs, Map<int, List<(int, HifzShare)>> surahs}) hifzMap(QuranIndex text, Map<int, Set<int>> memorized,
    {Map<int, Set<int>> fresh = const {}, Map<int, Set<int>> weak = const {}, QuranIndex? count}) {
  final juzs = [for (var i = 0; i < 30; i++) HifzShare()];
  final surahs = <int, List<(int, HifzShare)>>{};
  for (final (s, a, words) in ayahsOf(text)) {
    final juz = text.pageJuz(s, a).$2.clamp(1, 30);
    final inJuz = surahs.putIfAbsent(juz, () => []);
    if (inJuz.isEmpty || inJuz.last.$1 != s) inJuz.add((s, HifzShare()));
    for (final share in [juzs[juz - 1], inJuz.last.$2]) {
      share.all += words;
      share.ayahs++;
      if (!(memorized[s]?.contains(a) ?? false)) continue;
      share.ayahsMemorized++;
      if (weak[s]?.contains(a) ?? false) {
        share.weak += words;
      } else if (fresh[s]?.contains(a) ?? false) {
        share.fresh += words;
      } else {
        share.firm += words;
      }
    }
  }
  if (count != null && count.counted) {
    for (final share in [...juzs, for (final l in surahs.values) for (final (_, x) in l) x]) {
      share.ayahs = share.ayahsMemorized = 0;
    }
    final q = text.q, cq = count.q;
    for (final (s, a, _) in ayahsOf(count)) {
      final juz = count.pageJuz(s, a).$2.clamp(1, 30);
      final w0 = count.firstWord(s, a);
      if (w0 == null) continue;
      var kept = true;
      for (var w = w0; w < count.length && cq.sura[w] == s && cq.ayah[w] == a && kept; w++) {
        kept = memorized[q.sura[w]]?.contains(q.ayah[w]) ?? false;
      }
      final inJuz = surahs[juz]?.where((x) => x.$1 == s).firstOrNull?.$2;
      for (final share in [juzs[juz - 1], ?inJuz]) {
        share.ayahs++;
        if (kept) share.ayahsMemorized++;
      }
    }
  }
  return (juzs: juzs, surahs: surahs);
}
