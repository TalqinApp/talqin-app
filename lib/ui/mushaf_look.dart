// The Mushaf's look: the Mushaf to read in, each with a sight of it, and the text's size for the font Mushaf (its
// ayahs keep their room, scrolled inside it when the text grows: the size's slider stays where it is). The font
// Mushaf comes first and is the default; the Dar Al-Maarifah page images only when they are offered (mushafs.dart),
// with the whole Mushaf to download from the settings ([downloads]). In the first-run steps and in the settings.
import 'dart:io' show File;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/mushafs.dart';
import '../data/settings.dart';
import '../l10n/app_localizations.dart';
import '../services.dart';
import 'quran_lines.dart';
import 'theme.dart';
import 'widgets/common.dart';

class MushafLook extends StatelessWidget {
  final bool downloads; // the page images: the whole Mushaf to download (the settings)
  const MushafLook({super.key, this.downloads = false});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    final index = s.library.index!;
    return ListenableBuilder(
      listenable: Listenable.merge([s.settings, s.mushafs]),
      builder: (context, _) {
        final images = s.mushafs.chosen == MushafKind.maarifah;
        return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _Choice(
            chosen: !images,
            onTap: () => s.settings.mushaf = MushafKind.font.name,
            title: t.mushafWarsh,
            subtitle: t.mushafFont,
            footer: t.mushafPages(index.fontPages.pageCount),
            child: SizedBox(
              height: 210,
              child: SingleChildScrollView(
                child: QuranLines(
                    index: index,
                    from: index.startWord(1, 1)!,
                    to: index.firstWord(1, 5)! - 1,
                    size: s.settings.quranSize),
              ),
            ),
          ),
          if (maarifahOn) ...[
            const SizedBox(height: 16),
            _Choice(
              chosen: images,
              onTap: () => s.settings.mushaf = MushafKind.maarifah.name,
              title: t.mushafMaarifah,
              subtitle: t.mushafMaarifahHelp,
              footer: t.mushafPages(604),
              child: const _PageSight(),
            ),
          ],
          const SizedBox(height: 18),
          if (!images) ...[
            Text(t.quranTextSize, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: c.text)),
            Row(children: [
              Icon(Icons.text_decrease_rounded, size: 20, color: c.soft),
              Expanded(
                child: Slider(
                  value: s.settings.quranSize,
                  min: Settings.minQuranSize,
                  max: Settings.maxQuranSize,
                  divisions: 13,
                  onChanged: (v) => s.settings.quranSize = v,
                ),
              ),
              Icon(Icons.text_increase_rounded, size: 26, color: c.soft),
            ]),
          ] else if (downloads && !kIsWeb)
            const _WholeMushaf(),
        ]);
      },
    );
  }
}

/// A Mushaf to choose: its name, what it is, a sight of it; chosen, a green border and a tick.
class _Choice extends StatelessWidget {
  final bool chosen;
  final VoidCallback onTap;
  final String title, subtitle, footer;
  final Widget child;
  const _Choice(
      {required this.chosen,
      required this.onTap,
      required this.title,
      required this.subtitle,
      required this.footer,
      required this.child});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Stack(clipBehavior: Clip.none, children: [
      Material(
        color: c.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: chosen ? c.primary : c.line, width: chosen ? 1.8 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: c.text)),
              const SizedBox(height: 2),
              Text(subtitle, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
              Divider(height: 18, color: c.line),
              child,
              const SizedBox(height: 6),
              Text(footer, style: TextStyle(fontSize: 12, color: c.soft)),
            ]),
          ),
        ),
      ),
      if (chosen)
        PositionedDirectional(
          top: -10,
          start: -8,
          child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
                color: c.primary, shape: BoxShape.circle, border: Border.all(color: c.page, width: 2.5)),
            child: const Icon(Icons.check_rounded, size: 18, color: Colors.white),
          ),
        ),
    ]);
  }
}

/// The page-image Mushaf's first page, its top part (Al-Fatihah), on white paper.
class _PageSight extends StatefulWidget {
  const _PageSight();

  @override
  State<_PageSight> createState() => _PageSightState();
}

class _PageSightState extends State<_PageSight> {
  late final Future<File>? _first = kIsWeb ? null : context.talqin.mushafs.images.page(1);

  @override
  Widget build(BuildContext context) {
    Widget page(ImageProvider p) => Image(
          image: p,
          fit: BoxFit.fitWidth,
          alignment: Alignment.topCenter,
          errorBuilder: (context, e, _) => const Center(child: Icon(Icons.image_not_supported_outlined)),
        );
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: ColoredBox(
        color: Colors.white,
        child: SizedBox(
          height: 210,
          width: double.infinity,
          child: kIsWeb
              ? page(NetworkImage(maarifahPage(1), webHtmlElementStrategy: WebHtmlElementStrategy.fallback))
              : FutureBuilder<File>(
                  future: _first,
                  builder: (context, got) => got.hasData
                      ? page(FileImage(got.data!))
                      : Center(child: got.hasError ? const Icon(Icons.cloud_off_rounded) : const LoadingDot(size: 10)),
                ),
        ),
      ),
    );
  }
}

/// The whole page-image Mushaf on the phone: how much of it is there, downloading it all (with its progress, and
/// stopping), or letting it go.
class _WholeMushaf extends StatefulWidget {
  const _WholeMushaf();

  @override
  State<_WholeMushaf> createState() => _WholeMushafState();
}

class _WholeMushafState extends State<_WholeMushaf> {
  late final MushafImages images = context.talqin.mushafs.images;
  late Future<(int, int)> _there = images.onPhone();

  Future<void> _download() async {
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await images.downloadAll(604);
    } on Object catch (e) {
      debugPrint('mushaf: the whole Mushaf: $e');
      messenger.showSnackBar(SnackBar(content: Text(t.mushafDownloadFailed)));
    }
    if (mounted) setState(() => _there = images.onPhone());
  }

  Future<void> _delete() async {
    await images.clear();
    if (mounted) setState(() => _there = images.onPhone());
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return ValueListenableBuilder<int?>(
      valueListenable: images.downloading,
      builder: (context, done, _) => FutureBuilder<(int, int)>(
        future: _there,
        builder: (context, got) {
          final (n, bytes) = got.data ?? (0, 0);
          final all = n >= 604;
          return SoftCard(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Icon(all ? Icons.download_done_rounded : Icons.download_rounded, color: c.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(t.mushafDownload, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text)),
                    Text(
                        done != null
                            ? t.mushafDownloading(done, 604)
                            : '${t.mushafOnPhone(n, 604)} · '
                                '${t.settingAudioSize((bytes / 1048576).round().toString())}',
                        style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
                  ]),
                ),
                if (done != null)
                  TextButton(onPressed: images.stopAll, child: Text(t.mushafDownloadStop))
                else if (!all)
                  FilledButton.tonal(onPressed: _download, child: Text(t.mushafDownloadAll))
                else
                  TextButton(
                    onPressed: _delete,
                    style: TextButton.styleFrom(foregroundColor: c.dangerText),
                    child: Text(t.settingAudioClear),
                  ),
              ]),
              if (done != null) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(value: done / 604, minHeight: 6, backgroundColor: c.primarySoft),
                ),
              ] else if (!all) ...[
                const SizedBox(height: 6),
                Text(t.mushafDownloadHelp, style: TextStyle(fontSize: 12, color: c.soft, height: 1.5)),
              ],
            ]),
          );
        },
      ),
    );
  }
}
