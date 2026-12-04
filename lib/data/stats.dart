// What the reader's recitations (activity.dart) add up to: each day's reciting time, pages, ayahs and words, the
// streak of days, and how much of the Quran they have recited. A day's ayahs are those recited whole that day (in one
// recitation or across several); its pages, each page's share of words recited that day, added up; a day is part of
// the streak when at least one ayah was recited whole. Added up as the recitations come ([Tally]): a new one counts
// its day again, not the whole history; a long history is first added up in the background.
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import 'activity.dart';
import 'library.dart';

/// A day of the reader's calendar, as kept: 2026-11-06.
String dayOf(DateTime t) =>
    '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';

/// The calendar day [d] as a date (UTC midnight, so adding days never meets a clock change).
DateTime dateOf(String d) =>
    DateTime.utc(int.parse(d.substring(0, 4)), int.parse(d.substring(5, 7)), int.parse(d.substring(8, 10)));

/// The day [n] days after [d] (before it when [n] is negative).
String addDays(String d, int n) => dayOf(dateOf(d).add(Duration(days: n)));

class DayTotal {
  final String day;
  double seconds = 0; // reciting time
  int words = 0; // the Quran's words recited that day (each once; basmalas aside)
  int ayahs = 0; // ayahs recited whole that day
  double pages = 0; // Mushaf pages: each page's share of its words recited that day, added up
  double hizbs = 0, juzs = 0; // and each hizb's and juz's
  DayTotal(this.day);

  /// A day of the streak: at least one ayah recited whole.
  bool get counts => ayahs > 0;
}

class Stats {
  final String today;
  final Map<String, DayTotal> _days;
  final int streak; // days in a row up to today (or up to yesterday while today has nothing yet)
  final int best; // the longest run of days ever
  final double seconds; // in all
  final int ayahs, words; // the days' added up
  final double pages;
  final int activeDays; // days of the streak, in all
  final int covered, coverable; // words of the Quran recited at least once, of all of them (basmalas aside)
  final List<double> juz; // the share of each juz recited at least once (index: juz - 1)
  final List<double> hizb; // and of each hizb (index: hizb - 1)

  Stats._(this.today, this._days, this.streak, this.best, this.seconds, this.ayahs, this.words, this.pages,
      this.activeDays, this.covered, this.coverable, this.juz, this.hizb);

  DayTotal day(String d) => _days[d] ?? DayTotal(d);

  /// Today counts already (an ayah was recited whole today).
  bool get todayCounts => day(today).counts;

  double get coverage => coverable == 0 ? 0 : covered / coverable;

  /// [sessions] added up at once, for the Mushaf text [index] of [riwayah].
  static Stats of(List<Session> sessions, QuranIndex index, String riwayah, DateTime now) =>
      Tally.of(sessions, index, riwayah).stats(now);

  static Stats _of(Tally t, DateTime now) {
    final a = t._a;
    final days = Map.of(t._days); // as they are now: a later recitation changes the tally, not these statistics
    final counting = {for (final d in days.values) if (d.counts) d.day};
    final today = dayOf(now);
    var streak = 0;
    for (var d = counting.contains(today) ? today : addDays(today, -1); counting.contains(d); d = addDays(d, -1)) {
      streak++;
    }
    var best = 0;
    for (final start in counting) {
      if (counting.contains(addDays(start, -1))) continue; // not where a run starts
      var n = 0;
      for (var d = start; counting.contains(d); d = addDays(d, 1)) {
        n++;
      }
      best = max(best, n);
    }

    var seconds = 0.0, pages = 0.0, ayahs = 0, words = 0;
    for (final d in days.values) {
      seconds += d.seconds;
      pages += d.pages;
      ayahs += d.ayahs;
      words += d.words;
    }
    return Stats._(
      today,
      days,
      streak,
      best,
      seconds,
      ayahs,
      words,
      pages,
      counting.length,
      t._covered,
      a.coverable,
      [for (var j = 0; j < a.juzWords.length; j++) a.juzWords[j] == 0 ? 0 : t._juzHeard[j] / a.juzWords[j]],
      [for (var h = 0; h < a.hizbWords.length; h++) a.hizbWords[h] == 0 ? 0 : t._hizbHeard[h] / a.hizbWords[h]],
    );
  }
}

/// The recitations of a list (activity.dart's, which only grows) added up so far: each day's totals, and the words
/// recited at least once. [catchUp] adds the recitations after those counted: only their days are counted again, so a
/// recitation more costs the words of its day, not the whole history.
class Tally {
  final _Ayahs _a;
  final String riwayah; // the Mushaf text's: another riwayah's recitations count their time only
  int _counted = 0; // the list's recitations counted: [0, _counted)
  final Map<String, DayTotal> _days = {}; // in the order the days first come in the list
  final Map<String, List<int>> _byDay = {}; // each day's recitations (their places in the list), in order
  final Uint8List _heard; // the words recited at least once (1), basmalas aside
  int _covered = 0;
  final List<int> _juzHeard, _hizbHeard;

