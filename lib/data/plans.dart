// The reader's memorization plans: which ayahs, in what order, how many a lesson (or by which day), and each
// lesson's steps: listen to a reciter, repeat with the text showing (the tracker counts each pass), then recite from
// memory with the text hidden (each word peeked at costs a star). A lesson done comes back for review after 1, 3, 7,
// 14 and 30 days. Points (each step, each lesson and review, and each ayah recited whole), levels and badges come
// with them. For a signed-in reader: kept on the phone for their account, in plans/<uid>.json.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'account.dart';
import 'library.dart';
import 'stats.dart';

/// Ayahs [from]..[to] of [sura], memorized in this order.
class Part {
  final int sura, from, to;
  const Part(this.sura, this.from, this.to);

  int get ayahs => to - from + 1;
  List<int> toJson() => [sura, from, to];
  static Part fromJson(Object? j) => Part((j as List)[0] as int, j[1] as int, j[2] as int);
}

/// A lesson: ayahs [from]..[to] of [sura] (never more than one surah).
class Lesson {
  final int index, sura, from, to;
  const Lesson(this.index, this.sura, this.from, this.to);

  int get ayahs => to - from + 1;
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

/// After a lesson, its reviews: so many days after the lesson, then after each review.
const reviewDays = [1, 3, 7, 14, 30];

class Plan {
  final String id;
  final String preset; // the ready plan it came from ('juz_amma', ...) or 'own'
  final List<Part> parts;
  final int perDay; // ayahs a lesson
  final String reciter;
  final int listens, repeats; // each lesson: times to listen, times to repeat with the text
  final String started; // the day it began
  final String? deadline; // a challenge: the day it must be done by
  final Map<int, (String, int)> done; // lesson -> (the day it was done, its stars)
  final Map<int, (int, String)> reviews; // lesson -> (the next review's stage in reviewDays, its day)
  int listened = 0, repeated = 0; // the current lesson's steps so far
  late final List<Lesson> lessons = lessonsOf(parts, perDay);

  Plan({
    required this.id,
    required this.preset,
    required this.parts,
    required this.perDay,
    required this.reciter,
    required this.listens,
    required this.repeats,
    required this.started,
    this.deadline,
    Map<int, (String, int)>? done,
    Map<int, (int, String)>? reviews,
  })  : done = done ?? {},
        reviews = reviews ?? {};

  /// The next lesson to learn (null: the plan is done).
  Lesson? get current {
    for (final l in lessons) {
      if (!done.containsKey(l.index)) return l;
    }
    return null;
  }

  bool get finished => current == null;
  int get ayahs => parts.fold(0, (n, p) => n + p.ayahs);
  int get learnedAyahs => [for (final l in lessons) if (done.containsKey(l.index)) l.ayahs].fold(0, (a, b) => a + b);

  /// A lesson was done on [day] already (the day's lesson).
  bool learnedOn(String day) => done.values.any((d) => d.$1 == day);

  /// The lessons to review on [day] (due then or before), the most overdue first.
  List<Lesson> due(String day) => [
        for (final e in (reviews.entries.toList()..sort((a, b) => a.value.$2.compareTo(b.value.$2))))
          if (e.value.$2.compareTo(day) <= 0) lessons[e.key],
      ];

  Map<String, dynamic> toJson() => {
        'id': id,
        'preset': preset,
        'parts': [for (final p in parts) p.toJson()],
        'perDay': perDay,
        'reciter': reciter,
        'listens': listens,
        'repeats': repeats,
        'started': started,
        'deadline': deadline,
        'done': {for (final e in done.entries) '${e.key}': [e.value.$1, e.value.$2]},
        'reviews': {for (final e in reviews.entries) '${e.key}': [e.value.$1, e.value.$2]},
        'listened': listened,
        'repeated': repeated,
      };

