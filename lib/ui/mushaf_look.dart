// The Mushaf's look: the Mushaf to read in (the Warsh 6236 Mushaf's pages, or the King Fahd text in its Maghribi dabt),
// each with a sight of it, and the text's size for the font Mushaf (its ayahs keep their room, scrolled inside it when
// the text grows: the size's slider stays where it is). The Warsh 6236 Mushaf is chosen for a new reader
// (welcome_screen.dart); its pages are inside the app. Dar Al-Maarifah's and the Shathili one, when they are offered
// (mushafs.dart), come with the whole Mushaf to download from the settings ([downloads]). In the first-run steps and in the settings.
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/mushafs.dart';
import '../data/settings.dart';
import '../l10n/app_localizations.dart';
import '../services.dart';
import 'links.dart';
import 'quran_lines.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/screen_on.dart';
import 'widgets/alert.dart';

/// The page images' sights loaded ahead, so that they are there when [MushafLook] is (the browser downloads them).
void loadMushafSights(BuildContext context) {
  for (final kind in [for (final k in MushafKind.values) if (k.images && k.offered) k]) {
    precacheImage(AssetImage(imageMushafs[kind]!.sample), context, onError: (_, _) {}); // shown later, or not at all
  }
}

class MushafLook extends StatefulWidget {
  final bool downloads; // the page images: the whole Mushaf to download (the settings)
  final Key? downloadKey; // ...its card's (to scroll to it)
  const MushafLook({super.key, this.downloads = false, this.downloadKey});

  @override
  State<MushafLook> createState() => _MushafLookState();
}

class _MushafLookState extends State<MushafLook> {
  final _size = GlobalKey(); // the text's size: scrolled to as the text is chosen (it is under the last card)

  @override
  Widget build(BuildContext context) {
    final downloads = widget.downloads, downloadKey = widget.downloadKey;
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    final index = s.library.index!;
    return ListenableBuilder(
      listenable: Listenable.merge([s.settings, s.mushafs]),
      builder: (context, _) {
        final chosen = s.mushafs.chosen, images = chosen.images;
        // the King Fahd Complex's text in its own font (the Maghribi dabt)
        Widget font(String title, String help) => _Choice(
              kind: MushafKind.font,
              chosen: !images,
              onTap: () {
                s.settings
                  ..quranScript = 'maghribi'
                  ..mushaf = MushafKind.font.name
                  ..setTextSizeShown();
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  final at = _size.currentContext;
                  if (at != null && at.mounted) {
                    Scrollable.ensureVisible(at, alignment: 1, duration: const Duration(milliseconds: 300));
                  }
                });
              },
              title: title,
              subtitle: help,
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
            );
        return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (maarifahOn) ...[
            _Choice(
              kind: MushafKind.maarifah,
              chosen: chosen == MushafKind.maarifah,
              onTap: () => s.settings.mushaf = MushafKind.maarifah.name,
              title: t.mushafMaarifah,
              subtitle: t.mushafMaarifahHelp,
              footer: t.mushafPages(604),
              link: (t.mushafMaarifahShop, maarifahShop, Icons.shopping_bag_outlined), // the printed one, its shop
              child: _PageSight(imageMushafs[MushafKind.maarifah]!.sample),
            ),
            const SizedBox(height: 16),
          ],
          // a Mashriqi Warsh Mushaf, its ayat counted the Kufan way; where its pages come from
          _Choice(
            kind: MushafKind.warsh6236,
            chosen: chosen == MushafKind.warsh6236,
            onTap: () => s.settings.mushaf = MushafKind.warsh6236.name,
            title: t.mushafWarsh6236,
            subtitle: t.mushafWarsh6236Help,
            footer: t.mushafPages(604),
            link: (t.mushafPagesSource, warsh6236Source, Icons.open_in_new_rounded),
            child: _PageSight(imageMushafs[MushafKind.warsh6236]!.sample),
          ),
          const SizedBox(height: 16),
          // the King Fahd Complex's Warsh Mushaf, its pages downloaded; where they come from
          _Choice(
            kind: MushafKind.kfqc,
            chosen: chosen == MushafKind.kfqc,
            onTap: () => s.settings.mushaf = MushafKind.kfqc.name,
            title: t.mushafKfqc,
            subtitle: t.mushafKfqcHelp,
            footer: t.mushafPages(604),
            link: (t.mushafPagesSource, kfqcSource, Icons.open_in_new_rounded),
            child: _PageSight(imageMushafs[MushafKind.kfqc]!.sample),
          ),
          const SizedBox(height: 16),
          if (shathiliOn) ...[
            // the Algerian Warsh scans, black ink, its ayat counted the Kufan way; where its scans come from
            _Choice(
              kind: MushafKind.shathili,
              chosen: chosen == MushafKind.shathili,
              onTap: () => s.settings.mushaf = MushafKind.shathili.name,
              title: t.mushafShathili,
              subtitle: t.mushafShathiliHelp,
              footer: t.mushafPages(606),
              link: (t.mushafPagesSource, shathiliSource, Icons.open_in_new_rounded),
              child: _PageSight(imageMushafs[MushafKind.shathili]!.sample),
            ),
            const SizedBox(height: 16),
          ],
          font(t.mushafMaghribi, t.mushafMaghribiHelp),
          const SizedBox(height: 18),
          if (!images) ...[
            // its size, outlined to be seen; its pages go on below the screen
            SoftCard(
              key: _size,
              borderColor: c.primary,
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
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
                Row(children: [
                  Icon(Icons.keyboard_double_arrow_down_rounded, size: 20, color: c.primary),
                  const SizedBox(width: 6),
                  Expanded(child: Text(t.quranTextSizeHelp, style: TextStyle(fontSize: 13, color: c.soft))),
                ]),
              ]),
            ),
          ] else if (downloads && !kIsWeb && !chosen.pages!.bundled)
            _WholeMushaf(key: downloadKey, kind: chosen),
        ]);
      },
    );
  }
}

