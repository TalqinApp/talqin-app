// The reader's account: signing in with Google, or an email and a password (Firebase Authentication). An email account
// counts once its email is confirmed (the link Firebase sends; the server takes it only then, and only at a known
// provider: email_rules.dart). The app asks for an account from its first start (app.dart); only a phone where it
// cannot sign in goes on without it. Firebase comes from the platform's file (android/app/google-services.json, from
// the Firebase console); without it the app runs signed out. On a computer, Firebase is asked through its web addresses
// instead (desk_auth.dart: _desk).
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../platform/desk.dart';
import 'desk_auth.dart';
import 'desk_user.dart';
import 'firebase_web.dart';

/// Where the reader signs in from (an email and a password: the email screen, with its own steps).
enum SignInWith { google, email }

class Account extends ChangeNotifier {
  bool _available; // Firebase is set up here (not in tests, or on a platform without its file)
  User? _user;
  final DeskAuth? _desk; // a computer's way; null on a phone and in a browser
  (String, String)? _fake; // screen tests: a name and an email, as if signed in
  bool _fakeUnconfirmed = false; // ...with an email account not confirmed yet
  bool busy = false; // signing in, or deleting
  void Function(String uid)? onDeleted; // what is kept for the account on this phone goes with it
  Future<bool> Function()? beforeDelete; // what is kept on the server goes first (false: it could not)
  bool _googleReady = false;
  bool _known; // whether the reader is signed in is known (a browser restores the sign-in a moment after the start)
  StreamSubscription<User?>? _sub;

