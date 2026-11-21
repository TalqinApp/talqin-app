// How the Quran is read, from the book in the Quran page's top bar and a lesson's: the Mushaf (the Dar Al-Maarifah
// page images, or the King Fahd Complex's text), how the pages show with the phone on its side (one page as wide as
// the screen, or two side by side as an open Mushaf), and a button that turns the screen (rotation.dart).
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../data/mushafs.dart';
import '../l10n/app_localizations.dart';
import '../services.dart';
import 'rotation.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/sheet.dart';

/// The sheet: [chosen] is the Mushaf read now, [onMushaf] reads in another.
Future<void> showReadingMode(BuildContext context,
        {required MushafKind chosen, required ValueChanged<MushafKind> onMushaf}) =>
    showSheet<void>(context, builder: (_) => _ReadingMode(chosen: chosen, onMushaf: onMushaf));

class _ReadingMode extends StatelessWidget {
  final MushafKind chosen;
  final ValueChanged<MushafKind> onMushaf;
  const _ReadingMode({required this.chosen, required this.onMushaf});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final settings = context.talqin.settings;
    final two = settings.landscapeTwo;
    final sideways = isLandscape(context);
    void then(VoidCallback act) {
      Navigator.pop(context);
      act();
    }

    // each choice two tiles side by side under its name: the chosen one tinted, with its green border and tick (as in
    // the first-run steps and the settings)
    Widget part(String title, List<Widget> tiles) =>
        Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.soft)),
          const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(child: tiles[0]),
              const SizedBox(width: 12),
              Expanded(child: tiles[1]),
            ]),
          ),
        ]);
    final mushaf = maarifahOn
        ? part(t.readingMushaf, [
            _Tile(
                on: chosen == MushafKind.maarifah,
                icon: Icons.menu_book_rounded,
                title: t.readingImages,
                help: t.readingImagesHelp,
                onTap: () => then(() => onMushaf(MushafKind.maarifah))),
            _Tile(
                on: chosen == MushafKind.font,
                icon: Icons.article_rounded,
                title: t.readingText,
                help: t.readingTextHelp,
                onTap: () => then(() => onMushaf(MushafKind.font))),
          ])
        : null;
    final side = part(t.readingSideways, [
      _Tile(
          on: !two,
          icon: Icons.view_day_rounded,
          title: t.sidewaysOne,
          help: t.sidewaysOneHelp,
          onTap: () => then(() => settings.landscapeTwo = false)),
      _Tile(
          on: two,
          icon: Icons.auto_stories_rounded,
          title: t.sidewaysTwo,
          help: t.sidewaysTwoHelp,
          onTap: () => then(() => settings.landscapeTwo = true)),
    ]);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(18, 0, 18, 18 + MediaQuery.paddingOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(t.readingMode,
            textAlign: TextAlign.center, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.text)),
        // on its side the screen is short: no line under the title, less room between the parts
        if (!sideways) ...[
          const SizedBox(height: 2),
          Text(t.readingModeHelp, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: c.soft)),
        ],
        SizedBox(height: sideways ? 10 : 16),
        // on its side: the two choices side by side (the sheet is short and wide)
        if (sideways && mushaf != null)
          IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(child: mushaf),
              const SizedBox(width: 20),
              Expanded(child: side),
            ]),
          )
        else ...[
          if (mushaf != null) ...[mushaf, const SizedBox(height: 18)],
          side,
        ],
        // a browser turns with the device itself: no button there
        if (!kIsWeb) ...[
          SizedBox(height: sideways ? 12 : 16),
          OutlinedButton.icon(
            onPressed: () => then(() => turnScreen(context)),
            icon: const Icon(Icons.screen_rotation_rounded, size: 20),
            label: Text(sideways ? t.turnUpright : t.turnSideways),
          ),
        ],
      ]),
    );
  }
}

class _Tile extends StatelessWidget {
  final bool on;
  final IconData icon;
  final String title, help;
  final VoidCallback onTap;
  const _Tile({required this.on, required this.icon, required this.title, required this.help, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Stack(clipBehavior: Clip.none, children: [
      Positioned.fill(
        child: Material(
          color: on ? c.primarySoft : c.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: on ? c.primary : c.line, width: on ? 1.8 : 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(onTap: onTap),
        ),
      ),
      IgnorePointer(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 14, 10, 12),
          child: Column(children: [
            TileIcon(icon, background: on ? c.card : c.primarySoft),
            const SizedBox(height: 8),
            Text(title,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.text, height: 1.35)),
            const SizedBox(height: 3),
            Text(help, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: c.soft, height: 1.4)),
          ]),
        ),
      ),
      if (on)
        PositionedDirectional(
          top: -8,
          start: -6,
          child: Container(
            width: 26,
            height: 26,
            decoration:
                BoxDecoration(color: c.primary, shape: BoxShape.circle, border: Border.all(color: c.card, width: 2.5)),
            child: const Icon(Icons.check_rounded, size: 15, color: Colors.white),
          ),
        ),
    ]);
  }
}
