// The reader's daily wird: a goal for each day (minutes of reciting, pages, ayahs, hizbs or juz; a few to choose
// from, or their own number), its progress from what they recited (stats.dart) or a day they marked done themselves
// (read without the app listening), and a reminder at the time they chose (or by the prayers: salah.dart) on each day
// the wird is not done by then (reminders.dart). For a signed-in reader: kept on the phone for their account. Reminders
// are planned for the next 14 days (by the prayers: up to 30), again whenever something changes (a recitation ends,
// the app opens): so today's goes once the wird is done, and they stop after two weeks (or more) without the app.
import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';

import '../l10n/app_localizations.dart';
import 'account.dart';
import 'activity.dart';
import 'library.dart';
import 'reminders.dart';
import 'salah.dart';
import 'settings.dart';
import 'stats.dart';

enum WirdKind { minutes, pages, ayahs, hizbs, juzs } // kept by name

class WirdGoal {
  final WirdKind kind;
  final int amount;
  const WirdGoal(this.kind, this.amount);

  /// The amounts to choose from (or the reader's own, up to [most]).
  static const choices = {
    WirdKind.minutes: [5, 10, 15, 20, 30, 60],
    WirdKind.pages: [1, 2, 4, 5, 10, 20],
    WirdKind.ayahs: [5, 10, 20, 50, 100, 200],
    WirdKind.hizbs: [1, 2, 3, 4, 5, 10],
    WirdKind.juzs: [1, 2, 3, 5, 10, 15],
  };

  /// The most a day's own goal can be: 10 hours, the whole Mushaf's [pages] or [ayahs], 60 hizbs, 30 juz.
  static int most(WirdKind kind, {required int pages, required int ayahs}) => switch (kind) {
        WirdKind.minutes => 600,
        WirdKind.pages => pages,
        WirdKind.ayahs => ayahs,
        WirdKind.hizbs => 60,
        WirdKind.juzs => 30,
      };

  /// How many days a khatma takes at this goal (pages: of [pages]); null: not told (minutes, ayahs).
  int? khatmaDays(int pages) => switch (kind) {
        WirdKind.pages => (pages / amount).ceil(),
        WirdKind.hizbs => (60 / amount).ceil(),
        WirdKind.juzs => (30 / amount).ceil(),
        _ => null,
      };

  /// How much of it the day [d] holds: minutes, pages, ayahs, hizbs or juz (as pages: each one's share of its words).
  double done(DayTotal d) => switch (kind) {
        WirdKind.minutes => d.seconds / 60,
        WirdKind.pages => d.pages,
        WirdKind.ayahs => d.ayahs.toDouble(),
        WirdKind.hizbs => d.hizbs,
        WirdKind.juzs => d.juzs,
      };

  /// The day's wird is done (pages, hizbs, juz: within a hundredth, the shares of their words added up).
  bool met(DayTotal d) => done(d) >= amount - 0.01;

  /// The day's share of it, up to 1.
  double share(DayTotal d) => (done(d) / amount).clamp(0, 1).toDouble();

  @override
  bool operator ==(Object other) => other is WirdGoal && other.kind == kind && other.amount == amount;

  @override
  int get hashCode => Object.hash(kind, amount);
}

/// When to remind: at [minute] (of the day, on the reader's clock) on each of the next [days] days, but not today when
/// its wird is done or the time has passed.
List<DateTime> reminderTimes(DateTime now, int minute, {required bool todayDone, int days = 14}) => [
      for (var i = 0; i < days; i++)
        if (DateTime(now.year, now.month, now.day + i, minute ~/ 60, minute % 60) case final t
            when i > 0 || (!todayDone && t.isAfter(now)))
          t,
    ];

/// When to remind, the reminder of [kind] on at [minute] of the day: by the prayers when the reader chose so (and a place
/// is known), else at that time (as [reminderTimes]).
List<DateTime> remindTimes(Settings settings, String kind, DateTime now, int minute, {required bool todayDone}) {
  final r = settings.remindSalah(kind), place = settings.prayerPlace;
  if (r == null || place == null) return reminderTimes(now, minute, todayDone: todayDone);
  return salahReminderTimes(now, place, settings.prayerMethod, r, todayDone: todayDone, hanafi: settings.prayerHanafi);
}

