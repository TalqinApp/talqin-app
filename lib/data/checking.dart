// The reader's time for mistake checking today (GET /v1/me/plan, talqin-api plans.py): everything in the app is free,
// but one computer judges for everyone, so each account has so many minutes of checking a day (an hour; the staff can
// give more, or no limit), again from midnight in Algeria. Asked at sign-in, at each start, back in the app and after
// a checking recitation; the last answer is kept for the next start (with no internet). Not signed in: no checking.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../platform/store.dart';
import 'account.dart';
import 'api.dart';

class Checking extends ChangeNotifier {
  final Account account;
  final Api Function() api; // the API's address can change in the settings
  final Store _store;
  final bool enabled; // false: never asked (the screen tests)

  double? minutesDay; // the day's minutes; null: no limit
  double? minutesLeft; // what is left of them today; null: no limit
  DateTime? resets; // when they come back
  bool known = false; // an answer came (now, or kept from before)

  String? _uid;
  Future<void>? _asking;

  Checking(this.account, this.api, {Store? store, this.enabled = true}) : _store = store ?? Store.app('plan') {
    account.addListener(_follow);
    _follow();
  }

  /// The day's minutes used up (until [resets]); what was used on a day gone by is not counted any more.
  bool get usedUp => minutesLeft != null && minutesLeft! < 0.05 && !(resets?.isBefore(DateTime.now()) ?? false);

  void _follow() {
    final uid = account.uid;
    if (uid == _uid) return;
    _uid = uid;
    _clear();
    notifyListeners();
    if (uid != null) _read(uid).then((_) => refresh());
  }

  void _clear() {
    minutesDay = minutesLeft = null;
    resets = null;
    known = false;
  }

  /// Asks the server again (one at a time).
  Future<void> refresh() => _asking ??= _ask().whenComplete(() => _asking = null);

  Future<void> _ask() async {
    if (!enabled) return;
    final uid = _uid;
    final token = await account.token();
    if (uid == null || token == null) return;
    try {
      final (status, json) = await api().send('GET', '/v1/me/plan', token: token);
      if (status != 200 || json is! Map<String, dynamic> || _uid != uid) return;
      apply(json);
      await _store.write(_name(uid), jsonEncode(json));
    } on Object catch (e) {
      debugPrint('checking time: not asked now ($e)');
    }
  }

  /// GET /v1/me/plan's answer.
  @visibleForTesting
  void apply(Map<String, dynamic> j) {
    minutesDay = ((j['limits'] as Map?)?['minutes_day'] as num?)?.toDouble();
    minutesLeft = ((j['left'] as Map?)?['minutes'] as num?)?.toDouble();
    resets = DateTime.tryParse(j['resets'] as String? ?? '')?.toLocal();
    known = true;
    notifyListeners();
  }

  /// A checking recitation used [seconds]: what is left goes down until the server's next answer.
  void spent(double seconds) {
    if (seconds <= 0 || minutesLeft == null) return;
    minutesLeft = (minutesLeft! - seconds / 60).clamp(0, double.infinity);
    notifyListeners();
  }

  Future<void> _read(String uid) async {
    try {
      final text = await _store.read(_name(uid));
      if (text != null && _uid == uid && !known) apply(jsonDecode(text) as Map<String, dynamic>);
    } on Object catch (e) {
      debugPrint('checking time: could not read ($e)');
    }
  }

  /// The account [uid] was deleted.
  Future<void> forget(String uid) async {
    try {
      await _store.remove(_name(uid));
    } on Object catch (e) {
      debugPrint('checking time: $e');
    }
  }

  String _name(String uid) => '${safeName(uid)}.json';

  @override
  void dispose() {
    account.removeListener(_follow);
    super.dispose();
  }
}
