// The reciters a memorization plan listens to: one audio file per ayah (and per basmala) on the audio server, cut from
// their recitations by the training repo's scripts/reciters_audio/cut_ayahs.py, and kept on the phone once heard.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

class Reciter {
  final String id, ar, en;
  const Reciter(this.id, this.ar, this.en);

  String name(String lang) => lang == 'ar' ? ar : en;
}

const reciters = [
  Reciter('mahmoud_khalil_hussary', 'محمود خليل الحصري', 'Mahmoud Khalil Al-Hussary'),
  Reciter('abdulbasit_abdulsamad', 'عبد الباسط عبد الصمد', 'Abdulbasit Abdulsamad'),
];

Reciter reciterOf(String id) => reciters.firstWhere((r) => r.id == id, orElse: () => reciters.first);

/// Where the files are: `<audioBase>/<riwayah>/<reciter>/<sss><aaa>.mp3` (ayah 000: the surah's basmala). A
/// placeholder until they are online; `--dart-define=TALQIN_AUDIO=...` uses another (a computer of the local
/// network, after `adb reverse`).
const audioBase = String.fromEnvironment('TALQIN_AUDIO', defaultValue: 'https://audio.talqin.app');

/// The ayah's audio cannot be had (no internet, or the files are not online yet).
class AudioUnavailable implements Exception {
  final Object cause;
  const AudioUnavailable(this.cause);

  @override
  String toString() => 'AudioUnavailable($cause)';
}

class AyahAudio {
  final Directory? dir; // the tests' folder (else the app's own)
  final HttpClient _http = HttpClient()..connectionTimeout = const Duration(seconds: 10);
  AyahAudio({this.dir});

  static String name(int sura, int ayah) =>
      '${sura.toString().padLeft(3, '0')}${ayah.toString().padLeft(3, '0')}.mp3';

  Uri address(String riwayah, String reciter, int sura, int ayah) =>
      Uri.parse('$audioBase/$riwayah/$reciter/${name(sura, ayah)}');

  /// The ayah's file on the phone (ayah 0: the basmala), downloaded the first time.
  Future<File> file(String riwayah, String reciter, int sura, int ayah) async {
    final folder = dir ?? Directory('${(await getApplicationSupportDirectory()).path}/audio');
    final f = File('${folder.path}/$riwayah/$reciter/${name(sura, ayah)}');
    if (await f.exists()) return f;
    try {
      final req = await _http.getUrl(address(riwayah, reciter, sura, ayah));
      final res = await req.close().timeout(const Duration(seconds: 30));
      if (res.statusCode != 200) {
        await res.drain<void>();
        throw HttpException('${res.statusCode}');
      }
      await f.parent.create(recursive: true);
      final tmp = File('${f.path}.part');
      await res.pipe(tmp.openWrite());
      if (await tmp.length() < 512) throw const HttpException('too small'); // not an audio file
      return await tmp.rename(f.path);
    } on Object catch (e) {
      debugPrint('audio: ${address(riwayah, reciter, sura, ayah)}: $e');
      throw AudioUnavailable(e);
    }
  }
}
