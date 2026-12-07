// The reader's notifications inside the app (the bell at the bottom of the dashboard): a badge earned, a level
// reached, a newer version, their plan ending soon. Kept on this phone; each told once (a hidden one is not told
// again); new until the notifications page is opened (the bell's number), and standing out there until it is opened
// itself (a tap).
import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'settings.dart';
import 'updates.dart' show isNewer;

enum NoticeKind { badge, level, update, planEnds }

class Notice {
  final NoticeKind kind;
  final String value; // the badge's id, the level, the version, or the plan and its last day (pro|2027-01-31)
  final String? uid; // the account it is for (null: this phone)
  final int at; // when it came (ms)
  final bool read; // seen on the notifications page (the bell's number no longer counts it)
  final bool opened; // tapped there: no longer standing out
  final String? link; // a newer version's store page
  const Notice(this.kind, this.value,
      {this.uid, required this.at, this.read = false, this.opened = false, this.link});

  /// What it tells (one notice for each): badge:first_lesson, level:5, update:1.4.0, planEnds:pro|2027-01-31 (launch|… for the launch's gift).
  String get id => '${kind.name}:$value';
  String get _key => '${uid ?? ''}/$id';

  Notice get asRead => Notice(kind, value, uid: uid, at: at, read: true, opened: opened, link: link);
  Notice get asOpened => Notice(kind, value, uid: uid, at: at, read: true, opened: true, link: link);

  Map<String, dynamic> toJson() =>
      {'k': kind.name, 'v': value, 'u': ?uid, 'at': at, if (read) 'read': true, 'o': opened, 'l': ?link};

  static Notice? of(Object? j) {
    if (j is! Map || j['v'] is! String || j['at'] is! int) return null;
    final kind = NoticeKind.values.where((k) => k.name == j['k']).firstOrNull;
    if (kind == null) return null;
    final read = j['read'] == true;
    return Notice(kind, j['v'] as String,
        uid: j['u'] as String?,
        at: j['at'] as int,
        read: read,
        // kept before "opened" was (1.4.0+3025): one seen then stood out no more
        opened: j['o'] == true || (read && !j.containsKey('o')),
        link: j['l'] as String?);
  }
}

class Inbox extends ChangeNotifier {
  final Settings settings;
  static const _max = 100, _maxTold = 2000;

  List<Notice> _all = [];
  Set<String> _told = {}; // every notice told (the hidden ones too), so none comes twice
  Map<String, ({int since, int level})> _accounts = {}; // each account's first look here, and the level last told
  String? _uid;

  Inbox(this.settings) {
    _read();
  }

  /// The notices for this phone and the signed-in account, the latest first.
  List<Notice> get notices =>
      [for (final n in _all) if (n.uid == null || n.uid == _uid) n]..sort((a, b) => b.at.compareTo(a.at));

  int get unread => notices.where((n) => !n.read).length;

  /// The signed-in account (null: none): its notices show.
  set uid(String? v) {
    if (v == _uid) return;
    _uid = v;
    notifyListeners();
  }

  /// [n], unless told before.
  bool tell(Notice n) {
    if (_told.contains(n._key)) return false;
    _told.add(n._key);
    _all.add(n);
    if (_all.length > _max) {
      _all.sort((a, b) => b.at.compareTo(a.at));
      _all = _all.take(_max).toList();
    }
    _save();
    return true;
  }

