// The reader's account: signing in with Google (Firebase Authentication), only so their own progress can be kept
// (memorization plans, the daily wird, statistics). Guests use everything else. Firebase comes from the platform's
// file (android/app/google-services.json, from the Firebase console); without it the app runs signed out.
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class Account extends ChangeNotifier {
  bool _available; // Firebase is set up here (not in tests, or on a platform without its file)
  User? _user;
  (String, String)? _fake; // screen tests: a name and an email, as if signed in
  bool busy = false; // signing in, or deleting
  void Function(String uid)? onDeleted; // what is kept for the account on this phone goes with it
  Future<bool> Function()? beforeDelete; // what is kept on the server goes first (false: it could not)
  bool _googleReady = false;
  StreamSubscription<User?>? _sub;

  Account._(this._available) {
    if (!_available) return;
    _user = FirebaseAuth.instance.currentUser;
    _sub = FirebaseAuth.instance.authStateChanges().listen((u) {
      _user = u;
      notifyListeners();
    });
  }

  /// Never signed in: tests, and screens without Firebase.
  Account.off() : this._(false);

  /// Firebase from the platform's file, or an account that cannot sign in when it is missing.
  static Future<Account> create() async {
    try {
      await Firebase.initializeApp();
      return Account._(true);
    } on Object catch (e) {
      debugPrint('account: no Firebase here ($e)');
      return Account._(false);
    }
  }

  bool get available => _available;
  bool get signedIn => _user != null || _fake != null;
  String? get name => _fake?.$1 ?? _user?.displayName;
  String? get email => _fake?.$2 ?? _user?.email;
  String? get photo => _user?.photoURL;
  String? get uid => _fake != null ? 'debug' : _user?.uid;

  /// The reader's Firebase ID token, for the server (renewed when old); null when signed out.
  Future<String?> token() async {
    if (_fake != null) return 'debug';
    try {
      return await _user?.getIdToken();
    } on Object catch (e) {
      debugPrint('account: token: $e');
      return null;
    }
  }

  /// For the screen pictures: signed in as a name and an email, or signed out (null).
  @visibleForTesting
  set debugProfile((String, String)? p) {
    _fake = p;
    notifyListeners();
  }

  /// For the screen pictures: the sign-in button shows, though nothing is behind it.
  @visibleForTesting
  set debugAvailable(bool on) {
    _available = on;
    notifyListeners();
  }

  Future<void> _google() async {
    if (_googleReady) return;
    await GoogleSignIn.instance.initialize(); // the web client's id comes from google-services.json
    _googleReady = true;
  }

  /// Google's account picker, then Firebase. False when the reader closed the picker; throws when it failed.
  Future<bool> signIn() async {
    if (!available || busy) return false;
    busy = true;
    notifyListeners();
    try {
      await FirebaseAuth.instance.signInWithCredential(await _googleCredential());
      return true;
    } on GoogleSignInException catch (e) {
      if (_closed(e)) return false;
      rethrow;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<AuthCredential> _googleCredential() async {
    await _google();
    final g = await GoogleSignIn.instance.authenticate();
    return GoogleAuthProvider.credential(idToken: g.authentication.idToken);
  }

  static bool _closed(GoogleSignInException e) =>
      e.code == GoogleSignInExceptionCode.canceled || e.code == GoogleSignInExceptionCode.interrupted;

  /// What went wrong, in a word, for the message the reader sees (and can tell us).
  static String reason(Object e) => switch (e) {
        ServerKept() => 'server',
        GoogleSignInException(:final code) => code.name,
        FirebaseException(:final code) => code,
        _ => e.runtimeType.toString(),
      };

  Future<void> signOut() async {
    if (!available) return;
    await FirebaseAuth.instance.signOut();
    try {
      await _google();
      await GoogleSignIn.instance.signOut();
    } on Object catch (e) {
      debugPrint('account: google sign-out: $e');
    }
  }

  /// Deletes the account. Firebase wants a recent sign-in for that: when the last one is old, Google's picker shows
  /// again first. False when the reader closed it.
  Future<bool> delete() async {
    final u = available ? FirebaseAuth.instance.currentUser : null;
    if (u == null || busy) return false;
    final uid = u.uid;
    busy = true;
    notifyListeners();
    try {
      // Firebase deletes only after a recent sign-in: asked first, so that nothing is deleted when the reader
      // closes Google's picker; then what the server keeps, then the account
      final last = u.metadata.lastSignInTime;
      if (last == null || DateTime.now().difference(last) > const Duration(minutes: 4)) {
        await u.reauthenticateWithCredential(await _googleCredential());
      }
      if (beforeDelete != null && !await beforeDelete!()) throw const ServerKept();
      try {
        await u.delete();
      } on FirebaseAuthException catch (e) {
        if (e.code != 'requires-recent-login') rethrow;
        await u.reauthenticateWithCredential(await _googleCredential());
        await u.delete();
      }
      try {
        await _google();
        await GoogleSignIn.instance.disconnect(); // the app's access to the Google account goes too
      } on Object catch (e) {
        debugPrint('account: google disconnect: $e');
      }
      onDeleted?.call(uid);
      return true;
    } on GoogleSignInException catch (e) {
      if (_closed(e)) return false;
      rethrow;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

/// The server could not be reached to delete what it keeps for the account: nothing was deleted.
class ServerKept implements Exception {
  const ServerKept();
}
