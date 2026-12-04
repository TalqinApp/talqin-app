// The statistics' pictures: the streak with the last 7 days, a number with its name, the last 7 days' reciting time
// as bars, the calendar of days recited, and how much of the Quran (and of each juz) was recited. Amounts are one
// green, lighter to darker (in the dark: darker to lighter); a tap on a bar, a day or a juz shows its number.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;

import '../../data/stats.dart';
import '../../l10n/app_localizations.dart';
import '../theme.dart';
import 'common.dart';

/// Reciting time as the reader reads it, in whole minutes recited (as the wird counts them): 12 min, 1 h 20 min.
String duration(AppLocalizations t, double seconds) {
  final m = (seconds / 60).floor();
  return m < 60 ? t.durationM(m) : t.durationHM(m ~/ 60, m % 60);
}

/// A count with its thousands apart: 12,480.
String grouped(int n) => NumberFormat.decimalPattern('en').format(n);

/// Mushaf pages: one decimal under 100 (never more than was recited), whole above: 1.5, 1,240.
String pagesText(double pages) {
  if (pages >= 100) return grouped(pages.floor());
  final r = (pages * 10).floor() / 10;
  return r == r.roundToDouble() ? '${r.round()}' : r.toStringAsFixed(1);
}

/// A share as a percentage with one decimal (none at 0 or 100): 3.2.
String percent(double share) {
  final p = share * 100;
  if (p <= 0) return '0';
  if (p >= 100) return '100';
  if (p < 0.1) return '<0.1';
  return p.toStringAsFixed(1);
}

/// The five steps of an amount: none, then more and more (one green, as the theme's).
List<Color> amountColors(BuildContext context) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  final c = context.colors;
  return dark
      ? [c.line, Palette.emerald900, Palette.emerald700, Palette.emerald500, Palette.emerald300]
      : [c.cardHigh, Palette.emerald200, Palette.emerald400, Palette.emerald600, Palette.emerald800];
}

/// Text on a fill of [color]: white or near-black, whichever reads better.
Color textOn(Color color) {
  const white = Colors.white, ink = Color(0xFF111827);
  double ratio(Color a, Color b) {
    final la = a.computeLuminance(), lb = b.computeLuminance();
    return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
  }

  return ratio(white, color) >= ratio(ink, color) ? white : ink;
}

/// A weekday's letter, in the app's language.
String weekdayLetter(BuildContext context, String day) =>
    DateFormat('EEEEE', Localizations.localeOf(context).toString()).format(dateOf(day));

/// A day as the reader reads it: Thursday 6 November.
String longDay(BuildContext context, String day) {
  final locale = Localizations.localeOf(context).toString();
  final d = dateOf(day);
  return '${DateFormat.EEEE(locale).format(d)} ${d.day} ${DateFormat.MMMM(locale).format(d)}';
}

/// A number with its name (sentence case, no colon).
class StatTile extends StatelessWidget {
  final String label, value;
  const StatTile({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(fontSize: 12.5, color: c.soft)),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: c.text, height: 1.3)),
        ),
      ]),
    );
  }
}

/// The streak: how many days in a row, the longest, and the last 7 days (recited or not).
class StreakCard extends StatelessWidget {
  final Stats stats;
  const StreakCard({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final week = [for (var i = 6; i >= 0; i--) addDays(stats.today, -i)];
    final lit = stats.streak > 0;
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(color: lit ? c.warnBg : c.cardHigh, shape: BoxShape.circle),
            child: Icon(Icons.local_fire_department_rounded, size: 34, color: lit ? c.warnIcon : c.faint),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${stats.streak}',
                  style: TextStyle(fontSize: 48, fontWeight: FontWeight.w700, color: c.text, height: 1.05)),
              Text(t.streakCaption(stats.streak), style: TextStyle(fontSize: 13.5, color: c.soft)),
            ]),
          ),
          if (stats.best > 0)
            Pill(
              background: c.cardHigh,
              foreground: c.soft,
              leading: const Icon(Icons.emoji_events_outlined),
              child: Text(t.streakBest(stats.best), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
            ),
        ]),
        const SizedBox(height: 18),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          for (final d in week) DayDot(label: weekdayLetter(context, d), counts: stats.day(d).counts, today: d == stats.today),
        ]),
        const SizedBox(height: 14),
        Row(children: [
          Icon(stats.todayCounts ? Icons.check_circle_rounded : Icons.info_outline_rounded,
              size: 17, color: stats.todayCounts ? c.primary : c.faint),
          const SizedBox(width: 6),
          Expanded(
            child: Text(stats.todayCounts ? t.streakDone : (lit ? t.streakKeep : t.streakStart),
                style: TextStyle(fontSize: 13, color: stats.todayCounts ? c.primaryText : c.soft, height: 1.5)),
          ),
        ]),
      ]),
    );
  }
}

