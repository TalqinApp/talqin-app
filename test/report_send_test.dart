// Sending a report (report_sheet.dart): once at a time (pressed again while it is sent: nothing more), with the sound
// of the phrase the word was said in and every word said in it; another word of a phrase already sent points to its
// sound (audio_of) rather than sending it again, waiting for it if it is still being sent; its own sound when that one
// was not kept, or is gone on the server (409).
import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/ui/report_sheet.dart';
import 'package:talqin/ui/word_sheet.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

void main() {
  final calls = <(Map<String, Object?>, int)>[]; // what was sent: the data, the sound's length
  var lastId = 0;
  setUp(calls.clear);

  /// The server: keeps each report (and its sound, or the one it points to).
  Future<(int, Object?)> server(Map<String, Object?> data, Uint8List sound) async {
    calls.add((data, sound.length));
    return (200, {'reported': true, 'id': ++lastId, 'audio': sound.isNotEmpty || data['audio_of'] != null});
  }

  ReportClip clip(String recitation, double a, double b, double t0, double t1) => ReportClip(
      recitation: recitation,
      a: a,
      b: b,
      t0: t0,
      t1: t1,
      sound: (a, b) => Uint8List(((b - a) * 100).round()),
      words: (a, b) => [
            {'w': 1, 't0': 0.0, 't1': double.parse((b - a).toStringAsFixed(2))}
          ]);

  Map<String, Object?> details(int call) => calls[call].$1['details']! as Map<String, Object?>;

  test('the phrase sent once: another word in it points to its sound', () async {
    expect(await sendReport('r1:10', {'word': 10}, clip('r1', 2, 6, 3, 3.4), server), isTrue);
    expect(calls[0].$2, 400); // its sound
    expect((calls[0].$1['audio_of'], details(0)['word_at']), (null, 1.0));
    expect(details(0)['clip'], [2.0, 6.0]);
    expect(details(0)['words'], [
      {'w': 1, 't0': 0.0, 't1': 4.0}
    ]);
    final first = lastId;
    // another word of the phrase (its own stretch a little different): the first one's sound, its place in it
    expect(await sendReport('r1:11', {'word': 11}, clip('r1', 2.1, 6.5, 4, 4.3), server), isTrue);
    expect((calls[1].$2, calls[1].$1['audio_of'], details(1)['word_at']), (0, first, 2.0));
    expect(details(1)['clip'], [2.0, 6.0]);
    // a word outside it, or the same times in another recitation: their own
    expect(await sendReport('r1:12', {'word': 12}, clip('r1', 6, 9, 6.5, 7), server), isTrue);
    expect(await sendReport('r2:10', {'word': 10}, clip('r2', 2, 6, 3, 3.4), server), isTrue);
    expect([calls[2].$2, calls[3].$2], [300, 400]);
    expect([calls[2].$1['audio_of'], calls[3].$1['audio_of']], [null, null]);
  });

  test('while it is sent: turning, pressed again does nothing; a word of the same phrase waits for it', () async {
    final gate = Completer<void>();
    Future<(int, Object?)> slow(Map<String, Object?> data, Uint8List sound) async {
      if (calls.isEmpty) {
        calls.add((data, sound.length));
        await gate.future;
        return (200, {'reported': true, 'id': 77, 'audio': true});
      }
      return server(data, sound);
    }

    final one = sendReport('r3:1', {'word': 1}, clip('r3', 0, 5, 1, 1.5), slow);
    expect(reportsSending.value, contains('r3:1'));
    expect(await sendReport('r3:1', {'word': 1}, clip('r3', 0, 5, 1, 1.5), slow), isFalse); // not twice
    final two = sendReport('r3:2', {'word': 2}, clip('r3', 0, 5, 2, 2.5), slow);
    await pumpEventQueue();
    expect(calls.length, 1); // the second waits for the first one's sound
    expect(reportsSending.value, containsAll(['r3:1', 'r3:2']));
    gate.complete();
    expect(await one, isTrue);
    expect(await two, isTrue);
    expect((calls.length, calls[1].$2, calls[1].$1['audio_of']), (2, 0, 77));
    expect(reportsSending.value, isEmpty);
  });

  test('not kept (failed), or gone on the server: the next word sends its own sound', () async {
    var fail = true;
    Future<(int, Object?)> flaky(Map<String, Object?> data, Uint8List sound) async {
      if (fail) {
        calls.add((data, sound.length));
        fail = false;
        return (500, null);
      }
      if (data['audio_of'] != null) {
        calls.add((data, sound.length));
        return (409, {'detail': 'audio_of: no such sound'});
      }
      return server(data, sound);
    }

    expect(await sendReport('r4:1', {'word': 1}, clip('r4', 0, 5, 1, 1.5), flaky), isFalse);
    expect(await sendReport('r4:2', {'word': 2}, clip('r4', 0, 5, 2, 2.5), flaky), isTrue);
    expect((calls[1].$2, calls[1].$1['audio_of']), (500, null)); // its own: the first one was not kept
    final second = lastId;
    expect(await sendReport('r4:3', {'word': 3}, clip('r4', 0, 5, 3, 3.5), flaky), isTrue);
    expect((calls[2].$2, calls[2].$1['audio_of']), (0, second)); // pointed to the second one's...
    expect((calls[3].$2, calls[3].$1['audio_of']), (500, null)); // ...gone (409): sent its own
  });

  test('the words said in a stretch: in the order said, their times in it, extra words too', () {
    final text = ['w0', 'w1', 'w2', 'w3'];
    const v = [
      WordVerdict(w: 2, v: Verdict.letter, t0: 5.0, t1: 5.6),
      WordVerdict(w: 1, v: Verdict.ok, t0: 4.2, t1: 4.9),
      WordVerdict(w: 3, v: Verdict.ok, t0: 9.0, t1: 9.5), // after the stretch
      WordVerdict(w: 0, v: Verdict.ok, t0: 1.0, t1: 1.5), // before it
    ];
    const x = [Extra(after: 1, got: 'زِدْ', t0: 4.9, t1: 5.0)];
    expect(wordsIn(v, x, text, 4.0, 6.0), [
      {'w': 1, 'text': 'w1', 'v': 'ok', 't0': 0.2, 't1': 0.9},
      {'after': 1, 'got': 'زِدْ', 't0': 0.9, 't1': 1.0},
      {'w': 2, 'text': 'w2', 'v': 'letter', 't0': 1.0, 't1': 1.6},
    ]);
  });
}
