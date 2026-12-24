// Which Mushafs a build offers (mushafs.dart): the font one and the Shathili one always, Dar Al-Maarifah's only with
// TALQIN_MAARIFAH (its publisher's permission first). Never chosen: the Shathili one; a reader who had chosen Dar
// Al-Maarifah's reads the Shathili one meanwhile, their choice kept. The Shathili pages an earlier version downloaded
// are let go (they come inside the app now).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/data/api.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/mushafs.dart';
import 'package:talqin/data/settings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the choice: Dar Al-Maarifah only when offered, the others always', () async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    final settings = await Settings.load();
    final dir = Directory.systemTemp.createTempSync('talqin');
    final pages = Directory('${dir.path}/pages')..createSync();
    File('${pages.path}/page003.webp').writeAsStringSync('x'); // kept by an earlier version
    final shathili = Directory('${dir.path}/shathili')..createSync();
    File('${shathili.path}/page003.webp').writeAsStringSync('x'); // downloaded by an earlier version
    final mushafs = Mushafs(settings, Library(Api('http://localhost:9'), 'warsh', dir: dir), imagesOf: {
      maarifah: MushafImages(mushaf: imageMushafs[maarifah], dir: pages),
      MushafKind.shathili: MushafImages(mushaf: imageMushafs[MushafKind.shathili], dir: shathili),
    });
    expect(mushafs.chosen, MushafKind.shathili, reason: 'never chosen');
    settings.mushaf = maarifah.name;
    expect(mushafs.chosen, maarifahOn ? maarifah : MushafKind.shathili);
    expect(settings.mushaf, maarifah.name, reason: 'kept for when it is offered');
    settings.mushaf = MushafKind.shathili.name;
    expect(mushafs.chosen, MushafKind.shathili);
    settings.mushaf = MushafKind.font.name;
    expect(mushafs.chosen, MushafKind.font);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(pages.existsSync(), maarifahOn, reason: 'pages of a Mushaf not offered are let go');
    expect(shathili.existsSync(), isFalse, reason: 'the Shathili pages are inside the app');
    mushafs.dispose();
    dir.deleteSync(recursive: true);
  });
}
