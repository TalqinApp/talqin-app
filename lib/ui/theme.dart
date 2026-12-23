// Talqin's look: the web page's colours (Tailwind's emerald, amber, red and gray), a soft emerald glow on near-white,
// Almarai for the app's text and the Uthmanic Warsh font for the Mushaf; and the same in the dark.
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Tailwind's colours, as Talqin's website uses them.
abstract final class Palette {
  static const emerald50 = Color(0xFFECFDF5);
  static const emerald100 = Color(0xFFD1FAE5);
  static const emerald200 = Color(0xFFA7F3D0);
  static const emerald300 = Color(0xFF6EE7B7);
  static const emerald400 = Color(0xFF34D399);
  static const emerald500 = Color(0xFF10B981);
  static const emerald600 = Color(0xFF059669);
  static const emerald700 = Color(0xFF047857); // Talqin's colour
  static const emerald800 = Color(0xFF065F46);
  static const emerald900 = Color(0xFF064E3B);
  static const emerald950 = Color(0xFF022C22);
  static const amber50 = Color(0xFFFFFBEB);
  static const amber100 = Color(0xFFFEF3C7);
  static const amber200 = Color(0xFFFDE68A);
  static const amber300 = Color(0xFFFCD34D);
  static const amber400 = Color(0xFFFBBF24);
  static const amber500 = Color(0xFFF59E0B);
  static const amber600 = Color(0xFFD97706);
  static const amber900 = Color(0xFF78350F);
  static const red50 = Color(0xFFFEF2F2);
  static const red100 = Color(0xFFFEE2E2);
  static const red200 = Color(0xFFFECACA);
  static const red300 = Color(0xFFFCA5A5);
  static const red400 = Color(0xFFF87171);
  static const red500 = Color(0xFFEF4444);
  static const red600 = Color(0xFFDC2626);
  static const red700 = Color(0xFFB91C1C);
  static const red900 = Color(0xFF7F1D1D);
  static const gray100 = Color(0xFFF3F4F6);
  static const gray200 = Color(0xFFE5E7EB);
  static const gray300 = Color(0xFFD1D5DB);
  static const gray400 = Color(0xFF9CA3AF);
  static const gray500 = Color(0xFF6B7280);
  static const gray600 = Color(0xFF4B5563);
  static const gray800 = Color(0xFF1F2937);
  static const gray900 = Color(0xFF111827);
  static const orange50 = Color(0xFFFFF7ED);
  static const orange200 = Color(0xFFFED7AA);
  static const orange500 = Color(0xFFF97316);
  static const orange800 = Color(0xFF9A3412);
  static const sky50 = Color(0xFFF0F9FF);
  static const sky900 = Color(0xFF0C4A6E);
  // the backgrounds: almost white, and almost black, with only a breath of green (the emerald is for the accents)
  static const page = Color(0xFFFBFCFB); // the page background
  static const line = Color(0xFFE5EAE7); // card borders
  static const darkPage = Color(0xFF0A0C0B);
  static const darkCard = Color(0xFF121514);
  static const darkCardHigh = Color(0xFF191D1B);
  static const darkLine = Color(0xFF232826);
}

/// The Warsh text's two fonts, both the King Fahd Complex's: its Warsh font changed to the Mashriqi dabt by Duhaim
/// al-Buraidi (the app's first, the default), and its own, version 2.1, in the Maghribi dabt. Their letters are as wide:
/// the text is laid out the same in both.
const mashriqiFont = 'UthmanicWarsh', maghribiFont = 'UthmanicWarshMaghribi';

/// The font the Mushaf's text is drawn in (its pages, a lesson's or a review's text): the reader's choice
/// (Settings.quranScript, [useQuranScript]).
String mushafFont = mashriqiFont;

/// The font of the Warsh text everywhere else (the mutashabihat, challenges, tafsir, a word's or an ayah's sheet):
/// Mashriqi, whatever the Mushaf is read in.
const quranFont = mashriqiFont;

/// The font of [script] ('maghribi' or 'mashriqi').
String quranFontOf(String script) => script == 'maghribi' ? maghribiFont : mashriqiFont;

/// The Warsh text in [script]'s font from now on; [redraw]: every page built and drawn again (a change, not the start).
void useQuranScript(String script, {bool redraw = true}) {
  final font = quranFontOf(script);
  if (font == mushafFont) return;
  mushafFont = font;
  if (!redraw) return;
  // what the font drew is everywhere: every widget built again (each text and page then laid out in the new font)
  void again(Element e) {
    e.markNeedsBuild();
    e.visitChildren(again);
  }

  final root = WidgetsBinding.instance.rootElement;
  if (root != null) again(root);
}
const hafsFont = 'UthmanicHafs'; // the Hafs ayahs (word meanings): the King Fahd Complex's Hafs font, version 2.2

