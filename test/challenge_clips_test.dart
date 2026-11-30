// The challenges on readers' own recordings (tool/make_challenge_clips.py: their audio; what the shipped model heard
// in it, talqin-api's test:hearing; and what the app heard then): each clip replayed through the phone's own tracker,
// set up as each game sets it up (looked for near the question, or only in the passage), its messages taken by the
// app's Recitation as on the phone, and the game's answer judged as its screen judges it:
//   - the next ayah, asked for what the reader recited: right (never wrong); asked for the ayah after the first one
//     (the reader says the shown ayah first): right too;
//   - asked for another surah's ayah: never right, and mostly told wrong (where the reader was);
//   - asked for a look-alike of what they recited: never right, told as the look-alike;
//   - the passage they recited, from memory on hard: most of its words heard.
// Run:  TALQIN_TEST_DATA=assets/riwayat/warsh TALQIN_CLIPS=<bundle> flutter test test/challenge_clips_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/data/api.dart';
import 'package:talqin/data/challenges.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/mutashabihat.dart';
import 'package:talqin/data/settings.dart';
import 'package:talqin/recite/ear.dart';
import 'package:talqin/recite/recitation.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

final data = Platform.environment['TALQIN_TEST_DATA'];
final clips = Platform.environment['TALQIN_CLIPS'];

