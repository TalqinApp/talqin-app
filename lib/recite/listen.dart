// A lesson's ayahs from the reciter, one file after another, so many times over (the listen step of a memorization
// plan): each file downloaded first (reciters.dart), the ayah playing shown on the screen.
import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../data/reciters.dart';

class LessonPlayer extends ChangeNotifier {
  final AyahAudio audio;
  AudioPlayer? _player;
  int _run = 0; // a new play or stop ends the one before
  Completer<void>? _ended;

  bool loading = false, playing = false, paused = false;
  int? ayah; // the ayah playing (0: the basmala)
  int round = 0; // times played through
  Object? error; // AudioUnavailable: the files could not be had

  LessonPlayer(this.audio);

  Future<AudioPlayer> _get() async {
    if (_player != null) return _player!;
    final p = AudioPlayer();
    await p.setAudioContext(AudioContext(
      android: const AudioContextAndroid(audioFocus: AndroidAudioFocus.gain),
      iOS: AudioContextIOS(category: AVAudioSessionCategory.playback),
    ));
    p.onPlayerComplete.listen((_) => _end());
    return _player = p;
  }

  /// [ayahs] of [sura] (with its basmala first when [basmala]) by [reciter], [times] times; [onRound] after each.
  Future<void> play({
    required String riwayah,
    required String reciter,
    required int sura,
    required List<int> ayahs,
    required int times,
    bool basmala = false,
    VoidCallback? onRound,
  }) async {
    final run = ++_run;
    await _player?.stop();
    error = null;
    loading = true;
    playing = true;
    paused = false;
    round = 0;
    notifyListeners();
    final List<(int, File)> files;
    try {
      files = [for (final a in [if (basmala) 0, ...ayahs]) (a, await audio.file(riwayah, reciter, sura, a))];
    } on AudioUnavailable catch (e) {
      if (run != _run) return;
      error = e;
      loading = playing = false;
      notifyListeners();
      return;
    }
    if (run != _run) return;
    loading = false;
    final p = await _get();
    for (var r = 0; r < times && run == _run; r++) {
      for (final (a, f) in files) {
        if (run != _run) return;
        ayah = a;
        notifyListeners();
        _ended = Completer<void>();
        await p.play(DeviceFileSource(f.path));
        await _ended!.future;
      }
      if (run != _run) return;
      round = r + 1;
      onRound?.call();
      notifyListeners();
    }
    if (run == _run) {
      playing = false;
      ayah = null;
      notifyListeners();
    }
  }

  void _end() {
    final e = _ended;
    if (e != null && !e.isCompleted) e.complete();
  }

  Future<void> pause() async {
    if (!playing || paused) return;
    await _player?.pause();
    paused = true;
    notifyListeners();
  }

  Future<void> resume() async {
    if (!paused) return;
    await _player?.resume();
    paused = false;
    notifyListeners();
  }

  Future<void> stop() async {
    _run++;
    _end();
    _ended = null;
    await _player?.stop();
    playing = paused = loading = false;
    ayah = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _run++;
    _player?.dispose();
    super.dispose();
  }
}
