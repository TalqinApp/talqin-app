// The reader's account: signing in with Google, or GitHub in a build that has it (Firebase Authentication). The app
// asks for one from its first start (app.dart); only a phone where it cannot sign in goes on without it. Firebase comes
// from the platform's file (android/app/google-services.json, from the Firebase console); without it the app runs
// signed out.
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'firebase_web.dart';

/// GitHub's sign-in, in a build made with `--dart-define=TALQIN_GITHUB=true` (once it is turned on in the Firebase
/// console, with a GitHub OAuth app: README.md).
const githubOn = bool.fromEnvironment('TALQIN_GITHUB');

/// Where the reader signs in from.
enum SignInWith { google, github }

class Account extends ChangeNotifier {
  bool _available; // Firebase is set up here (not in tests, or on a platform without its file)
  User? _user;
  (String, String)? _fake; // screen tests: a name and an email, as if signed in
  bool busy = false; // signing in, or deleting
  void Function(String uid)? onDeleted; // what is kept for the account on this phone goes with it
  Future<bool> Function()? beforeDelete; // what is kept on the server goes first (false: it could not)
  bool _googleReady = false;
  bool _known; // whether the reader is signed in is known (a browser restores the sign-in a moment after the start)
  StreamSubscription<User?>? _sub;

  Account._(this._available) : _known = !kIsWeb || !_available {
    if (!_available) return;
    _user = FirebaseAuth.instance.currentUser;
    _sub = FirebaseAuth.instance.authStateChanges().listen((u) {
      _user = u;
      _known = true;
      notifyListeners();
    });
  }

  /// Never signed in: tests, and screens without Firebase.
  Account.off() : this._(false);

  /// Firebase from the platform's file, or an account that cannot sign in when it is missing.
  static Future<Account> create() async {
    try {
      if (kIsWeb) {
        final options = firebaseWebOptions;
        if (options == null) return Account._(false); // the web build without its settings: no sign-in
        await Firebase.initializeApp(options: options);
      } else {
        await Firebase.initializeApp();
      }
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

  /// Whether [signedIn] can be trusted yet: in a browser, not until Firebase has restored the last sign-in.
  bool get known => _known;

  /// When the account was made.
  DateTime? get joined => _user?.metadata.creationTime;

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

  /// Google's account picker (or GitHub's page), then Firebase. False when the reader closed it; throws when it
  /// failed (an email with an account from the other one: [otherWay]).
  Future<bool> signIn([SignInWith by = SignInWith.google]) async {
    if (!available || busy) return false;
    busy = true;
    notifyListeners();
    try {
      if (by == SignInWith.github) {
        // GitHub's page in a browser tab (a window on the web); its primary email even when it is not public
        final github = GithubAuthProvider()..addScope('user:email');
        await (kIsWeb
            ? FirebaseAuth.instance.signInWithPopup(github)
            : FirebaseAuth.instance.signInWithProvider(github));
      } else if (kIsWeb) {
        await FirebaseAuth.instance.signInWithPopup(GoogleAuthProvider()); // Google's window, in the browser
      } else {
        await FirebaseAuth.instance.signInWithCredential(await _googleCredential());
      }
      return true;
    } on GoogleSignInException catch (e) {
      if (_closed(e)) return false;
      rethrow;
    } on FirebaseAuthException catch (e) {
      if (_popupClosed(e)) return false;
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

  /// The reader closed the sign-in window in the browser (or opened a second one), or GitHub's tab on a phone.
  static bool _popupClosed(FirebaseAuthException e) =>
      (kIsWeb && (e.code == 'popup-closed-by-user' || e.code == 'cancelled-popup-request')) ||
      e.code == 'web-context-canceled' ||
      e.code == 'web-context-cancelled';

  /// The email already has an account from the other way (Google, or GitHub): the reader signs in that way.
  static bool otherWay(Object e) => e is FirebaseAuthException && e.code == 'account-exists-with-different-credential';

  static bool _withGithub(User u) => u.providerData.any((p) => p.providerId == GithubAuthProvider.PROVIDER_ID);

  /// Signed in again the same way, for deleting the account (Firebase wants a recent sign-in): Google, or GitHub;
  /// their window in a browser.
  Future<void> _reauthenticate(User u) async {
    if (_withGithub(u)) {
      final github = GithubAuthProvider()..addScope('user:email');
      await (kIsWeb ? u.reauthenticateWithPopup(github) : u.reauthenticateWithProvider(github));
      return;
    }
    await (kIsWeb
        ? u.reauthenticateWithPopup(GoogleAuthProvider())
        : u.reauthenticateWithCredential(await _googleCredential()));
  }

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
    if (kIsWeb) return;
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
      if (last == null || DateTime.now().difference(last) > const Duration(minutes: 4)) await _reauthenticate(u);
      if (beforeDelete != null && !await beforeDelete!()) throw const ServerKept();
      try {
        await u.delete();
      } on FirebaseAuthException catch (e) {
        if (e.code != 'requires-recent-login') rethrow;
        await _reauthenticate(u);
        await u.delete();
      }
      if (!kIsWeb && !_withGithub(u)) {
        try {
          await _google();
          await GoogleSignIn.instance.disconnect(); // the app's access to the Google account goes too
        } on Object catch (e) {
          debugPrint('account: google disconnect: $e');
        }
      }
      onDeleted?.call(uid);
      return true;
    } on GoogleSignInException catch (e) {
      if (_closed(e)) return false;
      rethrow;
    } on FirebaseAuthException catch (e) {
      if (_popupClosed(e)) return false;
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
