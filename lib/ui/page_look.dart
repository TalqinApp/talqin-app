// The page's look, from the Quran page's top bar: for the page images, the tajweed colours (or every word in black:
// only for a Mushaf printed in colours), the frame and the colours' key (or the text alone; a Mushaf with no frame: its
// margins) and a warmer paper; for the King Fahd text and the Mushaf drawn as its ink alone, the page's colours
// (as the app, light, dark, or warm and how warm). Each change shows at once on the page, kept in sight behind.
import 'package:flutter/material.dart';

import '../data/mushafs.dart' show ImageMushaf;
import '../data/settings.dart';
import '../l10n/app_localizations.dart';
import '../services.dart';
import 'screens/settings_screen.dart' show SettingRow, SwitchRow;
import 'theme.dart';
import 'widgets/sheet.dart';

/// The sheet: [mushaf], the page-image Mushaf read (null: the text).
Future<void> showPageLook(BuildContext context, {required ImageMushaf? mushaf}) => showSheet<void>(
      context,
      scrollControlled: false,
      barrierColor: Colors.black12, // the page stays in sight
      builder: (context) => _PageLook(mushaf: mushaf),
    );

class _PageLook extends StatelessWidget {
  final ImageMushaf? mushaf;
  const _PageLook({required this.mushaf});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.talqin.settings;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final c = context.colors;
        Widget warmth(double value, double min, ValueChanged<double> set) => Column(children: [
              SettingRow(icon: Icons.wb_twilight_rounded, title: t.pageWarmth, subtitle: t.pageWarmthHelp),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Slider(value: value, min: min, max: 1, divisions: ((1 - min) * 20).round(), onChanged: set),
              ),
            ]);
        // the page's colours: as the app, light, dark, or warm and how warm
        List<Widget> colours(String look, ValueChanged<String> set, double warm, ValueChanged<double> setWarm) => [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
                child: Text(t.textLookTitle, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: c.text)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: SegmentedButton<String>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: 'app', label: Text(t.textLookApp)),
                    ButtonSegment(value: 'light', label: Text(t.themeLight)),
                    ButtonSegment(value: 'dark', label: Text(t.themeDark)),
                    ButtonSegment(value: 'warm', label: Text(t.textLookWarm)),
                  ],
                  selected: {look},
                  onSelectionChanged: (v) => set(v.first),
                ),
              ),
              if (look == 'warm') ...[
                const SizedBox(height: 6),
                warmth(warm, 0.2, setWarm),
              ] else
                const SizedBox(height: 12),
            ];
        final m = mushaf;
        // the mutashabihat lit (read first, so the pages light them at once)
        final alike = SwitchRow(
          icon: Icons.compare_arrows_rounded,
          title: t.pageAlike,
          subtitle: t.pageAlikeHelp,
          value: s.pageAlike,
          onChanged: (v) async {
            if (v) await context.talqin.mutashabihat.readAyahs();
            s.pageAlike = v;
          },
        );
        final rows = m != null && m.ink
            // a Mushaf drawn as its ink alone: its page's colours, as the text's
            ? [
                ...colours(s.inkLook, (v) => s.inkLook = v, s.inkWarmth, (v) => s.inkWarmth = v),
                alike,
              ]
            : m != null
            ? [
                // the tajweed colours, or black: a Mushaf printed in colours (the other is black already)
                if (m.colors)
                  SwitchRow(
                    icon: Icons.format_paint_outlined,
                    title: t.pageColors,
                    subtitle: t.pageColorsHelp,
                    value: s.pageColors,
                    onChanged: (v) => s.pageColors = v,
                  ),
                // the frame and the colours' key; a Mushaf with neither: the white margin around its text
                SwitchRow(
                  icon: Icons.crop_free_rounded,
                  title: m.colors ? t.pageFrame : t.pageMargins,
                  subtitle: m.colors ? t.pageFrameHelp : t.pageMarginsHelp,
                  value: s.pageFrame,
                  onChanged: (v) => s.pageFrame = v,
                ),
                alike,
                warmth(s.pageWarmth, 0, (v) => s.pageWarmth = v),
              ]
            : [
                ...colours(s.textLook, (v) => s.textLook = v, s.textWarmth, (v) => s.textWarmth = v),
                alike,
              ];
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(t.pageLook,
                textAlign: TextAlign.center, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.text)),
            const SizedBox(height: 8),
            ...rows,
          ]),
        );
      },
    );
  }
}

