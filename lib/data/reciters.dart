// The reciters to listen to (the Quran page, the memorization plans): one audio file per ayah (and per basmala) on the
// audio server, cut from their recitations by the training repo's scripts/reciters_audio/cut_ayahs.py, and when each
// word starts in them (ayah_times.py, one file per surah); kept on the phone once heard, up to [AyahAudio.keepBytes]
// (the ayahs heard longest ago go first: a reader listening all through the Quran never keeps all of it).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class Reciter {
  final String id, ar, en;
  final (String, String) short; // as known, in a few letters (where room is short): Arabic, English
  const Reciter(this.id, this.ar, this.en, this.short);

  String name(String lang) => lang == 'ar' ? ar : en;
  String shortName(String lang) => lang == 'ar' ? short.$1 : short.$2;
}

const reciters = [
  Reciter('mahmoud_khalil_hussary', 'محمود خليل الحصري', 'Mahmoud Khalil Al-Hussary', ('الحصري', 'Al-Hussary')),
  Reciter('abdulbasit_abdulsamad', 'عبد الباسط عبد الصمد', 'Abdulbasit Abdulsamad', ('عبد الباسط', 'Abdulbasit')),
  Reciter('yassin_eljzairy', 'ياسين الجزائري', 'Yassin Al-Jazairi', ('ياسين', 'Yassin')),
  Reciter('ibrahim_doussery', 'إبراهيم الدوسري', 'Ibrahim Al-Dossary', ('الدوسري', 'Al-Dossary')),
];

/// The folder of the word times on the audio server: a new name for each new set of times (ayah_times.py's, from the
/// judging model, replaced word_times.py's `words`), since a surah's times are kept on the phone once downloaded and
/// the server's files are cached for good.
const wordsFolder = 'words_v2';

Reciter reciterOf(String id) => reciters.firstWhere((r) => r.id == id, orElse: () => reciters.first);

/// Where the files are: `<audioBase>/<riwayah>/<reciter>/<sss><aaa>.mp3` (ayah 000: the surah's basmala). A
/// R2 bucket talqin-reciters; `--dart-define=TALQIN_AUDIO=...` uses another (a computer of the local
/// network, after `adb reverse`).
const audioBase = String.fromEnvironment('TALQIN_AUDIO', defaultValue: 'https://reciters.talqin.app');

/// The ayah's audio cannot be had (no internet, or the files are not online yet).
class AudioUnavailable implements Exception {
  final Object cause;
  const AudioUnavailable(this.cause);

  @override
  String toString() => 'AudioUnavailable($cause)';
}

class AyahAudio {
  final Directory? dir; // the tests' folder (else the app's own)
  final int keepBytes; // the ayahs' files kept on the phone, at most (an ayah is 20 to 300 KB)
  late final HttpClient _http = HttpClient()..connectionTimeout = const Duration(seconds: 10); // phones only
  final Map<String, Map<int, List<double>>> _words = {}; // riwayah/reciter/sura -> ayah -> word starts
  int? _total; // bytes of the ayahs' files kept (counted the first time, then kept up to date)
  bool _trimming = false;
  AyahAudio({this.dir, this.keepBytes = 150 * 1024 * 1024});

  Future<Directory> _folder() async => dir ?? Directory('${(await getApplicationSupportDirectory()).path}/audio');

  /// [address] into [f] (through a .part file: whole or not at all); at least [min] bytes.
  Future<void> _download(Uri address, File f, {int min = 1}) async {
    final req = await _http.getUrl(address);
    final res = await req.close().timeout(const Duration(seconds: 30));
    if (res.statusCode != 200) {
      await res.drain<void>();
      throw HttpException('${res.statusCode}');
    }
    await f.parent.create(recursive: true);
    final tmp = File('${f.path}.part');
    await res.pipe(tmp.openWrite());
    if (await tmp.length() < min) throw const HttpException('too small');
    await tmp.rename(f.path);
  }