/// Hafs text as [hafsFont] draws it: the font has no «آ» (U+0622) of its own, so it is written as its canonical
/// equivalent, alif and maddah (U+0627 U+0653), as the Complex's own text writes it. The text is the same.
String forHafsFont(String text) => text.replaceAll('\u0622', '\u0627\u0653');

/// A Quran quote in a tafsir or a narration, as its book writes it (Hafs), in text of [size] and line [height]: its words
/// in [hafsFont], a little larger (its letters are smaller) on lines as high as the others, coloured, not bold (the font
/// has none); its brackets ({ } ﴿ ﴾, not in that font) in the app's. One with no Arabic letters (an English tafsir's):
/// bold, in the app's font.
TextSpan quranQuote(String text, {required Color color, required double size, required double height}) {
  if (!RegExp('[\u0621-\u064a]').hasMatch(text)) {
    return TextSpan(text: text, style: TextStyle(color: color, fontWeight: FontWeight.w700));
  }
  final m = RegExp(r'^([\s{﴿]*)([\s\S]*?)([\s}﴾]*)$').firstMatch(text)!;
  return TextSpan(style: TextStyle(color: color), children: [
    if (m[1]!.isNotEmpty) TextSpan(text: m[1]),
    TextSpan(
        text: forHafsFont(m[2]!),
        style: TextStyle(fontFamily: hafsFont, fontSize: size * 1.15, height: height / 1.15)),
    if (m[3]!.isNotEmpty) TextSpan(text: m[3]),
  ]);
}
const uiFont = 'Almarai';

/// The colours the app's own parts use (the Mushaf text, the marker, the verdicts, the cards), light or dark.
@immutable
class TalqinColors extends ThemeExtension<TalqinColors> {
  final Color page, glow1, glow2, card, cardHigh, line, text, soft, faint;
  final Color primary, primarySoft, primaryText, onPrimary;
  final Color marker, markerSoft, markerLine;
  final Color quranText, quranHeard, quranUpcoming, ayahMark, surahBg, surahText;
  final Color tashkeelBg, tashkeelText, tashkeelRing, letterBg, letterText, letterRing;
  final Color missingBg, missingText, missingLine, unsureBg, unsureText, unsureLine, hiddenLine, ayahBox, ayahLine, extra;
  final Color warnBg, warnLine, warnText, warnIcon, dangerBg, dangerText, danger, infoBg, infoText;

  const TalqinColors({
    required this.page,
    required this.glow1,
    required this.glow2,
    required this.card,
    required this.cardHigh,
    required this.line,
    required this.text,
    required this.soft,
    required this.faint,
    required this.primary,
    required this.primarySoft,
    required this.primaryText,
    required this.onPrimary,
    required this.marker,
    required this.markerSoft,
    required this.markerLine,
    required this.quranText,
    required this.quranHeard,
    required this.quranUpcoming,
    required this.ayahMark,
    required this.surahBg,
    required this.surahText,
    required this.tashkeelBg,
    required this.tashkeelText,
    required this.tashkeelRing,
    required this.letterBg,
    required this.letterText,
    required this.letterRing,
    required this.missingBg,
    required this.missingText,
    required this.missingLine,
    required this.unsureBg,
    required this.unsureText,
    required this.unsureLine,
    required this.hiddenLine,
    required this.ayahBox,
    required this.ayahLine,
    required this.extra,
    required this.warnBg,
    required this.warnLine,
    required this.warnText,
    required this.warnIcon,
    required this.dangerBg,
    required this.dangerText,
    required this.danger,
    required this.infoBg,
    required this.infoText,
  });

