// What the dashboard's adhkar card and «learn» part show, all inside the app (assets/learn, made and checked by
// tool/make_adhkar.py, make_learn.py, make_mutun.py and make_hadith.py, where the sources are named): the adhkar, the
// meanings of the Quran's words, the reasons of revelation, the poems (mutun) and the hadiths. Each file is read once, when first asked for. Ayahs are in the text's (Madani) count,
// but for the meanings': they are Hafs's.
import 'dart:convert';

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/services.dart' show rootBundle;

typedef _Json = Map<String, dynamic>;

/// Ayahs [from]..[to] of a surah; without its first [skip] words.
typedef Passage = ({int sura, int from, int to, int skip});

class Dhikr {
  final String text; // its words; or a passage of the Quran, shown in the app's own text:
  final List<Passage> quran;
  final int times;
  final String note; // when it is said
  final List<(String, String)> hadiths; // each one's book and number, and its whole text
  const Dhikr(this.text, this.quran, this.times, this.note, this.hadiths);
}

class AdhkarGroup {
  final String id, title, english, icon;
  final List<Dhikr> items;
  const AdhkarGroup(this.id, this.title, this.english, this.icon, this.items);

  /// Said as a whole, one after the other: the page counts how many are done.
  bool get inOrder => const {'morning', 'evening', 'prayer', 'sleep'}.contains(id);
}

/// How far the reader is in each group, while the app is open: the morning's are new the next day.
class AdhkarCounts {
  final _said = <String, (DateTime, List<int>)>{};

  static DateTime _day() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  /// How many times each dhikr of [g] was said: none yet on another day, or when all were done (opened again).
  List<int> open(AdhkarGroup g) {
    final had = _said[g.id];
    if (had != null && had.$1 == _day() && [for (final (i, d) in g.items.indexed) had.$2[i] >= d.times].contains(false)) {
      return had.$2;
    }
    return again(g);
  }

  List<int> again(AdhkarGroup g) {
    final none = List.filled(g.items.length, 0);
    _said[g.id] = (_day(), none);
    return none;
  }
}

/// A word of an ayah of Hafs and its meaning; [known]: grammar, or much repeated (shown only when asked for).
typedef WordMeaning = ({String word, String meaning, bool known});

/// The Quran's ayahs in the reading of Hafs, in its count, with the meanings of their words (the source's own).
class HafsWords {
  final List<String> _words, _meanings;
  final List<List> _ayahs; // per surah, per ayah: its text and its words (make_learn.py)
  HafsWords(this._words, this._meanings, this._ayahs);

  int ayahs(int sura) => _ayahs[sura - 1].length;
  String text(int sura, int ayah) => (_ayahs[sura - 1][ayah - 1] as List)[0] as String;

  List<WordMeaning> words(int sura, int ayah) {
    final w = ((_ayahs[sura - 1][ayah - 1] as List)[1] as List).cast<int>();
    return [
      for (var i = 0; i < w.length; i += 2) (word: _words[w[i]], meaning: _meanings[w[i + 1] >> 1], known: w[i + 1].isOdd),
    ];
  }
}

class Revelation {
  final int from, to; // the ayahs
  final List<String> stories; // what was narrated, with its sources (tafsir.dart's parseTafsir reads them)
  const Revelation(this.from, this.to, this.stories);
}

class Poem {
  final String id, title, by;
  final int count;
  final List<PoemChapter> chapters;
  const Poem(this.id, this.title, this.by, this.count, this.chapters);

  /// Verse [n]'s two halves.
  (String, String) verse(int n) {
    final c = chapters.lastWhere((c) => c.first <= n);
    return c.verses[n - c.first];
  }
}

class PoemChapter {
  final String title;
  final int first; // its first verse's number
  final List<(String, String)> verses;
  const PoemChapter(this.title, this.first, this.verses);
}

class HadithText {
  final String title, text, by, grade, explanation;
  final List<String> lessons;
  const HadithText(this.title, this.text, this.by, this.grade, this.explanation, this.lessons);
}

class Hadith {
  final int id; // in HadeethEnc.com
  final HadithText arabic;
  final HadithText? english;
  const Hadith(this.id, this.arabic, this.english);
}

class HadithChapter {
  final String id, title, english;
  final List<Hadith> items;
  const HadithChapter(this.id, this.title, this.english, this.items);
}