class Wird extends ChangeNotifier {
  final Settings settings;
  final Account account;
  final Activity activity;
  final Library library;
  final Reminders reminders;
  String? _uid; // whose wird this is: an account's uid, or [guest]
  WirdGoal? _goal;
  int? _remindAt; // minute of the day (null: no reminder)
  String _planned = ''; // the reminders last planned, not to plan the same again
  int _updated = 0; // when the wird last changed (ms since 1970): of two phones' wirds, the later one is kept
  final Set<String> _marked = {}; // days the reader marked done themselves (the last [_markedDays] kept)
  static const _markedDays = 60;

  static const defaultRemindAt = 20 * 60; // 8 in the evening

  Wird(this.settings, this.account, this.activity, this.library, this.reminders) {
    account.addListener(_follow);
    activity.addListener(_plan);
    library.addListener(_plan);
    settings.addListener(_plan); // the reminders' language
    _follow();
  }

  /// Whose wird it is when not signed in.
  static const guest = 'guest';

  /// A wird can be chosen (signed in or not).
  bool get on => _uid != null;
  WirdGoal? get goal => _goal;
  int? get remindAt => _remindAt;

  set goal(WirdGoal? g) {
    _goal = g;
    if (g == null) _remindAt = null;
    _save();
  }

  set remindAt(int? minute) {
    _remindAt = minute;
    _save();
  }

  /// The statistics the wird is measured with (null until the Mushaf text is there).
  Stats? get stats {
    final index = library.index;
    return on && index != null ? activity.stats(index, library.riwayah) : null;
  }

  /// Today's wird is done (marked done: also before the statistics are there).
  bool get doneToday {
    final st = stats, today = st?.today ?? dayOf(DateTime.now());
    return met(today, st?.day(today) ?? DayTotal(today));
  }

  /// The wird of [day] (its totals [total]) is done: recited, or marked done by the reader.
  bool met(String day, DayTotal total) => _goal != null && (_marked.contains(day) || _goal!.met(total));

  /// [day]'s share of the wird, up to 1 (all of it, marked done).
  double share(String day, DayTotal total) => _marked.contains(day) ? 1 : _goal?.share(total) ?? 0;

  /// [day] was marked done by the reader.
  bool markedOn(String day) => _marked.contains(day);

  /// [day] marked done by the reader (they read without the app listening), or not.
  void mark(String day, bool done) {
    if (done ? !_marked.add(day) : !_marked.remove(day)) return;
    final since = addDays(dayOf(DateTime.now()), -_markedDays);
    _marked.removeWhere((d) => d.compareTo(since) < 0);
    _save();
  }

  void _follow() {
    final uid = account.uid ?? guest;
    if (uid == _uid) return;
    _uid = uid;
    _take(null);
    final saved = _read(uid);
    if (saved != null) _take(saved);
    final theirs = uid == guest ? null : _read(guest);
    if (theirs != null) {
      // signed in: the wird chosen as a guest, when chosen after the account's; the days marked done, all of them
      final marked = {..._marked};
      if ((theirs['updated'] as int? ?? 0) > _updated) _take(theirs);
      _marked.addAll([...marked, for (final d in theirs['marked'] as List? ?? const []) '$d']);
      settings.setWirdOf(uid, jsonEncode(toDoc()));
      settings.setWirdOf(guest, null);
    }
    notifyListeners();
    _plan();
  }

  Map<String, dynamic>? _read(String uid) {
    final saved = settings.wirdOf(uid);
    if (saved == null) return null;
    try {
      return jsonDecode(saved) as Map<String, dynamic>;
    } on Object catch (e) {
      debugPrint('wird: $e');
      return null;
    }
  }

  void _take(Map<String, dynamic>? j) {
    final kind = j?['kind'] as String?;
    final k = kind == null ? null : WirdKind.values.asNameMap()[kind]; // a kind this version does not know: none
    _goal = k == null ? null : WirdGoal(k, j!['amount'] as int);
    _remindAt = _goal == null ? null : j!['remind'] as int?;
    _updated = j?['updated'] as int? ?? 0;
    _marked
      ..clear()
      ..addAll([for (final d in j?['marked'] as List? ?? const []) d as String]);
  }

