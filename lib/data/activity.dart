// The reader's recitations, kept on the device: when, for how long, and which words. The statistics (stats.dart) are
// added up from them: a new recitation counts its day again, not the whole history, and a long history is first added
// up in the background, so the screen never stops for it. One file per account, activity/<uid>.jsonl, one line per
// recitation, so a line is only ever added; a guest's in activity/guest.jsonl, joined to the account's when they sign
// in. A guest's file kept small: past [Activity.packOver] bytes, the days older than [Activity.packAfter] become one
// line each (the same statistics). Deleting the account deletes its file.
import 'dart:convert';
import 'dart:io' show Directory;
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../platform/store.dart';
import 'account.dart';
import 'library.dart';
import 'stats.dart';

/// One recitation, from the microphone on to off.
class Session {
  final String id; // random: the same recitation is never counted twice (when copied to a server later)
  final String day; // the reader's day when it started: 2026-11-06
  final int at; // when it started, in milliseconds since 1970 (UTC)
  final String riwayah; // the words below are numbered in its Mushaf text
  final String mode; // follow | memorize
  final double seconds; // reciting time: the phrases heard and the short pauses between them
  final List<(int, int)> words; // the words recited, as ranges (first, last), in order
  final String? followed; // device | server: who followed it (null: not said, older apps)

  const Session(
      {required this.id,
      required this.day,
      required this.at,
      required this.riwayah,
      required this.mode,
      required this.seconds,
      required this.words,
      this.followed});

  /// A recitation that started at [began], of [words] (in any order), followed by [followed] (device, server).
  factory Session.of(DateTime began, String mode, String riwayah, double seconds, Iterable<int> words,
      {String? followed}) {
    final sorted = words.toSet().toList()..sort();
    final ranges = <(int, int)>[];
    for (final w in sorted) {
      if (ranges.isNotEmpty && ranges.last.$2 == w - 1) {
        ranges.last = (ranges.last.$1, w);
      } else {
        ranges.add((w, w));
      }
    }
    final r = Random.secure();
    return Session(
      id: [for (var i = 0; i < 16; i++) r.nextInt(256).toRadixString(16).padLeft(2, '0')].join(),
      day: dayOf(began),
      at: began.toUtc().millisecondsSinceEpoch,
      riwayah: riwayah,
      mode: mode,
      seconds: seconds,
      words: ranges,
      followed: followed,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'day': day,
        'at': at,
        'r': riwayah,
        'm': mode,
        's': (seconds * 10).round() / 10,
        'w': [for (final (a, b) in words) [a, b]],
        if (followed != null) 'f': followed,
      };

  /// null when the line is not a recitation (a line cut short when the phone died while writing it).
  static Session? fromJson(Object? j) {
    if (j is! Map) return null;
    try {
      return Session(
        id: j['id'] as String,
        day: j['day'] as String,
        at: j['at'] as int,
        riwayah: j['r'] as String,
        mode: j['m'] as String,
        seconds: (j['s'] as num).toDouble(),
        words: [for (final x in j['w'] as List) ((x as List)[0] as int, x[1] as int)],
        followed: j['f'] as String?,
      );
    } on Object {
      return null;
    }
  }
}

class Activity extends ChangeNotifier {
  final Account account;
  final Directory? dir; // the tests' folder (else the app's own)
  late final Store _store = dir != null ? Store.at(dir!) : Store.app('activity');
  String? _uid; // whose recitations are loaded: an account's uid, or [guest]
  List<Session> _sessions = const [];
  Future<void> _loading = Future.value();
  String? _loaded; // whose recitations have been read
  int _version = 0; // goes up with every change, for the statistics worked out from them
  (int, String, PageMap, String)? _statsOf; // the Mushaf's pages (its text, and the Mushaf being read)
  Stats? _stats;
  int _list = 0; // goes up when [_sessions] is another list (another account, read from the phone), not just grown
  Tally? _tally; // [_sessions] added up, for _tallyOf's list, Mushaf text and riwayah
  (int, PageMap, String)? _tallyOf;
  (int, PageMap, String)? _making; // ...being added up in the background