  static const light = TalqinColors(
    page: Palette.page,
    glow1: Color(0x0D10B981),
    glow2: Color(0x33D1FAE5),
    card: Colors.white,
    cardHigh: Palette.gray100,
    line: Palette.line,
    text: Palette.gray800,
    soft: Palette.gray600, // helper text: readable, under the titles' dark
    faint: Palette.gray400,
    primary: Palette.emerald700,
    primarySoft: Palette.emerald50,
    primaryText: Palette.emerald800,
    onPrimary: Colors.white,
    marker: Color(0xFF94EEC8), // a little darker than emerald200, to see the word at a glance
    markerSoft: Color(0xFFC2F6DC), // a guess, a reciter reading: a little darker than emerald100, lighter than marker
    markerLine: Palette.emerald500,
    quranText: Palette.gray900,
    quranHeard: Palette.emerald800,
    quranUpcoming: Palette.gray400,
    ayahMark: Palette.emerald700,
    surahBg: Palette.emerald50,
    surahText: Palette.emerald800,
    tashkeelBg: Palette.red100,
    tashkeelText: Palette.red700,
    tashkeelRing: Palette.red300,
    letterBg: Palette.red200,
    letterText: Palette.red900,
    letterRing: Palette.red400,
    missingBg: Palette.gray200,
    missingText: Palette.gray500,
    missingLine: Palette.red500,
    unsureBg: Palette.amber100,
    unsureText: Palette.amber900,
    unsureLine: Palette.amber500,
    hiddenLine: Palette.gray300, // a hidden word: a line where it is
    // the ayah being recited (or to recite from): a faint grey behind it and a dark grey outline, seen without darkening
    // its letters (the tajweed's grey ones too)
    ayahBox: Color(0x0A111827),
    ayahLine: Color(0xB34B5563),
    extra: Palette.orange500,
    warnBg: Palette.amber50,
    warnLine: Palette.amber200,
    warnText: Palette.amber900,
    warnIcon: Palette.amber600,
    dangerBg: Palette.red50,
    dangerText: Palette.red700,
    danger: Palette.red600,
    infoBg: Palette.sky50,
    infoText: Palette.sky900,
  );

  static const dark = TalqinColors(
    page: Palette.darkPage,
    glow1: Color(0x0D10B981),
    glow2: Color(0x08059669),
    card: Palette.darkCard,
    cardHigh: Palette.darkCardHigh,
    line: Palette.darkLine,
    text: Color(0xFFE6EEEA),
    soft: Color(0xFFB4C4BD),
    faint: Color(0xFF6B7F77),
    primary: Palette.emerald600,
    primarySoft: Color(0xFF0F201A),
    primaryText: Palette.emerald300,
    onPrimary: Colors.white,
    marker: Color(0x6610B981),
    markerSoft: Color(0x3310B981),
    markerLine: Palette.emerald400,
    quranText: Color(0xFFF1EEE4),
    quranHeard: Palette.emerald300,
    quranUpcoming: Color(0xFF5E7169),
    ayahMark: Palette.emerald400,
    surahBg: Color(0xFF0F1D18),
    surahText: Palette.emerald300,
    tashkeelBg: Color(0x33EF4444),
    tashkeelText: Palette.red300,
    tashkeelRing: Color(0x80F87171),
    letterBg: Color(0x59EF4444),
    letterText: Palette.red200,
    letterRing: Palette.red400,
    missingBg: Color(0xFF232826),
    missingText: Color(0xFF8A9A93),
    missingLine: Palette.red400,
    unsureBg: Color(0x33FBBF24),
    unsureText: Palette.amber200,
    unsureLine: Palette.amber400,
    hiddenLine: Color(0xFF3A4540),
    ayahBox: Color(0x0FFFFFFF),
    ayahLine: Color(0x99D1D5DB),
    extra: Palette.orange500,
    warnBg: Color(0xFF241D0B),
    warnLine: Color(0xFF4A3A12),
    warnText: Palette.amber200,
    warnIcon: Palette.amber400,
    dangerBg: Color(0xFF2A1212),
    dangerText: Palette.red300,
    danger: Palette.red500,
    infoBg: Color(0xFF0D2130),
    infoText: Color(0xFFBAE6FD),
  );

  /// The King Fahd text's warm (sepia) page on the Quran page, [t] of the way from the light one to [_warmest].
  static TalqinColors warm(double t) => light.lerp(_warmest, t);

