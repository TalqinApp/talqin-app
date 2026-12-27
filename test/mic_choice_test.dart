// With Bluetooth earbuds connected: the microphone asked for before a recitation (ui/mic_choice.dart).
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/data/api.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/settings.dart';
import 'package:talqin/l10n/app_localizations.dart';
import 'package:talqin/recite/audio.dart';
import 'package:talqin/recite/ear.dart';
import 'package:talqin/recite/recitation.dart';
import 'package:talqin/ui/errors.dart';
import 'package:talqin/ui/mic_choice.dart';
import 'package:talqin/ui/theme.dart';

class _Mic extends Mic {
  bool connected = false;

  @override
  Future<bool> headsetConnected() async => connected;
}

/// A computer whose system reports no microphone.
class _NoMic extends Mic {
  @override
  Future<void> start(void Function(Float32List pcm) onBlock) async => throw NoMic();
}

class _NoMicRecitation extends Recitation {
  final _NoMic _input = _NoMic();

  @override
  _NoMic get mic => _input;

  _NoMicRecitation(super.settings, super.library, super.ear);
}

void main() {
  late Settings settings;
  late _Mic mic;
  bool? started; // the last answer: the recitation starts (true), or not (false)

  Future<void> open(WidgetTester tester) async {
    await tester.runAsync(() async => settings = await Settings.load());
    await tester.pumpWidget(MaterialApp(
      theme: talqinTheme(Brightness.light),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async => started = await chooseMic(context, settings: settings, mic: mic),
            child: const Text('mic'),
          ),
        ),
      ),
    ));
  }

  Future<void> tapMic(WidgetTester tester) async {
    started = null;
    await tester.tap(find.text('mic'));
    await tester.pumpAndSettle();
  }

  setUp(() {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    mic = _Mic();
  });

  testWidgets('No earbuds: nothing asked', (tester) async {
    await open(tester);
    await tapMic(tester);
    expect((started, mic.headset), (true, false));
    expect(find.byKey(const ValueKey('micDevice')), findsNothing);
  });

  testWidgets('Asked once each time the app opens; the device\'s microphone first', (tester) async {
    mic.connected = true;
    await open(tester);
    await tapMic(tester);
    expect(started, isNull); // waits for the answer
    await tester.tap(find.byKey(const ValueKey('micDevice')));
    await tester.pumpAndSettle();
    expect((started, mic.headset, settings.headsetMic), (true, false, null));
    await tapMic(tester); // not asked again while the app is open
    expect(find.byKey(const ValueKey('micDevice')), findsNothing);
    expect(started, isTrue);
    await open(tester); // opened again
    await tapMic(tester);
    expect(find.byKey(const ValueKey('micDevice')), findsOneWidget);
  });

  testWidgets('"Don\'t ask me again": kept, and Settings asks again', (tester) async {
    mic.connected = true;
    await open(tester);
    await tapMic(tester);
    await tester.tap(find.byKey(const ValueKey('micKeep')));
    await tester.pumpAndSettle();
    expect(find.text('You can change this in Settings'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('micHeadset')));
    await tester.pumpAndSettle();
    expect((started, mic.headset, settings.headsetMic), (true, true, true));
    await open(tester); // opened again: still not asked
    mic.headset = false;
    await tapMic(tester);
    expect((started, mic.headset), (true, true));
    expect(find.byKey(const ValueKey('micDevice')), findsNothing);
    settings.headsetMic = null; // Settings: "Ask me"
    await tapMic(tester);
    expect(find.byKey(const ValueKey('micDevice')), findsOneWidget);
  });

  testWidgets('The question closed: nothing starts', (tester) async {
    mic.connected = true;
    await open(tester);
    await tapMic(tester);
    await tester.tapAt(const Offset(5, 5)); // outside the question
    await tester.pumpAndSettle();
    expect(started, isFalse);
    expect(settings.headsetMicNow, isNull);
  });

  testWidgets('No microphone at all: said so', (tester) async {
    await open(tester);
    final dir = Directory.systemTemp.createTempSync('talqin_nomic');
    addTearDown(() => dir.deleteSync(recursive: true));
    final r = _NoMicRecitation(
        settings, Library(Api('http://localhost:9'), 'warsh', dir: dir), Ear()..debugSet(const EarStatus(EarKind.ready, speed: 3)));
    addTearDown(r.dispose);
    await tester.runAsync(() => r.start(null, Mode.follow));
    expect(r.status, Status.idle);
    expect(r.error, isA<MicError>().having((e) => e.none, 'none', true));
    final context = tester.element(find.text('mic'));
    expect(errorText(context, r.error!, Mode.follow), 'No microphone found.');
    expect(errorText(context, const MicError(false), Mode.follow), 'The microphone could not start.');
    expect(errorText(context, const MicError(true), Mode.follow), 'Allow the app to use your microphone.');
  });
}
