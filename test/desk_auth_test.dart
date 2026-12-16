// Signing in on a computer (lib/data/desk_auth_io.dart), with Firebase and Google answered here: an email account from
// its making to its deletion, Google through the browser (the code taken only with its state and PKCE), what stays
// between starts, and what goes when the account is gone elsewhere.
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:talqin/data/account.dart';
import 'package:talqin/data/desk_auth.dart';

class Firebase {
  final asked = <(String, Map<String, Object?>)>[];
  Map<String, Object?> user = {'localId': 'u1', 'email': 'a@gmail.com', 'createdAt': '1700000000000'};
  String? refuse; // the next question refused so
  bool away = false;
  int tokens = 0;
  Map<String, Object?> idp = {};

  late final client = MockClient((r) async {
    if (away) throw const SocketException('no network');
    final what = r.url.host == 'identitytoolkit.googleapis.com' ? r.url.path.split(':').last : r.url.host;
    final form = r.headers['content-type']?.startsWith('application/x-www-form') ?? false;
    asked.add((what, form ? r.bodyFields : (jsonDecode(r.body) as Map).cast()));
    if (refuse case final e?) {
      refuse = null;
      return http.Response(jsonEncode({'error': {'code': 400, 'message': e}}), 400);
    }
    final n = ++tokens;
    final signed = {'idToken': 'id$n', 'refreshToken': 'r$n', 'expiresIn': '3600', 'localId': user['localId']};
    return http.Response(
        jsonEncode(switch (what) {
          'lookup' => {'users': [user]},
          'securetoken.googleapis.com' => {'id_token': 'id$n', 'refresh_token': 'r$n', 'expires_in': '3600'},
          'oauth2.googleapis.com' => {'id_token': 'google-token'},
          'signInWithIdp' => {...signed, ...idp},
          _ => signed,
        }),
        200, headers: {'content-type': 'application/json; charset=utf-8'});
  });

  Map<String, Object?> last(String what) => asked.lastWhere((a) => a.$1 == what).$2;
}

const password = {'providerUserInfo': [{'providerId': 'password'}]};
const google = {'providerUserInfo': [{'providerId': 'google.com'}], 'emailVerified': true, 'displayName': 'سليم'};