  // a yellowed paper, brown ink; the marker, the verdicts and the accents as the light theme's
  static const _warmest = TalqinColors(
    page: Color(0xFFF3E7CC),
    glow1: Color(0x00F3E7CC),
    glow2: Color(0x00F3E7CC),
    card: Color(0xFFFAF2E0),
    cardHigh: Color(0xFFEEE1C4),
    line: Color(0xFFE2D1AE),
    text: Color(0xFF3B2F22),
    soft: Color(0xFF66573F),
    faint: Color(0xFFA8977C),
    primary: Palette.emerald700,
    primarySoft: Color(0xFFE6EBCF),
    primaryText: Palette.emerald800,
    onPrimary: Colors.white,
    marker: Color(0xFF94EEC8),
    markerSoft: Color(0xFFC2F6DC),
    markerLine: Palette.emerald500,
    quranText: Color(0xFF2A1F14),
    quranHeard: Palette.emerald800,
    quranUpcoming: Color(0xFFA8977C),
    ayahMark: Palette.emerald700,
    surahBg: Color(0xFFECDDBB),
    surahText: Palette.emerald800,
    tashkeelBg: Palette.red100,
    tashkeelText: Palette.red700,
    tashkeelRing: Palette.red300,
    letterBg: Palette.red200,
    letterText: Palette.red900,
    letterRing: Palette.red400,
    missingBg: Color(0xFFE6D8BA),
    missingText: Color(0xFF7A6A54),
    missingLine: Palette.red500,
    unsureBg: Palette.amber100,
    unsureText: Palette.amber900,
    unsureLine: Palette.amber500,
    hiddenLine: Color(0xFFD3C29E),
    ayahBox: Color(0x0F3B2F22),
    ayahLine: Color(0xB35C4A36),
    extra: Palette.orange500,
    warnBg: Palette.amber50,
    warnLine: Palette.amber200,
    warnText: Palette.amber900,
    warnIcon: Palette.amber600,
    dangerBg: Palette.red50,
    dangerText: Palette.red700,
    danger: Palette.red600,
    infoBg: Palette.sky50,
    infoText: Palette.sky900,
  );

  @override
  TalqinColors copyWith() => this;

  @override
  TalqinColors lerp(TalqinColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return TalqinColors(
      page: l(page, other.page),
      glow1: l(glow1, other.glow1),
      glow2: l(glow2, other.glow2),
      card: l(card, other.card),
      cardHigh: l(cardHigh, other.cardHigh),
      line: l(line, other.line),
      text: l(text, other.text),
      soft: l(soft, other.soft),
      faint: l(faint, other.faint),
      primary: l(primary, other.primary),
      primarySoft: l(primarySoft, other.primarySoft),
      primaryText: l(primaryText, other.primaryText),
      onPrimary: l(onPrimary, other.onPrimary),
      marker: l(marker, other.marker),
      markerSoft: l(markerSoft, other.markerSoft),
      markerLine: l(markerLine, other.markerLine),
      quranText: l(quranText, other.quranText),
      quranHeard: l(quranHeard, other.quranHeard),
      quranUpcoming: l(quranUpcoming, other.quranUpcoming),
      ayahMark: l(ayahMark, other.ayahMark),
      surahBg: l(surahBg, other.surahBg),
      surahText: l(surahText, other.surahText),
      tashkeelBg: l(tashkeelBg, other.tashkeelBg),
      tashkeelText: l(tashkeelText, other.tashkeelText),
      tashkeelRing: l(tashkeelRing, other.tashkeelRing),
      letterBg: l(letterBg, other.letterBg),
      letterText: l(letterText, other.letterText),
      letterRing: l(letterRing, other.letterRing),
      missingBg: l(missingBg, other.missingBg),
      missingText: l(missingText, other.missingText),
      missingLine: l(missingLine, other.missingLine),
      unsureBg: l(unsureBg, other.unsureBg),
      unsureText: l(unsureText, other.unsureText),
      unsureLine: l(unsureLine, other.unsureLine),
      hiddenLine: l(hiddenLine, other.hiddenLine),
      ayahBox: l(ayahBox, other.ayahBox),
      ayahLine: l(ayahLine, other.ayahLine),
      extra: l(extra, other.extra),
      warnBg: l(warnBg, other.warnBg),
      warnLine: l(warnLine, other.warnLine),
      warnText: l(warnText, other.warnText),
      warnIcon: l(warnIcon, other.warnIcon),
      dangerBg: l(dangerBg, other.dangerBg),
      dangerText: l(dangerText, other.dangerText),
      danger: l(danger, other.danger),
      infoBg: l(infoBg, other.infoBg),
      infoText: l(infoText, other.infoText),
    );
  }
}

extension TalqinTheme on BuildContext {
  TalqinColors get colors => Theme.of(this).extension<TalqinColors>()!;
}

