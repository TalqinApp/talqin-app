// The signed-in reader on a computer (desk_auth.dart): what Firebase says of their account, kept between starts.
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;

class DeskUser {
  final String uid;
  final String? name, email, photo;
  final bool emailVerified, google, password; // its email confirmed; its ways to sign in
  final DateTime? created, lastSignIn;

  const DeskUser(
      {required this.uid,
      this.name,
      this.email,
      this.photo,
      this.emailVerified = false,
      this.google = false,
      this.password = false,
      this.created,
      this.lastSignIn});

  /// From Firebase's accounts:lookup.
  factory DeskUser.from(Map<String, Object?> j) {
    DateTime? at(Object? ms) => ms == null ? null : DateTime.fromMillisecondsSinceEpoch(int.tryParse('$ms') ?? 0);
    final ways = [for (final p in j['providerUserInfo'] as List? ?? const []) '${(p as Map)['providerId']}'];
    return DeskUser(
      uid: j['localId'] as String,
      name: j['displayName'] as String?,
      email: j['email'] as String?,
      photo: j['photoUrl'] as String?,
      emailVerified: j['emailVerified'] == true,
      google: ways.contains('google.com'),
      password: ways.contains('password'),
      created: at(j['createdAt']),
      lastSignIn: at(j['lastLoginAt']),
    );
  }
}

/// What went wrong, with the plugins' own codes (the screens' messages go by them: email_screen.dart).
class DeskAuthException extends FirebaseAuthException {
  DeskAuthException(String code) : super(code: code);

  /// Firebase's word for it ("EMAIL_EXISTS", "WEAK_PASSWORD : Password should...") as the plugins' code.
  factory DeskAuthException.of(String? said) {
    final word = (said ?? '').split(':').first.trim();
    return DeskAuthException(switch (word) {
      'EMAIL_EXISTS' => 'email-already-in-use',
      'INVALID_EMAIL' || 'MISSING_EMAIL' => 'invalid-email',
      'WEAK_PASSWORD' || 'PASSWORD_DOES_NOT_MEET_REQUIREMENTS' => 'weak-password',
      'INVALID_LOGIN_CREDENTIALS' || 'INVALID_PASSWORD' => 'invalid-credential',
      'EMAIL_NOT_FOUND' || 'USER_NOT_FOUND' => 'user-not-found',
      'USER_DISABLED' => 'user-disabled',
      'TOO_MANY_ATTEMPTS_TRY_LATER' || 'RESET_PASSWORD_EXCEED_LIMIT' || 'QUOTA_EXCEEDED' => 'too-many-requests',
      'OPERATION_NOT_ALLOWED' || 'PASSWORD_LOGIN_DISABLED' => 'operation-not-allowed',
      'CREDENTIAL_TOO_OLD_LOGIN_AGAIN' => 'requires-recent-login',
      'TOKEN_EXPIRED' || 'INVALID_REFRESH_TOKEN' || 'INVALID_ID_TOKEN' => 'user-token-expired',
      '' => 'unknown',
      _ => word.toLowerCase().replaceAll('_', '-'),
    });
  }
}
