// A newer version announced from the dashboard (lib/data/updates.dart): versions compared number by number, and the
// release told only when newer than this app, with this platform's store page; nothing when the server is away or
// says nothing.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:talqin/data/updates.dart';
import 'package:talqin/l10n/app_localizations.dart';
import 'package:talqin/ui/theme.dart';
import 'package:talqin/ui/update_sheet.dart';

void main() {
  test('versions, number by number', () {
    expect(isNewer('1.10.0', '1.9.2'), isTrue);
    expect(isNewer('1.2.0', '1.2'), isFalse); // the same
    expect(isNewer('1.2.1', '1.2'), isTrue);
    expect(isNewer('1.1.0', '1.1.0'), isFalse);
    expect(isNewer('0.9', '1.0'), isFalse);
  });

  http.Client server(Object? body, {int status = 200}) =>
      MockClient((req) async => http.Response.bytes(utf8.encode(jsonEncode(body)), status));

  final latest = {
    'version': '1.2.0',
    'message': {'ar': 'تحديث مهم', 'en': ''},
    'changes': {'ar': [], 'en': ['Bookmarks', 'Full screen']},
    'urls': {'android': 'https://play.google.com/store/apps/details?id=app.talqin.mobile', 'ios': ''},
  };

  test('told when newer, with this platform\'s store page', () async {
    final r = (await findUpdate(client: server(latest), current: '1.1.0', platform: 'android'))!;
    expect(r.version, '1.2.0');
    expect(r.url, 'https://play.google.com/store/apps/details?id=app.talqin.mobile');
    expect(r.messageIn('en'), 'تحديث مهم'); // not said in English: the Arabic one
    expect(r.changesIn('ar'), ['Bookmarks', 'Full screen']);
  });

  test('nothing when up to date, with no store page here, or when the server says nothing or is away', () async {
    expect(await findUpdate(client: server(latest), current: '1.2.0', platform: 'android'), isNull);
    expect(await findUpdate(client: server(latest), current: '1.1.0', platform: 'ios'), isNull); // no App Store yet
    // a computer asks for its own release, and is given its own download
    final exe = {...latest, 'urls': {'windows': 'https://github.com/TalqinApp/talqin-app/releases/latest'}};
    Uri? asked;
    final desk = MockClient((req) async {
      asked = req.url;
      return http.Response.bytes(utf8.encode(jsonEncode(exe)), 200);
    });
    expect((await findUpdate(client: desk, current: '1.1.0', platform: 'windows'))!.url, contains('github.com'));
    expect(asked!.queryParameters['platform'], 'windows');
    expect(await findUpdate(client: server({'version': null}), current: '1.1.0', platform: 'android'), isNull);
    expect(await findUpdate(client: server(latest, status: 502), current: '1.1.0', platform: 'android'), isNull);
    final away = MockClient((req) async => throw http.ClientException('no network'));
    expect(await findUpdate(client: away, current: '1.1.0', platform: 'android'), isNull);
  });

  test('required: no "later" while this app is older than the newest release marked so', () async {
    Future<Release?> of(String current, Object? required) =>
        findUpdate(client: server({...latest, 'required': required}), current: current, platform: 'android');
    expect((await of('1.1.0', '1.1.5'))!.forced, isTrue);
    expect((await of('1.1.0', '1.2.0'))!.forced, isTrue);
    expect((await of('1.1.5', '1.1.5'))!.forced, isFalse, reason: 'this version or newer: may put it off');
    expect((await of('1.1.0', null))!.forced, isFalse);
    expect((await findUpdate(client: server(latest), current: '1.1.0', platform: 'android'))!.forced, isFalse,
        reason: 'a dashboard that does not say');
  });

  testWidgets('a required update: no "later", only the button to update', (tester) async {
    Future<void> show(Release r) async {
      await tester.pumpWidget(MaterialApp(
          theme: talqinTheme(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('ar'),
          home: UpdateWall(release: r, onLater: () {})));
      await tester.pump();
    }

    final t = await AppLocalizations.delegate.load(const Locale('ar'));
    await show(const Release('9.0.0', {}, {}, 'https://play.google.com/store/apps/details?id=app.talqin.mobile'));
    expect(find.text(t.updateLater), findsOneWidget);
    await show(const Release('9.0.0', {}, {}, 'https://play.google.com/store/apps/details?id=app.talqin.mobile',
        forced: true));
    expect(find.text(t.updateLater), findsNothing);
    expect(find.text(t.updateRequired), findsOneWidget);
    expect(find.text(t.updateNow), findsOneWidget);
  });

  test('the dashboard away: the newest release on GitHub, its page', () async {
    final asked = <String>[];
    MockClient gone(Object github) => MockClient((req) async {
          asked.add(req.url.host);
          if (req.url.host == 'api.github.com') return http.Response.bytes(utf8.encode(jsonEncode(github)), 200);
          throw http.ClientException('no such host');
        });
    final tag = {'tag_name': 'v1.6.0', 'html_url': 'https://github.com/TalqinApp/talqin-app/releases/tag/v1.6.0'};
    final r = (await findUpdate(client: gone(tag), current: '1.5.6', platform: 'linux'))!;
    expect([r.version, r.url, r.messageIn('ar')], ['1.6.0', tag['html_url'], '']);
    expect(asked.last, 'api.github.com');
    expect(await findUpdate(client: gone(tag), current: '1.6.0', platform: 'android'), isNull);
    expect(await findUpdate(client: gone(tag), current: '1.5.6', platform: 'ios'), isNull);
    final elsewhere = {...tag, 'html_url': 'https://example.com/x'};
    expect(await findUpdate(client: gone(elsewhere), current: '1.5.6', platform: 'windows'), isNull);
  });
}
