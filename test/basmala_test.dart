// A basmala said where the reader is (recitation.dart): in a surah, or before a surah that starts on another page, it
// is not a place (the marker stays, nothing shows as said, no verdicts); before a surah that starts on the same page,
// it is (the reader starts that surah).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/data/api.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/settings.dart';
import 'package:talqin/recite/ear.dart';
import 'package:talqin/recite/recitation.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Recitation r;
  late QuranIndex index;

  setUpAll(() async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    final settings = await Settings.load();
    final dir = Directory.systemTemp.createTempSync('talqin_bas');
    addTearDown(() => dir.existsSync() ? dir.deleteSync(recursive: true) : null); // no leftovers
    final library = Library(Api('http://localhost:9'), 'warsh', dir: dir);
    index = QuranIndex(QuranData.fromJson(
        jsonDecode(File('assets/riwayat/warsh/quran.json').readAsStringSync()) as Map<String, dynamic>));
    library.index = index;
    r = Recitation(settings, library, Ear());
  });

  setUp(() {
    r.clear();
    r.mode = Mode.follow;
  });

  (int, int) basmalaOf(int sura) {
    final first = index.startWord(sura, 1)!; // the basmala's first word
    var last = first;
    while (index.q.ayah[last + 1] == 0) {
      last++;
    }
    return (first, last);
  }

  Map<String, dynamic> piece(int w0, int w1) => {
        'type': 'piece', 't0': 0.0, 't1': 1.0, 'w0': w0, 'w1': w1,
        'words': [for (var w = w0; w <= w1; w++) {'w': w, 'v': 'ok', 't0': 0.1, 't1': 0.5}],
      };

  test('in a surah, a basmala said keeps the marker where it is', () {
    final at = index.firstWord(2, 9)!; // Al-Baqarah 2:9, page 3; its basmala is on page 2
    r.marker.value = Marker(at - 1, null, before: true);
    final (b0, b1) = basmalaOf(2);
    expect(index.pageOf(b0), isNot(index.pageOf(at)));
    r.debugTake(Interim(word: b1, hasSaid: true, said: (b0, b1)), fromServer: false);
    expect(r.marker.value.current, at - 1);
    expect(r.said, isEmpty);
    r.debugTake(Message.fromJson(piece(b0, b1))!, fromServer: false);
    expect(r.marker.value.current, at - 1);
    expect(r.verdicts, isEmpty);
  });

  test('before a surah that starts on the same page, the basmala is taken', () {
    final (b0, b1) = basmalaOf(113); // Al-Falaq starts on the page Al-Ikhlas ends on
    final end112 = b0 - 1;
    expect(index.pageOf(end112), index.pageOf(b0));
    r.marker.value = Marker(end112, null);
    r.debugTake(Interim(word: b1, hasSaid: true, said: (b0, b1)), fromServer: false);
    expect(r.said, containsAll([for (var w = b0; w <= b1; w++) w]));
  });
}