  /// The reader's [badges] (each with when it was earned, ms) and [level] as their stores have them now. Told: the
  /// badges earned since the account was first seen here (a new phone does not tell the old ones the account brings),
  /// and a level above the last one told. [settled]: the account's copy came, so [level] is theirs (the first level is
  /// only noted then).
  void achievements(String uid, Map<String, int> badges, int level, {required bool settled, DateTime? now}) {
    final t = now ?? DateTime.now(), ms = t.millisecondsSinceEpoch;
    final first = _accounts[uid] == null;
    var a = _accounts[uid] ?? (since: ms, level: 0);
    final from = DateTime.fromMillisecondsSinceEpoch(a.since);
    final sinceDay = DateTime(from.year, from.month, from.day).millisecondsSinceEpoch; // a badge's time: its day
    var changed = first;
    for (final e in badges.entries) {
      final key = '$uid/${NoticeKind.badge.name}:${e.key}';
      if (_told.contains(key)) continue;
      if (e.value >= sinceDay) {
        tell(Notice(NoticeKind.badge, e.key, uid: uid, at: ms));
      } else {
        _told.add(key); // earned before: not told, now or later
        changed = true;
      }
    }
    if (a.level == 0) {
      if (settled) {
        a = (since: a.since, level: level);
        changed = true;
      }
    } else if (level > a.level) {
      tell(Notice(NoticeKind.level, '$level', uid: uid, at: ms));
      a = (since: a.since, level: level);
      changed = true;
    }
    _accounts[uid] = a;
    if (changed) _save();
  }

  /// A newer version than [current] (the app's), with its store page: told once; those the app has reached go.
  void release(String? version, String current, {String? link, DateTime? now}) {
    final before = _all.length;
    _all.removeWhere((n) => n.kind == NoticeKind.update && !isNewer(n.value, current));
    if (version != null && isNewer(version, current)) {
      tell(Notice(NoticeKind.update, version, at: (now ?? DateTime.now()).millisecondsSinceEpoch, link: link));
    } else if (_all.length != before) {
      _save();
    }
  }

  /// The reader's [plan] ends on [day] (yyyy-mm-dd): told once for that day.
  void planEnds(String uid, String plan, String day, {DateTime? now}) =>
      tell(Notice(NoticeKind.planEnds, '$plan|$day', uid: uid, at: (now ?? DateTime.now()).millisecondsSinceEpoch));

  /// The notifications page was seen: none is new any more.
  void markRead() {
    if (unread == 0) return;
    _all = [for (final n in _all) n.uid == null || n.uid == _uid ? n.asRead : n];
    _save();
  }

  /// A notice tapped (opened): it no longer stands out.
  void open(Notice n) {
    final i = _all.indexWhere((m) => m._key == n._key);
    if (i < 0 || _all[i].opened) return;
    _all[i] = _all[i].asOpened;
    _save();
  }

  void hide(Notice n) {
    _all.removeWhere((m) => m._key == n._key);
    _save();
  }

  /// Every notice shown; returns them (to bring them back).
  List<Notice> hideAll() {
    final gone = notices;
    final keys = {for (final n in gone) n._key};
    _all.removeWhere((n) => keys.contains(n._key));
    _save();
    return gone;
  }

  /// Hidden notices back (an undo).
  void restore(List<Notice> ns) {
    final have = {for (final n in _all) n._key};
    _all.addAll(ns.where((n) => !have.contains(n._key)));
    _save();
  }

  /// The account was deleted: its notices go from this phone.
  void forget(String uid) {
    _all.removeWhere((n) => n.uid == uid);
    _told.removeWhere((k) => k.startsWith('$uid/'));
    _accounts.remove(uid);
    _save();
  }

  void _read() {
    final text = settings.inbox;
    if (text == null) return;
    try {
      final j = jsonDecode(text) as Map<String, dynamic>;
      _all = [for (final n in j['notices'] as List? ?? const []) ?Notice.of(n)];
      _told = {for (final k in j['told'] as List? ?? const []) if (k is String) k};
      _accounts = {
        for (final e in (j['accounts'] as Map? ?? const {}).entries)
          if (e.value is Map && e.value['since'] is int)
            '${e.key}': (since: e.value['since'] as int, level: e.value['level'] as int? ?? 0),
      };
    } on Object catch (e) {
      debugPrint('inbox: not read ($e)');
    }
  }

  void _save() {
    if (_told.length > _maxTold) _told = _told.skip(_told.length - _maxTold).toSet();
    settings.inbox = jsonEncode({
      'notices': [for (final n in _all) n.toJson()],
      'told': [..._told],
      'accounts': {for (final e in _accounts.entries) e.key: {'since': e.value.since, 'level': e.value.level}},
    });
    notifyListeners();
  }
}