  static Plan fromJson(Map<String, dynamic> j) => Plan(
        id: j['id'] as String,
        preset: j['preset'] as String,
        parts: [for (final p in j['parts'] as List) Part.fromJson(p)],
        perDay: j['perDay'] as int,
        reciter: j['reciter'] as String,
        listens: j['listens'] as int,
        repeats: j['repeats'] as int,
        started: j['started'] as String,
        deadline: j['deadline'] as String?,
        done: {
          for (final e in (j['done'] as Map).entries) int.parse(e.key as String): ((e.value as List)[0] as String, e.value[1] as int)
        },
        reviews: {
          for (final e in (j['reviews'] as Map).entries) int.parse(e.key as String): ((e.value as List)[0] as int, e.value[1] as String)
        },
      )
        ..listened = j['listened'] as int? ?? 0
        ..repeated = j['repeated'] as int? ?? 0;
}

/// The ready plans: (id, its parts, ayahs a lesson, days to finish it in or null).
List<(String, List<Part>, int, int?)> presets(QuranIndex index) {
  Part whole(int sura) => Part(sura, 1, index.ayahCount(sura));
  return [
    ('juz_amma', [for (var s = 114; s >= 78; s--) whole(s)], 5, null), // the short surahs first
    ('mulk_week', [whole(67)], 0, 7),
    ('kahf_month', [whole(18)], 0, 30),
    ('yasin_weeks', [whole(36)], 0, 14),
    ('baqara', [whole(2)], 5, null),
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
  'first_lesson', 'ten_lessons', 'first_surah', 'juz_amma', 'reviewer', 'challenge', //
  'streak_7', 'streak_30', 'pages_100', 'khatma',
];

class Plans extends ChangeNotifier {
  final Account account;
  final Directory? dir; // the tests' folder (else the app's own)
  String? _uid; // whose plans are loaded (null: signed out)
  List<Plan> _plans = [];
  int _points = 0; // from steps, lessons and reviews (each ayah recited whole adds its point apart: stats)
  int _reviews = 0;
  Map<String, String> _badges = {}; // badge -> the day it was earned
  Future<void> _loading = Future.value();
  Future<void> _writing = Future.value(); // one write after another

  Plans(this.account, {this.dir}) {
    account.addListener(_follow);
    _follow();
  }

  bool get on => _uid != null;
  Future<void> get ready => _loading;
  List<Plan> get plans => _plans;
  Map<String, String> get badges => _badges;
  int get reviewsDone => _reviews;

  /// All the points: the steps', lessons' and reviews', and one for each ayah recited whole ([stats]).
  int points(Stats? stats) => _points + (stats?.ayahs ?? 0);

  Plan? byId(String id) => _plans.where((p) => p.id == id).firstOrNull;

  void _follow() {
    final uid = account.uid;
    if (uid == _uid) return;
    _uid = uid;
    _plans = [];
    _points = _reviews = 0;
    _badges = {};
    notifyListeners();
    if (uid != null) _loading = _load(uid);
  }

  Future<void> _load(String uid) async {
    try {
      final f = await _file(uid);
      if (!await f.exists() || _uid != uid) return;
      final j = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
      if (_uid != uid) return;
      _plans = [for (final p in j['plans'] as List) Plan.fromJson(p as Map<String, dynamic>)];
      _points = j['points'] as int? ?? 0;
      _reviews = j['reviews'] as int? ?? 0;
      _badges = (j['badges'] as Map? ?? {}).cast<String, String>();
    } on Object catch (e) {
      debugPrint('plans: could not read: $e');
    }
    notifyListeners();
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
      final f = await _file(uid);
      await f.parent.create(recursive: true);
      final tmp = File('${f.path}.tmp');
      await tmp.writeAsString(jsonEncode({
        'plans': [for (final p in _plans) p.toJson()],
        'points': _points,
        'reviews': _reviews,
        'badges': _badges,
      }), flush: true);
      await tmp.rename(f.path); // whole or not at all
    } on Object catch (e) {
      debugPrint('plans: could not keep: $e');
    }
  }

  Future<File> _file(String uid) async {
    final folder = dir ?? Directory('${(await getApplicationSupportDirectory()).path}/plans');
    return File('${folder.path}/${uid.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_')}.json');
  }