void main() {
  test('the challenges judge readers\' own recitations right', () async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    final dir = Directory.systemTemp.createTempSync('talqin_clips');
    addTearDown(() => dir.existsSync() ? dir.deleteSync(recursive: true) : null); // no leftovers
    for (final f in ['info.json', 'quran.json', 'sounds.json']) {
      if (File('$data/$f').existsSync()) File('$data/$f').copySync('${dir.path}/$f');
    }
    final settings = await Settings.load();
    final library = Library(Api('http://localhost:9'), 'warsh', dir: dir);
    await library.open();
    final index = library.index!;
    final r = Recitation(settings, library, Ear());
    final muts = Mutashabihat(read: () async => File('assets/mutashabihat.json').readAsString());
    final sounds = Sounds(jsonDecode(File('$clips/sounds.json').readAsStringSync()) as Map<String, dynamic>);
    final words = jsonDecode(File('$clips/words.json').readAsStringSync()) as Map<String, dynamic>;
    final tracker = Tracker(sounds, Locator(sounds), Uint8List.fromList((words['sura'] as List).cast<int>()),
        Uint16List.fromList((words['ayah'] as List).cast<int>()));
    final meta = jsonDecode(File('$clips/meta.json').readAsStringSync()) as Map<String, dynamic>;

    List<Token> tokens(Object? xs) =>
        [for (final x in xs as List) (code: (x as List)[0] as int, t: (x[1] as num).toDouble())];

    /// [name] heard again from [word] (null: looked for, first in [near]), only in [within] if given; after each piece
    /// of audio, [done] asked whether to stop (the screen's answer decided).
    void replay(String name, {int? word, (int, int)? within, (int, int)? near, bool Function()? done}) {
      final bytes = File('$clips/$name.f32').readAsBytesSync();
      final audio = bytes.buffer.asFloat32List(bytes.offsetInBytes, bytes.lengthInBytes ~/ 4);
      final heard = jsonDecode(File('$clips/tokens/$name.json').readAsStringSync()) as Map<String, dynamic>;
      tracker.start(word, TrackOptions.alone, within: within, near: near);
      r.debugState(Status.idle);
      r.clear();
      r
        ..startedAt = word
        ..near = word == null ? near : null
        ..marker.value = Marker(word != null ? word - 1 : null, null, before: true)
        ..debugState(Status.mic, Tracking.device);
      final debug = Platform.environment['TALQIN_CLIP_DEBUG'] == name;
      var t = 0.0;
      void take(List<Message> out) {
        for (final m in out) {
          if (m is! PlaceMessage) r.debugTake(m, fromServer: false);
          // ignore: avoid_print
          if (debug && m is! PlaceMessage) print('${t.toStringAsFixed(1)}s ${jsonEncode(m.toJson()).replaceAll(RegExp(r'"(t0|t1|exp|got|conf)":[^,}]*,?'), '')}');
        }
      }

      var k = 0;
      for (final step in (heard['steps'] as List).cast<Map<String, dynamic>>()) {
        final pcm = Float32List.fromList(Float32List.sublistView(audio, k, min(k + 1600, audio.length)));
        k += 1600;
        t = k / 16000;
        take(tracker.update(pcm, tokens(step['tokens']), (step['heardS'] as num).toDouble()));
        if (done?.call() ?? false) return;
      }
      final flush = heard['flush'] as Map<String, dynamic>;
      take(tracker.update(Float32List(0), tokens(flush['tokens']), (flush['heardS'] as num).toDouble()));
      take(tracker.stop());
    }

    Heard now() {
      final e = r.elsewhere;
      return heardOf(r.said, {for (final e in r.verdicts.entries) e.key: e.value.v != Verdict.missing},
          at: r.marker.value.before ? null : r.marker.value.current, elsewhere: e == null ? null : (e.w0, e.w1));
    }

    Question? lastAsked;
    int? lastPlace;
    var lastPast = false;

    /// [x] asked, the clip [name] recited: the first answer judged (pending: none by its end), and where.
    ({Outcome outcome, int? place, bool past}) ask(String name, Question x) {
      var j = (outcome: Outcome.pending, place: null as int?, past: false);
      final shown = x.shown(index);
      lastAsked = x;
      replay(name, near: (shown.$1, max(shown.$2, x.target.$2)), done: () {
        j = judge(index, x, now());
        return j.outcome != Outcome.pending || j.past;
      });
      lastPlace = j.place;
      lastPast = j.past;
      return j;
    }

    Question next(int promptFirst) {
      final t0 = ayahEnd(index, promptFirst) + 1;
      final t = (t0, ayahEnd(index, t0));
      return Question(Game.nextAyah, prompt: (promptFirst, t0 - 1), target: t, need: needOf(index, t));
    }

    final counts = <String, Map<Outcome, int>>{};
    final wrongly = <String>[], unfinished = <String>[];
    String where(int? w) => w == null ? '-' : '${index.q.sura[w]}:${index.q.ayah[w]}';
    String said() {
      final xs = heardWords(r.said, {for (final e in r.verdicts.entries) e.key: e.value.v != Verdict.missing}).toList()
        ..sort();
      final runs = <String>[];
      for (var i = 0; i < xs.length; i++) {
        var j = i;
        while (j + 1 < xs.length && xs[j + 1] == xs[j] + 1) {
          j++;
        }
        runs.add('${where(xs[i])}(${xs[j] - xs[i] + 1})');
        i = j;
      }
      return runs.join(' ');
    }

    final past = <String, int>{};
    void count(String what, String name, Outcome o, {required Outcome want, Outcome? never}) {
      if (o == Outcome.pending && lastPast) past[what] = (past[what] ?? 0) + 1;
      if (o == Outcome.pending && want == Outcome.right) {
        // not judged right: what of the target was heard (its last word?), and how much
        final x = lastAsked!, t = [for (var w = x.target.$1; w <= x.target.$2; w++) w];
        final all = heardWords(r.said, {for (final e in r.verdicts.entries) e.key: e.value.v != Verdict.missing});
        unfinished.add('$what: $name asked ${where(x.target.$1)} (${t.length} words): heard ${t.where(all.contains).length}, '
            'its last ${all.contains(t.last) ? 'heard' : 'not heard'}; heard: ${said()}');
      }
      (counts[what] ??= {})[o] = (counts[what]![o] ?? 0) + 1;
      if (o == never) {
        final x = lastAsked!;
        wrongly.add('$what: $name ${o.name} (asked ${where(x.target.$1)}, place ${where(lastPlace)}, '
            'elsewhere ${where(r.elsewhere?.w0)}, heard: ${said()}; labels ${meta[name]})');
      }
    }

    final heardShare = <double>[];
    final groups = await muts.all();
    for (final name in (meta.keys.toList()..sort())) {
      if (!File('$clips/tokens/$name.json').existsSync()) continue;
      final m = meta[name] as Map<String, dynamic>;
      final sura = m['sura'] as int;
      // what was recited: as the tracker hears it in the recording, looked for only in the ayahs the app heard then
      // (and one more on each side: those labels are not reviewed)
      final f0 = max(1, (m['first'] as int) - 1), l0 = min(index.ayahCount(sura), (m['last'] as int) + 1);
      final w0 = index.startWord(sura, f0)!, w1 = ayahEnd(index, index.firstWord(sura, l0)!);
      replay(name, word: index.firstWord(sura, f0), within: (w0, w1));
      final all = heardWords(r.said, {for (final e in r.verdicts.entries) e.key: e.value.v != Verdict.missing});
      final heardAyahs = [for (final w in all) if (index.q.ayah[w] != 0 && index.q.sura[w] == sura) index.q.ayah[w]]..sort();
      if (heardAyahs.isEmpty) continue;
      // an ayah counts as recited when most of its words were heard
      bool recited(int a) {
        final f = index.firstWord(sura, a)!, e = ayahEnd(index, f);
        return [for (var w = f; w <= e; w++) if (all.contains(w)) w].length >= (e - f + 1) * 0.6;
      }
      final first = [for (var a = heardAyahs.first; a <= heardAyahs.last; a++) if (recited(a)) a].firstOrNull;
      if (first == null) continue;
      var last = first;
      while (last + 1 <= heardAyahs.last && recited(last + 1)) {
        last++;
      }
      final a = index.firstWord(sura, first)!;
      // the passage they recited, from memory (hard): its words heard
      final p = Passage(index, (a, ayahEnd(index, index.firstWord(sura, last)!)), Level.hard);
      final missing = [for (final e in r.verdicts.entries) if (e.value.v == Verdict.missing) e.key];
      p.take(all, missing, r.marker.value.current);
      heardShare.add(p.toRecite == 0 ? 1 : p.heard.where((w) => w >= p.first && w <= p.last).length / p.toRecite);
      // the next ayah: the one they started with (the ayah before it shown)
      if (first >= 2) {
        count('next: the ayah recited', name, ask(name, next(index.firstWord(sura, first - 1)!)).outcome,
            want: Outcome.right, never: Outcome.wrong);
      }
      // ...the one after it (they say the shown ayah first)
      if (first + 1 <= last) {
        count('next: after the first ayah', name, ask(name, next(a)).outcome, want: Outcome.right, never: Outcome.wrong);
      }
      // another surah's ayah asked: never right
      final other = sura == 112 ? 113 : 112, o1 = index.firstWord(other, 1)!;
      final wrong = ask(name, next(o1));
      count('next: another surah asked', name, wrong.outcome, want: Outcome.wrong, never: Outcome.right);
      // a look-alike of what they recited asked: never right, told where (in what they recited)
      final g = groups.where((g) => g.src.first.sura == sura && g.src.first.ayah >= max(2, first) && g.src.first.ayah <= last);
      for (final grp in g.take(1)) {
        for (final mm in grp.muts.take(1)) {
          final t0 = index.firstWord(mm.first.sura, mm.first.ayah), p0 = index.firstWord(mm.first.sura, mm.first.ayah - 1);
          final s0 = index.firstWord(grp.src.first.sura, grp.src.first.ayah)!;
          if (t0 == null || p0 == null || mm.first.ayah < 2) continue;
          final t = (t0, ayahEnd(index, index.firstWord(mm.last.sura, mm.last.ayah)!));
          final alike = [(s0, ayahEnd(index, index.firstWord(grp.src.last.sura, grp.src.last.ayah)!))];
          final own = ownWords(index, t, alike);
          if (own.length < 2) continue; // as the game: not asked
          final x = Question(Game.similar,
              prompt: (p0, t0 - 1), target: t, need: needOf(index, t, alike), alike: alike, own: own);
          final j = ask(name, x);
          count('similar: its look-alike asked', name, j.outcome, want: Outcome.wrong, never: Outcome.right);
        }
      }
    }
    r.debugState(Status.idle);
    heardShare.sort();
    // ignore: avoid_print
    print([
      for (final e in counts.entries)
        '${e.key}: ${[for (final o in Outcome.values) '${o.name} ${e.value[o] ?? 0}'].join(', ')}'
            '${past[e.key] != null ? ' (gone past: ${past[e.key]})' : ''}',
      'passages: words heard ${(100 * heardShare.reduce((a, b) => a + b) / heardShare.length).round()}% on average, '
          'median ${(100 * heardShare[heardShare.length ~/ 2]).round()}%, lowest ${(100 * heardShare.first).round()}% '
          '(${heardShare.length} clips)',
      if (wrongly.isNotEmpty) 'WRONGLY JUDGED:\n  ${wrongly.join('\n  ')}',
      if (unfinished.isNotEmpty) 'not judged right:\n  ${unfinished.join('\n  ')}',
    ].join('\n'));
    final right = counts['next: the ayah recited'] ?? {};
    expect(wrongly, isEmpty, reason: 'a reader judged wrong for the right ayah, or right for the wrong one');
    expect((right[Outcome.right] ?? 0) / max(1, right.values.fold(0, (a, b) => a + b)), greaterThanOrEqualTo(0.85),
        reason: 'the ayah recited is heard as right');
    final other = counts['next: another surah asked'] ?? {};
    expect((other[Outcome.wrong] ?? 0) / max(1, other.values.fold(0, (a, b) => a + b)), greaterThanOrEqualTo(0.7),
        reason: 'another place is told wrong');
  }, skip: data == null || clips == null, timeout: const Timeout(Duration(minutes: 20)));
}