  /// Up to this many words recited in all, a history is added up at once (a few tens of milliseconds on a slow
  /// phone); a longer one in the background, its statistics empty for that moment.
  static const atOnce = 40000;

  /// Whose recitations they are when not signed in.
  static const guest = 'guest';

  /// A guest's file this big (about 8,000 recitations) is packed: each day older than [packAfter] days one line.
  static const packOver = 1 << 20;
  static const packAfter = 90;

  Activity(this.account, {this.dir}) {
    account.addListener(_follow);
    _follow();
  }

  /// Recitations are kept (signed in or not).
  bool get on => _uid != null;

  /// The reader's recitations are read from the device.
  Future<void> get ready => _loading;
  bool get loaded => _uid != null && _loaded == _uid;

  /// The reader's recitations, oldest first.
  List<Session> get sessions => _sessions;

  /// The statistics for the Mushaf text [index] of [riwayah], as of [now] (worked out again only after a change).
  /// Empty while a long history is being added up in the background: listeners are told once it is there.
  Stats stats(QuranIndex index, String riwayah, {DateTime? now}) {
    final t = now ?? DateTime.now();
    final key = (_version, dayOf(t), index.pages, riwayah);
    if (_stats == null || _statsOf != key) {
      _stats = _tallyFor(index, riwayah)?.stats(t) ?? Stats.of(const [], index, riwayah, t);
      _statsOf = key;
    }
    return _stats!;
  }

  /// The statistics are there (not being added up in the background).
  bool get statsReady => _making == null;

  /// The recitations added up, the new ones too; null while a long history is added up in the background.
  Tally? _tallyFor(QuranIndex index, String riwayah) {
    final key = (_list, index.pages, riwayah);
    final t = _tally;
    if (t != null && _tallyOf == key) return t..catchUp(_sessions);
    if (_making == key) return null;
    var words = 0;
    for (final s in _sessions) {
      for (final (w0, w1) in s.words) {
        words += w1 - w0 + 1;
      }
    }
    if (words <= atOnce) {
      _making = null;
      _tallyOf = key;
      return _tally = Tally.of(_sessions, index, riwayah);
    }
    _make(key, index, riwayah);
    return null;
  }

  Future<void> _make((int, PageMap, String) key, QuranIndex index, String riwayah) async {
    _making = key;
    final list = _sessions;
    Tally t;
    try {
      t = await Tally.inBackground(list, index, riwayah);
    } on Object catch (e) {
      debugPrint('activity: added up here instead ($e)');
      t = Tally.of(list, index, riwayah);
    }
    if (_making != key) return; // another history meanwhile: its own is on its way
    _making = null;
    if (key.$1 != _list) return; // another list now (signed out, or read again): added up when asked
    _tally = t;
    _tallyOf = key;
    _version++; // the statistics are there: worked out again
    notifyListeners();
  }

  void _follow() {
    final uid = account.uid ?? guest;
    if (uid == _uid) return;
    _uid = uid;
    _loaded = null;
    _sessions = const [];
    _list++;
    _version++;
    notifyListeners();
    _loading = _load(uid);
  }

  Future<List<Session>> _read(String uid) async {
    final list = <Session>[];
    try {
      final text = await _store.read(_name(uid)) ?? '';
      for (final line in text.split('\n')) {
        if (line.trim().isEmpty) continue;
        try {
          if (Session.fromJson(jsonDecode(line)) case final s?) list.add(s);
        } on FormatException {
          // a line cut short: the others are fine
        }
      }
      if (uid == guest && text.length > packOver) {
        final packed = packSessions(list, addDays(dayOf(DateTime.now()), -packAfter));
        await _store.write(_name(uid), [for (final s in packed) '${jsonEncode(s.toJson())}\n'].join());
        return packed;
      }
    } on Object catch (e) {
      debugPrint('activity: could not read: $e');
    }
    return list;
  }

