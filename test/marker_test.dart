// The marker on real recitations: short pieces of what the tracker said on recorded reciters (talqin-api's
// record_trace.ts), in marker_cases.json, where the marker used to jump to an alike ayah and back, or turn the page
// and back. Each case says what must hold now: the marker stays on the words said, never goes back, goes back with the
// reciter when they repeat, or stays while another surah is offered.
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
}
