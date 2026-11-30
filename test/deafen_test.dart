// A word's sheet open while reciting: the microphone's sound reaches nothing (the voice played back, the word said to
// oneself), and it is heard again once the sheet closes, after half a second of echo; open it again, muted again.
// Closing it twice counts once; a second sheet over it keeps it muted until both close (Recitation.deafen).
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/data/api.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/settings.dart';
import 'package:talqin/recite/ear.dart';
import 'package:talqin/recite/recitation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Recitation r;

  setUp(() async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    final settings = await Settings.load();
    final dir = Directory.systemTemp.createTempSync('talqin_deafen');
    addTearDown(() => dir.existsSync() ? dir.deleteSync(recursive: true) : null); // no leftovers
    r = Recitation(settings, Library(Api('http://localhost:9'), 'warsh', dir: dir), Ear());
  });

  // half a second of the reader's voice at a time: the echo after a sheet closes is one such block
  final voice = Float32List.fromList(List.filled(8000, 0.3));
  bool heard() => r.debugHear(voice).any((x) => x != 0);

  test('open: muted; closed: heard again after the echo; open again: muted again', () {
    expect(heard(), isTrue);
    for (var round = 0; round < 3; round++) {
      final close = r.deafen(); // the sheet opens
      expect([heard(), heard(), heard()], [false, false, false], reason: 'round $round: open');
      close(); // the sheet closes
      expect(heard(), isFalse, reason: 'round $round: the echo of what played'); // half a second
      expect([heard(), heard()], [true, true], reason: 'round $round: closed');
    }
  });

  test('closed twice counts once; a sheet over another keeps it muted until both close', () {
    final word = r.deafen();
    final report = r.deafen(); // the report form over the word's sheet
    word();
    word(); // closed again (a second call does nothing)
    expect(heard(), isFalse); // the report form is still open
    report();
    expect(heard(), isFalse); // the echo
    expect(heard(), isTrue);
    final again = r.deafen();
    expect(heard(), isFalse); // a new sheet: muted, the earlier double close took nothing from it
    again();
  });

  test('nothing muted when no sheet was opened', () {
    expect([for (var i = 0; i < 4; i++) heard()], [true, true, true, true]);
  });
}