/// A day of the last 7: its weekday's letter, and a tick when it counts (today ringed).
class DayDot extends StatelessWidget {
  final String label;
  final bool counts, today;
  const DayDot({super.key, required this.label, required this.counts, required this.today});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(children: [
      Text(label,
          style: TextStyle(
              fontSize: 12, fontWeight: today ? FontWeight.w700 : FontWeight.w400, color: today ? c.text : c.soft)),
      const SizedBox(height: 6),
      Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: counts ? c.primary : null,
          shape: BoxShape.circle,
          border: counts ? null : Border.all(color: today ? c.primary : c.line, width: today ? 2 : 1.5),
        ),
        child: counts ? const Icon(Icons.check_rounded, size: 18, color: Colors.white) : null,
      ),
    ]);
  }
}

/// The last 7 days' reciting time, a bar each (today last); a tap shows a day's time.
class WeekBars extends StatefulWidget {
  final Stats stats;
  const WeekBars({super.key, required this.stats});

  @override
  State<WeekBars> createState() => _WeekBarsState();
}

class _WeekBarsState extends State<WeekBars> {
  String? _picked;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final st = widget.stats;
    final days = [for (var i = 6; i >= 0; i--) addDays(st.today, -i)];
    final seconds = [for (final d in days) st.day(d).seconds];
    final top = max(300.0, seconds.reduce(max)); // at least 5 minutes high
    final picked = _picked ?? st.today;
    const plot = 112.0;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(t.statsWeekTotal(duration(t, seconds.reduce((a, b) => a + b))),
          style: TextStyle(fontSize: 13, color: c.soft)),
      const SizedBox(height: 8),
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        for (var i = 0; i < days.length; i++)
          Expanded(
            child: Semantics(
              button: true,
              label: '${longDay(context, days[i])}: ${duration(t, seconds[i])}',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _picked = days[i]),
                child: SizedBox(
                  height: plot + 22,
                  child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                    if (days[i] == picked)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(duration(t, seconds[i]),
                            maxLines: 1,
                            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: c.text)),
                      ),
                    if (seconds[i] > 0)
                      Container(
                        width: 22,
                        height: max(3.0, plot * seconds[i] / top),
                        decoration: BoxDecoration(
                          // the day tapped (today at first) in full; the others lighter
                          color: days[i] == picked ? c.primary : Color.alphaBlend(c.primary.withValues(alpha: 0.45), c.card),
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                        ),
                      ),
                  ]),
                ),
              ),
            ),
          ),
      ]),
      Container(height: 1, color: c.line),
      const SizedBox(height: 6),
      Row(children: [
        for (final d in days)
          Expanded(
            child: Text(weekdayLetter(context, d),
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: d == picked ? FontWeight.w700 : FontWeight.w400,
                    color: d == picked ? c.text : c.soft)),
          ),
      ]),
    ]);
  }
}

/// The last 16 weeks, a square a day (a column a week, as the reader's weeks start), darker for more reciting time;
/// a tap shows a day's time.
class DayGrid extends StatefulWidget {
  final Stats stats;
  const DayGrid({super.key, required this.stats});

  @override
  State<DayGrid> createState() => _DayGridState();
}

class _DayGridState extends State<DayGrid> {
  static const weeks = 16, gap = 3.0;
  String? _picked;

