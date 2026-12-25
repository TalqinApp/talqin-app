// The riwayah's texts, kept on the phone: its description, the Mushaf text and the Quran as sounds. They come inside
// the app (assets/riwayat/<id>, made by tool/bundle_data.py), so it works with no server at all; a server, when it
// answers, is asked in the background whether they changed (only what changed is sent). The streaming model is
// downloaded once from Hugging Face (model.json), else from Talqin's files (R2).
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

import 'api.dart';
import 'hizbs.dart';
import 'storage.dart';

/// Where every word is in a Mushaf's pages: the page of every word, the first and last word of every page.
class PageMap {
  final Int16List wordPage; // the page of every word
  late final Int32List pageFirst; // the first word of every page (index page - 1)
  late final Int32List pageLast;
  late final int pageCount;

  PageMap(this.wordPage) {
    var pages = 0;
    for (final p in wordPage) {
      if (p > pages) pages = p;
    }
    pageCount = pages;
    pageFirst = Int32List(pages)..fillRange(0, pages, -1);
    pageLast = Int32List(pages);
    for (var w = 0; w < wordPage.length; w++) {
      final i = wordPage[w] - 1;
      if (pageFirst[i] < 0) pageFirst[i] = w;
      pageLast[i] = w;
    }
  }
}

/// The Mushaf text with what the screens look up: the first word of every ayah, the words of every page. The pages
/// are the Mushaf being read's ([pages]): the text's own (the font Mushaf), or a page-image Mushaf's (mushafs.dart),
/// whose pages differ on a few ayat. Everything that goes from a word to a page asks here.
class QuranIndex {
  final QuranData q;
  final Map<String, int> _first = {}; // "sura:ayah" -> its first word (ayah 0: the basmala)
  late final PageMap fontPages; // the text's own pages
  late PageMap _pages;
  final QuranIndex? _text; // counted another way (a Mushaf's own count): the text as it comes, counted as it does

  /// The text [q]; [text]: the same words as [text]'s, counted otherwise ([WordBoxes.countedIndex]).
  QuranIndex(this.q, [QuranIndex? text]) : _text = text {
    final n = q.length;
    final wordPage = Int16List(n);
    for (var w = 0; w < n; w++) {
      _first.putIfAbsent('${q.sura[w]}:${q.ayah[w]}', () => w);
      wordPage[w] = pageJuz(q.sura[w], q.ayah[w]).$1;
    }
    _pages = fontPages = PageMap(wordPage);
  }

  /// The pages of the Mushaf being read.
  PageMap get pages => _pages;

  /// The text as it comes, counted as the riwayah's files are (the reciters' audio, the mutashabihat, word times):
  /// itself, unless this is a Mushaf's own count of it (the Warsh 6236 Mushaf's, Kufan, as Hafs counts: the tafsir's).
  QuranIndex get text => _text ?? this;

  /// [text]'s words counted another way: each ayah begins at one of [starts] (their first words, in order); a basmala
  /// before a surah is not counted (ayah 0) unless it begins one (the Fatiha's, Kufan). Each ayah's page and juz: of the
  /// text's ayah its first word is in.
  factory QuranIndex.countedBy(QuranIndex text, List<int> starts) {
    final q = text.q, n = q.length;
    final begins = Uint8List(n);
    for (final w in starts) {
      begins[w] = 1;
    }
    final ayah = List<int>.filled(n, 0);
    final counts = List<int>.filled(q.surahs.length + 2, 0);
    final pages = <String, List<int>>{};
    for (var w = 0; w < n; w++) {
      final s = q.sura[w];
      if (begins[w] == 1) {
        counts[s]++;
        final (page, juz) = text.pageJuz(s, q.ayah[w]);
        pages['$s:${counts[s]}'] = [page, juz];
      }
      if (q.ayah[w] == 0 && counts[s] == 0) continue; // its basmala, not counted
      ayah[w] = counts[s];
    }
    return QuranIndex(
        QuranData.fromJson({
          'surahs': [for (final (number, name, _) in q.surahs) [number, name, counts[number]]],
          // each ayah's end in the text's font: its number's glyph, as the text's own are
          'markers': {for (final k in pages.keys) k: String.fromCharCode(0xFC00 + int.parse(k.split(':')[1]) - 1)},
          'pages': pages,
          'words': [for (var w = 0; w < n; w++) [q.text[w], q.sura[w], ayah[w]]],
          'istiadha': q.istiadha,
        }),
        text);
  }

  /// Counted as a Mushaf counts its own ayat, not as the text does ([text]).
  bool get counted => _text != null;