  /// The wird as kept on the phone and on the server (sync.dart); a stopped one too (so it stops on every phone).
  Map<String, dynamic> toDoc() => {
        'kind': _goal?.kind.name,
        'amount': _goal?.amount,
        'remind': _remindAt,
        'marked': [..._marked]..sort(),
        'updated': _updated,
      };

  /// The server's wird when it changed later than this phone's (sync.dart).
  void applyDoc(Map<String, dynamic> doc) {
    final uid = _uid;
    if (uid == null || (doc['updated'] as int? ?? 0) <= _updated) return;
    _take(doc);
    settings.setWirdOf(uid, jsonEncode(toDoc()));
    notifyListeners();
    _plan();
  }

  void _save() {
    final uid = _uid;
    if (uid == null) return;
    _updated = DateTime.now().millisecondsSinceEpoch;
    settings.setWirdOf(uid, jsonEncode(toDoc()));
    notifyListeners();
    _plan();
  }

  /// The account [uid] was deleted: its wird goes too.
  void forget(String uid) => settings.setWirdOf(uid, null);

  /// Plans the reminders again (the notifications are ready now).
  void replan() {
    _planned = '';
    _plan();
  }

  void _plan() {
    final g = _goal, at = _remindAt;
    if (_uid == null || g == null || at == null) {
      if (_planned.isNotEmpty) reminders.clear();
      _planned = '';
      return;
    }
    final done = doneToday; // asks for the statistics: a long history is added up in the background, then told again
    if (!activity.statsReady) return; // planned then, with today's real totals
    final t = _texts();
    final times = remindTimes(settings, 'wird', DateTime.now(), at, todayDone: done);
    final title = t.wirdTitle, body = t.wirdReminderBody(goalText(t, g)), channel = t.wirdChannel;
    final plan = jsonEncode([for (final x in times) x.toIso8601String(), title, body]);
    if (plan == _planned) return;
    _planned = plan;
    reminders.plan(times, title: title, body: body, channel: channel);
  }

  /// The app's texts in the reader's language, for the reminders (written before they are shown).
  AppLocalizations _texts() {
    final l = settings.locale;
    final known = AppLocalizations.supportedLocales.any((s) => s.languageCode == l.languageCode);
    return lookupAppLocalizations(known ? Locale(l.languageCode) : const Locale('ar'));
  }

  @override
  void dispose() {
    account.removeListener(_follow);
    activity.removeListener(_plan);
    library.removeListener(_plan);
    settings.removeListener(_plan);
    super.dispose();
  }
}

/// A goal as the reader reads it: 10 minutes, 2 pages, 20 ayahs, a hizb, 2 juz.
String goalText(AppLocalizations t, WirdGoal g) => switch (g.kind) {
      WirdKind.minutes => t.wirdMinutes(g.amount),
      WirdKind.pages => t.wirdPages(g.amount),
      WirdKind.ayahs => t.ayahCount(g.amount),
      WirdKind.hizbs => t.wirdHizbs(g.amount),
      WirdKind.juzs => t.wirdJuzs(g.amount),
    };

/// How much of the goal a day holds, as a number (never more than was recited): 6, 1.5.
String doneNumber(WirdGoal g, DayTotal d) {
  final v = g.done(d);
  if (g.kind == WirdKind.minutes || g.kind == WirdKind.ayahs) return '${v.floor()}';
  final r = (v * 10).floor() / 10;
  return r == r.roundToDouble() ? '${r.round()}' : r.toStringAsFixed(1);
}

/// How much of the goal a day holds, as the reader reads it: 6 of 10 minutes.
String progressText(AppLocalizations t, WirdGoal g, DayTotal d) {
  final done = doneNumber(g, d);
  return switch (g.kind) {
    WirdKind.minutes => t.wirdOfMinutes(done, g.amount),
    WirdKind.pages => t.wirdOfPages(done, g.amount),
    WirdKind.ayahs => t.wirdOfAyahs(done, g.amount),
    WirdKind.hizbs => t.wirdOfHizbs(done, g.amount),
    WirdKind.juzs => t.wirdOfJuzs(done, g.amount),
  };
}