  /// When each word of each ayah of [sura] starts in [reciter]'s files (seconds; ayah 0: the basmala), downloaded
  /// the first time; null when not to be had (no internet, not online yet: the words then get a share of the time).
  Future<Map<int, List<double>>?> words(String riwayah, String reciter, int sura) async {
    final key = '$riwayah/$reciter/$sura';
    final known = _words[key];
    if (known != null) return known;
    final name = '$wordsFolder/${sura.toString().padLeft(3, '0')}.json';
    final address = Uri.parse('$audioBase/$riwayah/$reciter/$name');
    try {
      final String text;
      if (kIsWeb) {
        // a browser keeps it in its own cache (the bucket needs CORS for this site)
        final res = await http.get(address).timeout(const Duration(seconds: 20));
        if (res.statusCode != 200) throw StateError('${res.statusCode}');
        text = utf8.decode(res.bodyBytes);
      } else {
        final f = File('${(await _folder()).path}/$riwayah/$reciter/$name');
        if (!await f.exists()) await _download(address, f, min: 2);
        text = await f.readAsString();
      }
      final j = jsonDecode(text) as Map<String, dynamic>;
      return _words[key] = {
        for (final e in j.entries) int.parse(e.key): [for (final x in e.value as List) (x as num).toDouble()]
      };
    } on Object catch (e) {
      debugPrint('audio: words of $key: $e');
      return null;
    }
  }

  static String name(int sura, int ayah) =>
      '${sura.toString().padLeft(3, '0')}${ayah.toString().padLeft(3, '0')}.mp3';

  Uri address(String riwayah, String reciter, int sura, int ayah) =>
      Uri.parse('$audioBase/$riwayah/$reciter/${name(sura, ayah)}');

  /// The ayah's file on the phone (ayah 0: the basmala), downloaded the first time; heard now, so kept longest.
  Future<File> file(String riwayah, String reciter, int sura, int ayah) async {
    final f = File('${(await _folder()).path}/$riwayah/$reciter/${name(sura, ayah)}');
    if (await f.exists()) {
      f.setLastModified(DateTime.now()).catchError((Object _) {}); // the trim keeps the ones heard last
      return f;
    }
    try {
      await _download(address(riwayah, reciter, sura, ayah), f, min: 512); // smaller: not an audio file
    } on Object catch (e) {
      debugPrint('audio: ${address(riwayah, reciter, sura, ayah)}: $e');
      throw AudioUnavailable(e);
    }
    _added(f);
    return f;
  }

  /// A file downloaded: counted; past [keepBytes], the ones heard longest ago go (down to 80% of it, so it is not
  /// done again at every ayah). Never in the way of playing: quietly, after.
  Future<void> _added(File f) async {
    try {
      final known = _total;
      _total = known == null ? await _sizeOfAll() : known + await f.length();
      if (_total! > keepBytes && !_trimming) await _trim();
    } on Object catch (e) {
      debugPrint('audio: trim: $e');
    }
  }

  Future<List<(File, FileStat)>> _files() async {
    final root = await _folder();
    if (!await root.exists()) return const [];
    return [
      await for (final e in root.list(recursive: true))
        if (e is File && e.path.endsWith('.mp3')) (e, await e.stat()),
    ];
  }

  Future<int> _sizeOfAll() async => (await _files()).fold<int>(0, (s, f) => s + f.$2.size);

  /// Bytes of the ayahs' files kept on the phone (the settings show it).
  Future<int> size() async => _total ??= await _sizeOfAll();

  /// Every ayah's file let go (the reader's choice, in the settings): each is downloaded again when heard.
  Future<void> clear() async {
    for (final (f, _) in await _files()) {
      try {
        await f.delete();
      } on Object {
        // being played: it goes at the next trim
      }
    }
    _total = await _sizeOfAll();
  }

  Future<void> _trim() async {
    _trimming = true;
    try {
      final files = await _files()..sort((a, b) => a.$2.modified.compareTo(b.$2.modified)); // heard longest ago first
      var total = files.fold<int>(0, (s, f) => s + f.$2.size);
      for (final (f, stat) in files) {
        if (total <= keepBytes * 0.8) break;
        try {
          await f.delete();
          total -= stat.size;
        } on Object {
          // being played or already gone: the next one
        }
      }
      _total = total;
    } finally {
      _trimming = false;
    }
  }

  /// The tests: a file as if just downloaded (counted, and the oldest let go past [keepBytes]).
  @visibleForTesting
  Future<void> debugAdded(File f) => _added(f);
}