/// A Mushaf to choose: its name and how its ayat are counted, what it is, a sight of it; chosen, a green border
/// and a tick.
class _Choice extends StatelessWidget {
  final MushafKind kind;
  final bool chosen;
  final VoidCallback onTap;
  final String title, subtitle, footer;
  final Widget child;
  final (String, String, IconData)? link; // a text, the address it opens and its icon, under the footer
  const _Choice(
      {required this.kind,
      required this.chosen,
      required this.onTap,
      required this.title,
      required this.subtitle,
      required this.footer,
      required this.child,
      this.link});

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
              // the title, its badges beside it (under it when there is no room)
              Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: c.text)),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  CountBadge(kind),
                  if (kind == MushafKind.kfqc || kind == MushafKind.font) ...[
                    const SizedBox(width: 5),
                    CountBadge(kind, label: AppLocalizations.of(context).dabtMaghribi),
                  ],
                ]),
              ]),
              const SizedBox(height: 2),
              Text(subtitle, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
              Divider(height: 18, color: c.line),
              child,
              const SizedBox(height: 6),
              Text(footer, style: TextStyle(fontSize: 12, color: c.soft)),
              if (link case (final text, final address, final icon))
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4), visualDensity: VisualDensity.compact),
                    onPressed: () => openLink(context, address),
                    icon: Icon(icon, size: 20),
                    // the address on its own line, left to right (never broken inside Arabic text)
                    label: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(text, style: const TextStyle(fontSize: 13)),
                      Text(Uri.parse(address).host,
                          textDirection: TextDirection.ltr,
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: c.soft)),
                    ]),
                  ),
                ),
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

/// A page-image Mushaf's last page (inside the app: no download), on white paper: its first surah whole whatever the
/// width (a phone's, or a computer's window), the rest of the page scrolled inside it.
class _PageSight extends StatelessWidget {
  final String asset;
  const _PageSight(this.asset);

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: ColoredBox(
          color: Colors.white,
          child: AspectRatio(
            aspectRatio: 1 / 0.7, // the next surah's title cut: there is more below
            child: SingleChildScrollView(child: Image.asset(asset, width: double.infinity, fit: BoxFit.fitWidth)),
          ),
        ),
      );
}

/// The whole page-image Mushaf on the phone: how much of it is there, downloading it all (with its progress, and
/// stopping), or letting it go.
class _WholeMushaf extends StatefulWidget {
  final MushafKind kind; // the page-image Mushaf chosen
  const _WholeMushaf({super.key, required this.kind});

  @override
  State<_WholeMushaf> createState() => _WholeMushafState();
}

class _WholeMushafState extends State<_WholeMushaf> {
  MushafImages get images => context.talqin.mushafs.imagesOf(widget.kind);
  int get _pages => images.mushaf.pages;
  late Future<(int, int)> _there = images.onPhone();

  @override
  void didUpdateWidget(_WholeMushaf old) {
    super.didUpdateWidget(old);
    if (old.kind != widget.kind) _there = images.onPhone(); // another Mushaf chosen: its pages on the phone
  }

  Future<void> _download() async {
    final t = AppLocalizations.of(context);
    // asked first: the app kept open, the screen on (it stays on by itself while downloading)
    final go = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.download_rounded),
        title: Text(t.mushafDownloadAskTitle),
        content: Text(t.mushafDownloadAskBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t.mushafDownloadAskGo)),
        ],
      ),
    );
    if (go != true || !mounted) return;
    context.talqin.settings.mushafQuietly = true; // kept from now on (quietly too, as the app does at first)
    try {
      await keepScreenOnWhile(images.downloadAll(_pages)); // false: stopped
    } on Object catch (e) {
      debugPrint('mushaf: the whole Mushaf: $e');
      showAlert(t.mushafDownloadFailed);
    }
    if (mounted) setState(() => _there = images.onPhone());
  }

  Future<void> _delete() async {
    context.talqin.settings.mushafQuietly = false; // let go: not downloaded again quietly
    images.stopQuiet();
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
          final all = n >= _pages;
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
                            ? t.mushafDownloading(done, _pages)
                            : '${t.mushafOnPhone(n, _pages)} · '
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
                  child: LinearProgressIndicator(value: done / _pages, minHeight: 6, backgroundColor: c.primarySoft),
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
