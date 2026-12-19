// The tafsirs: what an ayah means, from Tafsir Center's database (CC BY 4.0, tafsir.net; tool/make_tafsir.py).
// Al-Muyassar is in the app; the others come a surah at a time from Talqin's files (R2: tafsir/v1/...; a build that does not know them, and a
// browser: from core, /v1/files/tafsir/...), kept on the phone once read. They are numbered as Hafs counts the ayahs: a Warsh ayah is the Hafs ayahs it covers
// (assets/tafsir/warsh_hafs.json, made from the two texts and checked against risan/quran-json's own map: the same for
// all 6214 ayahs).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import 'api.dart';
import 'storage.dart';

const tafsirVersion = 'v1';

class TafsirBook {
  final String id;
  final (String, String) name, by; // Arabic, English
  final bool english; // its text is in English (left to right)
  const TafsirBook(this.id, this.name, this.by, {this.english = false});

  bool get inApp => id == 'muyassar';
  String nameIn(String lang) => lang == 'ar' ? name.$1 : name.$2;
  String byIn(String lang) => lang == 'ar' ? by.$1 : by.$2;
}

const tafsirBooks = [
  TafsirBook('muyassar', ('التفسير الميسر', 'Al-Muyassar'),
      ('نخبة من العلماء، مجمع الملك فهد لطباعة المصحف الشريف', 'Scholars of the King Fahd Complex')),
  TafsirBook('mukhtasar', ('المختصر في التفسير', 'Al-Mukhtasar'),
      ('مركز تفسير للدراسات القرآنية', 'Tafsir Center for Quranic Studies')),
  TafsirBook('saadi', ('تفسير السعدي', "Al-Sa'di"),
      ('تيسير الكريم الرحمن، عبد الرحمن السعدي (ت 1376هـ)', "Taysir al-Karim al-Rahman, al-Sa'di (d. 1376 AH)")),
  TafsirBook('baghawi', ('تفسير البغوي', 'Al-Baghawi'),
      ('معالم التنزيل، الحسين بن مسعود البغوي (ت 510هـ)', "Ma'alim al-Tanzil, al-Baghawi (d. 510 AH)")),
  TafsirBook('ibnkathir', ('تفسير ابن كثير', 'Ibn Kathir'),
      ('تفسير القرآن العظيم، إسماعيل بن عمر ابن كثير (ت 774هـ)', "Tafsir al-Qur'an al-'Azim, Ibn Kathir (d. 774 AH)")),
  TafsirBook('tabari', ('تفسير الطبري', 'Al-Tabari'),
      ('جامع البيان، محمد بن جرير الطبري (ت 310هـ)', "Jami' al-Bayan, al-Tabari (d. 310 AH)")),
  TafsirBook('mukhtasar_en', ('المختصر (بالإنجليزية)', 'Al-Mukhtasar (English)'),
      ('مركز تفسير للدراسات القرآنية', 'Tafsir Center for Quranic Studies'),
      english: true),
];

TafsirBook tafsirOf(String id) => tafsirBooks.firstWhere((b) => b.id == id, orElse: () => tafsirBooks.first);

/// The ayahs explained together, one tafsir for them all: [warsh], the riwayah's (one ayah, or the two that are one in
/// the Hafs count), and [ayahs], their Hafs ayahs in Hafs surah [sura] (al-Fatihah's first for a basmala).
typedef HafsAyahs = ({int sura, List<int> ayahs, List<int> warsh});

/// One Hafs ayah's text (the same text for the ayahs explained together is given once, at the first).
typedef TafsirPart = ({int ayah, String text});

class Tafsirs {
  final Api Function() api;
  final Directory? dir; // where the downloaded surahs are kept (null: the app's support folder; none in a browser)
  final Future<String> Function(Uri)? fetch; // the tests' own (null: downloaded)
  Tafsirs({required this.api, this.dir, this.fetch});

  Map<int, Map<int, List<int>>>? _map; // Warsh surah: ayah: Hafs ayahs (the ones numbered otherwise)
  Future<List<List<String>>>? _inApp;
  final _surahs = <String, List<String>>{}; // id:surah, the last few read (in the order read: a map keeps it)

  /// [sura]:[ayah] of [riwayah] in the Hafs count, with the ayahs around it that share a Hafs ayah with it (the basmala,
  /// ayah 0: al-Fatihah's first ayah); [count]: the surah's ayahs in [riwayah].
  Future<HafsAyahs> hafsOf(String riwayah, int sura, int ayah, {required int count}) async {
    if (ayah == 0) return (sura: 1, ayahs: [1], warsh: [0]);
    if (riwayah == 'hafs') return (sura: sura, ayahs: [ayah], warsh: [ayah]);
    final m = _map ??= await _loadMap();
    List<int> of(int a) => m[sura]?[a] ?? [a];
    var lo = ayah, hi = ayah;
    final hs = {...of(ayah)};
    for (var grew = true; grew;) {
      grew = false;
      if (lo > 1 && of(lo - 1).any(hs.contains)) {
        hs.addAll(of(--lo));
        grew = true;
      }
      if (hi < count && of(hi + 1).any(hs.contains)) {
        hs.addAll(of(++hi));
        grew = true;
      }
    }
    return (sura: sura, ayahs: hs.toList()..sort(), warsh: [for (var a = lo; a <= hi; a++) a]);
  }

  Future<Map<int, Map<int, List<int>>>> _loadMap() async {
    final j = jsonDecode(await rootBundle.loadString('assets/tafsir/warsh_hafs.json')) as Map<String, dynamic>;
    return {
      for (final e in j.entries)
        int.parse(e.key): {
          for (final a in (e.value as Map<String, dynamic>).entries)
            int.parse(a.key): [for (final h in a.value as List) h as int],
        },
    };
  }