  /// A new plan (signed in only).
  Future<Plan?> add({
    required String preset,
    required List<Part> parts,
    required int perDay,
    required String reciter,
    int listens = 3,
    int repeats = 5,
    int? days,
    DateTime? now,
  }) async {
    if (_uid == null || parts.isEmpty) return null;
    await _loading;
    final today = dayOf(now ?? DateTime.now());
    final ayahs = parts.fold(0, (n, p) => n + p.ayahs);
    final r = Random.secure();
    final p = Plan(
      id: [for (var i = 0; i < 8; i++) r.nextInt(256).toRadixString(16).padLeft(2, '0')].join(),
      preset: preset,
      parts: parts,
      perDay: days != null ? perDayFor(ayahs, days) : max(1, perDay),
      reciter: reciter,
      listens: listens,
      repeats: repeats,
      started: today,
      deadline: days != null ? addDays(today, days - 1) : null,
    );
    _plans = [..._plans, p];
    await _save();
    return p;
  }

  Future<void> remove(String id) async {
    _plans = [for (final p in _plans) if (p.id != id) p];
    await _save();
  }

  /// The current lesson was listened to once more.
  Future<void> listened(Plan p) async {
    if (p.listened >= p.listens) return;
    p.listened++;
    _points += 1;
    await _save();
  }

  /// The current lesson was repeated once more (with the text).
  Future<void> repeated(Plan p) async {
    p.repeated++;
    _points += 2;
    await _save();
  }

  /// The steps before reciting from memory are skipped (the reader knows the ayahs already).
  Future<void> skipSteps(Plan p) async {
    p.listened = p.listens;
    p.repeated = max(p.repeated, p.repeats);
    await _save();
  }

  /// The lesson was recited from memory with [stars] (0 to 3): done, its first review tomorrow. The badges earned by
  /// it come back.
  Future<List<String>> learned(Plan p, Lesson l, int stars, {required QuranIndex index, Stats? stats, DateTime? now}) async {
    final today = dayOf(now ?? DateTime.now());
    p.done[l.index] = (today, stars);
    p.reviews[l.index] = (0, addDays(today, reviewDays[0]));
    p.listened = p.repeated = 0;
    _points += 20 + 5 * stars;
    final earned = _award(index, stats, today);
    await _save();
    return earned;
  }

  /// A review of lesson [l] with [stars]: the next one after a longer while, none after the last.
  Future<List<String>> reviewed(Plan p, Lesson l, int stars, {required QuranIndex index, Stats? stats, DateTime? now}) async {
    final today = dayOf(now ?? DateTime.now());
    final stage = (p.reviews[l.index]?.$1 ?? 0) + 1;
    if (stage < reviewDays.length) {
      p.reviews[l.index] = (stage, addDays(today, reviewDays[stage]));
    } else {
      p.reviews.remove(l.index); // learned for good
    }
    _reviews++;
    _points += 10 + 2 * stars;
    final earned = _award(index, stats, today);
    await _save();
    return earned;
  }

  /// The ayahs learned in all the plans: sura -> its ayahs.
  Map<int, Set<int>> learnedAyahs() {
    final out = <int, Set<int>>{};
    for (final p in _plans) {
      for (final l in p.lessons) {
        if (p.done.containsKey(l.index)) out.putIfAbsent(l.sura, () => {}).addAll([for (var a = l.from; a <= l.to; a++) a]);
      }
    }
    return out;
  }

  /// The badges earned now and not before (kept with the day). [stats]: the reciting ones.
  List<String> _award(QuranIndex index, Stats? stats, String today) {
    final learned = learnedAyahs();
    bool whole(int sura) => (learned[sura]?.length ?? 0) >= index.ayahCount(sura);
    final lessons = _plans.fold(0, (n, p) => n + p.done.length);
    final have = {
      if (lessons >= 1) 'first_lesson',
      if (lessons >= 10) 'ten_lessons',
      if (learned.keys.any(whole)) 'first_surah',
      if ([for (var s = 78; s <= 114; s++) s].every(whole)) 'juz_amma',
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
      final f = await _file(uid);
      if (await f.exists()) await f.delete();
    } on Object catch (e) {
      debugPrint('plans: could not delete: $e');
    }
    if (_uid == uid) {
      _plans = [];
      _points = _reviews = 0;
      _badges = {};
      notifyListeners();
    }
  }

  @override
  void dispose() {
    account.removeListener(_follow);
    super.dispose();
  }
}