  /// The Fatiha's basmala is its first ayah in this count (the Kufan one), not a basmala before it.
  bool get fatihaBasmala => counted && q.length > 0 && q.ayah[0] != 0;

  /// Where a recitation from word [w] starts, for the tracker (which counts as the text does): a basmala that is not an
  /// ayah here, from its surah's first ayah; the Fatiha's, an ayah here (Kufan), from its own words (followed as said).
  int recitedFrom(int w) => counted && q.ayah[w] == 0 ? text.ayahStart(w) : w;

  /// Another Mushaf's pages (null: the text's own).
  void usePages(PageMap? map) => _pages = map ?? fontPages;

  Int16List get wordPage => _pages.wordPage;
  Int32List get pageFirst => _pages.pageFirst;
  Int32List get pageLast => _pages.pageLast;
  int get pageCount => _pages.pageCount;

  int get length => q.length;

  /// The text's own page (the font Mushaf's) and juz of an ayah (a basmala is on its surah's page). The page of the
  /// Mushaf being read is [pageOf].
  (int, int) pageJuz(int sura, int ayah) => q.pages['$sura:${ayah == 0 ? 1 : ayah}'] ?? (1, 1);

  int pageOf(int w) => _pages.wordPage[w];
  int juzOf(int w) => pageJuz(q.sura[w], q.ayah[w]).$2;

  /// Each juz's first and last word (-1: none here), found once.
  late final (List<int>, List<int>) juzEnds = () {
    final first = List.filled(30, -1), last = List.filled(30, -1);
    for (var w = 0; w < length; w++) {
      final j = juzOf(w) - 1;
      if (j < 0 || j >= 30) continue;
      if (first[j] < 0) first[j] = w;
      last[j] = w;
    }
    return (first, last);
  }();

  /// Each hizb's first word (index hizb - 1): its first ayah's, from the basmala before a surah's first (hizbs.dart);
  /// the same words in every count (each starts a Kufan ayah too).
  late final List<int> hizbFirsts = [for (final (s, a) in hizbStarts) text.startWord(s, a) ?? 0];
  late final Uint8List _hizb = () {
    final out = Uint8List(length);
    var h = 0;
    for (var w = 0; w < length; w++) {
      while (h < hizbFirsts.length && hizbFirsts[h] <= w) {
        h++;
      }
      out[w] = h;
    }
    return out;
  }();

  /// The hizb word [w] is in (1 to 60).
  int hizbOf(int w) => _hizb[w];

  int? firstWord(int sura, int ayah) => _first['$sura:$ayah'];

  /// Where a recitation from this ayah starts: the basmala before ayah 1 when the surah has one.
  int? startWord(int sura, int ayah) => (ayah == 1 ? _first['$sura:0'] : null) ?? _first['$sura:$ayah'];

  /// The place word [w] is in, as the reader keeps it: its ayah, by its first word (a basmala's: its surah's first
  /// ayah, the basmala said before it).
  int ayahStart(int w) {
    final sura = q.sura[w], ayah = q.ayah[w];
    return firstWord(sura, ayah == 0 ? 1 : ayah) ?? w;
  }

  /// The first ayah that starts on page [page] (its first word): where a page turned to is read from.
  int pageAyah(int page) {
    final first = pageFirst[page - 1], last = pageLast[page - 1];
    final a = ayahStart(first);
    if (a >= first) return a;
    // the page starts inside an ayah begun on the page before: the next one
    var w = first;
    while (w < last && ayahStart(w) == a) {
      w++;
    }
    return ayahStart(w) >= first ? ayahStart(w) : a;
  }

  String surahName(int sura) => q.surahs[sura - 1].$2;
  int ayahCount(int sura) => q.surahs[sura - 1].$3;
  int get surahCount => q.surahs.length;

  /// Every word's letters, without its marks (harakat, the Mushaf's small signs, a hizb's sign and its space, the
  /// writing direction marks), every alif one letter: the same word with another ending, or its hamza written
  /// another way (أَلَمْ, اَلَمْ), is the same. A surah's opening letters stand apart (الٓمٓ is not أَلَمْ). Made in the
  /// background once the text is read ([lettersReady]), else at the first ask (0.13 s on a phone; a RegExp took 1 s:
  /// the mutashabihat screen froze); a Mushaf's own count of the text has the same words: the text's.
  List<String> get _letters => _lettersMade ??= _text?._letters ?? _allLetters(q.text);
  List<String>? _lettersMade;

