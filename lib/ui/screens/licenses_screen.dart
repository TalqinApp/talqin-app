// The licenses (About, Licenses): every package, font, drawing and runtime the app ships, from Flutter's license
// registry (main.dart adds the fonts', the drawing's and the runtimes'), and each one's texts.
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:go_router/go_router.dart';

import '../../data/mushafs.dart' show shathiliOn;
import '../../data/settings.dart' show appVersion;
import '../../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Beside the Dart packages' own (Flutter lists those by itself): the fonts, the texts and data, the reciters' audio, the
/// drawing and the sound, and the runtimes the packages carry inside (assets/licenses). Once, at the start (main.dart).
void addAppLicenses() => LicenseRegistry.addLicense(() async* {
      for (final (names, file) in [
        (['Almarai (font)'], 'almarai'),
        (['KFGQPC Uthmanic Script Warsh (the Mushaf fonts, Maghribi and Mashriqi)'], 'kfgqpc_warsh'),
        (['KFGQPC HAFS Uthmanic Script (the Hafs ayahs, and the Quran quoted in the tafsirs)'], 'kfgqpc_hafs'),
        (['The Warsh 6236 Mushaf (scanned pages)'], 'warsh6236'),
        (['The King Fahd Complex\'s Warsh Mushaf (its pages, from quran-ws/quran-svg)'], 'kfqc'),
        if (shathiliOn) (['The Shathili Mushaf (scanned pages)'], 'shathili'),
        (['Bismillah.svg (drawing)'], 'basmala'),
        (['Tafsir Center for Quranic Studies (tafsirs)'], 'tafsir_center'),
        (['Quran Mutashabihat Data (similar ayahs)'], 'mutashabihat'),
        (['Nur al-Hifz data (hizbs)'], 'hizbs'),
        (['Tafsir Center, Tanzil, HadeethEnc, hadith-api, Ketab Online, the books (the learn part)'], 'learn'),
        (['The reciters (their audio)'], 'reciters'),
        (['GeoNames (cities for the prayers\' times)'], 'geonames'),
        (['Material Design sounds (start and stop sound)'], 'material_sounds'),
        (['sherpa-onnx (WebAssembly)'], 'sherpa_onnx'),
        (['ONNX Runtime'], 'onnxruntime'),
        (['PDFium (the books\' pages on computers)'], 'pdfium'),
        (['PDF.js (the books\' pages in a browser)'], 'pdfjs'),
      ]) {
        yield LicenseEntryWithLineBreaks(names, await rootBundle.loadString('assets/licenses/$file.txt'));
      }
    });

/// Each package's licenses, by its name (read once).
final Future<Map<String, List<LicenseEntry>>> _licenses = () async {
  final byName = <String, List<LicenseEntry>>{};
  await for (final e in LicenseRegistry.licenses) {
    for (final p in e.packages) {
      (byName[p] ??= []).add(e);
    }
  }
  final names = byName.keys.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  return {for (final n in names) n: byName[n]!};
}();

class LicensesScreen extends StatelessWidget {
  const LicensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(t.licenses), actions: const [HomeButton()]),
        body: FutureBuilder(
          future: _licenses,
          builder: (context, got) {
            final all = got.data;
            if (all == null) return const Center(child: CircularProgressIndicator());
            return MoreBelow.list(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 28 + MediaQuery.paddingOf(context).bottom),
              children: [
                const Center(child: LogoTile(size: 64)),
                const SizedBox(height: 10),
                Text(t.appName,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: c.primary)),
                Text(t.versionN(appVersion), textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: c.soft)),
                const SizedBox(height: 16),
                SoftCard(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(children: [
                    for (final MapEntry(key: name, value: entries) in all.entries)
                      ListTile(
                        dense: true,
                        title: Text(name,
                            textDirection: TextDirection.ltr,
                            style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: c.text)),
                        subtitle: Text(t.licensesCount(entries.length), style: TextStyle(color: c.soft)),
                        trailing: Icon(Icons.chevron_right_rounded, color: c.faint),
                        onTap: () => context.push('/settings/about/licenses/${Uri.encodeComponent(name)}'),
                      ),
                  ]),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// One package's license texts (in English, left to right).
class LicenseScreen extends StatelessWidget {
  final String name;
  const LicenseScreen({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(name, textDirection: TextDirection.ltr), actions: const [HomeButton()]),
        body: FutureBuilder(
          future: _licenses,
          builder: (context, got) {
            final entries = got.data?[name];
            if (got.data == null) return const Center(child: CircularProgressIndicator());
            return Directionality(
              textDirection: TextDirection.ltr,
              child: MoreBelow.list(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 28 + MediaQuery.paddingOf(context).bottom),
                children: [
                  for (final (i, e) in (entries ?? const <LicenseEntry>[]).indexed) ...[
                    if (i > 0) Divider(height: 32, color: c.line),
                    for (final p in e.paragraphs)
                      Padding(
                        padding: EdgeInsets.only(
                            bottom: 8, left: p.indent == LicenseParagraph.centeredIndent ? 0 : 16.0 * p.indent),
                        child: Text(p.text,
                            textAlign: p.indent == LicenseParagraph.centeredIndent ? TextAlign.center : TextAlign.start,
                            style: TextStyle(fontSize: 13, color: c.text, height: 1.5)),
                      ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
