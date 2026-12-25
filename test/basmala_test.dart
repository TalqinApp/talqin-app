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

  test('the next surah\'s basmala, on the next page, said after the surah before it: taken', () {
    // the first surah after the Fatiha that starts at the top of a page
    final sura = [for (var s = 3; s <= 114; s++) s].firstWhere((s) {
      final b0 = basmalaOf(s).$1;
      return index.pageOf(b0 - 1) != index.pageOf(b0);
    });
    final (b0, b1) = basmalaOf(sura);
    for (final at in [b0 - 1, b0 - 2]) {
      // the marker on the surah before's last word, or a word behind
      r.clear();
      r.marker.value = Marker(at, null);
      r.debugTake(Interim(word: b1, hasSaid: true, said: (b0, b1)), fromServer: false);
      expect(r.said, containsAll([for (var w = b0; w <= b1; w++) w]), reason: 'sura $sura, marker at $at');
    }
  });

  // The Warsh 6236 Mushaf (Kufan): the Fatiha's basmala is its first ayah. Its page in view and no place given, the
  // tracker starts on it, so it is lit as it is said; recited before another surah, it is taken back and the reader is
  // taken there at once.
  group('the Fatiha\'s page in view, its basmala an ayah', () {
    late (int, int) bas;
    late int hamd;
    setUp(() {
      bas = (0, index.firstWord(1, 1)! - 1);
      hamd = index.firstWord(1, 1)!;
      r.debugFatihaInView();
    });

    test('said: lit as it is said, then the Fatiha followed on', () {
      r.debugTake(Interim(word: 2, hasSaid: true, said: (0, 2)), fromServer: false);
      expect(r.said, {0, 1, 2});
      expect(r.marker.value.current, 2);
      r.debugTake(Interim(word: bas.$2, hasSaid: true, said: (0, bas.$2)), fromServer: false);
      r.debugTake(Message.fromJson(piece(bas.$1, bas.$2))!, fromServer: false);
      r.debugTake(Interim(word: hamd + 1, hasSaid: true, said: (hamd, hamd + 1)), fromServer: false);
      r.debugTake(Message.fromJson(piece(hamd, hamd + 1))!, fromServer: false);
      expect(r.said, containsAll([for (var w = 0; w <= hamd + 1; w++) w]));
      expect(r.marker.value.current, hamd + 1);
      // further on, another surah heard is only offered (the reader is in the Fatiha)
      final there = Candidate(w0: index.firstWord(67, 1)!, w1: index.firstWord(67, 1)! + 3, sura: 67, ayah: 1, ayahEnd: 1,
          score: 0.9);
      r.debugTake(Interim(elsewhere: there), fromServer: false);
      expect((r.elsewhere?.sura, r.said.contains(0)), (67, true));
    });

    test('said before another surah (offered as it is heard): taken back, and there at once', () {
      r.debugTake(Interim(word: bas.$2, hasSaid: true, said: bas), fromServer: false);
      r.debugTake(Message.fromJson(piece(bas.$1, bas.$2))!, fromServer: false);
      expect(r.said, containsAll([0, bas.$2]));
      final w0 = index.firstWord(67, 7)!;
      r.debugTake(Interim(elsewhere: Candidate(w0: w0, w1: w0 + 4, sura: 67, ayah: 7, ayahEnd: 7, score: 0.9)),
          fromServer: false);
      expect(r.elsewhere, isNull);
      expect((r.found, r.marker.value.current, r.marker.value.before), (w0, w0 + 4, true));
      expect(r.said, {for (var w = w0; w <= w0 + 4; w++) w});
      expect(r.unsaid, containsAll([0, bas.$2]));
    });

    test('another surah found first (the basmala in the same phrase): the basmala taken back', () {
      r.debugTake(Interim(word: bas.$2, hasSaid: true, said: bas), fromServer: false);
      final w0 = index.firstWord(112, 1)!;
      r.debugTake(Interim(word: w0 + 2, hasSaid: true, said: (w0, w0 + 2), found: true), fromServer: false);
      expect(r.found, w0);
      expect(r.said, {w0, w0 + 1, w0 + 2});
    });

    test('no guess in a Mushaf counting it as a basmala: a basmala said with no place is not lit', () {
      r.clear();
      r.debugTake(Interim(word: bas.$2, hasSaid: true, said: bas), fromServer: false);
      expect(r.said, isEmpty);
    });
  });
}