  static int _level(double seconds) {
    final m = seconds / 60;
    if (m <= 0) return 0;
    if (m < 5) return 1;
    if (m < 15) return 2;
    if (m < 30) return 3;
    return 4;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final st = widget.stats;
    final colors = amountColors(context);
    final first = MaterialLocalizations.of(context).firstDayOfWeekIndex; // 0: Sunday
    final today = dateOf(st.today);
    int row(DateTime d) => (d.weekday % 7 - first + 7) % 7;
    final start = dayOf(today.subtract(Duration(days: (weeks - 1) * 7 + row(today))));
    final picked = _picked ?? st.today;
    final locale = Localizations.localeOf(context).toString();
    return LayoutBuilder(builder: (context, box) {
      final step = min(24.0, box.maxWidth / weeks);
      final cell = step - gap;
      // a month's name over the week it starts in (not too close to the one before)
      final months = <(int, String)>[];
      for (var w = 0; w < weeks; w++) {
        final d = dateOf(addDays(start, w * 7));
        final before = w == 0 ? null : dateOf(addDays(start, (w - 1) * 7));
        if (before != null && before.month == d.month) continue;
        if (w == 0 && dateOf(addDays(start, 3 * 7)).month != d.month) continue; // its month ends at once
        if (months.isNotEmpty && w - months.last.$1 < 3) continue;
        months.add((w, DateFormat.MMM(locale).format(d)));
      }
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${longDay(context, picked)}: ${duration(t, st.day(picked).seconds)}',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.text)),
        const SizedBox(height: 10),
        SizedBox(
          height: 16,
          width: step * weeks,
          child: Stack(clipBehavior: Clip.none, children: [
            for (final (w, name) in months)
              PositionedDirectional(
                start: w * step,
                child: Text(name, maxLines: 1, softWrap: false, style: TextStyle(fontSize: 11, color: c.soft)),
              ),
          ]),
        ),
        const SizedBox(height: 4),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (var w = 0; w < weeks; w++)
            Column(children: [
              for (var r = 0; r < 7; r++)
                Builder(builder: (context) {
                  final day = addDays(start, w * 7 + r);
                  final future = day.compareTo(st.today) > 0;
                  final s = st.day(day).seconds;
                  return Padding(
                    padding: const EdgeInsetsDirectional.only(end: gap, bottom: gap),
                    child: future
                        ? SizedBox.square(dimension: cell)
                        : Semantics(
                            button: true,
                            label: '${longDay(context, day)}: ${duration(t, s)}',
                            child: GestureDetector(
                              onTap: () => setState(() => _picked = day),
                              child: Container(
                                width: cell,
                                height: cell,
                                decoration: BoxDecoration(
                                  color: colors[_level(s)],
                                  borderRadius: BorderRadius.circular(4),
                                  border: day == picked ? Border.all(color: c.text, width: 1.5) : null,
                                ),
                              ),
                            ),
                          ),
                  );
                }),
            ]),
        ]),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          Text(t.statsLess, style: TextStyle(fontSize: 11, color: c.soft)),
          const SizedBox(width: 6),
          for (final color in colors)
            Container(
              width: 12,
              height: 12,
              margin: const EdgeInsetsDirectional.only(end: 3),
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
            ),
          const SizedBox(width: 3),
          Text(t.statsMore, style: TextStyle(fontSize: 11, color: c.soft)),
        ]),
      ]);
    });
  }
}

/// How much of the Quran was recited at least once, and of each juz or hizb (darker for more); a tap shows its share.
class Coverage extends StatefulWidget {
  final Stats stats;
  const Coverage({super.key, required this.stats});

  @override
  State<Coverage> createState() => _CoverageState();
}

class _CoverageState extends State<Coverage> {
  int? _shown; // the juz or hizb tapped
  bool _hizbs = false; // the 60 hizbs, not the 30 juz

