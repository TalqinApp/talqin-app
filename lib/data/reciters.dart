// The reciters to listen to (the Quran page, the memorization plans): one audio file per ayah (and per basmala) on the
// audio server, cut from their recitations by the training repo's scripts/reciters_audio/cut_ayahs.py (ayah_files.py
// for the newer ones), and when each word starts in them (ayah_times.py, one file per surah; for the newer ones also
// every word said, repeats included); kept on the phone once heard, up to [AyahAudio.keepBytes]
// (the ayahs heard longest ago go first: a reader listening all through the Quran never keeps all of it). Surahs the
// reader downloads (the listening settings) are kept for good, apart from that limit.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import 'storage.dart';

class Reciter {
  final String id, ar, en;
  final (String, String) short; // as known, in a few letters (where room is short): Arabic, English
  final bool sayings; // its files have every word said, in order, repeats included ([sayingsFolder])
  const Reciter(this.id, this.ar, this.en, this.short, {this.sayings = false});

  String name(String lang) => lang == 'ar' ? ar : en;
  String shortName(String lang) => lang == 'ar' ? short.$1 : short.$2;
}

const reciters = [
  Reciter('mahmoud_khalil_hussary', 'محمود خليل الحصري', 'Mahmoud Khalil Al-Hussary', ('الحصري', 'Al-Hussary')),
  Reciter('abdulbasit_abdulsamad', 'عبد الباسط عبد الصمد', 'Abdulbasit Abdulsamad', ('عبد الباسط', 'Abdulbasit')),
  Reciter('yassin_eljzairy', 'ياسين الجزائري', 'Yassin Al-Jazairi', ('ياسين', 'Yassin')),
  Reciter('ibrahim_doussery', 'إبراهيم الدوسري', 'Ibrahim Al-Dossary', ('الدوسري', 'Al-Dossary')),
  Reciter('laayoun_elkouchi', 'العيون الكوشي', 'Laayoun Elkouchi', ('الكوشي', 'Elkouchi'), sayings: true),
  Reciter('omar_qazabri', 'عمر القزابري', 'Omar Qazabri', ('القزابري', 'Qazabri'), sayings: true),
  Reciter('mustapha_gharbi', 'مصطفى غربي', 'Mustapha Gharbi', ('غربي', 'Gharbi'), sayings: true),
];

/// The folder of the word times on the audio server: a new name for each new set of times (ayah_times.py's, from the
/// judging model, replaced word_times.py's `words`), since a surah's times are kept on the phone once downloaded and
/// the server's files are cached for good.
const wordsFolder = 'words_v2';

/// The folder of every word said in each ayah's file, in the order said (a word said again, a repeat, each time):
/// `{"<ayah>": [[ayah, word, start, end], ...]}` (word: its place in that ayah, from 1; a word of the ayah before said
/// again has that ayah's number); only the [Reciter.sayings] ones have it.
const sayingsFolder = 'sayings';

Reciter reciterOf(String id) => reciters.firstWhere((r) => r.id == id, orElse: () => reciters.first);

/// Where the files are: `<base>/<riwayah>/<reciter>/<sss><aaa>.mp3` (ayah 000: the surah's basmala). A R2 bucket
/// (its host given to Talqin's own builds), else its copy on Hugging Face (storage.dart); `--dart-define=TALQIN_AUDIO=...`
/// uses another (a computer of the local network, after `adb reverse`).
const _audioHere = String.fromEnvironment('TALQIN_AUDIO');

/// Bytes of a second of the reciters' files (40 kbps): a surah's size from its seconds, before it is downloaded.
const audioBytesPerSecond = 5000;

/// A reciter's download going on: which surahs, how far.
@immutable
class ReciterDownload {
  final String riwayah, reciter;
  final int suras, surasDone, files, filesDone;
  final int? sura; // the surah being downloaded
  const ReciterDownload(this.riwayah, this.reciter, this.suras, this.surasDone, this.files, this.filesDone, this.sura);