  static List<String> _allLetters(List<String> text) =>
      [for (final t in text) _lettersIn(t) + (_opening(t) ? '*' : '')];

  /// Every word's letters made in a background isolate, so the first screen to compare words does not wait.
  Future<void> lettersReady() async {
    if (kIsWeb || _lettersMade != null || _text != null) return;
    final text = q.text;
    final made = await Isolate.run(() => _allLetters(text));
    _lettersMade ??= made;
  }

  static String _lettersIn(String t) {
    final out = t.length <= _buf.length ? _buf : Uint16List(t.length);
    var n = 0;
    for (var i = 0; i < t.length; i++) {
      final c = t.codeUnitAt(i);
      if (_dropped(c)) continue;
      out[n++] = c == 0x623 || c == 0x625 || c == 0x622 || c == 0x671 ? 0x627 : c; // أ إ آ ٱ: ا
    }
    return String.fromCharCodes(out, 0, n);
  }

  static final _buf = Uint16List(64);

  /// Word [w] is a surah's opening letters (الٓمٓ, حمٓ...).
  bool opening(int w) => _letters[w].endsWith('*');

  /// Word [w]'s letters, without its marks (two words alike: the same letters; see [_letters]).
  String lettersOf(int w) => _letters[w];

  /// A surah's opening letters (الٓمٓ, حمٓ, نٓ...), said by their names: the Mushaf puts a madd on a consonant there,
  /// and nowhere else (elsewhere it is on a long vowel's letter).
  static bool _opening(String word) {
    int? base;
    for (final c in word.runes) {
      if (c == 0x653) {
        if (base != null && !_long.contains(base)) return true;
      } else if (c == 0x670 || c == 0x6E5 || c == 0x6E6 || !_isMark(c)) {
        base = c;
      }
    }
    return false;
  }

  // ا و ي ى أ إ آ ٱ ے, the small alif, waw and ya, ء ؤ ئ
  static const _long = {
    0x627, 0x648, 0x64A, 0x649, 0x623, 0x625, 0x622, 0x671, 0x6D2, 0x670, 0x6E5, 0x6E6, 0x621, 0x624, 0x626, //
  };
  static bool _isMark(int c) =>
      (c >= 0x610 && c <= 0x61A) || (c >= 0x64B && c <= 0x65F) || (c >= 0x6D6 && c <= 0x6ED) || c == 0x640 ||
      c == 0x670 || (c >= 0x200B && c <= 0x200F) || c == 0x20;

  // not letters: the harakat and the Mushaf's signs, the tatweel, the writing direction marks, any space
  static bool _dropped(int c) =>
      (c >= 0x610 && c <= 0x61A) || c == 0x61C || c == 0x640 || (c >= 0x64B && c <= 0x65F) || c == 0x670 ||
      (c >= 0x6D6 && c <= 0x6ED) || (c >= 0x200B && c <= 0x200F) || (c >= 0x9 && c <= 0xD) || c == 0x20 ||
      c == 0xA0 || c == 0x1680 || (c >= 0x2000 && c <= 0x200A) || c == 0x2028 || c == 0x2029 || c == 0x202F ||
      c == 0x205F || c == 0x3000 || c == 0xFEFF;

  /// Every place written as words [w0]..[w1] are (letters only), in the Quran's order, theirs among them; never in a
  /// basmala (it starts nearly every surah).
  List<int> sameWords(int w0, int w1) {
    final l = _letters, n = w1 - w0 + 1, out = <int>[];
    for (var w = 0; w + n <= l.length; w++) {
      if (l[w] != l[w0] || q.ayah[w] == 0) continue;
      var same = true;
      for (var i = 1; i < n && same; i++) {
        same = l[w + i] == l[w0 + i];
      }
      if (same) out.add(w);
    }
    return out;
  }
}

enum LibraryState { loading, ready, failed }

/// Where the streaming model's two files can be downloaded from, and what they must be.
@immutable
class ModelSource {
  final String name;
  final String version; // the folder it is kept in on the phone (the server's own name for this model)
  final int size; // bytes of the model file
  final String model; // the model file's address: a full URL, or a path on the API
  final String tokens;
  final Map<String, String> sha256; // file name -> SHA-256 (empty: checked by size only)
  final String? folder; // the same files' folder on Talqin's files (under imagesOrigin); null: not there

  const ModelSource(
      {required this.name,
      required this.version,
      required this.size,
      required this.model,
      required this.tokens,
      this.sha256 = const {},
      this.folder});

