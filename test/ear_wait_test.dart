// A recitation started while the phone's model is on its way (loading as the app opens, or downloading the first
// time) waits for it, the button turning (a ring filling while it downloads), then the phone follows: the server is
// never asked meanwhile. A stop while waiting begins nothing. Where the model cannot run (too slow here, or it failed)
// the reader is told: nothing else follows them.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/data/api.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/settings.dart';
import 'package:talqin/recite/ear.dart';
import 'package:talqin/recite/recitation.dart';
import 'package:talqin/ui/widgets/mic_button.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Settings settings;
  late Library library;
  late Ear ear;
  late Recitation r;

  setUpAll(() async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    settings = await Settings.load();
    final dir = Directory.systemTemp.createTempSync('talqin_ear_wait');
    addTearDown(() => dir.existsSync() ? dir.deleteSync(recursive: true) : null);
    // no server there: a recitation that reaches for it fails to connect
    library = Library(Api('http://localhost:9'), 'warsh', dir: dir);
  });

  setUp(() {
    ear = Ear();
    r = Recitation(settings, library, ear);
  });

  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

  test('loading as the app opens: the tap waits for the model, then the phone follows (never the server)', () async {
    ear.debugSet(const EarStatus(EarKind.starting));
    final started = r.start(null, Mode.follow);
    await settle();
    expect((r.status, r.waiting, r.loadingModel, r.started), (Status.connecting, true, true, true));
    expect(r.modelProgress.value, isNull, reason: 'loading into memory: the spinner just turns');
    expect(r.debugConnects, 0);
    await r.start(null, Mode.follow); // a second tap meanwhile: nothing more
    ear.debugSet(const EarStatus(EarKind.ready, speed: 3));
    await started;
    expect((r.waiting, r.loadingModel), (false, false));
    expect(r.debugConnects, 0, reason: 'the phone follows: the server is not asked');
    // past the wait, it went for the microphone (none in a test)
    expect(r.error, isA<MicError>());
    expect(r.status, Status.idle);
  });

  test('downloading the first time: the ring fills as it downloads, then turns while it loads', () async {
    ear.debugSet(const EarStatus(EarKind.loading, total: 1000));
    final started = r.start(5, Mode.follow);
    await settle();
    expect((r.waiting, r.modelProgress.value), (true, null));
    ear.debugSet(const EarStatus(EarKind.loading, loaded: 250, total: 1000));
    expect(r.modelProgress.value, 0.25);
    ear.debugSet(const EarStatus(EarKind.loading, loaded: 1000, total: 1000));
    expect(r.modelProgress.value, 1.0);
    ear.debugSet(const EarStatus(EarKind.starting));
    expect((r.waiting, r.modelProgress.value), (true, null));
    ear.debugSet(const EarStatus(EarKind.ready, speed: 3));
    await started;
    expect((r.waiting, r.modelProgress.value, r.debugConnects), (false, null, 0));
    expect(r.error, isA<MicError>());
  });

  test('stopped while waiting (the screen left, the app in the background): nothing begins, even once ready',
      () async {
    ear.debugSet(const EarStatus(EarKind.starting));
    final started = r.start(null, Mode.find);
    await settle();
    expect(r.waiting, isTrue);
    await r.stop();
    expect((r.status, r.waiting, r.loadingModel, r.started, r.busy), (Status.idle, false, false, false, false));
    await started;
    ear.debugSet(const EarStatus(EarKind.ready, speed: 3));
    await settle();
    expect((r.status, r.error, r.debugConnects), (Status.idle, null, 0), reason: 'no microphone, no server');
    // and a new tap starts afresh at once (the model is ready now)
    await r.start(null, Mode.follow);
    expect(r.error, isA<MicError>());
    expect(r.debugConnects, 0);
  });

  test('stopped the moment the model got ready, or tapped again at once after a stop: one wait at a time', () async {
    ear.debugSet(const EarStatus(EarKind.starting));
    final first = r.start(null, Mode.follow);
    await settle();
    ear.debugSet(const EarStatus(EarKind.ready, speed: 3)); // ready...
    await r.stop(); // ...and stopped before the start saw it
    await first;
    expect((r.status, r.error, r.debugConnects), (Status.idle, null, 0), reason: 'no microphone opened');
    ear.debugSet(const EarStatus(EarKind.starting));
    final second = r.start(null, Mode.follow);
    await settle();
    await r.stop();
    final third = r.start(null, Mode.follow); // at once, before the second's wait has ended
    await settle();
    expect((r.waiting, r.loadingModel), (true, true), reason: 'the third waits, as the second gives up');
    await second;
    expect((r.waiting, r.loadingModel), (true, true));
    ear.debugSet(const EarStatus(EarKind.ready, speed: 3));
    await third;
    expect(r.error, isA<MicError>());
    expect(r.debugConnects, 0);
  });

  test('the model will not run here after all (failed while waiting): the reader is told, the server not asked',
      () async {
    ear.debugSet(const EarStatus(EarKind.starting));
    final started = r.start(null, Mode.follow);
    await settle();
    ear.debugSet(const EarStatus(EarKind.error, why: 'test'));
    await started;
    expect((r.status, r.loadingModel, r.debugConnects), (Status.idle, false, 0));
    expect(r.error, isA<EarNotReady>().having((e) => e.ear.kind, 'kind', EarKind.error));
  });

  test('too slow here: told at once, following or reciting from memory, the server not asked', () async {
    ear.debugSet(const EarStatus(EarKind.slow, speed: 1.1));
    for (final mode in [Mode.follow, Mode.memorize]) {
      await r.start(10, mode);
      expect((r.status, r.loadingModel, r.debugConnects), (Status.idle, false, 0));
      expect(r.error, isA<EarNotReady>().having((e) => e.ear.kind, 'kind', EarKind.slow));
    }
  });

  test('reciting from memory waits for the model too, then asks for the server (it judges)', () async {
    ear.debugSet(const EarStatus(EarKind.starting));
    final started = r.start(10, Mode.memorize);
    await settle();
    expect((r.loadingModel, r.waiting, r.debugConnects), (true, true, 0));
    ear.debugSet(const EarStatus(EarKind.ready, speed: 3));
    await started;
    expect(r.debugConnects, 1);
    expect(r.error, isA<ConnectError>());
  });

  testWidgets('the button: a ring as full as the download, else the spinner', (tester) async {
    final progress = ValueNotifier<double?>(0.4);
    Widget button(MicState state) => MaterialApp(
        home: Scaffold(
            body: Center(child: MicButton(state: state, onPressed: null, tooltip: '', progress: progress))));
    await tester.pumpWidget(button(MicState.connecting));
    CircularProgressIndicator ring() => tester.widget(find.byType(CircularProgressIndicator));
    expect(ring().value, 0.4);
    progress.value = 0.8;
    await tester.pump();
    expect(ring().value, 0.8);
    progress.value = null;
    await tester.pump();
    expect(ring().value, isNull);
    await tester.pumpWidget(button(MicState.idle));
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byIcon(Icons.mic_rounded), findsOneWidget);
    await tester.pumpWidget(Container());
  });
}