  Account._(this._available, [this._desk]) : _known = !kIsWeb || !_available {
    if (_desk != null) _desk.onChange = notifyListeners;
    if (!_available || _desk != null) return;
    _user = FirebaseAuth.instance.currentUser;
    // every change of the user (also its name, and its email confirmed once read again), not only signing in and out
    _sub = FirebaseAuth.instance.userChanges().listen((u) {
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
      if (onDesk) {
        final desk = await DeskAuth.create();
        return Account._(desk != null, desk);
      }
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

  /// A computer's, with Firebase answered by the test.
  @visibleForTesting
  Account.desk(DeskAuth desk) : this._(true, desk);

  bool get available => _available;
  DeskUser? get _deskUser => _desk?.user;

  /// Signed in, and an email account's email confirmed.
  bool get signedIn => (_user != null || _deskUser != null || _fake != null) && !needsConfirming;

  /// Signed in with an email and a password whose email is not confirmed yet: the account does not count until then.
  bool get needsConfirming {
    if (_fake != null) return _fakeUnconfirmed;
    if (_deskUser case final u?) return u.password && !u.google && !u.emailVerified;
    return _user != null && _onlyPassword(_user!) && !_user!.emailVerified;
  }

  /// The account has a password (it can be changed; deleting it asks for it).
  bool get withPassword => _deskUser?.password ?? (_user != null && _hasPassword(_user!));
  String? get name => _fake?.$1 ?? _deskUser?.name ?? _user?.displayName;
  String? get email => _fake?.$2 ?? _deskUser?.email ?? _user?.email;
  String? get photo => _deskUser?.photo ?? _user?.photoURL;
  /// The account's id, for what is kept for it; null when signed out, and before an email account's email is
  /// confirmed (nothing is kept for it until then).
  String? get uid => needsConfirming ? null : (_fake != null ? 'debug' : _deskUser?.uid ?? _user?.uid);

  /// Whether [signedIn] can be trusted yet: in a browser, not until Firebase has restored the last sign-in.
  bool get known => _known;

  /// When the account was made.
  DateTime? get joined => _deskUser?.created ?? _user?.metadata.creationTime;

  /// The reader's Firebase ID token, for the server (renewed when old); null when signed out, or before an email
  /// account's email is confirmed (the server would not take it).
  Future<String?> token() async {
    if (_fake != null) return debugToken;
    if (needsConfirming) return null;
    try {
      if (_desk != null) return await _desk.token();
      final u = _user;
      if (u != null && _onlyPassword(u)) {
        // an email confirmed since the last token: that one still says it is not (the server would refuse it)
        final r = await u.getIdTokenResult();
        return r.claims?['email_verified'] == true ? r.token : await u.getIdToken(true);
      }
      return await u?.getIdToken();
    } on Object catch (e) {
      debugPrint('account: token: $e');
      return null;
    }
  }

  /// The token of the account [debugProfile] makes.
  @visibleForTesting
  String debugToken = 'debug';

  /// For the screen pictures: signed in as a name and an email, or signed out (null).
  @visibleForTesting
  set debugProfile((String, String)? p) {
    _fake = p;
    _fakeUnconfirmed = false;
    notifyListeners();
  }

  /// For the screen pictures: signed in with an email account not confirmed yet (null: signed out).
  @visibleForTesting
  set debugUnconfirmed(String? email) {
    _fake = email == null ? null : ('', email);
    _fakeUnconfirmed = email != null;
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

  /// Google's account picker, then Firebase. False when the reader closed it; throws when it failed (an email with an
  /// account from the other way: [otherWay]).
  Future<bool> signIn([SignInWith by = SignInWith.google]) async {
    if (!available || busy || by == SignInWith.email) return false;
    busy = true;
    notifyListeners();
    try {
      if (_desk != null) return await _desk.withGoogle(); // Google's page, in the reader's browser
      if (kIsWeb) {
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

  /// On a computer: the reader is choosing their account in the browser, and would rather not ([waitsForBrowser]).
  void stopWaiting() => _desk?.stopWaiting();

  /// Signing in with Google goes through the browser here: the screen says so, with a way to stop.
  bool get waitsForBrowser => _desk != null;

  Future<AuthCredential> _googleCredential() async {
    await _google();
    final g = await GoogleSignIn.instance.authenticate();
    return GoogleAuthProvider.credential(idToken: g.authentication.idToken);
  }

  /// A new account with an email and a password, its name given, then the link that confirms the email sent (in the
  /// app's [language]). Throws FirebaseAuthException: email-already-in-use, weak-password, invalid-email,
  /// too-many-requests, network-request-failed, operation-not-allowed (email accounts not turned on).
  Future<void> signUpWithEmail({required String name, required String email, required String password, required String language}) =>
      _busyWith(() async {
        if (_desk != null) return _desk.signUp(name, email, password, language);
        final auth = FirebaseAuth.instance;
        await auth.setLanguageCode(language);
        final u = (await auth.createUserWithEmailAndPassword(email: email, password: password)).user!;
        await u.updateDisplayName(name);
        await u.sendEmailVerification();
        await _readAgain();
      });

  /// Signed in with an email and its password ([needsConfirming] when its email is not confirmed yet). Throws
  /// FirebaseAuthException: invalid-credential (a wrong email or password, the same for both), user-disabled,
  /// too-many-requests, network-request-failed.
  Future<void> signInWithEmail({required String email, required String password}) => _busyWith(() async {
        if (_desk != null) return _desk.signIn(email, password);
        await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: password);
        await _readAgain();
      });

  /// The link that confirms the email, sent again (in the app's [language]).
  Future<void> sendConfirmation(String language) async {
    if (_desk != null) return _desk.sendConfirmation(language);
    final u = available ? FirebaseAuth.instance.currentUser : null;
    if (u == null) return;
    await FirebaseAuth.instance.setLanguageCode(language);
    await u.sendEmailVerification();
  }

  /// Whether the email is confirmed now (the link opened, in the mail): asked of Firebase again, and the token renewed
  /// with it for the server.
  Future<bool> checkConfirmed() async {
    if (_desk case final d?) {
      await d.reload();
      if (d.user?.emailVerified ?? false) await d.token(renew: true);
      return d.user?.emailVerified ?? false;
    }
    final u = available ? FirebaseAuth.instance.currentUser : null;
    if (u == null) return false;
    await u.reload();
    final now = FirebaseAuth.instance.currentUser;
    if (now != null && now.emailVerified) await now.getIdToken(true);
    _user = now;
    notifyListeners();
    return now?.emailVerified ?? false;
  }

  /// A link to choose a new password, sent to the email (in the app's [language]) if an account has it: the reader is
  /// told the same either way (no one learns which emails have an account).
  Future<void> sendPasswordReset({required String email, required String language}) async {
    if (!available) return;
    try {
      if (_desk != null) return await _desk.sendReset(email, language);
      final auth = FirebaseAuth.instance;
      await auth.setLanguageCode(language);
      await auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      if (e.code != 'user-not-found') rethrow;
    }
  }

  /// A new password, after the one in use (Firebase wants a recent sign-in for it). Throws FirebaseAuthException:
  /// invalid-credential (the one in use is wrong), weak-password, too-many-requests.
  Future<void> changePassword({required String current, required String next}) => _busyWith(() async {
        if (_desk != null) {
          await _desk.againWithPassword(current);
          return _desk.setPassword(next);
        }
        final u = FirebaseAuth.instance.currentUser;
        if (u == null || u.email == null) return;
        await u.reauthenticateWithCredential(EmailAuthProvider.credential(email: u.email!, password: current));
        await u.updatePassword(next);
      });

  Future<void> _busyWith(Future<void> Function() act) async {
    if (!available || busy) return;
    busy = true;
    notifyListeners();
    try {
      await act();
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  /// The user as Firebase has it now (its name and whether its email is confirmed).
  Future<void> _readAgain() async {
    final u = FirebaseAuth.instance.currentUser;
    try {
      await u?.reload();
    } on Object catch (e) {
      debugPrint('account: read again: $e');
    }
    _user = FirebaseAuth.instance.currentUser;
  }

  static bool _closed(GoogleSignInException e) =>
      e.code == GoogleSignInExceptionCode.canceled || e.code == GoogleSignInExceptionCode.interrupted;

  /// The reader closed the sign-in window in the browser (or opened a second one).
  static bool _popupClosed(FirebaseAuthException e) =>
      (kIsWeb && (e.code == 'popup-closed-by-user' || e.code == 'cancelled-popup-request')) ||
      e.code == 'web-context-canceled' ||
      e.code == 'web-context-cancelled';

  /// The email already has an account from the other way (Google, or an email and a password): signed in that way.
  static bool otherWay(Object e) => e is FirebaseAuthException && e.code == 'account-exists-with-different-credential';

  static bool _withGoogle(User u) => u.providerData.any((p) => p.providerId == GoogleAuthProvider.PROVIDER_ID);
  static bool _hasPassword(User u) => u.providerData.any((p) => p.providerId == EmailAuthProvider.PROVIDER_ID);

  /// An email account without Google's (whose email Google confirmed): signed in again with its password.
  static bool _onlyPassword(User u) => _hasPassword(u) && !_withGoogle(u);

  /// Signed in again the same way, for deleting the account (Firebase wants a recent sign-in): Google, or the password
  /// of an email account ([password] asks the reader for it).
  Future<void> _reauthenticate(User u, Future<String?> Function()? password) async {
    if (_onlyPassword(u)) {
      final p = await password?.call();
      if (p == null || p.isEmpty) throw const _Closed();
      await u.reauthenticateWithCredential(EmailAuthProvider.credential(email: u.email!, password: p));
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
    if (_desk != null) return _desk.signOut();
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
  /// again first (an email account: [password] asks for its password). False when the reader closed it.
  Future<bool> delete({Future<String?> Function()? password}) async {
    if (_desk != null) return _deleteOnDesk(_desk, password);
    final u = available ? FirebaseAuth.instance.currentUser : null;
    if (u == null || busy) return false;
    final uid = u.uid;
    busy = true;
    notifyListeners();
    try {
      // Firebase deletes only after a recent sign-in: asked first, so that nothing is deleted when the reader
      // closes Google's picker; then what the server keeps, then the account
      final last = u.metadata.lastSignInTime;
      if (last == null || DateTime.now().difference(last) > const Duration(minutes: 4)) await _reauthenticate(u, password);
      if (beforeDelete != null && !await beforeDelete!()) throw const ServerKept();
      try {
        await u.delete();
      } on FirebaseAuthException catch (e) {
        if (e.code != 'requires-recent-login') rethrow;
        await _reauthenticate(u, password);
        await u.delete();
      }
      if (!kIsWeb && _withGoogle(u)) {
        try {
          await _google();
          await GoogleSignIn.instance.disconnect(); // the app's access to the Google account goes too
        } on Object catch (e) {
          debugPrint('account: google disconnect: $e');
        }
      }
      onDeleted?.call(uid);
      return true;
    } on _Closed {
      return false;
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

  /// [delete] on a computer, in the same order: the reader signs in again, the server's copy goes, then the account.
  Future<bool> _deleteOnDesk(DeskAuth desk, Future<String?> Function()? password) async {
    final u = desk.user;
    if (u == null || busy) return false;
    busy = true;
    notifyListeners();
    try {
      if (u.google) {
        if (!await desk.againWithGoogle()) return false;
      } else {
        final p = await password?.call();
        if (p == null || p.isEmpty) return false;
        await desk.againWithPassword(p);
      }
      if (beforeDelete != null && !await beforeDelete!()) throw const ServerKept();
      await desk.delete();
      onDeleted?.call(u.uid);
      return true;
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

/// The reader closed the question for their password.
class _Closed implements Exception {
  const _Closed();
}

/// The server could not be reached to delete what it keeps for the account: nothing was deleted.
class ServerKept implements Exception {
  const ServerKept();
}