void main() {
  late Directory dir;
  late Firebase fb;
  Uri? opened;
  Future<void> Function(Uri page) browser = (_) async {};
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('desk');
    fb = Firebase();
    opened = null;
  });
  tearDown(() => dir.delete(recursive: true));
  Future<DeskAuth> start() => DeskAuth.test(dir, fb.client, (u) async {
        opened = u;
        browser(u).ignore();
        return true;
      });

  /// The browser coming back to the app.
  Future<int> back(Uri page, Map<String, String> q) async {
    final c = HttpClient();
    final res = await (await c.getUrl(Uri.parse(page.queryParameters['redirect_uri']!).replace(path: '/', queryParameters: q))).close();
    await res.drain<void>();
    c.close();
    return res.statusCode;
  }

  Matcher fails(String code) => throwsA(isA<FirebaseAuthException>().having((e) => e.code, 'code', code));

  test('an email account: made, confirmed, its password changed, deleted', () async {
    fb.user = {...fb.user, ...password, 'displayName': 'Salim', 'emailVerified': false};
    final a = Account.desk(await start());
    expect((a.available, a.signedIn), (true, false));
    await a.signUpWithEmail(name: 'Salim', email: 'a@gmail.com', password: 'p1', language: 'ar');
    expect((a.signedIn, a.needsConfirming, a.uid), (false, true, null));
    expect(await a.token(), isNull); // the server would refuse it
    expect(fb.last('sendOobCode')['requestType'], 'VERIFY_EMAIL');
    expect(await a.checkConfirmed(), isFalse);
    fb.user = {...fb.user, 'emailVerified': true};
    final before = fb.asked.where((x) => x.$1 == 'securetoken.googleapis.com').length;
    expect(await a.checkConfirmed(), isTrue);
    expect(fb.asked.where((x) => x.$1 == 'securetoken.googleapis.com').length, before + 1); // a token that says so
    expect((a.signedIn, a.uid, a.name, a.withPassword), (true, 'u1', 'Salim', true));
    await a.changePassword(current: 'p1', next: 'p2');
    expect(fb.last('update')['password'], 'p2');
    fb.refuse = 'INVALID_LOGIN_CREDENTIALS';
    await expectLater(a.changePassword(current: 'no', next: 'p3'), fails('invalid-credential'));
    expect((a.busy, a.signedIn), (false, true));
    expect(await a.delete(password: () async => null), isFalse); // the question closed
    expect(await a.delete(password: () async => 'p2'), isTrue);
    expect((a.signedIn, File('${dir.path}/account.bin').existsSync()), (false, false));
  });

  test('what Firebase refuses, in the codes the screens know', () async {
    final a = Account.desk(await start());
    for (final (said, code) in [
      ('EMAIL_EXISTS', 'email-already-in-use'),
      ('WEAK_PASSWORD : Password should be at least 6 characters', 'weak-password'),
      ('TOO_MANY_ATTEMPTS_TRY_LATER : later', 'too-many-requests'),
      ('SOMETHING_NEW', 'something-new'),
    ]) {
      fb.refuse = said;
      await expectLater(a.signUpWithEmail(name: 'x', email: 'a@gmail.com', password: 'p', language: 'en'), fails(code));
    }
    fb.refuse = 'EMAIL_NOT_FOUND';
    await a.sendPasswordReset(email: 'no@gmail.com', language: 'en'); // no one learns which emails have an account
    fb.away = true;
    await expectLater(a.signInWithEmail(email: 'a@gmail.com', password: 'p'), fails('network-request-failed'));
  });

  test('Google, through the browser', () async {
    fb.user = {...fb.user, ...google};
    final a = Account.desk(await start());
    browser = (page) async {
      expect(page.host, 'accounts.google.com');
      expect(Uri.parse(page.queryParameters['redirect_uri']!).host, '127.0.0.1');
      expect(await back(page, {'code': 'stolen', 'state': 'guessed'}), 404); // not this question's answer
      expect(await back(page, {'code': 'c1', 'state': page.queryParameters['state']!}), 200);
    };
    expect(await a.signIn(), isTrue);
    final t = fb.last('oauth2.googleapis.com');
    expect(t['code'], 'c1');
    expect(base64Url.encode(sha256.convert(ascii.encode(t['code_verifier']! as String)).bytes).replaceAll('=', ''),
        opened!.queryParameters['code_challenge']);
    expect(fb.last('signInWithIdp')['postBody'], contains('id_token=google-token'));
    expect((a.signedIn, a.name, a.withPassword), (true, 'سليم', false));
    expect(await a.token(), isNotNull);

    // refused on Google's page; stopped in the app; the email has a password account
    browser = (page) => back(page, {'error': 'access_denied', 'state': page.queryParameters['state']!});
    expect(await a.signIn(), isFalse);
    browser = (_) async => a.stopWaiting();
    expect(await a.signIn(), isFalse);
    expect(a.busy, isFalse);
    fb.idp = {'needConfirmation': true};
    browser = (page) => back(page, {'code': 'c2', 'state': page.queryParameters['state']!});
    await expectLater(a.signIn(), throwsA(predicate((e) => Account.otherWay(e!))));
    expect(a.signedIn, isTrue); // as before

    // deleting asks for the same Google account
    fb.idp = {'localId': 'another'};
    await expectLater(a.delete(), fails('user-mismatch'));
    fb.idp = {};
    expect(await a.delete(), isTrue);
    expect(a.signedIn, isFalse);
  });

  test('kept between starts, offline too; gone when the account is gone', () async {
    fb.user = {...fb.user, ...password, 'emailVerified': true};
    await Account.desk(await start()).signInWithEmail(email: 'a@gmail.com', password: 'p');
    if (!Platform.isWindows) {
      expect(File('${dir.path}/account.bin').statSync().mode & 0x3f, 0); // for this user of the computer alone
    }
    fb.away = true;
    final b = Account.desk(await start());
    expect((b.signedIn, b.email), (true, 'a@gmail.com'));
    expect(await b.token(), isNull); // no network: not signed out for it
    expect(b.signedIn, isTrue);
    fb.away = false;
    expect(await b.token(), isNotNull);
    await b.signOut();
    expect(Account.desk(await start()).signedIn, isFalse);

    await Account.desk(await start()).signInWithEmail(email: 'a@gmail.com', password: 'p');
    fb.away = true;
    final c = Account.desk(await start());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    fb.away = false;
    fb.refuse = 'USER_DISABLED';
    expect(await c.token(), isNull);
    expect(c.signedIn, isFalse);
    await File('${dir.path}/account.bin').writeAsString('not this');
    expect(Account.desk(await start()).signedIn, isFalse); // a damaged file: signed out, no crash
  });
}
