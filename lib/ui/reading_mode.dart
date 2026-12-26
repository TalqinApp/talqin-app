// How the Quran is read, from the book in the Quran page's top bar and a lesson's: the Mushaf (the page images
// offered, or the King Fahd Complex's text), how the pages turn (a swipe to the side, as a book's, or scrolled
// down; a lesson's too, on the page images), the page images with the phone on its side (one as wide as the screen, or
// two side by side as an open Mushaf), and a button that turns the screen (rotation.dart); in a browser, full screen
// instead (the page alone, its bars hidden: the page's own full screen).
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../platform/desk.dart';
import '../platform/desk_window.dart';
import 'desk_keys.dart';
import 'frame.dart';
import '../data/mushafs.dart';
import '../l10n/app_localizations.dart';
import '../services.dart';
import '../platform/fullscreen.dart' show canFullscreen;
import 'rotation.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/sheet.dart';

/// The sheet: [chosen] is the Mushaf read now, [onMushaf] reads in another; [turning]: how the pages turn is offered
/// (a lesson in the text: its words flow, no pages); [onFullscreen]: the page's full screen, in a browser.
Future<void> showReadingMode(BuildContext context,
        {required MushafKind chosen,
        required ValueChanged<MushafKind> onMushaf,
        bool turning = true,
        VoidCallback? onFullscreen}) =>
    showSheet<void>(context,
        builder: (_) =>
            _ReadingMode(chosen: chosen, onMushaf: onMushaf, turning: turning, onFullscreen: onFullscreen));

class _ReadingMode extends StatelessWidget {
  final MushafKind chosen;
  final ValueChanged<MushafKind> onMushaf;
  final bool turning;
  final VoidCallback? onFullscreen;
  const _ReadingMode({required this.chosen, required this.onMushaf, required this.turning, this.onFullscreen});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final settings = context.talqin.settings;
    final big = isBigWindow(MediaQuery.sizeOf(context));
    final landscape = isLandscape(context) && !big; // a phone on its side: short
    void then(VoidCallback act) {
      Navigator.pop(context);
      act();
    }

    // each choice's tiles under its name, the chosen one tinted with its tick: two side by side (a third across under
    // them), or (the phone on its side, the parts themselves side by side) one under the other
    Widget part(String title, List<_Tile> tiles) =>
        Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(title, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: c.text)),
          const SizedBox(height: 10),
          if (landscape)
            for (final (i, tile) in tiles.indexed) ...[if (i > 0) const SizedBox(height: 10), tile],
          if (!landscape)
            for (var i = 0; i < tiles.length; i += 2) ...[
              if (i > 0) const SizedBox(height: 10),
              if (i + 1 < tiles.length)
                IntrinsicHeight(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Expanded(child: tiles[i]),
                    const SizedBox(width: 10),
                    Expanded(child: tiles[i + 1]),
                  ]),
                )
              else
                tiles[i],
            ],
        ]);
    final images = chosen.images;
    final parts = [
      part(t.readingMushaf, [
        if (maarifahOn)
          _Tile(
              on: chosen == MushafKind.maarifah,
              icon: Icons.menu_book_rounded,
              title: t.readingImages,
              help: t.readingImagesHelp,
              count: MushafKind.maarifah,
              onTap: () => then(() => onMushaf(MushafKind.maarifah))),
        _Tile(
            on: chosen == MushafKind.warsh6236,
            icon: Icons.chrome_reader_mode_rounded,
            title: t.mushafWarsh6236,
            help: t.mushafPagesShort,
            count: MushafKind.warsh6236,
            onTap: () => then(() => onMushaf(MushafKind.warsh6236))),
        _Tile(
            on: chosen == MushafKind.kfqc,
            icon: Icons.import_contacts_rounded,
            title: t.mushafKfqcShort,
            help: t.mushafKfqc,
            count: MushafKind.kfqc,
            maghribi: true,
            onTap: () => then(() => onMushaf(MushafKind.kfqc))),
        if (shathiliOn)
          _Tile(
              on: chosen == MushafKind.shathili,
              icon: Icons.auto_stories_rounded,
              title: t.mushafShathili,
              help: t.mushafPagesShort,
              count: MushafKind.shathili,
              onTap: () => then(() => onMushaf(MushafKind.shathili))),
        // the King Fahd text in the Complex's own font (the Maghribi dabt)
        _Tile(
            on: !images,
            icon: Icons.article_rounded,
            title: t.readingMaghribi,
            help: t.readingOriginal,
            count: MushafKind.font,
            maghribi: true,
            onTap: () => then(() {
                  settings.quranScript = 'maghribi';
                  if (images) onMushaf(MushafKind.font);
                })),
      ]),
      if (turning)
        part(t.pagesTurn, [
          _Tile(
              on: settings.swipePages,
              icon: Icons.swipe_rounded,
              title: t.pagesSwipe,
              help: t.pagesSwipeHelp,
              onTap: () => then(() => settings.swipePages = true)),
          _Tile(
              on: !settings.swipePages,
              icon: Icons.swap_vert_rounded,
              title: t.pagesScroll,
              help: t.pagesScrollHelp,
              onTap: () => then(() => settings.swipePages = false)),
        ]),
      // two pages side by side: the page images only (the text flows as wide as the screen)
      if (images)
        part(big ? t.readingWide : t.readingSideways, [
          _Tile(
              on: !settings.landscapeTwo,
              icon: Icons.view_day_rounded,
              title: big ? t.wideOne : t.sidewaysOne,
              help: big ? t.wideOneHelp : t.sidewaysOneHelp,
              onTap: () => then(() => settings.landscapeTwo = false)),
          _Tile(
              on: settings.landscapeTwo,
              icon: Icons.auto_stories_rounded,
              title: t.sidewaysTwo,
              help: t.sidewaysTwoHelp,
              onTap: () => then(() => settings.landscapeTwo = true)),
        ]),
    ];
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(18, 0, 18, 18 + MediaQuery.paddingOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(t.readingMode,
            textAlign: TextAlign.center, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.text)),
        // on its side the screen is short: no line under the title, the parts side by side
        if (!landscape) ...[
          const SizedBox(height: 2),
          Text(t.readingModeHelp, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: c.soft)),
        ],
        SizedBox(height: landscape ? 10 : 16),
        if (landscape)
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final (i, p) in parts.indexed) ...[if (i > 0) const SizedBox(width: 16), Expanded(child: p)],
          ])
        else
          for (final (i, p) in parts.indexed) ...[if (i > 0) const SizedBox(height: 16), p],
        // a phone, or a browser with no full screen (an iPhone's: the app turns itself, the reader turns the phone): a
        // button that turns the screen; a browser that has it (a computer's): full screen, the page alone (the tap is
        // the browser's leave for it: done at once, in that tap)
        if (onDesk) ...[
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => then(() => setWindowFull(!windowFull.value)),
            icon: Icon(windowFull.value ? Icons.fullscreen_exit_rounded : Icons.fullscreen_rounded, size: 22),
            label: Text(windowFull.value ? t.leaveFullScreen : t.fullScreen),
          ),
        ] else if (!kIsWeb || !canFullscreen) ...[
          SizedBox(height: landscape ? 12 : 16),
          OutlinedButton.icon(
            onPressed: () => then(() => turnScreen(context)),
            icon: const Icon(Icons.screen_rotation_rounded, size: 20),
            label: Text(landscape ? t.turnUpright : t.turnSideways),
          ),
        ] else if (onFullscreen != null) ...[
          SizedBox(height: landscape ? 12 : 16),
          OutlinedButton.icon(
            onPressed: () => then(onFullscreen!),
            icon: const Icon(Icons.fullscreen_rounded, size: 22),
            label: Text(t.fullScreen),
          ),
        ],
        if (hasKeyboard) ...[const SizedBox(height: 16), const _Keys()],
      ]),
    );
  }
}

