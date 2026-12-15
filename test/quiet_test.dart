// A recitation stops by itself when no recitation is heard (lib/recite/quiet.dart): what counts as the Quran heard,
// and the 25 s window. With traces of talqin-api's tracker (packages/tracker: npm run test:trace, on a bundle made by
// the training repo's make_tracker_bundle.py) it is also tried on real recitations, every second as the app does:
//   TALQIN_TRACE=<trace.jsonl> flutter test test/quiet_test.dart        recitations: never stopped while reciting
//   TALQIN_NOISE_TRACE=<trace.jsonl> flutter test test/quiet_test.dart  talk, noise...: each stops (said when)
// (With mistake detection, the traces have only the phone's messages, not the server's: harder than in the app.)
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/recite/quiet.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

/// Each run of a trace (a recording, a way of starting): how long it is, and the tracker's messages with when.
Map<String, (double, List<(double, Message)>)> _runs(String path) {
  final runs = <String, (double, List<(double, Message)>)>{};
  String? run;
  for (final line in File(path).readAsLinesSync()) {
    if (line.isEmpty) continue;
    final j = jsonDecode(line) as Map<String, dynamic>;
    if (j.containsKey('rec')) {
      run = '${j['rec']} ${j['how']}';
      runs[run] = (0, []);
      continue;
    }
    final t = (j['heardS'] as num?)?.toDouble();
    if (t == null || run == null) continue;
    final msgs = runs[run]!.$2;
    for (final o in j['out'] as List) {
      final m = o as Map<String, dynamic>;
      final msg = m['type'] == 'place'
          ? PlaceMessage(t: (m['t'] as num).toDouble(), w0: m['w0'] as int, w1: m['w1'] as int)
          : Message.fromJson(m);
      if (msg != null) msgs.add((t, msg));
    }
    runs[run] = (t, msgs);
  }
  return runs;
}

/// When the app would stop it (checked every half second), and when the Quran was last heard in it.
(double?, double) _replay(double end, List<(double, Message)> msgs) {
  final watch = QuietWatch();
  double? stop;
  var last = 0.0;
  var i = 0;
  for (var t = 0.5; t <= end; t += 0.5) {
    while (i < msgs.length && msgs[i].$1 <= t) {
      final (at, m) = msgs[i++];
      watch.take(m, at);
      if (QuietWatch.wordsOf(m) != null) last = at;
    }
    if (stop == null && watch.quiet(t)) stop = t;
  }
  return (stop, last);
}

void main() {
  Interim said(int w0, int w1) => Interim(word: w1, hasSaid: true, said: (w0, w1));

  test('not before the window, then fewer than three words of the Quran in it stop', () {
    final w = QuietWatch();
    expect(w.quiet(10), isFalse); // too soon to tell
    expect(w.quiet(24.9), isFalse);
    expect(w.quiet(25), isTrue); // nothing heard
    w.take(said(10, 11), 26);
    expect(w.quiet(30), isTrue); // two words: a match now and then in talk or noise
    w.take(said(11, 12), 30);
    expect(w.quiet(31), isFalse); // three
    expect(w.quiet(50.9), isFalse);
    expect(w.quiet(51), isTrue); // the first two left the window
  });

  test('back from looking at a word (nothing heard meanwhile): a whole window again before stopping', () {
    final w = QuietWatch();
    w.take(said(10, 12), 5);
    expect(w.quiet(40), isTrue); // 35 s with the sheet open and nothing heard: would stop
    w.reset(40.5); // the sheet closed at 40 s
    expect(w.quiet(60), isFalse);
    expect(w.quiet(65.4), isFalse);
    expect(w.quiet(65.5), isTrue); // a whole window after it, still nothing
  });

  test('what counts: words followed or placed, here or elsewhere, found, a sure likely ayah', () {
    final cand = Candidate(w0: 1, w1: 4, sura: 1, ayah: 1, ayahEnd: 2, score: 0.8);
    final weak = Candidate(w0: 1, w1: 4, sura: 1, ayah: 1, ayahEnd: 2, score: 0.5);
    for (final (m, counts) in [
      (said(5, 9), true),
      (Interim(word: 9, hasSaid: true), false), // following, not sure of the words
      (Interim(elsewhere: cand), true),
      (Interim(candidates: [cand]), true),
      (Interim(candidates: [weak]), false),
      (Interim(next: 10), false), // a guess as the voice comes back
      (Piece(t0: 0, t1: 2, heard: '', w0: 5, w1: 9), true),
      (Piece(t0: 0, t1: 2, heard: '', elsewhere: cand), true),
      (Piece(t0: 0, t1: 2, heard: '', candidates: [weak]), false),
      (const PlaceMessage(t: 1, w0: 5, w1: 9), true),
    ]) {
      final w = QuietWatch()..take(m, 20);
      expect(w.quiet(30), !counts, reason: jsonEncode(m.toJson()));
    }
  });

  final real = Platform.environment['TALQIN_TRACE'];
  test('real recitations: never stopped while reciting', () {
    for (final MapEntry(key: run, value: (end, msgs)) in _runs(real!).entries) {
      final (stop, last) = _replay(end, msgs);
      // ignore: avoid_print
      print('$run: ${end.round()} s, recited until $last s, stopped ${stop == null ? 'never' : 'at $stop s'}');
      expect(stop == null || stop > last, isTrue, reason: '$run stopped at $stop s, recited until $last s');
    }
  }, skip: real == null ? 'TALQIN_TRACE not set' : false);

  final noise = Platform.environment['TALQIN_NOISE_TRACE'];
  test('talk, noise, a recitation then quiet: stopped', () {
    for (final MapEntry(key: run, value: (end, msgs)) in _runs(noise!).entries) {
      final (stop, last) = _replay(end, msgs);
      // ignore: avoid_print
      print('$run: stopped at ${stop ?? '-'} s (the Quran last heard at $last s)');
      expect(stop, isNotNull, reason: run);
    }
  }, skip: noise == null ? 'TALQIN_NOISE_TRACE not set' : false);
}