  Tally._(this._a, this.riwayah)
      : _heard = Uint8List(_a.id.length),
        _juzHeard = List.filled(_a.juzWords.length, 0),
        _hizbHeard = List.filled(_a.hizbWords.length, 0);

  /// [sessions] added up now, on this thread.
  factory Tally.of(List<Session> sessions, QuranIndex index, String riwayah) =>
      Tally._(_Ayahs.of(index), riwayah)..catchUp(sessions);

  /// [sessions] added up in a background isolate (the screen goes on meanwhile; in a browser, on this thread).
  static Future<Tally> inBackground(List<Session> sessions, QuranIndex index, String riwayah) =>
      compute(_tally, (sessions, _Ayahs.of(index), riwayah));

  static Tally _tally((List<Session>, _Ayahs, String) m) => Tally._(m.$2, m.$3)..catchUp(m.$1);

  /// How many of the list's recitations are in.
  int get counted => _counted;

  /// The statistics as of [now].
  Stats stats(DateTime now) => Stats._of(this, now);

  /// The recitations of [sessions] after those counted (the same list, grown since): added, their days counted again.
  void catchUp(List<Session> sessions) {
    if (_counted >= sessions.length) return;
    final changed = <String>{}; // in the order they come: a new day goes after the others, as in the list
    for (var i = _counted; i < sessions.length; i++) {
      final day = sessions[i].day;
      (_byDay[day] ??= []).add(i);
      changed.add(day);
    }
    _counted = sessions.length;
    for (final day in changed) {
      _days[day] = _count(day, sessions);
    }
  }

  /// Day [day] counted from its recitations, in their order; the words recited for the first time are added to those
  /// recited at least once.
  DayTotal _count(String day, List<Session> sessions) {
    final a = _a, n = a.id.length;
    final d = DayTotal(day);
    final set = <int>{};
    for (final i in _byDay[day]!) {
      final s = sessions[i];
      d.seconds += s.seconds;
      if (s.riwayah != riwayah) continue; // another riwayah's words are numbered differently
      for (final (w0, w1) in s.words) {
        for (var w = max(0, w0); w <= w1 && w < n; w++) {
          set.add(w);
        }
      }
    }
    final perAyah = <int, int>{};
    for (final w in set) {
      final id = a.id[w];
      if (id < 0) continue; // a basmala
      d.words++;
      d.pages += 1 / a.pageWords[a.page[w] - 1];
      d.hizbs += 1 / a.hizbWords[a.hizb[w] - 1];
      d.juzs += 1 / a.juzWords[a.juz[w] - 1];
      if (_heard[w] == 0) {
        _heard[w] = 1;
        _covered++;
        _juzHeard[a.juz[w] - 1]++;
        _hizbHeard[a.hizb[w] - 1]++;
      }
      perAyah[id] = (perAyah[id] ?? 0) + 1;
    }
    for (final MapEntry(key: id, value: k) in perAyah.entries) {
      if (k == a.length[id]) d.ayahs++;
    }
    return d;
  }
}

/// The ayahs of a Mushaf text, looked up word by word (worked out once per text).
class _Ayahs {
  final Int32List id; // every word's ayah, numbered through the Quran from 0 (-1: a word of a basmala)
  final List<int> length = []; // every ayah's number of words
  final Uint8List juz; // every word's juz
  final Uint16List page; // every word's Mushaf page
  final List<int> juzWords = List.filled(30, 0); // every juz's words (basmalas aside)
  final Uint8List hizb; // every word's hizb
  final List<int> hizbWords = List.filled(60, 0); // every hizb's words (basmalas aside)
  final List<int> pageWords; // every Mushaf page's words (basmalas aside)
  int coverable = 0;

  static final _made = Expando<_Ayahs>();
  static _Ayahs of(QuranIndex index) => _made[index.pages] ??= _Ayahs._(index); // per Mushaf: its own pages

  _Ayahs._(QuranIndex index)
      : id = Int32List(index.length),
        juz = Uint8List(index.length),
        hizb = Uint8List(index.length),
        page = Uint16List.fromList(index.wordPage),
        pageWords = List.filled(index.pageCount, 0) {
    final q = index.q;
    var sura = -1, ayah = -1, j = 1;
    for (var w = 0; w < index.length; w++) {
      hizb[w] = index.hizbOf(w).clamp(1, 60);
      if (q.ayah[w] == 0) {
        id[w] = -1;
        juz[w] = j;
        continue;
      }
      if (q.sura[w] != sura || q.ayah[w] != ayah) {
        sura = q.sura[w];
        ayah = q.ayah[w];
        length.add(0);
        j = index.pageJuz(sura, ayah).$2.clamp(1, 30);
      }
      id[w] = length.length - 1;
      length[length.length - 1]++;
      juz[w] = j;
      juzWords[j - 1]++;
      hizbWords[hizb[w] - 1]++;
      pageWords[index.wordPage[w] - 1]++;
      coverable++;
    }
  }
}
