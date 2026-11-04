// The riwayah's texts, kept on the phone: its description (with the streaming model), the Mushaf text and the Quran
// as sounds. They come from the API once, then from the phone at every start (so the app opens at once, also
// offline), and are checked again in the background (only what changed is sent).
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

import 'api.dart';

/// The Mushaf text with what the screens look up: the first word of every ayah, the words of every page.
class QuranIndex {
  final QuranData q;
  final Map<String, int> _first = {}; // "sura:ayah" -> its first word (ayah 0: the basmala)
  late final Int16List wordPage; // the Mushaf page of every word
  late final Int32List pageFirst; // the first word of every page (index page - 1)
  late final Int32List pageLast;
  late final int pageCount;

  QuranIndex(this.q) {
    final n = q.length;
    wordPage = Int16List(n);
    var pages = 0;
    for (var w = 0; w < n; w++) {
      _first.putIfAbsent('${q.sura[w]}:${q.ayah[w]}', () => w);
      final p = pageJuz(q.sura[w], q.ayah[w]).$1;
      wordPage[w] = p;
      if (p > pages) pages = p;
    }
    pageCount = pages;
    pageFirst = Int32List(pages)..fillRange(0, pages, -1);
    pageLast = Int32List(pages);
    for (var w = 0; w < n; w++) {
      final i = wordPage[w] - 1;
      if (pageFirst[i] < 0) pageFirst[i] = w;
      pageLast[i] = w;
    }
  }

  int get length => q.length;

  /// Mushaf page and juz of an ayah (a basmala is on its surah's page).
  (int, int) pageJuz(int sura, int ayah) => q.pages['$sura:${ayah == 0 ? 1 : ayah}'] ?? (1, 1);

  int pageOf(int w) => wordPage[w];
  int juzOf(int w) => pageJuz(q.sura[w], q.ayah[w]).$2;

  int? firstWord(int sura, int ayah) => _first['$sura:$ayah'];

  /// Where a recitation from this ayah starts: the basmala before ayah 1 when the surah has one.
  int? startWord(int sura, int ayah) => (ayah == 1 ? _first['$sura:0'] : null) ?? _first['$sura:$ayah'];

  String surahName(int sura) => q.surahs[sura - 1].$2;
  int ayahCount(int sura) => q.surahs[sura - 1].$3;
  int get surahCount => q.surahs.length;
}

enum LibraryState { loading, ready, failed }

class Library extends ChangeNotifier {
  Api api;
  final String riwayah;
  LibraryState state = LibraryState.loading;
  Object? error;
  RiwayahInfo? info;
  QuranIndex? index;

  /// The Quran as sounds (/v1/riwayat/{id}/sounds), as text for the device's tracker; null without a streaming model.
  String? sounds;
  Directory? _dir;

  /// [dir]: where the texts are kept (tests give their own; else the app's support folder).
  Library(this.api, this.riwayah, {this._dir});

  Future<Directory> get dir async =>
      _dir ??= await Directory('${(await getApplicationSupportDirectory()).path}/riwayat/$riwayah')
          .create(recursive: true);

  File _file(Directory d, String name) => File('${d.path}/$name');

  /// From the phone if it has the texts, else from the API; then checked again in the background.
  Future<void> open() async {
    state = LibraryState.loading;
    error = null;
    notifyListeners();
    final d = await dir;
    try {
      if (await _file(d, 'quran.json').exists() && await _file(d, 'info.json').exists()) {
        info = RiwayahInfo.fromJson(jsonDecode(await _file(d, 'info.json').readAsString()) as Map<String, dynamic>);
        index = await _parse(_file(d, 'quran.json').path);
        final s = _file(d, 'sounds.json');
        sounds = await s.exists() ? await s.readAsString() : null;
        state = LibraryState.ready;
        notifyListeners();
        await refresh();
        return;
      }
    } on Object catch (e) {
      debugPrint('library: the saved texts could not be read ($e), downloading them again');
    }
    try {
      await refresh(first: true);
      state = LibraryState.ready;
    } on Object catch (e) {
      error = e;
      state = LibraryState.failed;
    }
    notifyListeners();
  }

  /// Asks the API what changed (nothing is sent for what the phone has already).
  Future<void> refresh({bool first = false}) async {
    final d = await dir;
    try {
      final infoAnswer = await api.get('/v1/riwayat/$riwayah');
      final newInfo = RiwayahInfo.fromJson(jsonDecode(infoAnswer!.body) as Map<String, dynamic>);
      final quranAnswer = await _getSaved(d, 'quran', timeout: const Duration(seconds: 60));
      if (quranAnswer != null || index == null) index = await _parse(_file(d, 'quran.json').path);
      if (newInfo.stream != null) {
        await _getSaved(d, 'sounds');
        sounds = await _file(d, 'sounds.json').readAsString();
      } else {
        sounds = null;
      }
      await _file(d, 'info.json').writeAsString(infoAnswer.body);
      final changed = jsonEncode(info?.toJson()) != jsonEncode(newInfo.toJson());
      info = newInfo;
      if (changed || quranAnswer != null) notifyListeners();
    } on Object catch (e) {
      if (first) rethrow;
      debugPrint('library: not checked with the API now ($e)');
    }
  }

  /// GET /v1/riwayat/{id}/{name}, saved with its tag; the answer when it changed, else null.
  Future<Answer?> _getSaved(Directory d, String name, {Duration timeout = const Duration(seconds: 20)}) async {
    final file = _file(d, '$name.json'), tag = _file(d, '$name.etag');
    final have = await file.exists() && await tag.exists() ? await tag.readAsString() : null;
    final a = await api.get('/v1/riwayat/$riwayah/$name', etag: have, timeout: timeout);
    if (a == null) return null;
    await file.writeAsString(a.body);
    if (a.etag != null) await tag.writeAsString(a.etag!);
    return a;
  }

  /// The 2.6 MB Mushaf text is read and indexed in a background isolate, so the loader keeps drawing smoothly.
  static Future<QuranIndex> _parse(String path) => Isolate.run(
      () => QuranIndex(QuranData.fromJson(jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>)));

  void useApi(Api a) {
    api.close();
    api = a;
  }
}
