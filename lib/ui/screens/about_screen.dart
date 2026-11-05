// About the app: its name and version, the riwayah, the credits, and the AI warning.
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../theme.dart';
import '../widgets/common.dart';

const appVersion = '0.2.0'; // as pubspec.yaml

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final info = context.talqin.library.info;
    Widget credit(IconData icon, String s) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, size: 18, color: c.primary),
            const SizedBox(width: 10),
            Expanded(child: Text(s, style: TextStyle(fontSize: 13.5, color: c.text, height: 1.6))),
          ]),
        );
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(t.sectionAbout)),
        body: ListView(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 28 + MediaQuery.paddingOf(context).bottom),
          children: [
            const Center(child: LogoTile(size: 84)),
            const SizedBox(height: 14),
            Text(t.appName,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: c.primary)),
            Text(t.versionN(appVersion), textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: c.soft)),
            const SizedBox(height: 22),
            SectionLabel(t.riwayah),
            SoftCard(
              child: Row(children: [
                Icon(Icons.menu_book_rounded, color: c.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(info?.name ?? '—',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text)),
                ),
              ]),
            ),
            SectionLabel(t.credits),
            SoftCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(children: [
                credit(Icons.font_download_outlined, t.creditMushafFont),
                credit(Icons.text_fields_rounded, t.creditAlmarai),
                credit(Icons.brush_outlined, t.creditBasmala),
                credit(Icons.memory_rounded, t.creditSherpa),
              ]),
            ),
            const SizedBox(height: 18),
            Note(kind: NoteKind.warn, child: Text(t.disclaimer)),
          ],
        ),
      ),
    );
  }
}
