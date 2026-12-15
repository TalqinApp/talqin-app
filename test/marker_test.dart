// The marker on real recitations: short pieces of what the tracker said on recorded reciters (talqin-api's
// record_trace.ts), in marker_cases.json, where the marker used to jump to an alike ayah and back, or turn the page
// and back. Each case says what must hold now: the marker stays on the words said, never goes back, goes back with the
// reciter when they repeat, stays while another surah is offered (the words that were that surah's taken back), or
// gets to the reciter who skipped ahead.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/data/api.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/settings.dart';
import 'package:talqin/recite/ear.dart';
import 'package:talqin/recite/recitation.dart';
import 'package:talqin/ui/mushaf/mushaf_page.dart' show markerWord;
import 'package:talqin_tracker/talqin_tracker.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Recitation r;

  setUpAll(() async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    final settings = await Settings.load();
    final dir = Directory.systemTemp.createTempSync('talqin_marker');
    addTearDown(() => dir.existsSync() ? dir.deleteSync(recursive: true) : null); // no leftovers
    r = Recitation(settings, Library(Api('http://localhost:9'), 'warsh', dir: dir), Ear());
  });

  final cases = jsonDecode(File('test/marker_cases.json').readAsStringSync()) as List;
  for (final c in cases.cast<Map<String, dynamic>>()) {
    test('${c['name']}: ${c['why']}', () {
      r.clear();
      r.marker.value = Marker(c['current'] as int?, c['next'] as int?, before: c['before'] as bool);
      final seen = [markerWord(r.marker.value, Mode.follow)];
      for (final j in (c['messages'] as List).cast<Map<String, dynamic>>()) {
        r.debugTake(Message.fromJson(j)!, fromServer: false);
        final w = markerWord(r.marker.value, Mode.follow);
        if (w != seen.last) seen.add(w);
      }
      final ws = seen.whereType<int>().toList();
      final want = c['expect'] as Map<String, dynamic>;
      final why = 'the marker went $ws';
      if (want['min'] case final int min) expect(ws.reduce(math.min), greaterThanOrEqualTo(min), reason: why);
      if (want['max'] case final int max) expect(ws.reduce(math.max), lessThanOrEqualTo(max), reason: why);
      if (want['on'] == true) {
        for (var i = 1; i < ws.length; i++) {
          expect(ws[i], greaterThan(ws[i - 1]), reason: why);
        }
      }
      if (want['back_to'] case final int to) expect(ws.any((w) => w <= to), isTrue, reason: why);
      if (want['reach'] case final int to) expect(ws.any((w) => w >= to), isTrue, reason: why);
      if (want['end'] case final int end) expect(ws.last, end, reason: why);
      if (want['unsaid'] case [final int a, final int b]) {
        expect(r.said.where((w) => w >= a && w <= b), isEmpty, reason: 'words $a..$b shown said');
      }
      if (want['offer'] case final int sura) {
        // heard in another surah: offered, and going there moves the marker after the phrase heard there
        final there = r.elsewhere;
        expect(there?.sura, sura, reason: 'the surah offered');
        r.goElsewhere();
        expect(r.marker.value.current, there!.w1, reason: 'the marker after going there');
        expect(r.elsewhere, isNull);
      }
    });
  }

  // Another surah heard while the reciter is still speaking: offered at once (not at the pause); and gone by itself
  // once they read on in their surah, a few words on, or when a phrase of theirs is placed here.
  test('another surah offered while reciting, gone when the reciter reads on here', () {
    r.clear();
    r.marker.value = const Marker(99, null, before: true);
    const insan = Candidate(w0: 70000, w1: 70004, sura: 76, ayah: 1, ayahEnd: 1, score: 0.9);
    r.debugTake(const Interim(elsewhere: insan), fromServer: false);
    expect(r.elsewhere?.sura, 76, reason: 'offered while still speaking');
    for (var w = 100; w <= 101; w++) {
      r.debugTake(Interim(word: w, hasSaid: true, said: (w, w)), fromServer: false);
    }
    expect(r.elsewhere, isNotNull, reason: 'two words on: still asked');
    r.debugTake(const Interim(word: 103, hasSaid: true, said: (102, 103)), fromServer: false);
    expect(r.elsewhere, isNull, reason: 'reading on here: the offer goes');
    r.debugTake(const Interim(elsewhere: insan), fromServer: false);
    r.debugTake(Piece(t0: 0, t1: 3, heard: '', w0: 104, w1: 106, words: [for (var w = 104; w <= 106; w++) WordVerdict(w: w, v: Verdict.ok, t0: 0, t1: 0)]),
        fromServer: false);
    expect(r.elsewhere, isNull, reason: 'a phrase placed here: the offer goes');
  });

  // Words of a phrase left out: never shown as said, whether the live words or the phrase placed at the pause tell it.
  test('skipped words are not shown as said', () {
    r.clear();
    r.marker.value = const Marker(199, null, before: true);
    r.debugTake(const Interim(word: 204, hasSaid: true, said: (200, 204), skipped: [202]), fromServer: false);
    expect(r.said.contains(202), isFalse);
    expect(r.said.containsAll([200, 201, 203, 204]), isTrue);
    r.debugTake(const Interim(word: 207, hasSaid: true, said: (205, 207)), fromServer: false);
    r.debugTake(Piece(t0: 0, t1: 4, heard: '', w0: 200, w1: 207, skipped: [206], words: [
      for (var w = 200; w <= 207; w++)
        if (w != 206) WordVerdict(w: w, v: Verdict.ok, t0: 0, t1: 0),
    ]), fromServer: false);
    expect(r.said.contains(206), isFalse, reason: 'said live, left out in the phrase');
    expect(r.verdicts[206]?.v, Verdict.missing);
  });

  // (last: this one leaves a recitation starting, with no model nor server to start it)
  test('a new recitation forgets what the last one heard before it says it starts (a lesson\'s last pass is not '
      'taken as recited from memory while the next connects)', () async {
    r.clear();
    r.debugState(Status.mic, Tracking.device);
    r.debugTake(Interim(word: 20, hasSaid: true, said: (10, 20)), fromServer: false);
    expect(r.said, isNotEmpty);
    r.debugState(Status.idle);
    Set<int>? seen;
    void first() => seen ??= {...r.said};
    r.addListener(first);
    r.ear.debugSet(const EarStatus(EarKind.ready, speed: 3));
    unawaited(r.start(10, Mode.memorize).catchError((Object _) {}));
    expect(r.status, Status.connecting);
    expect(seen, isEmpty, reason: 'the last recitation\'s words, told as this one starts');
    r.removeListener(first);
  });
}