  /// [ayahs]'s texts in tafsir [id] (one text explaining several ayahs: given once).
  Future<List<TafsirPart>> explain(String id, int sura, List<int> ayahs) async {
    final texts = await surah(id, sura);
    final out = <TafsirPart>[];
    for (final a in ayahs) {
      final text = a <= texts.length ? texts[a - 1] : '';
      if (text.isNotEmpty && !out.any((p) => p.text == text)) out.add((ayah: a, text: text));
    }
    return out;
  }

  /// Every Hafs ayah's text of [sura] in tafsir [id]: in the app, kept on the phone, or downloaded now.
  Future<List<String>> surah(String id, int sura) async {
    if (id == 'muyassar') return (await (_inApp ??= _loadInApp()))[sura - 1];
    final key = '$id:$sura';
    final kept = _surahs.remove(key);
    if (kept != null) return _surahs[key] = kept; // the last read, kept last
    final file = kIsWeb ? null : File('${(dir ?? Directory('${(await getApplicationSupportDirectory()).path}/tafsir')).path}'
        '/$tafsirVersion/$id/$sura.json');
    // read, kept and decoded away from the screen (al-Tabari's al-Baqarah is 7 MB of text): the spinner turns meanwhile
    final List<String> texts;
    if (file != null && await file.exists()) {
      texts = await compute(_readTexts, file.path);
    } else {
      // Talqin's files (its own host, else the copy on Hugging Face: storage.dart); a browser asks the server first
      final get = fetch ?? _get;
      Future<String> json(Uri u) async {
        final raw = await get(u);
        if (!raw.trimLeft().startsWith('[')) throw FormatException('tafsir: not its texts at $u'); // a page instead
        return raw;
      }

      Future<String> files() => imageFiles.fetch('tafsir/$tafsirVersion/$id/$sura.json.gz', json);
      final raw = kIsWeb
          ? await json(Uri.parse('${api().base}/v1/files/tafsir/$tafsirVersion/$id/$sura')).catchError((Object e) {
              debugPrint('tafsir: from the server: $e');
              return files();
            })
          : await files();
      texts = await compute(_keepTexts, (raw, file?.path));
    }
    _surahs[key] = texts;
    while (_surahs.length > 6) {
      _surahs.remove(_surahs.keys.first); // al-Tabari's surahs are big: a few kept
    }
    return texts;
  }

  static Future<String> _get(Uri u) async {
    final r = await http.get(u, headers: storageHeaders(u)).timeout(const Duration(seconds: 30));
    if (r.statusCode != 200) throw Exception('tafsir: ${r.statusCode} for $u');
    return compute(_utf8, r.bodyBytes);
  }

  Future<List<List<String>>> _loadInApp() async {
    final raw = await rootBundle.loadString('assets/tafsir/muyassar.json');
    return compute(_decodeSurahs, raw);
  }
}

/// Talqin's files keep them packed (gzip); core sends them plain.
String _utf8(Uint8List bytes) =>
    utf8.decode(bytes.length > 2 && bytes[0] == 0x1f && bytes[1] == 0x8b ? gzip.decode(bytes) : bytes);

List<String> _texts(String raw) => [for (final x in jsonDecode(raw) as List) x as String];

List<String> _readTexts(String path) => _texts(File(path).readAsStringSync());

/// A downloaded surah's texts, kept on the phone at [path] once they decode (a broken answer is not kept).
List<String> _keepTexts((String, String?) got) {
  final (raw, path) = got;
  final texts = _texts(raw);
  if (path != null) {
    File(path).parent.createSync(recursive: true);
    File('$path.part')
      ..writeAsStringSync(raw)
      ..renameSync(path);
  }
  return texts;
}

List<List<String>> _decodeSurahs(String raw) => [
      for (final s in jsonDecode(raw) as List) [for (final x in s as List) x as String],
    ];

/// A tafsir's text as shown: plain text, Quran words (in {...} or ﴿...﴾, and _..._ in al-Mukhtasar: [underscores]), and
/// the editors' footnotes (¬...¥, numbered in the text, listed under it).
sealed class TafsirBit {}

class Plain extends TafsirBit {
  final String text;
  Plain(this.text);
}

class QuranQuote extends TafsirBit {
  final String text;
  QuranQuote(this.text);
}

class NoteMark extends TafsirBit {
  final int n;
  NoteMark(this.n);
}

/// [text]'s parts, and its footnotes in order (numbered from [firstNote]).
(List<TafsirBit>, List<String>) parseTafsir(String text, {int firstNote = 1, bool underscores = false}) {
  final bits = <TafsirBit>[];
  final notes = <String>[];
  final re = RegExp(r'¬([^¥]*)¥|\{([^{}]*)\}|﴿([^﴾]*)﴾' + (underscores ? r'|_([^_\n]+)_' : ''));
  var at = 0;
  for (final m in re.allMatches(text)) {
    if (m.start > at) bits.add(Plain(text.substring(at, m.start)));
    if (m.group(1) != null) {
      notes.add(m.group(1)!.trim());
      bits.add(NoteMark(firstNote + notes.length - 1));
    } else {
      final q = m.group(2) ?? m.group(3) ?? (m.groupCount >= 4 ? m.group(4) : null) ?? '';
      bits.add(QuranQuote(m.group(3) != null ? '﴿$q﴾' : (m.group(2) != null ? '{$q}' : q)));
    }
    at = m.end;
  }
  if (at < text.length) bits.add(Plain(text.substring(at)));
  return (bits, notes);
}
