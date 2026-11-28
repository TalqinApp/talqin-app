// One phone and one browser at a time for each account (talqin-api accounts.py): this device's place. Once signed in,
// the server is asked whether the account's place of this kind (a phone, a browser) is held by another device; if so,
// the reader is asked whether to go on here (the other one is then signed out) or to leave. Signed in elsewhere since,
// the server answers this device "device-replaced": it signs out, and says why. Signing out leaves the place.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;

import 'account.dart';
import 'api.dart';

enum PlaceState {
  none, // signed out, or not known yet (no internet: asked again later)
  checking,
  held, // this device holds the account's place
  asking, // another device holds it: the reader is asked
  replaced, // another device took it: signed out here, the reader is told
}

class DevicePlace extends ChangeNotifier {
  final Account account;
  final Future<(int, Object?)> Function(String method, String token) _send; // GET, POST or DELETE /v1/me/device
  final Future<void> Function() _signOut;
  String? _uid;
  PlaceState state = PlaceState.none;
  String slot = 'phone'; // the place's kind (phone, web), as the server says
  bool busy = false; // taking the place now
  AppLifecycleListener? _life;

  DevicePlace(this.account, this._send, {Future<void> Function()? signOut, bool watch = true})
      : _signOut = signOut ?? account.signOut {
    account.addListener(_follow);
    ThisDevice.onReplaced = replaced;
    // back in the app: asked again when it was not known (no internet before)
    if (watch) _life = AppLifecycleListener(onResume: () => state == PlaceState.none ? check() : null);
    _follow();
  }

  void _set(PlaceState s) {
    if (s == state) return;
    state = s;
    notifyListeners();
  }

  void _follow() {
    final uid = account.uid;
    if (uid == _uid) return;
    _uid = uid;
    if (uid == null) {
      if (state != PlaceState.replaced) _set(PlaceState.none); // replaced: the notice stays until read
      return;
    }
    _set(PlaceState.none); // signed in (again, or as another account): its place asked anew
    unawaited(check());
  }

  /// Asks the server about this device's place: held here, held by another device (the reader is asked), or by none
  /// (taken at once).
  Future<void> check() async {
    final uid = _uid;
    if (uid == null || state == PlaceState.checking || state == PlaceState.asking || state == PlaceState.held) return;
    _set(PlaceState.checking);
    try {
      final token = await account.token();
      if (token == null || _uid != uid) return _set(PlaceState.none);
      final (status, json) = await _send('GET', token);
      if (_uid != uid) return;
      if (status != 200 || json is! Map) return _set(PlaceState.none); // not now: asked again later
      slot = json['slot'] as String? ?? slot;
      if (json['mine'] == true) return _set(PlaceState.held);
      if (json['other'] == true) return _set(PlaceState.asking);
      _set(PlaceState.none);
      await take();
    } on Object catch (e) {
      debugPrint('device: $e');
      if (_uid == uid) _set(PlaceState.none);
    }
  }

  /// Goes on here: this device takes the account's place (the other one is signed out). False when it could not
  /// (no internet: the reader may try again).
  Future<bool> take() async {
    final uid = _uid;
    if (uid == null || busy) return false;
    busy = true;
    notifyListeners();
    try {
      final token = await account.token();
      if (token == null || _uid != uid) return false;
      final (status, _) = await _send('POST', token);
      if (_uid != uid || status != 200) return false;
      _set(PlaceState.held);
      return true;
    } on Object catch (e) {
      debugPrint('device: $e');
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  /// Not here: signed out on this device (the other one keeps the place).
  Future<void> leave() async {
    _set(PlaceState.none);
    await _signOut();
  }

  /// Another device took this one's place (a request answered "device-replaced"): signed out here, and told. Before
  /// the place is known, the server is asked (the reader is then asked whether to go on here).
  void replaced() {
    if (state == PlaceState.held) {
      _set(PlaceState.replaced);
      unawaited(_signOut());
    } else if (state == PlaceState.none) {
      unawaited(check());
    }
  }

  /// The notice of being signed out here was read.
  void dismiss() {
    if (state == PlaceState.replaced) _set(PlaceState.none);
  }

  /// Signing out: this device leaves the place (only when it holds it), so the next device to sign in is not asked.
  Future<void> release() async {
    if (state != PlaceState.held) return;
    try {
      final token = await account.token();
      if (token != null) await _send('DELETE', token).timeout(const Duration(seconds: 5));
    } on Object catch (e) {
      debugPrint('device: release: $e');
    }
  }

  /// For the screen pictures: this state (and kind of place) as if the server said so.
  @visibleForTesting
  void debugState(PlaceState s, {String slot = 'phone'}) {
    this.slot = slot;
    _set(s);
  }

  @override
  void dispose() {
    account.removeListener(_follow);
    if (ThisDevice.onReplaced == replaced) ThisDevice.onReplaced = null;
    _life?.dispose();
    super.dispose();
  }
}
