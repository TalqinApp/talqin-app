// Finding an ayah by typing: as people type (no vowels, the usual spelling, slips), on the real Mushaf text.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/typed_search.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

void main() {
  final index = QuranIndex(QuranData.fromJson(
      jsonDecode(File('assets/riwayat/warsh/quran.json').readAsStringSync()) as Map<String, dynamic>));
  final q = index.q;
  final search = TypedSearch.of(q);
  List<String> where(String typed) =>
      [for (final p in search.find(typed)) '${q.sura[p.w0]}:${q.ayah[p.w0]}'];

  test('the usual spelling finds the Mushaf\'s', () {
    expect(where('مالك يوم الدين'), ['1:3']); // مَلِكِ in Warsh
    expect(where('قل هو الله احد'), ['112:1']);
    expect(where('الله لا اله الا هو الحي القيوم'), ['2:253', '3:1']); // Warsh counts: Hafs 2:255, 3:2
    expect(where('ابراهيم').length, greaterThan(60));
    expect(where('اسرائيل'), isNotEmpty); // إِسْرَٰٓءِيلَ
    expect(where('يا ايها الذين امنوا').length, greaterThanOrEqualTo(89));
    expect(where('فباي الاء ربكما تكذبان').length, 31);
  });

  test('a ya carrying a small alef inside a word is typed as an alef; places inside words only when nothing else', () {
    // اَت۪يٰكَ; «الله لا تكلف» and «قلبها لتكون» have its letters too, from inside a word
    expect(where('هل أتاك'), ['51:24', '79:15', '85:17', '88:1', '20:8', '38:20']);
    expect(where('هل اتاك حديث'), ['51:24', '79:15', '85:17', '88:1', '20:8']);
    expect(where('اشتراه'), ['2:101', '12:21']); // اِ۪شْتَر۪يٰهُ
    expect(where('هل اتى'), ['76:1']); // at a word's end: ى (هَلَ اَت۪ىٰ)
    expect(where('موسى').length, greaterThan(100));
  });

  test('slips and spaces are allowed', () {
    expect(where('اللة لا الاه الا هوا الحى القيوم'), ['2:253', '3:1']);
    expect(where('الحمدلله رب العلمين'), contains('1:1'));
    expect(where('واقيمو الصلاه واتو الزكاه'), containsAll(['2:42', '2:109', '73:18']));
    expect(where('قل اعوذ برب الفلك'), ['113:1']); // one letter wrong
    expect(where('كهيعص'), ['19:1']);
  });

  test('the places\' words, whole words first; nothing for too little or nothing near', () {
    final p = search.find('رب العالمين').first;
    expect([p.w1 - p.w0, typedLetters(q.text[p.w0]).length, typedLetters(q.text[p.w1]).length], [1, 2, 6]); // رب، لعلمين
    expect(search.find('ب'), isEmpty);
    expect(search.find('hello'), isEmpty);
    expect(search.find('قثصضشسيبلاتنمكطظزوةىرؤءئ'), isEmpty);
  });

  test('fast enough to search at each letter typed', () {
    final sw = Stopwatch()..start();
    for (final t in ['ال', 'الل', 'الله', 'يا ايها الذين امنوا', 'واقيمو الصلاه واتو الزكاه وما تقدموا لانفسكم من خير']) {
      search.find(t);
    }
    expect(sw.elapsedMilliseconds, lessThan(2000)); // (a test run, not compiled: much slower than the app)
    // ignore: avoid_print
    print('5 searches: ${sw.elapsedMilliseconds} ms');
  });
}