  factory ModelSource.fromJson(Map<String, dynamic> j) => ModelSource(
        name: j['name'] as String,
        version: j['version'] as String,
        size: j['size'] as int,
        model: j['model'] as String,
        tokens: j['tokens'] as String,
        sha256: (j['sha256'] as Map? ?? const {}).cast<String, String>(),
        folder: j['folder'] as String?,
      );

  /// The same model on Talqin's files; null when it is not there.
  ModelSource? on(String origin) => folder == null || origin.isEmpty
      ? null
      : ModelSource(
          name: name,
          version: version,
          size: size,
          model: '$origin/$folder/model.int8.onnx',
          tokens: '$origin/$folder/tokens.txt',
          sha256: sha256);
}

class Library extends ChangeNotifier {
  final Api api;
  final String riwayah;
  LibraryState state = LibraryState.loading;
  Object? error;
  RiwayahInfo? info;

  /// Can mistakes be checked? Only with a server that has the judging model (not the production server yet).
  bool get mistakes => info?.mistakes ?? false;

  /// Checking is closed for now on purpose, the models being improved (the server's "mistakes_soon"): the reader is
  /// told it is coming soon (else, not checked: the server cannot now).
  bool mistakesSoon = false;
  static bool _soon(String infoJson) => (jsonDecode(infoJson) as Map<String, dynamic>)['mistakes_soon'] == true;
  QuranIndex? index;

  /// The text counted the Kufan way, as the Warsh 6236 Mushaf numbers its ayat (Hafs counts so too: the tafsir's ayahs):
  /// the same words, each with its ayah in that count; null when not known for this text (made with the Mushaf's
  /// boxes: tool/make_kufan_boxes.py, assets/mushafs/warsh6236/ayat.json).
  QuranIndex? get kufan {
    final text = index, starts = _kufanStarts;
    if (text == null || starts == null || starts.$1 != text.length) return null;
    if (_kufanOf != text) {
      _kufan = QuranIndex.countedBy(text, starts.$2);
      _kufanOf = text;
    }
    return _kufan;
  }

  QuranIndex? _kufan, _kufanOf;
  (int, List<int>)? _kufanStarts; // the text's number of words, the first word of each Kufan ayah
  bool _countsRead = false;

  Future<void> _readCounts() async {
    if (_countsRead) return;
    _countsRead = true;
    try {
      final j = jsonDecode(await rootBundle.loadString('assets/mushafs/warsh6236/ayat.json')) as Map<String, dynamic>;
      _kufanStarts = (j['words'] as int, [for (final w in j['starts'] as List) w as int]);
    } on Object catch (e) {
      debugPrint('library: the Kufan count could not be read ($e)');
    }
  }

  /// The Quran as sounds (/v1/riwayat/{id}/sounds), as text for the device's tracker; null without a streaming model.
  String? sounds;

  /// The streaming model as the app knows it (on Hugging Face, a fixed version); null for a riwayah without one inside.
  ModelSource? model;
  Directory? _dir;

  /// [dir]: where the texts are kept (tests give their own; else the app's support folder).
  Library(this.api, this.riwayah, {this._dir});

  Future<Directory> get dir async =>
      _dir ??= await Directory('${(await getApplicationSupportDirectory()).path}/riwayat/$riwayah')
          .create(recursive: true);

  File _file(Directory d, String name) => File('${d.path}/$name');

  /// Where the streaming model can come from, in order: Hugging Face (model.json), then the same model on Talqin's
  /// files, or (a build that does not know them) the server's copy.
  List<ModelSource> get modelSources {
    final hub = model, ours = hub?.on(imagesOrigin), server = info?.stream;
    return [
      ?hub,
      ?ours,
      if (ours == null && server != null && (hub == null || (server.version == hub.version && server.model != hub.model)))
        ModelSource(
            name: server.name,
            version: server.version,
            size: server.size,
            model: server.model,
            tokens: server.tokens,
            sha256: hub?.sha256 ?? const {}),
    ];
  }

