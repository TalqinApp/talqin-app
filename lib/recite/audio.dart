// Audio in and out: the microphone as 16 kHz float32 in 0.1 s pieces (what the model hears), everything recorded in
// this recitation (to hear any stretch of it again), and playback of a stretch.
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

const int sr = 16000;
const int block = sr ~/ 10; // 0.1 s, as the web page sends it

/// For testing on a phone: `--dart-define=TALQIN_FAKE_MIC=name.f32` makes the app hear that file (16 kHz float32,
/// pushed to the app's own folder: /sdcard/Android/data/(app id)/files/) at the speed of a real microphone.
const fakeMic = String.fromEnvironment('TALQIN_FAKE_MIC');

class MicDenied implements Exception {}

/// A computer with no microphone at all, as its system reports.
class NoMic implements Exception {}

/// The microphone (or the test file): 0.1 s pieces of 16 kHz audio to [onBlock].
class Mic {
  AudioRecorder? _recorder; // made on first use (the plugin is not touched before)
  AudioRecorder get _rec => _recorder ??= AudioRecorder();
  StreamSubscription<Uint8List>? _sub;
  Timer? _fake;
  final _pending = Float32List(block);
  int _filled = 0;
  int? _oddByte; // half of a 16-bit sample cut between two pieces

  /// With Bluetooth earbuds or a headset connected (Android): heard through their microphone (true), or the device's
  /// own (false, the default). Theirs comes as in a phone call (often 8 kHz, compressed, their own noise cutting): the
  /// model follows far fewer words in it (mic_choice.dart asks the reader).
  bool headset = false;

  /// No microphone at all, as the system reports (Windows, Linux; false when not known, and elsewhere: a browser's list
  /// is empty after any failure, a refused microphone too).
  Future<bool> noneFound() async {
    if (kIsWeb || !(Platform.isWindows || Platform.isLinux)) return false;
    try {
      return (await _rec.listInputDevices()).isEmpty;
    } on Object catch (e) {
      debugPrint('mic: inputs not read ($e)');
      return false;
    }
  }

  /// Bluetooth earbuds or a headset with a microphone connected (Android only: elsewhere the system chooses).
  Future<bool> headsetConnected() async {
    if (kIsWeb || !Platform.isAndroid || fakeMic.isNotEmpty) return false;
    try {
      final inputs = await _rec.listInputDevices();
      return inputs.any((d) => d.type == InputDeviceType.bluetoothSco || d.type == InputDeviceType.bluetoothLe);
    } on Object catch (e) {
      debugPrint('mic: inputs not read ($e)');
      return false;
    }
  }

  Future<void> start(void Function(Float32List pcm) onBlock) async {
    _filled = 0;
    _oddByte = null;
    if (fakeMic.isNotEmpty) return _startFake(onBlock);
    if (await noneFound()) throw NoMic();
    if (!await _rec.hasPermission()) throw MicDenied();
    final stream = await _rec.startStream(RecordConfig(
      encoder: AudioEncoder.pcm16bits,
      sampleRate: sr,
      numChannels: 1,
      // As the web page: noise suppression and echo cancellation eat long madd vowels; level control helps a far mic.
      autoGain: true,
      echoCancel: false,
      noiseSuppress: false,
      androidConfig: AndroidRecordConfig(audioSource: AndroidAudioSource.voiceRecognition, manageBluetooth: headset),
      audioInterruption: AudioInterruptionMode.none,
    ));
    _sub = stream.listen((bytes) => _take(bytes, onBlock));
  }

  void _take(Uint8List bytes, void Function(Float32List) onBlock) {
    var i = 0;
    if (_oddByte != null && bytes.isNotEmpty) {
      _push((bytes[0] << 8 | _oddByte!).toSigned(16) / 32768.0, onBlock);
      _oddByte = null;
      i = 1;
    }
    for (; i + 1 < bytes.length; i += 2) {
      _push((bytes[i + 1] << 8 | bytes[i]).toSigned(16) / 32768.0, onBlock);
    }
    if (i < bytes.length) _oddByte = bytes[i];
  }

  void _push(double v, void Function(Float32List) onBlock) {
    _pending[_filled++] = v;
    if (_filled == block) {
      _filled = 0;
      onBlock(Float32List.fromList(_pending));
    }
  }

  Future<void> _startFake(void Function(Float32List) onBlock) async {
    final dir = Platform.isAndroid ? await getExternalStorageDirectory() : await getApplicationDocumentsDirectory();
    final bytes = await File('${dir!.path}/$fakeMic').readAsBytes();
    final audio = bytes.buffer.asFloat32List(bytes.offsetInBytes, bytes.lengthInBytes ~/ 4);
    var sent = 0; // blocks given so far
    final watch = Stopwatch()..start();
    _fake = Timer.periodic(const Duration(milliseconds: 20), (_) {
      // as a real microphone: the audio comes as time passes, never faster (then silence, until stopped)
      while ((sent + 1) * block <= watch.elapsedMilliseconds * sr ~/ 1000) {
        final at = sent * block;
        final out = at + block <= audio.length
            ? Float32List.fromList(Float32List.sublistView(audio, at, at + block))
            : Float32List(block);
        sent++;
        onBlock(out);
      }
    });
  }

  Future<void> stop() async {
    _fake?.cancel();
    _fake = null;
    await _sub?.cancel();
    _sub = null;
    // a recorder that never came up (no microphone, its plugin missing): nothing to stop, never an error here
    try {
      if (fakeMic.isEmpty && _recorder != null && await _rec.isRecording()) await _rec.stop();
    } on Object catch (e) {
      debugPrint('mic: not stopped ($e)');
    }
  }

  Future<void> dispose() async {
    await stop();
    await _recorder?.dispose();
  }
}

