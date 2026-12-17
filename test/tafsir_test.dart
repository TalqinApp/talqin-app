// The tafsirs: each Warsh ayah's Hafs ayahs (the tafsirs are numbered as Hafs counts), al-Muyassar from the app, the
// others downloaded once then read from the phone, and their texts' Quran words and footnotes.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/data/api.dart';
import 'package:talqin/data/storage.dart';
import 'package:talqin/data/tafsir.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('each Warsh ayah is the Hafs ayahs it covers, with the ayah that shares one with it', () async {
    final t = Tafsirs(api: () => Api('http://localhost:9'));
    const counts = {1: 7, 2: 285, 11: 121, 112: 4}; // the Warsh count
    // (Hafs surah, Hafs ayahs, the Warsh ayahs shown together)
    Future<(int, String, String)> of(int s, int a) async {
      final h = await t.hafsOf('warsh', s, a, count: counts[s]!);
      return (h.sura, h.ayahs.join(','), h.warsh.join(','));
    }

    expect(await of(1, 0), (1, '1', '0'), reason: 'the basmala: al-Fatihah\'s first ayah in Hafs');
    expect(await of(1, 1), (1, '2', '1'));
    expect(await of(1, 6), (1, '7', '6,7'), reason: 'Warsh ends an ayah at عليهم: Hafs 7 is two ayahs');
    expect(await of(1, 7), (1, '7', '6,7'));
    expect(await of(2, 1), (2, '1,2', '1'), reason: 'الم is not an ayah of its own in the Madinan count');
    expect(await of(2, 2), (2, '3', '2'));
    expect(await of(2, 253), (2, '255', '253,254'), reason: 'Ayat al-Kursi is two ayahs in Warsh: both shown');
    expect(await of(2, 254), (2, '255', '253,254'));
    expect(await of(2, 285), (2, '286', '285'), reason: 'al-Baqarah: 285 ayahs in Warsh, 286 in Hafs');
    expect(await of(11, 81), (11, '82,83', '81,82'), reason: 'a split and a join next to each other: all of it');
    expect(await of(112, 1), (112, '1', '1'));
    final h = await t.hafsOf('hafs', 2, 1, count: 286);
    expect((h.sura, h.ayahs.join(','), h.warsh.join(',')), (2, '1', '1'), reason: 'Hafs: the same numbers');
  });

  test('al-Muyassar from the app, one text for the ayahs it explains together', () async {
    final t = Tafsirs(api: () => Api('http://localhost:9'), fetch: (_) => throw StateError('no download'));
    final ikhlas = await t.explain('muyassar', 112, [1]);
    expect(ikhlas.single.text, startsWith('قل -أيها الرسول-'));
    expect((await t.explain('muyassar', 2, [1, 2])).map((p) => p.ayah), [1, 2]);
    expect((await t.explain('muyassar', 4, [66, 67])).map((p) => p.ayah), [66], reason: 'the same text: once');
  });

  test('another tafsir: downloaded once, then from the phone; no internet: an error to show', () async {
    final dir = Directory.systemTemp.createTempSync('talqin_tafsir');
    addTearDown(() => dir.deleteSync(recursive: true));
    final asked = <Uri>[];
    Future<String> fetch(Uri u) async {
      asked.add(u);
      return '["الأولى","الثانية","الثالثة","الرابعة"]';
    }

    final t = Tafsirs(api: () => Api('https://core.example'), dir: dir, fetch: fetch);
    expect((await t.explain('saadi', 112, [2])).single.text, 'الثانية');
    expect(asked, [
      Uri.parse(storageOn ? '$imagesOrigin/tafsir/v1/saadi/112.json.gz' : 'https://core.example/v1/files/tafsir/v1/saadi/112')
    ]);
    expect(File('${dir.path}/v1/saadi/112.json').existsSync(), isTrue);
    // the app opened again: from the phone, nothing asked
    final again = Tafsirs(api: () => Api('https://core.example'), dir: dir, fetch: (_) => throw StateError('asked'));
    expect((await again.explain('saadi', 112, [4])).single.text, 'الرابعة');
    final off = Tafsirs(api: () => Api('https://core.example'), dir: dir, fetch: (_) async => throw const SocketException('off'));
    await expectLater(off.surah('tabari', 1), throwsA(isA<SocketException>()));
  });

  test('a tafsir text: the Quran words in it, its footnotes numbered', () {
    final (bits, notes) = parseTafsir('قوله: {الحمد لله} أي الثناء ¬في (ب): زيادة.¥ والشكر ﴿رب العالمين﴾.', firstNote: 3);
    expect([for (final b in bits) b.runtimeType.toString()], ['Plain', 'QuranQuote', 'Plain', 'NoteMark', 'Plain', 'QuranQuote', 'Plain']);
    expect((bits[1] as QuranQuote).text, '{الحمد لله}');
    expect((bits[3] as NoteMark).n, 3);
    expect(notes, ['في (ب): زيادة.']);
    final (m, _) = parseTafsir('ذلك _القرآن_ العظيم', underscores: true);
    expect((m[1] as QuranQuote).text, 'القرآن', reason: 'al-Mukhtasar marks the explained words with _..._');
    final (plain, _) = parseTafsir('a_b_c');
    expect(plain.length, 1, reason: 'the others: an underscore is only an underscore');
  });
}