/// What the keyboard does on the Quran's pages (desk_keys.dart).
class _Keys extends StatelessWidget {
  const _Keys();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    Widget key(Object name, String does) => Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
                color: c.cardHigh, borderRadius: BorderRadius.circular(6), border: Border.all(color: c.line)),
            child: name is String
                ? Text(name,
                    textDirection: TextDirection.ltr,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: c.text))
                : Icon(name as IconData, size: 17, color: c.text),
          ),
          const SizedBox(width: 6),
          Text(does, style: TextStyle(fontSize: 12.5, color: c.soft)),
        ]);
    return Wrap(spacing: 16, runSpacing: 8, alignment: WrapAlignment.center, children: [
      key(Icons.swap_horiz_rounded, t.keyTurn), // the two arrows
      key('Space', t.keyRecite),
      key('H', t.keyHide),
      key(Icons.ads_click_rounded, t.keyWord), // the mouse's right button
      if (onDesk) key('F11', t.fullScreen),
      key('Esc', t.keyBack),
    ]);
  }
}

/// A choice: its icon beside its name and a line under it; chosen, tinted with a green border and a tick.
class _Tile extends StatelessWidget {
  final bool on;
  final IconData icon;
  final String title, help;
  final VoidCallback onTap;
  final MushafKind? count; // a Mushaf: how it counts its ayahs, a badge under its line
  final bool maghribi; // ...and its dabt, the Maghribi one, a badge beside it
  const _Tile(
      {required this.on, required this.icon, required this.title, required this.help, required this.onTap, this.count, this.maghribi = false});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Stack(clipBehavior: Clip.none, children: [
      Positioned.fill(
        child: Material(
          color: on ? c.primarySoft : c.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: on ? c.primary : c.line, width: on ? 1.8 : 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(onTap: onTap),
        ),
      ),
      IgnorePointer(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(10, 10, 8, 10),
          child: Row(children: [
            TileIcon(icon, size: 36, background: on ? c.card : c.primarySoft),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text(title,
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: c.text, height: 1.3)),
                const SizedBox(height: 2),
                Text(help, style: TextStyle(fontSize: 11.5, color: c.soft, height: 1.35)),
                if (count != null) ...[
                  const SizedBox(height: 5),
                  Wrap(spacing: 5, runSpacing: 4, children: [
                    CountBadge(count!, on: on),
                    if (maghribi) CountBadge(count!, on: on, label: AppLocalizations.of(context).dabtMaghribi),
                  ]),
                ],
              ]),
            ),
          ]),
        ),
      ),
      if (on)
        PositionedDirectional(
          top: -7,
          end: -5,
          child: Container(
            width: 22,
            height: 22,
            decoration:
                BoxDecoration(color: c.primary, shape: BoxShape.circle, border: Border.all(color: c.card, width: 2)),
            child: const Icon(Icons.check_rounded, size: 13, color: Colors.white),
          ),
        ),
    ]);
  }
}