  double get share => files == 0 ? 0 : filesDone / files;
}

/// The ayah's audio cannot be had (no internet, or the files are not online yet).
class AudioUnavailable implements Exception {
  final Object cause;
  const AudioUnavailable(this.cause);

  @override
  String toString() => 'AudioUnavailable($cause)';
}

class AyahAudio {
  final Directory? dir; // the tests' folder (else the app's own)
  final FileHost files; // where the files are (the tests': a server of their own)
  final int keepBytes; // the ayahs' files kept on the phone, at most (an ayah is 20 to 300 KB)
  late final HttpClient _http = HttpClient()..connectionTimeout = const Duration(seconds: 10); // phones only
  final Map<String, Map<int, List<double>>> _words = {}; // riwayah/reciter/sura -> ayah -> word starts
  final Map<String, Map<int, List<(int, int, double)>>> _sayings = {}; // ... -> ayah -> (ayah, word, start), as said
  int? _total; // bytes of the ayahs' files kept as heard (counted the first time, then kept up to date)
  bool _trimming = false;
  final Map<String, Set<int>> _kept = {}; // riwayah/reciter -> surahs the reader downloaded (never let go)
  bool _keptRead = false;
  final Map<String, Map<int, Map<int, double>>> _index = {}; // riwayah/reciter -> surah -> ayah -> seconds
  final ValueNotifier<ReciterDownload?> downloading = ValueNotifier(null); // the download going on (null: none)
  bool _stopDownload = false;
  bool _shown = true; // the app on the screen
  int _hidings = 0;
  Completer<void>? _back;
  AyahAudio({this.dir, String? base, this.keepBytes = 150 * 1024 * 1024})
      : files = base != null || _audioHere.isNotEmpty ? FileHost(base ?? _audioHere, '') : audioFiles;

  /// The app left the screen (the phone cuts a hidden app's network): a download cut then waits for it to be back.
  void appHidden() {
    _shown = false;
    _hidings++;
  }

  void appShown() {
    _shown = true;
    _back?.complete();
    _back = null;
  }

  Future<void> _untilShown() => _shown ? Future.value() : (_back ??= Completer<void>()).future;

  Future<Directory> _folder() async => dir ?? Directory('${(await getApplicationSupportDirectory()).path}/audio');

  /// The file at [path] into [f] (through a .part file: whole or not at all); at least [min] bytes, and its first
  /// bytes such that [kind] says yes (not a page in its place).
  Future<void> _download(String path, File f, {int min = 1, required bool Function(List<int>) kind}) =>
      files.fetch(path, (address) async {
        final req = await _http.getUrl(address);
        storageHeaders(address).forEach(req.headers.set); // the key Cloudflare asks of Talqin's files
        final res = await req.close().timeout(const Duration(seconds: 30));
        if (res.statusCode != 200) {
          await res.drain<void>();
          throw HttpException('${res.statusCode}');
        }
        await f.parent.create(recursive: true);
        final tmp = File('${f.path}.part');
        await res.pipe(tmp.openWrite()).timeout(const Duration(seconds: 60));
        if (await tmp.length() < min) throw const HttpException('too small');
        final head = await tmp.openRead(0, 16).fold(<int>[], (a, b) => a..addAll(b));
        if (!kind(head)) throw const HttpException('not the file');
        await tmp.rename(f.path);
      });

  static bool _json(List<int> b) => b.isNotEmpty && b[0] == 0x7B; // '{'

  /// When each word of each ayah of [sura] starts in [reciter]'s files (seconds; ayah 0: the basmala), downloaded
  /// the first time; null when not to be had (no internet, not online yet: the words then get a share of the time).
  Future<Map<int, List<double>>?> words(String riwayah, String reciter, int sura) async {
    final key = '$riwayah/$reciter/$sura';
    final known = _words[key];
    if (known != null) return known;
    final j = await _surahJson(riwayah, reciter, wordsFolder, sura);
    if (j == null) return null;
    try {
      return _words[key] = {
        for (final e in j.entries) int.parse(e.key): [for (final x in e.value as List) (x as num).toDouble()]
      };
    } on Object catch (e) {
      debugPrint('audio: words of $key: $e');
      return null;
    }
  }