  Future<void> _load(String uid) async {
    final list = await _read(uid);
    if (_uid != uid) return; // signed out, or in as someone else, meanwhile
    if (uid != guest) {
      // signed in: what they recited as a guest joins the account's, and the guest's file goes
      final theirs = await _read(guest);
      if (_uid != uid) return;
      if (theirs.isNotEmpty) {
        final have = {for (final s in list) s.id};
        final more = [for (final s in theirs) if (have.add(s.id)) s];
        try {
          if (more.isNotEmpty) await _store.append(_name(uid), [for (final s in more) '${jsonEncode(s.toJson())}\n'].join());
          await _store.remove(_name(guest));
        } on Object catch (e) {
          debugPrint('activity: could not join the guest\'s: $e');
        }
        if (_uid != uid) return;
        list.addAll(more);
      }
    }
    _sessions = [...list, ..._sessions]; // any added while reading come after
    _loaded = uid;
    _list++;
    _version++;
    notifyListeners();
  }

  /// A recitation ended: kept.
  Future<void> add(Session s) async {
    final uid = _uid;
    if (uid == null) return;
    await _loading;
    if (_uid != uid) return;
    _sessions = [..._sessions, s];
    _version++;
    notifyListeners();
    try {
      await _store.append(_name(uid), '${jsonEncode(s.toJson())}\n');
    } on Object catch (e) {
      debugPrint('activity: could not keep a recitation: $e');
    }
  }

  /// Recitations from the server (made on another phone): kept, those this phone does not have. How many were new.
  /// [forUid]: the account they are of (another one signed in meanwhile, or none: not kept).
  Future<int> addAll(Iterable<Session> more, {String? forUid}) async {
    final uid = _uid;
    if (uid == null || (forUid != null && uid != forUid)) return 0;
    await _loading;
    if (_uid != uid) return 0;
    final have = {for (final s in _sessions) s.id};
    final fresh = [for (final s in more) if (have.add(s.id)) s];
    if (fresh.isEmpty) return 0;
    _sessions = [..._sessions, ...fresh];
    _version++;
    notifyListeners();
    try {
      await _store.append(_name(uid), [for (final s in fresh) '${jsonEncode(s.toJson())}\n'].join());
    } on Object catch (e) {
      debugPrint('activity: could not keep recitations: $e');
    }
    return fresh.length;
  }

  /// The account [uid] was deleted: its recitations on this phone go too.
  Future<void> forget(String uid) async {
    try {
      await _store.remove(_name(uid));
    } on Object catch (e) {
      debugPrint('activity: could not delete: $e');
    }
    if (_uid == uid) {
      _sessions = const [];
      _list++;
      _version++;
      notifyListeners();
    }
  }

  String _name(String uid) => '${safeName(uid)}.jsonl';

  @override
  void dispose() {
    account.removeListener(_follow);
    super.dispose();
  }
}

/// [list] with the recitations of each day before [before] (of each riwayah) as one: their seconds added up, their
/// words together, the first one's id and time. A day's statistics come out the same (stats.dart adds up a day so).
List<Session> packSessions(List<Session> list, String before) {
  final out = <Session>[];
  final at = <String, int>{}; // a day and riwayah -> its recitation's place in [out]
  for (final s in list) {
    final key = '${s.day} ${s.riwayah}';
    final i = at[key];
    if (s.day.compareTo(before) >= 0) {
      out.add(s);
    } else if (i == null) {
      at[key] = out.length;
      out.add(s);
    } else {
      final p = out[i];
      final ranges = [...p.words, ...s.words]..sort((a, b) => a.$1.compareTo(b.$1));
      final words = <(int, int)>[];
      for (final r in ranges) {
        if (words.isNotEmpty && r.$1 <= words.last.$2 + 1) {
          words.last = (words.last.$1, max(words.last.$2, r.$2));
        } else {
          words.add(r);
        }
      }
      out[i] = Session(
          id: p.id,
          day: p.day,
          at: p.at,
          riwayah: p.riwayah,
          mode: p.mode,
          seconds: p.seconds + s.seconds,
          words: words,
          followed: p.followed);
    }
  }
  return out;
}
