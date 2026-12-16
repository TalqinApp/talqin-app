// desk_auth.dart on a computer. Google: its page opened in the reader's own browser, which comes back to an address of
// this computer only (127.0.0.1, as Google asks of installed apps: a code, with PKCE, taken once), then Firebase is given
// Google's token. An email and a password: Firebase's web addresses. What stays between starts is the refresh token, in
// the app's folder, sealed for this user of the computer (secret_file.dart).
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'desk_user.dart';
import 'secret_file.dart';

// Talqin's own builds are given these (--dart-define-from-file); without them there is no sign-in. Not secrets: every
// installed app holds its own (Google says so of an installed app's "secret" too).
const _key = String.fromEnvironment('TALQIN_DESK_API_KEY');
const _client = String.fromEnvironment('TALQIN_DESK_CLIENT_ID');
const _clientSecret = String.fromEnvironment('TALQIN_DESK_CLIENT_SECRET');

/// How long the reader has to choose their account in the browser.
const googleWait = Duration(minutes: 5);

class DeskAuth {
  final SecretFile _kept;
  final http.Client _http;
  final String apiKey, clientId, clientSecret;
  final Future<bool> Function(Uri) _open; // the reader's browser
  DeskUser? _user;
  String? _refresh, _token;
  DateTime _until = DateTime(0); // when [_token] is too old
  Future<void>? _renewing;
  HttpServer? _waiting; // Google's answer, coming from the browser
  void Function()? onChange;

  DeskAuth._(this._kept, this._http, this.apiKey, this.clientId, this.clientSecret, this._open);

  /// The account as it was left here, or null when this build has none of Firebase's settings.
  static Future<DeskAuth?> create() async {
    if (_key.isEmpty) return null;
    final dir = await getApplicationSupportDirectory();
    final a = DeskAuth._(SecretFile(File('${dir.path}/account.bin')), http.Client(), _key, _client, _clientSecret,
        (u) => launchUrl(u, mode: LaunchMode.externalApplication));
    await a._restore();
    return a;
  }

  @visibleForTesting
  static Future<DeskAuth> test(Directory dir, http.Client client, Future<bool> Function(Uri) open) async {
    final a = DeskAuth._(SecretFile(File('${dir.path}/account.bin')), client, 'key', 'client', 'secret', open);
    await a._restore();
    return a;
  }

  DeskUser? get user => _user;

  // ---- what is kept between starts

  Future<void> _restore() async {
    try {
      final text = await _kept.read();
      if (text == null) return;
      final j = (jsonDecode(text) as Map).cast<String, Object?>();
      _refresh = j['refresh'] as String;
      _user = DeskUser.from((j['user'] as Map).cast());
      unawaited(reload().catchError((Object e) => debugPrint('account: $e'))); // as Firebase has it now, if it answers
    } on Object catch (e) {
      debugPrint('account: not restored ($e)'); // another user's, or damaged: signed out
      _refresh = null;
      _user = null;
    }
  }

  Future<void> _gone() async {
    _user = null;
    _refresh = _token = null;
    _until = DateTime(0);
    await _kept.remove();
    onChange?.call();
  }

  // ---- Firebase's web addresses

  Future<Map<String, Object?>> _post(Uri to, Object body, {Map<String, String> headers = const {}}) async {
    final http.Response res;
    try {
      res = await _http
          .post(to,
              headers: {if (body is String) 'Content-Type': 'application/json', ...headers}, body: body)
          .timeout(const Duration(seconds: 20));
    } on Object {
      throw DeskAuthException('network-request-failed');
    }
    Object? j;
    try {
      j = jsonDecode(utf8.decode(res.bodyBytes));
    } on FormatException {
      j = null; // a page instead of an answer (a hotel's sign-in page, a proxy)
    }
    if (res.statusCode == 200 && j is Map) return j.cast();
    final error = j is Map ? j['error'] : null;
    throw error == null && res.statusCode >= 500
        ? DeskAuthException('network-request-failed')
        : DeskAuthException.of(error is Map ? error['message'] as String? : error?.toString());
  }