/// Everything heard in this recitation (as 16-bit, half the memory; the last 30 minutes), to hear any stretch again.
class Recording {
  static const _keepS = 30 * 60;
  final List<Int16List> _chunks = [];
  int _dropped = 0; // samples no longer kept, at the start
  int _length = 0;

  void add(Float32List pcm) {
    final s = Int16List(pcm.length);
    for (var i = 0; i < pcm.length; i++) {
      s[i] = (pcm[i].clamp(-1.0, 1.0) * 32767).round();
    }
    _chunks.add(s);
    _length += s.length;
    while (_length - _chunks.first.length > _keepS * sr) {
      _length -= _chunks.first.length;
      _dropped += _chunks.removeAt(0).length;
    }
  }

  /// The seconds of the recitation still kept: from [start] (later than 0 after 30 minutes) to [end].
  double get start => _dropped / sr;
  double get end => (_dropped + _length) / sr;

  /// Seconds t0..t1 of the recitation (empty if no longer kept).
  Int16List slice(double t0, double t1) {
    final a = math.max(0, (t0 * sr).floor() - _dropped), b = math.min(_length, (t1 * sr).ceil() - _dropped);
    if (b <= a) return Int16List(0);
    final out = Int16List(b - a);
    var at = 0, pos = 0;
    for (final c in _chunks) {
      final from = math.max(a, pos), to = math.min(b, pos + c.length);
      if (from < to) {
        out.setRange(at, at + to - from, c, from - pos);
        at += to - from;
      }
      pos += c.length;
      if (pos >= b) break;
    }
    return out;
  }
}

/// [pcm] as 16-bit little-endian PCM, for a server that reads it (half of float32's bytes): the microphone's own
/// samples again, as they came (16-bit, made int16 / 32768 here), so the server hears exactly the same.
Uint8List pcm16(Float32List pcm) {
  final out = ByteData(pcm.length * 2);
  for (var i = 0; i < pcm.length; i++) {
    out.setInt16(i * 2, (pcm[i] * 32768).round().clamp(-32768, 32767), Endian.little);
  }
  return out.buffer.asUint8List();
}

/// 16 kHz 16-bit audio as a WAV file.
Uint8List wav(Int16List pcm) {
  final out = ByteData(44 + pcm.length * 2);
  void text(int at, String s) {
    for (var i = 0; i < s.length; i++) {
      out.setUint8(at + i, s.codeUnitAt(i));
    }
  }

  text(0, 'RIFF');
  out.setUint32(4, 36 + pcm.length * 2, Endian.little);
  text(8, 'WAVEfmt ');
  out.setUint32(16, 16, Endian.little);
  out.setUint16(20, 1, Endian.little); // PCM
  out.setUint16(22, 1, Endian.little); // mono
  out.setUint32(24, sr, Endian.little);
  out.setUint32(28, sr * 2, Endian.little);
  out.setUint16(32, 2, Endian.little);
  out.setUint16(34, 16, Endian.little);
  text(36, 'data');
  out.setUint32(40, pcm.length * 2, Endian.little);
  for (var i = 0; i < pcm.length; i++) {
    out.setInt16(44 + i * 2, pcm[i], Endian.little);
  }
  return out.buffer.asUint8List();
}

/// One stretch plays at a time; [key] says which button started it, so that button shows pause / stop.
class Playback extends ChangeNotifier {
  AudioPlayer? _player;
  String? key;
  bool paused = false;
  int _n = 0;
  int _run = 0; // a stop ends a file still getting ready

  Future<AudioPlayer> _get() async {
    if (_player != null) return _player!;
    final p = AudioPlayer();
    p.positionUpdater = null; // its position is not shown: no frame drawn for it while it plays
    // on iPhones playing must not stop the microphone of a recitation going on
    await p.setAudioContext(AudioContext(
      iOS: AudioContextIOS(category: AVAudioSessionCategory.playAndRecord, options: const {
        AVAudioSessionOptions.defaultToSpeaker,
        AVAudioSessionOptions.allowBluetooth,
        AVAudioSessionOptions.mixWithOthers,
      }),
      android: const AudioContextAndroid(audioFocus: AndroidAudioFocus.gainTransientMayDuck),
    ));
    p.onPlayerComplete.listen((_) => _clear());
    return _player = p;
  }

  void _clear() {
    key = null;
    paused = false;
    notifyListeners();
  }

  /// Plays a sound file (a reciter's ayah), unless stopped while it gets ready.
  Future<void> playSource(String k, Source source) async {
    await stop();
    final run = ++_run;
    final p = await _get();
    if (run != _run) return;
    key = k;
    paused = false;
    notifyListeners();
    await p.setSource(source);
    if (run != _run) return; // stopped meanwhile
    await p.resume();
  }

  Future<void> play(String k, Int16List pcm) async {
    await stop();
    if (pcm.isEmpty) return;
    final Source source;
    if (kIsWeb) {
      source = BytesSource(wav(pcm), mimeType: 'audio/wav'); // no files in a browser
    } else {
      final file = File('${(await getTemporaryDirectory()).path}/talqin_clip_${_n++ % 4}.wav');
      await file.writeAsBytes(wav(pcm), flush: true);
      source = DeviceFileSource(file.path);
    }
    final p = await _get();
    key = k;
    paused = false;
    notifyListeners();
    await p.play(source);
  }

  Future<void> pause() async {
    if (key == null) return;
    await _player?.pause();
    paused = true;
    notifyListeners();
  }

  Future<void> resume() async {
    if (key == null) return;
    await _player?.resume();
    paused = false;
    notifyListeners();
  }

  Future<void> stop() async {
    _run++;
    if (key == null) return;
    await _player?.stop();
    _clear();
  }
}