  /// The texts that come inside the app, put where the phone keeps them (again after an app update brought new ones).
  /// False when the app has none for this riwayah.
  Future<bool> _unpack(Directory d) async {
    final base = 'assets/riwayat/$riwayah';
    final String stamp;
    try {
      stamp = await rootBundle.loadString('$base/quran.etag');
      model = ModelSource.fromJson(jsonDecode(await rootBundle.loadString('$base/model.json')) as Map<String, dynamic>);
    } on Object {
      return false;
    }
    final mark = _file(d, 'bundle.stamp');
    if (await mark.exists() && await mark.readAsString() == stamp && await _file(d, 'quran.json').exists()) return true;
    for (final f in ['info.json', 'quran.json', 'quran.etag', 'sounds.json', 'sounds.etag']) {
      final data = await rootBundle.load('$base/$f');
      await _file(d, f).writeAsBytes(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes), flush: true);
    }
    await mark.writeAsString(stamp);
    return true;
  }

  /// From the phone (the texts inside the app the first time), else from the API; then checked again in the
  /// background.
  Future<void> open() async {
    state = LibraryState.loading;
    error = null;
    notifyListeners();
    if (kIsWeb) return _openWeb();
    final d = await dir;
    try {
      await _unpack(d);
    } on Object catch (e) {
      debugPrint('library: the texts inside the app could not be unpacked ($e)');
    }
    try {
      if (await _file(d, 'quran.json').exists() && await _file(d, 'info.json').exists()) {
        final watch = Stopwatch()..start();
        final saved = await _file(d, 'info.json').readAsString();
        info = RiwayahInfo.fromJson(jsonDecode(saved) as Map<String, dynamic>);
        mistakesSoon = _soon(saved);
        index = await _parse(_file(d, 'quran.json').path);
        debugPrint('library: the Mushaf text read in ${watch.elapsedMilliseconds} ms');
        final s = _file(d, 'sounds.json');
        sounds = await s.exists() ? await s.readAsString() : null;
        await _readCounts();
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
      await _readCounts();
      state = LibraryState.ready;
    } on Object catch (e) {
      error = e;
      state = LibraryState.failed;
    }
    notifyListeners();
  }

  /// In a browser: the texts that come with the web build (each release brings the current ones; the browser caches
  /// them), and what the server says of the riwayah (its streaming model, whether it checks mistakes).
  Future<void> _openWeb() async {
    final base = 'assets/riwayat/$riwayah';
    try {
      model = ModelSource.fromJson(jsonDecode(await rootBundle.loadString('$base/model.json')) as Map<String, dynamic>);
      info = RiwayahInfo.fromJson(jsonDecode(await rootBundle.loadString('$base/info.json')) as Map<String, dynamic>);
      final text = await rootBundle.loadString('$base/quran.json');
      index = QuranIndex(QuranData.fromJson(jsonDecode(text) as Map<String, dynamic>));
      sounds = await rootBundle.loadString('$base/sounds.json');
      await _readCounts();
      state = LibraryState.ready;
      notifyListeners();
    } on Object catch (e) {
      error = e;
      state = LibraryState.failed;
      notifyListeners();
      return;
    }
    await refresh();
  }

  /// Asks the API what changed (nothing is sent for what the phone has already).
  Future<void> refresh({bool first = false}) async {
    if (kIsWeb) {
      try {
        final a = await api.get('/v1/riwayat/$riwayah');
        final newInfo = RiwayahInfo.fromJson(jsonDecode(a!.body) as Map<String, dynamic>), soon = _soon(a.body);
        final changed = jsonEncode(info?.toJson()) != jsonEncode(newInfo.toJson()) || soon != mistakesSoon;
        info = newInfo;
        mistakesSoon = soon;
        if (changed) notifyListeners();
      } on Object catch (e) {
        debugPrint('library: not checked with the API now ($e)');
      }
      return;
    }
    final d = await dir;
    try {
      final infoAnswer = await api.get('/v1/riwayat/$riwayah');
      final newInfo = RiwayahInfo.fromJson(jsonDecode(infoAnswer!.body) as Map<String, dynamic>);
      final quranAnswer = await _getSaved(d, 'quran', timeout: const Duration(seconds: 60));
      if (quranAnswer != null || index == null) index = await _parse(_file(d, 'quran.json').path);
      if (newInfo.stream != null) {
        await _getSaved(d, 'sounds');
        sounds = await _file(d, 'sounds.json').readAsString();
      } // (else the app's own copy stays: the phone can follow without the server)
      await _file(d, 'info.json').writeAsString(infoAnswer.body);
      final soon = _soon(infoAnswer.body);
      final changed = jsonEncode(info?.toJson()) != jsonEncode(newInfo.toJson()) || soon != mistakesSoon;
      info = newInfo;
      mistakesSoon = soon;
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

  /// The 2.6 MB Mushaf text is read and indexed in a background isolate, so the loader keeps drawing smoothly; every
  /// word's letters made after it, in another (not waited for).
  static Future<QuranIndex> _parse(String path) async {
    final index = await Isolate.run(
        () => QuranIndex(QuranData.fromJson(jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>)));
    index.lettersReady().ignore();
    return index;
  }
}