/// A surah's introduction (tool/make_surah_intro.py): its names under the study's own labels, Makki or Madani, its
/// place in the order of revelation, its goal, and its virtues (the hadiths kept, under their headings).
class SurahIntro {
  final List<(String label, String names)> names;
  final bool makki;
  final int order;
  final String goal;
  final List<VirtueGroup> virtues;
  const SurahIntro(this.names, this.makki, this.order, this.goal, this.virtues);
}

class VirtueGroup {
  final String title;
  final List<Virtue> hadiths;
  const VirtueGroup(this.title, this.hadiths);
}

/// A hadith (its number in the study), and who reported it ('bukhari', 'muslim', 'both') or else its grade.
class Virtue {
  final int n;
  final String text;
  final String? by, grade;
  const Virtue(this.n, this.text, this.by, this.grade);
}

class Learn {
  final Future<String> Function(String name) _read;
  final counts = AdhkarCounts();

  Learn({Future<String> Function(String name)? read})
      : _read = read ?? ((name) => rootBundle.loadString('assets/learn/$name.json'));

  static Object? _decode(String text) => jsonDecode(text);
  Future<T> _load<T>(String name, T Function(Object? json) make) async =>
      make(await compute(_decode, await _read(name))); // decoded off the screen's thread

  late final Future<List<AdhkarGroup>> adhkar = _load('adhkar', (j) => [
        for (final g in (j as List).cast<_Json>())
          AdhkarGroup(g['id'] as String, g['title'] as String, g['en'] as String, g['icon'] as String, [
            for (final d in (g['items'] as List).cast<_Json>())
              Dhikr(d['text'] as String? ?? '', [
                for (final q in (d['q'] as List? ?? const []).cast<List>())
                  (sura: q[0] as int, from: q[1] as int, to: q[2] as int, skip: q.length > 3 ? q[3] as int : 0),
              ], d['n'] as int, d['note'] as String? ?? '', [
                for (final h in (d['h'] as List).cast<List>()) (h[0] as String, h[1] as String),
              ]),
          ]),
      ]);

  late final Future<HafsWords> words = _load('words', (j) {
    final all = j as _Json;
    return HafsWords((all['w'] as List).cast<String>(), (all['t'] as List).cast<String>(), (all['s'] as List).cast<List>());
  });

  /// Every surah's reasons of revelation (index surah - 1; none: empty).
  late final Future<List<List<Revelation>>> asbab = _load('asbab', (j) => [
        for (final s in (j as List).cast<List>())
          [for (final r in s.cast<List>()) Revelation(r[0] as int, r[1] as int, (r[2] as List).cast<String>())],
      ]);

  /// Every surah's introduction (index surah - 1).
  late final Future<List<SurahIntro>> surahs = _load('surahs', (j) {
    final all = (j as _Json)['surahs'] as _Json;
    return [
      for (var n = 1; n <= 114; n++)
        if (all['$n'] case final _Json s)
          SurahIntro(
            [for (final x in (s['names'] as List? ?? const []).cast<_Json>()) (x['label'] as String, x['names'] as String)],
            s['type'] == 'makki',
            s['order'] as int,
            s['goal'] as String,
            [
              for (final g in (s['virtues'] as List? ?? const []).cast<_Json>())
                VirtueGroup(g['title'] as String, [
                  for (final h in (g['hadiths'] as List).cast<_Json>())
                    Virtue(h['n'] as int, h['text'] as String, h['by'] as String?, h['grade'] as String?),
                ]),
            ],
          ),
    ];
  });

  late final Future<List<Poem>> poems = _load('mutun', (j) => [
        for (final p in (j as List).cast<_Json>())
          Poem(p['id'] as String, p['title'] as String, p['by'] as String, p['count'] as int, [
            for (final c in (p['chapters'] as List).cast<_Json>())
              PoemChapter(c['t'] as String, c['n'] as int, [
                for (final v in (c['v'] as List).cast<List>()) (v[0] as String, v[1] as String),
              ]),
          ]),
      ]);

  static HadithText? _hadith(Object? j) => j is! _Json
      ? null
      : HadithText(j['title'] as String, j['text'] as String, j['by'] as String, j['grade'] as String,
          j['explain'] as String, (j['hints'] as List).cast<String>());

  late final Future<List<HadithChapter>> hadiths = _load('hadith', (j) => [
        for (final c in (j as List).cast<_Json>())
          HadithChapter(c['id'] as String, c['title'] as String, c['en'] as String, [
            for (final h in (c['items'] as List).cast<_Json>()) Hadith(h['id'] as int, _hadith(h['ar'])!, _hadith(h['en'])),
          ]),
      ]);
}