  static int _level(double share) => share <= 0 ? 0 : (1 + (share * 4).floor()).clamp(1, 4);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final st = widget.stats;
    final colors = amountColors(context);
    final shares = _hizbs ? st.hizb : st.juz;
    String label(int j) => _hizbs ? t.statsHizbN(j, percent(shares[j - 1])) : t.statsJuzN(j, percent(shares[j - 1]));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text('${percent(st.coverage)}%',
            textDirection: TextDirection.ltr,
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: c.text, height: 1.1)),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 3),
            child: Text(t.statsCoverageWords(grouped(st.covered), grouped(st.coverable)),
                style: TextStyle(fontSize: 12.5, color: c.soft)),
          ),
        ),
      ]),
      const SizedBox(height: 10),
      LayoutBuilder(
        builder: (context, box) => Container(
          height: 8,
          alignment: AlignmentDirectional.centerStart,
          decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(99)),
          child: Container(
            width: st.covered == 0 ? 0 : max(8.0, box.maxWidth * st.coverage),
            decoration: BoxDecoration(color: c.primary, borderRadius: BorderRadius.circular(99)),
          ),
        ),
      ),
      const SizedBox(height: 18),
      Row(children: [
        Expanded(
          child: Text(_shown == null ? (_hizbs ? t.statsHizbHelp : t.statsJuzHelp) : label(_shown!),
              style: TextStyle(
                  fontSize: 12.5,
                  color: _shown == null ? c.soft : c.text,
                  fontWeight: _shown == null ? null : FontWeight.w700)),
        ),
        const SizedBox(width: 8),
        SegmentedButton<bool>(
          showSelectedIcon: false,
          style: const ButtonStyle(visualDensity: VisualDensity(horizontal: -3, vertical: -3)),
          segments: [
            ButtonSegment(value: false, label: Text(t.statsByJuz, style: const TextStyle(fontSize: 12.5))),
            ButtonSegment(value: true, label: Text(t.statsByHizb, style: const TextStyle(fontSize: 12.5))),
          ],
          selected: {_hizbs},
          onSelectionChanged: (v) => setState(() {
            _hizbs = v.first;
            _shown = null;
          }),
        ),
      ]),
      const SizedBox(height: 10),
      LayoutBuilder(builder: (context, box) {
        const perRow = 10, space = 6.0;
        final size = (box.maxWidth - space * (perRow - 1)) / perRow;
        return Wrap(spacing: space, runSpacing: space, children: [
          for (var j = 1; j <= shares.length; j++)
            Builder(builder: (context) {
              final fill = colors[_level(shares[j - 1])];
              return Semantics(
                button: true,
                label: label(j),
                child: GestureDetector(
                  onTap: () => setState(() => _shown = j),
                  child: Container(
                    width: size,
                    height: size,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: fill,
                      borderRadius: BorderRadius.circular(7),
                      border: _shown == j ? Border.all(color: c.text, width: 1.5) : null,
                    ),
                    child: Text('$j',
                        style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: _level(shares[j - 1]) == 0 ? c.soft : textOn(fill))),
                  ),
                ),
              );
            }),
        ]);
      }),
    ]);
  }
}

/// A share (0 to 1) as a ring: the track a light step of the green, the share in full green, from the top.
class ProgressRing extends StatelessWidget {
  final double share, size, stroke;
  final Widget? child;
  const ProgressRing({super.key, required this.share, required this.size, this.stroke = 10, this.child});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _Ring(share.clamp(0, 1).toDouble(), c.primarySoft, c.primary, stroke),
        child: Center(child: child),
      ),
    );
  }
}

class _Ring extends CustomPainter {
  final double share, stroke;
  final Color track, fill;
  _Ring(this.share, this.track, this.fill, this.stroke);

  @override
  void paint(Canvas canvas, Size size) {
    final r = (Offset.zero & size).deflate(stroke / 2);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(r, 0, 2 * pi, false, p..color = track);
    if (share > 0) canvas.drawArc(r, -pi / 2, 2 * pi * share, false, p..color = fill);
  }

  @override
  bool shouldRepaint(_Ring old) => old.share != share || old.track != track || old.fill != fill || old.stroke != stroke;
}