  Future<Map<String, Object?>> _ask(String what, Map<String, Object?> body, {String? language}) => _post(
      Uri.https('identitytoolkit.googleapis.com', '/v1/accounts:$what', {'key': apiKey}), jsonEncode(body),
      headers: {'X-Firebase-Locale': ?language});

  void _takeTokens(Map<String, Object?> j) {
    _token = (j['idToken'] ?? j['id_token'])! as String;
    _refresh = (j['refreshToken'] ?? j['refresh_token'])! as String;
    final s = int.tryParse('${j['expiresIn'] ?? j['expires_in']}') ?? 3600;
    _until = DateTime.now().add(Duration(seconds: s - 300)); // renewed five minutes early
  }

  /// Signed in by [j] (a sign-in's answer): the user read, and kept.
  Future<void> _in(Map<String, Object?> j) async {
    final (token, refresh, until) = (_token, _refresh, _until);
    _takeTokens(j);
    try {
      await _read();
    } on Object {
      _token = token;
      _refresh = refresh;
      _until = until;
      rethrow;
    }
  }

  Future<void> _read() async {
    final j = await _ask('lookup', {'idToken': _token});
    final u = ((j['users'] as List).first as Map).cast<String, Object?>()..remove('passwordHash');
    _user = DeskUser.from(u);
    await _kept.write(jsonEncode({'refresh': _refresh, 'user': u}));
    onChange?.call();
  }

  Future<void> _renew() async {
    final refresh = _refresh;
    if (refresh == null) throw DeskAuthException('user-token-expired');
    try {
      final j = await _post(Uri.https('securetoken.googleapis.com', '/v1/token', {'key': apiKey}),
          {'grant_type': 'refresh_token', 'refresh_token': refresh});
      if (_refresh == refresh) _takeTokens(j); // else signed out meanwhile
    } on DeskAuthException catch (e) {
      // deleted or turned off elsewhere, or its password changed: signed out here too (never for a network's fault)
      if (const {'user-token-expired', 'user-disabled', 'user-not-found'}.contains(e.code) && _refresh == refresh) await _gone();
      rethrow;
    }
  }

  /// The ID token for the server, renewed when old (or [renew]: an email confirmed since).
  Future<String?> token({bool renew = false}) async {
    if (_refresh == null) return null;
    if (renew || _token == null || DateTime.now().isAfter(_until)) {
      await (_renewing ??= _renew().whenComplete(() => _renewing = null)); // once for all who ask together
    }
    return _token;
  }

  /// The user as Firebase has it now.
  Future<void> reload() async {
    if (await token() != null) await _read();
  }

  // ---- an email and a password

  Future<void> signUp(String name, String email, String password, String language) async {
    final j = await _ask('signUp', {'email': email, 'password': password, 'returnSecureToken': true});
    _takeTokens(j);
    await _ask('update', {'idToken': _token, 'displayName': name, 'returnSecureToken': false});
    await _read();
    await sendConfirmation(language);
  }

  Future<void> signIn(String email, String password) async =>
      _in(await _ask('signInWithPassword', {'email': email, 'password': password, 'returnSecureToken': true}));

  Future<void> againWithPassword(String password) => signIn(_user!.email!, password);

  Future<void> sendConfirmation(String language) async =>
      _ask('sendOobCode', {'requestType': 'VERIFY_EMAIL', 'idToken': await token()}, language: language);

  Future<void> sendReset(String email, String language) =>
      _ask('sendOobCode', {'requestType': 'PASSWORD_RESET', 'email': email}, language: language);

  Future<void> setPassword(String password) async =>
      _in(await _ask('update', {'idToken': await token(), 'password': password, 'returnSecureToken': true}));

  Future<void> delete() async {
    await _ask('delete', {'idToken': await token()});
    await _gone();
  }

  Future<void> signOut() => _gone();

  // ---- Google, in the reader's browser

  /// False when the reader stopped it, or let it go by.
  Future<bool> withGoogle() async {
    final google = await _google();
    if (google == null) return false;
    await _idp(google);
    return true;
  }

