// The soft sound when a recitation starts and when it stops (assets/sounds/recite.wav: Google's Material "confirm",
// CC BY 4.0, assets/licenses/material_sounds.txt), at the media volume. It takes no audio focus, so whatever else
// plays is not paused or lowered, and on iPhones it does not stop the microphone.
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

Future<AudioPlayer>? _player;

Future<AudioPlayer> _get() => _player ??= _make().catchError((Object e) {
      _player = null; // tried again next time
      throw e;
    });

Future<AudioPlayer> _make() async {
  final p = AudioPlayer();
  // no position asked at each frame: in low latency the end is never told, so it would draw the app 60 times a second
  // from the first sound on (a slow phone hung)
  p.positionUpdater = null;
  await p.setAudioContext(AudioContext(
    iOS: AudioContextIOS(category: AVAudioSessionCategory.playAndRecord, options: const {
      AVAudioSessionOptions.defaultToSpeaker,
      AVAudioSessionOptions.allowBluetooth,
      AVAudioSessionOptions.mixWithOthers,
    }),
    android: const AudioContextAndroid(
      audioFocus: AndroidAudioFocus.none,
      usageType: AndroidUsageType.media, // the media volume, as the reciters: heard with the phone on vibrate too
      contentType: AndroidContentType.sonification,
    ),
  ));
  await p.setPlayerMode(PlayerMode.lowLatency);
  await p.setReleaseMode(ReleaseMode.stop);
  await p.setSource(AssetSource('sounds/recite.wav'));
  return p;
}

bool get _testing => !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST'); // no player in tests

/// Plays the sound (the reader chose sounds: the caller asks the settings).
Future<void> chime() async {
  if (_testing) return;
  try {
    final p = await _get();
    await p.stop();
    await p.resume();
  } on Object catch (e) {
    debugPrint('sounds: not played ($e)'); // no sound: nothing lost
  }
}

/// Ready before the first tap, so it plays at once.
void chimeReady() {
  if (!_testing) _get().ignore();
}
