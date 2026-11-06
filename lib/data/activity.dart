// The reader's recitations, kept on the phone for their account: when, for how long, and which words. The
// statistics (stats.dart) are worked out from them. Kept only while signed in (guests have no statistics), one file
// per account: activity/<uid>.jsonl, one line per recitation, so a line is only ever added. Deleting the account
// deletes its file.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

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

  const Session(
      {required this.id,
      required this.day,
      required this.at,
      required this.riwayah,
      required this.mode,
      required this.seconds,
      required this.words});

  /// A recitation that started at [began], of [words] (in any order).
  factory Session.of(DateTime began, String mode, String riwayah, double seconds, Iterable<int> words) {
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
      );
    } on Object {
      return null;
    }
  }
}

class Activity extends ChangeNotifier {
  final Account account;
  final Directory? dir; // the tests' folder (else the app's own)
  String? _uid; // whose recitations are loaded (null: signed out)
  List<Session> _sessions = const [];
  Future<void> _loading = Future.value();
  int _version = 0; // goes up with every change, for the statistics worked out from them
  (int, String, QuranIndex, String)? _statsOf;
  Stats? _stats;

  Activity(this.account, {this.dir}) {
    account.addListener(_follow);
    _follow();
  }

  /// Signed in: recitations are kept.
  bool get on => _uid != null;

  /// The signed-in reader's recitations are read from the phone.
  Future<void> get ready => _loading;

  /// The signed-in reader's recitations, oldest first.
  List<Session> get sessions => _sessions;

  /// The statistics for the Mushaf text [index] of [riwayah], as of [now] (worked out again only after a change).
  Stats stats(QuranIndex index, String riwayah, {DateTime? now}) {
    final t = now ?? DateTime.now();
    final key = (_version, dayOf(t), index, riwayah);
    if (_stats == null || _statsOf != key) {
      _stats = Stats.of(_sessions, index, riwayah, t);
      _statsOf = key;
    }
    return _stats!;
  }

  void _follow() {
    final uid = account.uid;
    if (uid == _uid) return;
    _uid = uid;
    _sessions = const [];
    _version++;
    notifyListeners();
    if (uid != null) _loading = _load(uid);
  }

  Future<void> _load(String uid) async {
    final list = <Session>[];
    try {
      final f = await _file(uid);
      if (await f.exists()) {
        for (final line in await f.readAsLines()) {
          if (line.trim().isEmpty) continue;
          try {
            if (Session.fromJson(jsonDecode(line)) case final s?) list.add(s);
          } on FormatException {
            // a line cut short: the others are fine
          }
        }
      }
    } on Object catch (e) {
      debugPrint('activity: could not read: $e');
    }
    if (_uid != uid) return; // signed out, or in as someone else, meanwhile
    _sessions = [...list, ..._sessions]; // any added while reading come after
    _version++;
    notifyListeners();
  }

  /// A recitation ended: kept when signed in.
  Future<void> add(Session s) async {
    final uid = _uid;
    if (uid == null) return;
    await _loading;
    if (_uid != uid) return;
    _sessions = [..._sessions, s];
    _version++;
    notifyListeners();
    try {
      final f = await _file(uid);
      await f.parent.create(recursive: true);
      await f.writeAsString('${jsonEncode(s.toJson())}\n', mode: FileMode.append, flush: true);
    } on Object catch (e) {
      debugPrint('activity: could not keep a recitation: $e');
    }
  }

  /// Recitations from the server (made on another phone): kept, those this phone does not have. How many were new.
  Future<int> addAll(Iterable<Session> more) async {
    final uid = _uid;
    if (uid == null) return 0;
    await _loading;
    if (_uid != uid) return 0;
    final have = {for (final s in _sessions) s.id};
    final fresh = [for (final s in more) if (have.add(s.id)) s];
    if (fresh.isEmpty) return 0;
    _sessions = [..._sessions, ...fresh];
    _version++;
    notifyListeners();
    try {
      final f = await _file(uid);
      await f.parent.create(recursive: true);
      await f.writeAsString([for (final s in fresh) '${jsonEncode(s.toJson())}\n'].join(), mode: FileMode.append, flush: true);
    } on Object catch (e) {
      debugPrint('activity: could not keep recitations: $e');
    }
    return fresh.length;
  }

  /// The account [uid] was deleted: its recitations on this phone go too.
  Future<void> forget(String uid) async {
    try {
      final f = await _file(uid);
      if (await f.exists()) await f.delete();
    } on Object catch (e) {
      debugPrint('activity: could not delete: $e');
    }
    if (_uid == uid) {
      _sessions = const [];
      _version++;
      notifyListeners();
    }
  }

  Future<File> _file(String uid) async {
    final folder = dir ?? Directory('${(await getApplicationSupportDirectory()).path}/activity');
    return File('${folder.path}/${uid.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_')}.jsonl');
  }

  @override
  void dispose() {
    account.removeListener(_follow);
    super.dispose();
  }
}
