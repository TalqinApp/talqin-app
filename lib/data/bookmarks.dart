// The reader's bookmarks: ayahs and whole pages they marked, to go back to (the Quran page's ayah sheet and its top
// bar), each with a name if they give it one; a page's bookmark can be moved to another page (the place they read to).
// A change is dated, so the newer one wins when two phones' copies meet. Kept on this device for each account
// (bookmarks/<uid>.json) and copied with it to the server (sync.dart, the "bookmarks" document, merged with another
// phone's); a guest's in bookmarks/guest.json, joined to the account's when they sign in (and still theirs when signed
// out).
import 'dart:convert';
import 'dart:io' show Directory;
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../platform/store.dart';
import 'account.dart';

class Bookmark {
  final String id;
  final int word; // the ayah's first word, or the page's
  final bool page; // a whole page (else an ayah)
  final int at; // when it was made, in milliseconds since 1970
  final String? name; // the reader's name for it
  final int up; // when it was last changed (named, moved): [at] until then

  const Bookmark(this.id, this.word, {required this.page, required this.at, this.name, int? up}) : up = up ?? at;

  Map<String, dynamic> toJson() =>
      {'id': id, 'w': word, if (page) 'page': true, 'at': at, if (name != null) 'name': name, if (up != at) 'up': up};

  static Bookmark? fromJson(Object? j) {
    if (j is! Map || j['id'] is! String || j['w'] is! int) return null;
    final at = j['at'] as int? ?? 0;
    return Bookmark(j['id'] as String, j['w'] as int,
        page: j['page'] == true, at: at, name: j['name'] as String?, up: j['up'] as int? ?? at);
  }

  Bookmark changed({int? word, String? name, bool clearName = false}) => Bookmark(id, word ?? this.word,
      page: page, at: at, name: clearName ? null : name ?? this.name, up: DateTime.now().millisecondsSinceEpoch);
}

class Bookmarks extends ChangeNotifier {
  final Account account;
  final Directory? dir; // the tests' folder (else the app's own)
  late final Store _store = dir != null ? Store.at(dir!) : Store.app('bookmarks');
  String? _who; // whose are loaded: an account's uid, or 'guest'
  List<Bookmark> _marks = [];
  Map<String, int> _deleted = {}; // bookmark -> when it was deleted (so another phone's copy does not bring it back)
  Future<void> _loading = Future.value();
  Future<void> _writing = Future.value(); // one write after another

  Bookmarks(this.account, {this.dir}) {
    account.addListener(_follow);
    _follow();
  }

  Future<void> get ready => _loading;

  /// The newest first.
  List<Bookmark> get all => [..._marks]..sort((a, b) => b.at.compareTo(a.at));

  Bookmark? ofAyah(int word) => _marks.where((m) => !m.page && m.word == word).firstOrNull;
  Bookmark? ofPage(int word) => _marks.where((m) => m.page && m.word == word).firstOrNull;

  /// The ayah (or page) starting at [word] marked, or no longer.
  Future<void> toggle(int word, {required bool page}) async {
    await _loading;
    final had = page ? ofPage(word) : ofAyah(word);
    if (had != null) return remove(had.id);
    _marks = [..._marks, Bookmark(_newId(), word, page: page, at: DateTime.now().millisecondsSinceEpoch)];
    await _save();
  }

  /// The reader's name for bookmark [id] (empty: none).
  Future<void> rename(String id, String name) async {
    await _loading;
    final n = name.trim();
    _marks = [for (final m in _marks) m.id == id ? (n.isEmpty ? m.changed(clearName: true) : m.changed(name: n)) : m];
    await _save();
  }

  /// Bookmark [id] now at [word] (a page's: the page read to). Returns where it was, to undo it.
  Future<int?> moveTo(String id, int word) async {
    await _loading;
    final had = _marks.where((m) => m.id == id).firstOrNull;
    if (had == null) return null;
    _marks = [for (final m in _marks) m.id == id ? m.changed(word: word) : m];
    await _save();
    return had.word;
  }

  Future<void> remove(String id) async {
    await _loading;
    _marks = [for (final m in _marks) if (m.id != id) m];
    _deleted = {..._deleted, id: DateTime.now().millisecondsSinceEpoch};
    await _save();
  }