/// The app's theme, light or dark; [colors] instead of the brightness's own (the Quran page's warm text page).
ThemeData talqinTheme(Brightness brightness, {TalqinColors? colors}) {
  final dark = brightness == Brightness.dark;
  final c = colors ?? (dark ? TalqinColors.dark : TalqinColors.light);
  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.primary,
    onPrimary: c.onPrimary,
    primaryContainer: dark ? Palette.emerald900 : Palette.emerald100,
    onPrimaryContainer: dark ? Palette.emerald100 : Palette.emerald900,
    secondary: dark ? Palette.amber400 : Palette.amber600,
    onSecondary: Colors.black,
    secondaryContainer: dark ? const Color(0xFF3A2E0C) : Palette.amber100,
    onSecondaryContainer: dark ? Palette.amber100 : Palette.amber900,
    tertiary: dark ? Palette.emerald400 : Palette.emerald600,
    onTertiary: Colors.white,
    error: c.danger,
    onError: Colors.white,
    errorContainer: c.dangerBg,
    onErrorContainer: c.dangerText,
    surface: c.card,
    onSurface: c.text,
    onSurfaceVariant: c.soft,
    surfaceContainerLowest: c.card,
    surfaceContainerLow: c.card,
    surfaceContainer: c.card,
    surfaceContainerHigh: c.cardHigh,
    surfaceContainerHighest: c.cardHigh,
    outline: dark ? const Color(0xFF2E443B) : Palette.gray300,
    outlineVariant: c.line,
    shadow: Colors.black,
    inverseSurface: dark ? Palette.gray100 : Palette.gray800,
    onInverseSurface: dark ? Palette.gray900 : Colors.white,
    inversePrimary: dark ? Palette.emerald700 : Palette.emerald300,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: uiFont,
    brightness: brightness,
  );
  final text = base.textTheme.apply(bodyColor: c.text, displayColor: c.text, fontFamily: uiFont);
  TextStyle? bold(TextStyle? s) => s?.copyWith(fontWeight: FontWeight.w700, height: 1.35);
  final overlay = (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarContrastEnforced: false,
  );
  return base.copyWith(
    scaffoldBackgroundColor: c.page,
    extensions: [c],
    textTheme: text.copyWith(
      displaySmall: bold(text.displaySmall),
      headlineMedium: bold(text.headlineMedium),
      headlineSmall: bold(text.headlineSmall),
      titleLarge: bold(text.titleLarge),
      titleMedium: bold(text.titleMedium),
      titleSmall: bold(text.titleSmall),
      labelLarge: bold(text.labelLarge),
      bodyLarge: text.bodyLarge?.copyWith(height: 1.55),
      bodyMedium: text.bodyMedium?.copyWith(height: 1.55),
      bodySmall: text.bodySmall?.copyWith(height: 1.5, color: c.soft),
    ),
    appBarTheme: AppBarThemeData(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      foregroundColor: c.text,
      systemOverlayStyle: overlay,
      titleTextStyle: TextStyle(fontFamily: uiFont, fontSize: 19, fontWeight: FontWeight.w700, color: c.text),
    ),
    cardTheme: CardThemeData(
      color: c.card,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: c.line)),
    ),
    dividerTheme: DividerThemeData(color: c.line, space: 1, thickness: 1),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.primary,
        foregroundColor: c.onPrimary,
        minimumSize: const Size(48, 52),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        textStyle: const TextStyle(fontFamily: uiFont, fontSize: 16, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.primaryText,
        minimumSize: const Size(48, 48),
        side: BorderSide(color: c.line),
        textStyle: const TextStyle(fontFamily: uiFont, fontSize: 15, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.primaryText,
        textStyle: const TextStyle(fontFamily: uiFont, fontSize: 15, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(foregroundColor: c.text)),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.card,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: c.faint.withValues(alpha: 0.5),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: dark ? Palette.gray100 : Palette.gray800,
      contentTextStyle: TextStyle(fontFamily: uiFont, color: dark ? Palette.gray900 : Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: c.card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c.line)),
      enabledBorder:
          OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c.line)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c.primary, width: 1.6)),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.white : null),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.primary : null),
      trackOutlineColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.primary : null),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: c.primary,
      thumbColor: c.primary,
      inactiveTrackColor: c.line,
      overlayColor: c.primary.withValues(alpha: 0.12),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: c.primary, linearTrackColor: c.line),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        // one that cannot be chosen: faded (its words and its box), not like the others
        backgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.disabled)
            ? c.line.withValues(alpha: 0.35)
            : s.contains(WidgetState.selected)
                ? c.primarySoft
                : null),
        foregroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.disabled)
            ? c.faint.withValues(alpha: 0.7)
            : s.contains(WidgetState.selected)
                ? c.primaryText
                : c.text),
        side: WidgetStatePropertyAll(BorderSide(color: c.line)),
        textStyle: const WidgetStatePropertyAll(TextStyle(fontFamily: uiFont, fontWeight: FontWeight.w700, fontSize: 13.5)),
      ),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
    }),
  );
}