/// The mutashabihat to light on the pages (the page look's switch; null: not lit, or not read yet: [onRead] once they
/// are).
Set<int>? alikeLit(Services s, {required VoidCallback onRead}) {
  if (!s.settings.pageAlike) return null;
  final a = s.mutashabihat.ayahs;
  if (a == null) s.mutashabihat.readAyahs().then((_) => onRead());
  return a;
}

/// [child], the King Fahd text's page area ([text]: that text is read), in the colours the reader chose for it (light,
/// dark, warm) on its own paper; the screen's bars around it stay as the app. Always under a Theme and a box, so that
/// changing the look keeps the pages where they are.
class TextPageArea extends StatelessWidget {
  final bool text;
  final Widget child;
  const TextPageArea({super.key, required this.text, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = text ? textPageTheme(context.talqin.settings) : null;
    return Theme(
      data: theme ?? Theme.of(context),
      child: ColoredBox(color: theme?.extension<TalqinColors>()!.page ?? Colors.transparent, child: child),
    );
  }
}

/// The King Fahd text's page as the reader chose it on the Quran page ([Settings.textLook]): null, as the app.
ThemeData? textPageTheme(Settings s) => switch (s.textLook) {
      'light' => _themes.putIfAbsent('light', () => talqinTheme(Brightness.light)),
      'dark' => _themes.putIfAbsent('dark', () => talqinTheme(Brightness.dark)),
      'warm' => _themes.putIfAbsent('warm ${s.textWarmth.toStringAsFixed(2)}',
          () => talqinTheme(Brightness.light, colors: TalqinColors.warm(s.textWarmth))),
      _ => null,
    };

final _themes = <String, ThemeData>{}; // made once each (a slider's few dozen warm ones at most)

/// The King Fahd text's size, offered once: the first time it is read in (its page goes on below the screen).
void offerTextSize(BuildContext context) {
  final settings = context.talqin.settings;
  if (settings.textSizeShown) return;
  settings.setTextSizeShown();
  showTextSize(context);
}

/// The King Fahd text's size (the Quran page's, a lesson's): it grows or shrinks as the slider moves, the page in sight.
void showTextSize(BuildContext context) {
  final s = context.talqin;
  final t = AppLocalizations.of(context);
  showSheet<void>(
    context,
    scrollControlled: false,
    barrierColor: Colors.black12, // the page stays in sight
    builder: (context) => ListenableBuilder(
      listenable: s.settings,
      builder: (context, _) {
        final c = context.colors;
        final size = s.settings.quranSize;
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(t.quranTextSize, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: c.text)),
            const SizedBox(height: 6),
            Row(children: [
              IconButton(
                onPressed: size > Settings.minQuranSize ? () => s.settings.quranSize = size - 2 : null,
                icon: const Icon(Icons.text_decrease_rounded),
              ),
              Expanded(
                child: Slider(
                  value: size,
                  min: Settings.minQuranSize,
                  max: Settings.maxQuranSize,
                  divisions: 13,
                  onChanged: (v) => s.settings.quranSize = v,
                ),
              ),
              IconButton(
                onPressed: size < Settings.maxQuranSize ? () => s.settings.quranSize = size + 2 : null,
                icon: const Icon(Icons.text_increase_rounded),
              ),
            ]),
          ]),
        );
      },
    ),
  );
}