  static String _newId() {
    final r = Random.secure();
    return [for (var i = 0; i < 8; i++) r.nextInt(256).toRadixString(16).padLeft(2, '0')].join();
  }

  void _follow() {
    final who = account.uid ?? 'guest';
    if (who == _who) return;
    _who = who;
    _marks = [];
    _deleted = {};
    notifyListeners();
    _loading = _load(who);
  }

  Future<Map<String, dynamic>?> _read(String who) async {
    try {
      final text = await _store.read(_name(who));
      return text == null ? null : jsonDecode(text) as Map<String, dynamic>;
    } on Object catch (e) {
      debugPrint('bookmarks: could not read: $e');
      return null;
    }
  }

  Future<void> _load(String who) async {
    final mine = await _read(who);
    if (_who != who) return;
    if (mine != null) _take(mine);
    if (who != 'guest') {
      // signed in: what they marked as a guest joins the account's (unless deleted from it since)
      final guest = await _read('guest');
      if (_who != who) return;
      final have = {for (final m in _marks) m.id};
      final more = [
        for (final m in _marksOf(guest))
          if (!have.contains(m.id) && (_deleted[m.id] ?? -1) < m.at) m,
      ];
      if (more.isNotEmpty) {
        _marks = [..._marks, ...more];
        _save(); // written once this load is over (a write waits for it)
      }
    }
    notifyListeners();
  }

  static List<Bookmark> _marksOf(Map<String, dynamic>? doc) =>
      [for (final j in doc?['marks'] as List? ?? const []) ?Bookmark.fromJson(j)];

  void _take(Map<String, dynamic> doc) {
    _marks = _marksOf(doc);
    _deleted = (doc['deleted'] as Map? ?? {}).cast<String, int>();
  }

  /// All of them, as kept here and on the server (sync.dart).
  Map<String, dynamic> toDoc() => {'marks': [for (final m in _marks) m.toJson()], 'deleted': _deleted};

  /// What the server had, merged with this phone's (sync.dart): kept as this phone's.
  Future<void> applyDoc(Map<String, dynamic> doc) async {
    await _loading;
    if (_who == null || _who == 'guest') return;
    _take(doc);
    await _save();
  }

  Future<void> _save() {
    notifyListeners();
    return _writing = _writing.then((_) => _write());
  }

  Future<void> _write() async {
    await _loading; // never over bookmarks not read yet
    final who = _who;
    if (who == null) return;
    try {
      await _store.write(_name(who), jsonEncode(toDoc()));
    } on Object catch (e) {
      debugPrint('bookmarks: could not keep: $e');
    }
  }

  String _name(String who) => '${safeName(who)}.json';

  /// The account [uid] was deleted: its bookmarks on this phone go too.
  Future<void> forget(String uid) async {
    try {
      await _store.remove(_name(uid));
    } on Object catch (e) {
      debugPrint('bookmarks: could not delete: $e');
    }
    if (_who == uid) {
      _marks = [];
      _deleted = {};
      notifyListeners();
    }
  }

  @override
  void dispose() {
    account.removeListener(_follow);
    super.dispose();
  }
}

/// Two copies of the bookmarks (this phone's and the server's) as one: those of both, unless deleted after they were
/// made; a bookmark in both as it was last changed.
Map<String, dynamic> mergeBookmarkDocs(Map<String, dynamic> a, Map<String, dynamic>? b) {
  final deleted = <String, int>{};
  for (final d in [a['deleted'], b?['deleted']]) {
    for (final e in (d as Map? ?? const {}).entries) {
      deleted[e.key as String] = max(deleted[e.key] ?? 0, e.value as int);
    }
  }
  final marks = <String, Bookmark>{};
  for (final m in [...Bookmarks._marksOf(a), ...Bookmarks._marksOf(b)]) {
    if ((deleted[m.id] ?? -1) >= m.at) continue;
    final had = marks[m.id];
    if (had == null || m.up >= had.up) marks[m.id] = m;
  }
  return {'marks': [for (final m in marks.values) m.toJson()], 'deleted': deleted};
}
