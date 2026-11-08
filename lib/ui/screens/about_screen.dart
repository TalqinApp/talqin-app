// About the app: its name and version, the riwayah, following on this device, the licenses (the fonts', the
// drawing's, the software's: Flutter's licenses page, with main.dart's additions), and the AI warning.
import 'package:flutter/material.dart';

import '../../data/settings.dart';
import '../../l10n/app_localizations.dart';
import '../../recite/ear.dart';
import '../../services.dart';
import '../theme.dart';
import '../widgets/common.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final info = context.talqin.library.info;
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
            const _Device(),
            const SizedBox(height: 14),
            SoftCard(
              onTap: () => showLicensePage(
                context: context,
                applicationName: t.appName,
                applicationVersion: appVersion,
                applicationIcon: const Padding(padding: EdgeInsets.all(12), child: LogoTile(size: 56)),
              ),
              child: Row(children: [
                Icon(Icons.description_outlined, color: c.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(t.licenses, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text)),
                    Text(t.licensesHelp, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
                  ]),
                ),
                Icon(Icons.chevron_right_rounded, color: c.faint),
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

/// Whether this device follows the reciter by itself (its streaming model, fast enough here) or the server does.
class _Device extends StatelessWidget {
  const _Device();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final svc = context.talqin;
    final c = context.colors;
    return ListenableBuilder(
      listenable: Listenable.merge([svc.ear, svc.library]),
      builder: (context, _) {
        if (svc.library.modelSources.firstOrNull == null) return const SizedBox.shrink();
        final e = svc.ear.status;
        final status = switch (e.kind) {
          EarKind.ready => '${t.deviceReady} · ${t.deviceSpeed(e.speed.toStringAsFixed(1))}',
          EarKind.starting => t.deviceReady,
          EarKind.loading =>
            e.total > 0 && e.loaded < e.total ? t.deviceLoading((100 * e.loaded / e.total).round()) : t.deviceChecking,
          EarKind.slow => '${t.deviceSlow} (${t.deviceSpeed(e.speed.toStringAsFixed(1))})',
          EarKind.error => t.deviceError,
          EarKind.off => t.deviceServer,
        };
        final good = e.kind == EarKind.ready || e.kind == EarKind.starting;
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SectionLabel(t.sectionDevice),
          SoftCard(
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.smartphone_rounded, color: c.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t.deviceSwitch, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text)),
                  Text(t.deviceSwitchHelp, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
                  const SizedBox(height: 8),
                  Text(status,
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: good ? c.primaryText : (e.kind == EarKind.loading ? c.soft : c.warnText))),
                ]),
              ),
            ]),
          ),
        ]);
      },
    );
  }
}
