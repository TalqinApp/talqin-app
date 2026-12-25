// Which Mushafs a build offers (mushafs.dart): the font one and the Warsh 6236 one always, Dar Al-Maarifah's only with
// TALQIN_MAARIFAH (its publisher's permission first), the Shathili one only with TALQIN_SHATHILI (a sound copy
// first). Never chosen: the Warsh 6236 one; a reader who had chosen one not offered reads the Warsh 6236 one meanwhile,
// their choice kept. Pages an earlier version downloaded for one not offered are let go.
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

  test('the choice: Dar Al-Maarifah and the Shathili one only when offered, the others always', () async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    final settings = await Settings.load();
    final dir = Directory.systemTemp.createTempSync('talqin');
    final pages = Directory('${dir.path}/pages')..createSync();
    File('${pages.path}/page003.webp').writeAsStringSync('x'); // kept by an earlier version
    final shathili = Directory('${dir.path}/shathili')..createSync();
    File('${shathili.path}/page003.webp').writeAsStringSync('x'); // downloaded by an earlier version
    final hub = Directory('${dir.path}/warsh6236')..createSync();
    File('${hub.path}/page003.webp').writeAsStringSync('x'); // never downloaded: inside the app
    final mushafs = Mushafs(settings, Library(Api('http://localhost:9'), 'warsh', dir: dir), imagesOf: {
      maarifah: MushafImages(mushaf: imageMushafs[maarifah], dir: pages),
      MushafKind.shathili: MushafImages(mushaf: imageMushafs[MushafKind.shathili], dir: shathili),
      MushafKind.warsh6236: MushafImages(mushaf: imageMushafs[MushafKind.warsh6236], dir: hub),
    });
    expect(mushafs.chosen, MushafKind.warsh6236, reason: 'never chosen');
    settings.mushaf = maarifah.name;
    expect(mushafs.chosen, maarifahOn ? maarifah : MushafKind.warsh6236);
    expect(settings.mushaf, maarifah.name, reason: 'kept for when it is offered');
    settings.mushaf = MushafKind.shathili.name;
    expect(mushafs.chosen, shathiliOn ? MushafKind.shathili : MushafKind.warsh6236);
    settings.mushaf = MushafKind.warsh6236.name;
    expect(mushafs.chosen, MushafKind.warsh6236);
    settings.mushaf = MushafKind.font.name;
    expect(mushafs.chosen, MushafKind.font);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(pages.existsSync(), maarifahOn, reason: 'pages of a Mushaf not offered are let go');
    expect(shathili.existsSync(), shathiliOn);
    expect(hub.existsSync(), isFalse, reason: 'the Warsh 6236 pages are inside the app');
    mushafs.dispose();
    dir.deleteSync(recursive: true);
  });

  test('both Kufan Mushafs count the ayat the same way; only the Warsh 6236 pages come inside the app', () {
    expect([for (final k in MushafKind.values) if (k.kufan) k], [MushafKind.shathili, MushafKind.warsh6236]);
    final hub = imageMushafs[MushafKind.warsh6236]!, shathili = imageMushafs[MushafKind.shathili]!;
    expect((hub.bundled, hub.cut, hub.pages), (true, true, 604));
    expect((shathili.bundled, shathili.cut, shathili.pages), (false, true, 606));
    expect(File(shathili.sample).existsSync(), isTrue, reason: 'its page in the settings, never downloaded');
    for (var p = 1; p <= hub.pages; p++) {
      expect(File(hub.asset(p)).existsSync(), isTrue, reason: 'page $p');
    }
    expect((hub.labelled(1), hub.labelled(2), hub.labelled(3), shathili.labelled(3)), (false, false, true, false));
  });
}
