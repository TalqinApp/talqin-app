// The phone's own ear, in a background isolate so the screen never stutters: sherpa-onnx's native recognizer runs the
// streaming model on the microphone's audio, and talqin_tracker (the same search and rules as the server) turns
// what it hears into the server's messages (the marker, the place found, the phrases). The Dart twin of talqin-web's
// src/device/worker.ts.
import 'dart:convert';
import 'dart:ffi';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;
// The result as JSON, for its start time (the package's getResult leaves it out).
// ignore: implementation_imports
import 'package:sherpa_onnx/src/sherpa_onnx_bindings.dart' show SherpaOnnxBindings;
import 'package:talqin_tracker/talqin_tracker.dart';

const _sr = 16000;

/// What the ear needs to start.
class EarSetup {
  final String model; // model.int8.onnx on the phone
  final String tokens;
  final String sounds; // /v1/riwayat/{id}/sounds
  final Uint8List sura; // of every word
  final Uint16List ayah;
  final bool speedTest; // measure how fast this phone hears (once per model version)
  final int threads;
  final SendPort reply;

  const EarSetup(
      {required this.model,
      required this.tokens,
      required this.sounds,
      required this.sura,
      required this.ayah,
      required this.speedTest,
      required this.threads,
      required this.reply});
}

// The app to the ear.
sealed class ToEar {
  const ToEar();
}

class EarStart extends ToEar {
  final int session; // what the ear answers about this recitation carries its number
  final int? word;
  final TrackOptions opts;
  final (int, int)? within; // a lesson: its first and last word, the only ones searched
  final (int, int)? near; // the place unknown: the pages in view (first and last word), where it is looked for first
  const EarStart(this.session, this.word, this.opts, [this.within, this.near]);
}

class EarAudio extends ToEar {
  final Float32List pcm;
  const EarAudio(this.pcm);
}

class EarSeek extends ToEar {
  final int word;
  const EarSeek(this.word);
}

class EarStop extends ToEar {
  const EarStop();
}

class EarClose extends ToEar {
  const EarClose();
}

// The ear to the app.
sealed class FromEar {
  const FromEar();
}

class EarReady extends FromEar {
  final double speed; // times faster than real time (0: not measured)
  final SendPort port;
  const EarReady(this.speed, this.port);
}

class EarFailed extends FromEar {
  final String why;
  const EarFailed(this.why);
}

class EarOut extends FromEar {
  final int session;
  final List<Message> msgs;
  final double heardS; // seconds of audio heard so far, for the app to see whether the ear keeps up
  const EarOut(this.session, this.msgs, this.heardS);
}

class EarDone extends FromEar {
  final int session;
  const EarDone(this.session);
}

/// sherpa-onnx's streaming recognizer, as talqin_tracker's Hearing uses it.
class SherpaRecognizer implements Recognizer {
  final sherpa.OnlineRecognizer _r;

  SherpaRecognizer(String model, String tokens, int threads)
      : _r = sherpa.OnlineRecognizer(sherpa.OnlineRecognizerConfig(
          feat: const sherpa.FeatureConfig(sampleRate: _sr, featureDim: 80),
          model: sherpa.OnlineModelConfig(
            zipformer2Ctc: sherpa.OnlineZipformer2CtcModelConfig(model: model),
            tokens: tokens,
            numThreads: threads,
            debug: false,
          ),
          enableEndpoint: false,
        ));

  @override
  RecognizerStream createStream() => _Stream(_r.createStream());

  @override
  bool isReady(RecognizerStream s) => _r.isReady((s as _Stream).s);

  @override
  void decode(RecognizerStream s) => _r.decode((s as _Stream).s);

  @override
  void reset(RecognizerStream s) => _r.reset((s as _Stream).s);

  @override
  RecognizerResult getResult(RecognizerStream s) {
    final p = SherpaOnnxBindings.getOnlineStreamResultAsJson!(_r.ptr, (s as _Stream).s.ptr);
    if (p == nullptr) return (tokens: const [], timestamps: const [], startTime: 0);
    final j = jsonDecode(p.toDartString()) as Map<String, dynamic>;
    SherpaOnnxBindings.destroyOnlineStreamResultJson!(p);
    return (
      tokens: (j['tokens'] as List).cast<String>(),
      timestamps: [for (final t in j['timestamps'] as List) (t as num).toDouble()],
      startTime: (j['start_time'] as num?)?.toDouble() ?? 0,
    );
  }

  @override
  void free() => _r.free();
}

class _Stream implements RecognizerStream {
  final sherpa.OnlineStream s;
  _Stream(this.s);

  @override
  void acceptWaveform(Float32List pcm) => s.acceptWaveform(samples: pcm, sampleRate: _sr);

  @override
  void inputFinished() => s.inputFinished();

  @override
  void free() => s.free();
}

/// How many times faster than real time this phone hears: 1 s to warm up, then 4 s of quiet noise.
double speedTest(Hearing h) {
  var seed = 1;
  final noise = Float32List(5 * _sr);
  for (var i = 0; i < noise.length; i++) {
    seed = (seed * 16807) % 2147483647;
    noise[i] = (seed / 2147483647 - 0.5) * 0.02;
  }
  h.begin();
  const step = _sr ~/ 10;
  for (var k = 0; k < _sr; k += step) {
    h.feed(Float32List.sublistView(noise, k, k + step));
  }
  final watch = Stopwatch()..start();
  for (var k = _sr; k < noise.length; k += step) {
    h.feed(Float32List.sublistView(noise, k, k + step));
  }
  final took = watch.elapsedMicroseconds / 1e6;
  h.begin();
  return 4 / (took < 1e-3 ? 1e-3 : took);
}

/// The isolate: loads the model, then follows one recitation at a time.
void earMain(EarSetup setup) {
  final inbox = ReceivePort();
  final Hearing hearing;
  final Tracker tracker;
  try {
    sherpa.initBindings();
    final sounds = Sounds(jsonDecode(setup.sounds) as Map<String, dynamic>);
    hearing = Hearing(SherpaRecognizer(setup.model, setup.tokens, setup.threads), sounds); // ~8 s on a slow phone
    tracker = Tracker(sounds, Locator(sounds), setup.sura, setup.ayah);
    setup.reply.send(EarReady(setup.speedTest ? speedTest(hearing) : 0, inbox.sendPort));
  } on Object catch (e) {
    setup.reply.send(EarFailed('$e'));
    inbox.close();
    return;
  }
  var session = -1;
  inbox.listen((msg) {
    try {
      switch (msg) {
        case EarStart(session: final n, :final word, :final opts, :final within, :final near):
          session = n;
          hearing.begin();
          tracker.start(word, opts, within: within, near: near);
        case EarAudio(:final pcm):
          final outs = tracker.update(pcm, hearing.feed(pcm), hearing.fedS);
          if (tracker.canRestart() && hearing.segmentTokens > 0) hearing.restart();
          setup.reply.send(EarOut(session, outs, hearing.fedS));
        case EarSeek(:final word):
          tracker.seek(word); // what was said before it is not heard again from there
        case EarStop():
          final outs = tracker.update(Float32List(0), hearing.flush(), hearing.fedS + 0.5);
          setup.reply.send(EarOut(session, [...outs, ...tracker.stop()], hearing.fedS));
          setup.reply.send(EarDone(session));
        case EarClose():
          hearing.free();
          inbox.close();
      }
    } on Object catch (e) {
      setup.reply.send(EarFailed('$e'));
    }
  });
}