  /// Every word said in each ayah's file of [sura] ([sayingsFolder]): ayah -> (ayah, word from 1, start seconds) in the
  /// order said, repeats included; downloaded the first time. Null for a reciter whose files do not have it, or when
  /// not to be had (then [words] alone: each word lit once).
  Future<Map<int, List<(int, int, double)>>?> sayings(String riwayah, String reciter, int sura) async {
    if (!reciters.any((r) => r.id == reciter && r.sayings)) return null;
    final key = '$riwayah/$reciter/$sura';
    final known = _sayings[key];
    if (known != null) return known;
    final j = await _surahJson(riwayah, reciter, sayingsFolder, sura);
    if (j == null) return null;
    try {
      return _sayings[key] = {
        for (final e in j.entries)
          int.parse(e.key): [
            for (final x in e.value as List)
              ((x as List)[0] as int, x[1] as int, (x[2] as num).toDouble()),
          ]
      };
    } on Object catch (e) {
      debugPrint('audio: sayings of $key: $e');
      return null;
    }
  }

  /// A surah's JSON file of [folder] (`<folder>/<sss>.json`), downloaded the first time (kept on the phone; a browser
  /// keeps it in its own cache); null when not to be had.
  Future<Map<String, dynamic>?> _surahJson(String riwayah, String reciter, String folder, int sura) async {
    final name = '$folder/${sura.toString().padLeft(3, '0')}.json';
    try {
      final String text;
      if (kIsWeb) {
        // (the bucket needs CORS for this site)
        text = await files.fetch('$riwayah/$reciter/$name', (address) async {
          final res = await http.get(address, headers: storageHeaders(address)).timeout(const Duration(seconds: 20));
          if (res.statusCode != 200 || !_json(res.bodyBytes)) throw StateError('${res.statusCode}');
          return utf8.decode(res.bodyBytes);
        });
      } else {
        final f = File('${(await _folder()).path}/$riwayah/$reciter/$name');
        if (!await f.exists()) await _download('$riwayah/$reciter/$name', f, min: 2, kind: _json);
        text = await f.readAsString();
      }
      return jsonDecode(text) as Map<String, dynamic>;
    } on Object catch (e) {
      debugPrint('audio: $riwayah/$reciter/$name: $e');
      return null;
    }
  }

  static String name(int sura, int ayah) =>
      '${sura.toString().padLeft(3, '0')}${ayah.toString().padLeft(3, '0')}.mp3';

  static String _path(String riwayah, String reciter, int sura, int ayah) => '$riwayah/$reciter/${name(sura, ayah)}';

  /// A browser: the ayah's file as it is, fetched with the key Cloudflare asks of Talqin's files (an <audio> element
  /// cannot send it); the browser keeps it in its cache.
  Future<Uint8List> webBytes(String riwayah, String reciter, int sura, int ayah) =>
      files.fetch(_path(riwayah, reciter, sura, ayah), (at) async {
        final res = await http.get(at, headers: storageHeaders(at)).timeout(const Duration(seconds: 30));
        if (res.statusCode != 200 || !isMp3(res.bodyBytes)) throw AudioUnavailable('$at: ${res.statusCode}');
        return res.bodyBytes;
      });

