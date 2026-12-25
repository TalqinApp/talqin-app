// The Shathili Mushaf not offered (1.6.2 and 1.6.3 had it inside, the reader's first): who read it reads the Warsh
// 6236 one, their review too, and every plan learned in it (one coming from another phone later too) is the Warsh 6236
// one's, its lessons as they were (both count the ayat the Kufan way). Needs the riwayah's data:
//   TALQIN_TEST_DATA=assets/riwayat/warsh flutter test test/shathili_move_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/data/api.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/mushafs.dart';
import 'package:talqin/data/plans.dart';
import 'package:talqin/data/settings.dart';
import 'package:talqin/recite/ear.dart';
import 'package:talqin/recite/recitation.dart';
import 'package:talqin/services.dart';

final data = Platform.environment['TALQIN_TEST_DATA'];

void main() {
  testWidgets('a Shathili reader, their review and plans: the Warsh 6236 Mushaf', skip: data == null || shathiliOn,
      (tester) async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.withData(
        {'setupDone': true, 'mushaf': 'shathili', 'reviewMushaf': 'shathili', 'mashriqiGone': true});
    final dir = Directory.systemTemp.createTempSync('talqin_shathili');
    addTearDown(() => dir.existsSync() ? dir.deleteSync(recursive: true) : null);
    for (final f in ['info.json', 'quran.json', 'sounds.json']) {
      if (File('$data/$f').existsSync()) File('$data/$f').copySync('${dir.path}/$f');
    }
    late Services s;
    await tester.runAsync(() async {
      final settings = await Settings.load();
      final library = Library(Api('http://localhost:9'), 'warsh', dir: dir);
      final ear = Ear();
      s = Services(settings, library, ear, Recitation(settings, library, ear),
          dataDir: Directory('${dir.path}/data'), sync: false);
      await library.open();
      await s.plans.ready;
    });
    Future<void> settle() => tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await settle();
    expect(s.plans.loaded, isTrue);
    expect((s.settings.mushaf, s.settings.reviewMushaf), ('warsh6236', 'warsh6236'));
    expect(s.mushafs.chosen, MushafKind.warsh6236);

    // a plan learned in the Shathili Mushaf (as another phone's older app would send it): moved, nothing counted again
    final p = await tester.runAsync(() => s.plans.add(
        preset: 'own', parts: const [Part(2, 1, 20)], perDay: 5, reciter: s.settings.reciter, listens: 1, repeats: 1,
        mushaf: 'shathili'));
    final lessons = [for (final l in p!.lessons) (l.sura, l.from, l.to)];
    await settle();
    final moved = s.plans.byId(p.id)!;
    expect(moved.mushaf, 'warsh6236');
    expect([for (final l in moved.lessons) (l.sura, l.from, l.to)], lessons, reason: 'the same Kufan count');
  });
}