  /// The same Google account again (before deleting the account).
  Future<bool> againWithGoogle() async {
    final uid = _user?.uid;
    final google = await _google(hint: _user?.email);
    if (google == null) return false;
    await _idp(google, only: uid);
    return true;
  }

  Future<void> _idp(String googleToken, {String? only}) async {
    final j = await _ask('signInWithIdp', {
      'postBody': Uri(queryParameters: {'id_token': googleToken, 'providerId': 'google.com'}).query,
      'requestUri': 'http://localhost',
      'returnSecureToken': true,
    });
    if (j['needConfirmation'] == true) throw DeskAuthException('account-exists-with-different-credential');
    if (only != null && j['localId'] != only) throw DeskAuthException('user-mismatch');
    await _in(j);
  }

  /// The reader would rather not: the wait for the browser ends.
  void stopWaiting() => unawaited(_waiting?.close(force: true));

  static String _random(int n) {
    final r = Random.secure();
    return base64Url.encode([for (var i = 0; i < n; i++) r.nextInt(256)]).replaceAll('=', '');
  }

  /// Google's ID token for the account chosen in the browser; null when the reader stopped it.
  Future<String?> _google({String? hint}) async {
    if (clientId.isEmpty) throw DeskAuthException('operation-not-allowed');
    final server = _waiting = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final here = 'http://127.0.0.1:${server.port}';
    final verifier = _random(48), state = _random(16);
    final limit = Timer(googleWait, () => server.close(force: true));
    try {
      final page = Uri.https('accounts.google.com', '/o/oauth2/v2/auth', {
        'client_id': clientId,
        'redirect_uri': here,
        'response_type': 'code',
        'scope': 'openid email profile',
        'code_challenge': base64Url.encode(sha256.convert(ascii.encode(verifier)).bytes).replaceAll('=', ''),
        'code_challenge_method': 'S256',
        'state': state,
        'prompt': 'select_account',
        'login_hint': ?hint,
      });
      if (!await _open(page)) throw DeskAuthException('no-browser');
      await for (final ask in server) {
        final q = ask.uri.queryParameters;
        // only the answer to this very question (the browser also asks for an icon; another page cannot know the state)
        if (ask.uri.path != '/' || q['state'] != state) {
          ask.response.statusCode = HttpStatus.notFound;
          await ask.response.close();
          continue;
        }
        final code = q['code'];
        ask.response.headers.contentType = ContentType.html;
        ask.response.headers.set('Cache-Control', 'no-store');
        ask.response.write(_donePage(ok: code != null));
        await ask.response.close();
        if (code == null) return null; // "cancel" on Google's page
        final j = await _post(Uri.https('oauth2.googleapis.com', '/token'), {
          'client_id': clientId,
          'client_secret': clientSecret,
          'code': code,
          'code_verifier': verifier,
          'grant_type': 'authorization_code',
          'redirect_uri': here,
        });
        return j['id_token']! as String;
      }
      return null; // stopped, or too long
    } finally {
      limit.cancel();
      _waiting = null;
      await server.close(force: true);
    }
  }

  /// What the browser shows at the end (it does not know the app's language: both).
  static String _donePage({required bool ok}) {
    final (ar, en) = ok
        ? ('تمّ الدخول. يمكنك إغلاق هذه الصفحة والعودة إلى تلقين.', 'Signed in. You can close this page and go back to Talqin.')
        : ('لم يتمّ الدخول. يمكنك إغلاق هذه الصفحة.', 'Not signed in. You can close this page.');
    return '<!doctype html><html lang="ar" dir="rtl"><head><meta charset="utf-8">'
        '<meta name="viewport" content="width=device-width"><title>تلقين · Talqin</title></head>'
        '<body style="margin:0;min-height:100vh;display:grid;place-items:center;background:#ECFDF5;color:#064E3B;'
        'font:600 20px/1.7 system-ui,sans-serif;text-align:center"><div style="padding:24px"><p>$ar</p>'
        '<p lang="en" dir="ltr" style="font-weight:400;font-size:17px">$en</p></div></body></html>';
  }
}