  /// The ayah's file on the phone (ayah 0: the basmala), downloaded the first time; heard now, so kept longest.
  Future<File> file(String riwayah, String reciter, int sura, int ayah) async {
    final f = File('${(await _folder()).path}/$riwayah/$reciter/${name(sura, ayah)}');
    if (await f.exists()) {
      f.setLastModified(DateTime.now()).catchError((Object _) {}); // the trim keeps the ones heard last
      return f;
    }
    try {
      await _download(_path(riwayah, reciter, sura, ayah), f, min: 512, kind: isMp3); // smaller: not an audio file
    } on Object catch (e) {
      debugPrint('audio: ${_path(riwayah, reciter, sura, ayah)}: $e');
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

  /// The ayahs' files on the phone (of one reciter, [under] riwayah/reciter), and whether the reader downloaded
  /// them (their surah kept for good).
  Future<List<(File, FileStat, bool)>> _files([String? under]) async {
    await _readKept();
    final root = await _folder();
    final from = Directory(under == null ? root.path : '${root.path}/$under');
    if (!await from.exists()) return const [];
    return [
      await for (final e in from.list(recursive: true))
        if (e is File && e.path.endsWith('.mp3')) (e, await e.stat(), _isKept(root, e)),
    ];
  }

  bool _isKept(Directory root, File f) {
    final parts = f.path.substring(root.path.length + 1).split(RegExp(r'[/\\]')); // riwayah/reciter/sssaaa.mp3
    if (parts.length != 3) return false;
    final sura = int.tryParse(parts[2].substring(0, 3));
    return sura != null && (_kept['${parts[0]}/${parts[1]}']?.contains(sura) ?? false);
  }

  /// Bytes of the files kept as heard (the ones the reader downloaded are not counted: they stay).
  Future<int> _sizeOfAll() async => (await _files()).where((f) => !f.$3).fold<int>(0, (s, f) => s + f.$2.size);

  /// Bytes of the ayahs' files on the phone: all of them, or one reciter's.
  Future<int> size([String? riwayah, String? reciter]) async {
    final files = await _files(riwayah == null ? null : '$riwayah/$reciter');
    return files.fold<int>(0, (s, f) => s + f.$2.size);
  }

  /// Every ayah's file let go, the downloaded ones too (or one reciter's): each is downloaded again when heard. The
  /// word times stay (small, and the same).
  Future<void> clear([String? riwayah, String? reciter]) async {
    for (final (f, _, _) in await _files(riwayah == null ? null : '$riwayah/$reciter')) {
      try {
        await f.delete();
      } on Object {
        // being played: it goes at the next trim
      }
    }
    if (riwayah == null) {
      _kept.clear();
    } else {
      _kept.remove('$riwayah/$reciter');
    }
    await _writeKept();
    _total = await _sizeOfAll();
  }

  Future<File> _keptFile() async => File('${(await _folder()).path}/kept.json');

  Future<void> _readKept() async {
    if (_keptRead) return;
    _keptRead = true;
    try {
      final f = await _keptFile();
      if (!await f.exists()) return;
      final j = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
      for (final e in j.entries) {
        _kept[e.key] = {for (final x in e.value as List) x as int};
      }
    } on Object catch (e) {
      debugPrint('audio: kept: $e');
    }
  }

  Future<void> _writeKept() async {
    final f = await _keptFile();
    await f.parent.create(recursive: true);
    await f.writeAsString(jsonEncode({for (final e in _kept.entries) e.key: (e.value.toList()..sort())}));
  }

  /// The surahs of [reciter] the reader downloaded (kept for good).
  Future<Set<int>> downloaded(String riwayah, String reciter) async {
    await _readKept();
    return {...?_kept['$riwayah/$reciter']};
  }

  /// The reciter's files on the audio server (its index.json): surah -> ayah (0: the basmala) -> seconds; asked of
  /// the server each time it can be (kept on the phone for when it cannot); null when not to be had at all (no
  /// internet the first time, or the reciter not online yet).
  Future<Map<int, Map<int, double>>?> index(String riwayah, String reciter) async {
    final key = '$riwayah/$reciter';
    if (_index[key] != null) return _index[key];
    final f = File('${(await _folder()).path}/$key/index.json');
    try {
      await _download('$key/index.json', f, min: 2, kind: _json);
    } on Object catch (e) {
      debugPrint('audio: index of $key: $e');
    }
    try {
      final seconds = (jsonDecode(await f.readAsString()) as Map<String, dynamic>)['seconds'] as Map<String, dynamic>;
      final out = <int, Map<int, double>>{};
      for (final e in seconds.entries) {
        final [sura, ayah] = [for (final x in e.key.split(':')) int.parse(x)];
        (out[sura] ??= {})[ayah] = (e.value as num).toDouble();
      }
      return _index[key] = out;
    } on Object catch (e) {
      debugPrint('audio: index of $key: $e');
      return null;
    }
  }

  /// [suras] of [reciter] downloaded now: each ayah's file, three at a time, and the surah's word times; kept for
  /// good (never let go as the ones heard are). [downloading] says how far. False when stopped ([stopDownload]);
  /// throws [AudioUnavailable] when a file could not be had while the app was on the screen all along (no internet):
  /// what is downloaded stays, and the same surahs again go on from there. A file cut while the app was off the screen
  /// is asked again once it is back.
  Future<bool> download(String riwayah, String reciter, List<int> suras) async {
    if (downloading.value != null || kIsWeb) return false;
    final index = await this.index(riwayah, reciter);
    if (index == null) throw const AudioUnavailable('no index');
    await _readKept();
    _stopDownload = false;
    final todo = [for (final s in suras) if (index[s] != null) s];
    final files = todo.fold<int>(0, (n, s) => n + index[s]!.length);
    var done = 0, surasDone = 0;
    void tell(int? sura) =>
        downloading.value = ReciterDownload(riwayah, reciter, todo.length, surasDone, files, done, sura);
    try {
      for (final s in todo) {
        if (_stopDownload) return false;
        tell(s);
        final ayahs = index[s]!.keys.toList();
        var next = 0;
        Future<void> worker() async {
          while (!_stopDownload && next < ayahs.length) {
            await _keep(riwayah, reciter, s, ayahs[next++]);
            done++;
            tell(s);
          }
        }

        await Future.wait([worker(), worker(), worker()], eagerError: true);
        if (_stopDownload) return false;
        await words(riwayah, reciter, s); // the word times too (not to be had: the words get a share of the time)
        await sayings(riwayah, reciter, s); // and every word said, for the reciters that have it
        (_kept['$riwayah/$reciter'] ??= {}).add(s);
        await _writeKept();
        surasDone++;
      }
      return true;
    } finally {
      downloading.value = null;
      _total = null; // counted again: the downloaded files are not the heard ones'
    }
  }

  /// The download stopped (the files already there stay; a surah begun is not marked downloaded).
  void stopDownload() {
    _stopDownload = true;
    _back?.complete();
    _back = null;
  }

  Future<void> _keep(String riwayah, String reciter, int sura, int ayah) async {
    final f = File('${(await _folder()).path}/$riwayah/$reciter/${name(sura, ayah)}');
    if (await f.exists()) return;
    for (var attempt = 1;; attempt++) {
      final hidings = _hidings;
      try {
        await _download(_path(riwayah, reciter, sura, ayah), f, min: 512, kind: isMp3);
        return;
      } on Object catch (e) {
        if (_stopDownload) return;
        if (!_shown || hidings != _hidings) {
          await _untilShown(); // cut while off the screen: again once the app is back
          continue;
        }
        if (e is HttpException && e.message == '429' && attempt < 20) {
          // too many asked at once (Hugging Face's limit, the copy taking a whole reciter): a minute, then on
          await Future<void>.delayed(tooMany);
          continue;
        }
        if (attempt >= 3) throw AudioUnavailable(e);
        await Future<void>.delayed(Duration(seconds: attempt));
      }
    }
  }

  /// The wait after a host said "too many requests".
  @visibleForTesting
  static Duration tooMany = const Duration(minutes: 1);

  Future<void> _trim() async {
    _trimming = true;
    try {
      // heard longest ago first; the downloaded ones never
      final files = (await _files()).where((f) => !f.$3).toList()..sort((a, b) => a.$2.modified.compareTo(b.$2.modified));
      var total = files.fold<int>(0, (s, f) => s + f.$2.size);
      for (final (f, stat, _) in files) {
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
