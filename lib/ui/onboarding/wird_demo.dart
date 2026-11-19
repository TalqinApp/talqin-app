// The first-run step that shows keeping a wird, as an example: a streak, the week's days filling in, today's wird and
// a memorization plan's lesson with its review (the dashboard's cards, drawn here with made-up numbers).
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../l10n/app_localizations.dart';
import '../theme.dart';

class WirdDemo extends StatefulWidget {
  const WirdDemo({super.key});

  @override
  State<WirdDemo> createState() => _WirdDemoState();
}

class _WirdDemoState extends State<WirdDemo> with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))
    ..forward();

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final lang = Localizations.localeOf(context).languageCode;
    final today = DateTime.now();
    final days = [for (var i = 6; i >= 0; i--) today.subtract(Duration(days: i))];
    return AnimatedBuilder(
      animation: _a,
      builder: (context, _) {
        final v = _a.value;
        double part(double a, double b) => Curves.easeOutCubic.transform(((v - a) / (b - a)).clamp(0.0, 1.0));
        return DecoratedBox(
          decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(22), border: Border.all(color: c.line)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(color: Palette.amber100, borderRadius: BorderRadius.circular(15)),
                  child: const Icon(Icons.local_fire_department_rounded, color: Palette.amber600, size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(t.demoStreak(5), style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.text)),
                    Text(t.demoBestStreak(12), style: TextStyle(fontSize: 12.5, color: c.soft)),
                  ]),
                ),
              ]),
              const SizedBox(height: 14),
              // the week: five days done (filling in one by one), today on its way
              Row(children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: Column(children: [
                      Text(DateFormat('EEEEE', lang).format(days[i]),
                          style: TextStyle(fontSize: 11.5, color: i == 6 ? c.primaryText : c.soft, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      _Day(done: i >= 1 && i <= 5 ? part(0.1 + (i - 1) * 0.1, 0.25 + (i - 1) * 0.1) : 0, today: i == 6),
                    ]),
                  ),
              ]),
              Divider(height: 26, color: c.line),
              Row(children: [
                Icon(Icons.menu_book_rounded, size: 18, color: c.primary),
                const SizedBox(width: 8),
                Expanded(child: Text(t.demoWirdToday, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.text))),
                Text(t.demoWirdPages(3, 4), style: TextStyle(fontSize: 12.5, color: c.soft)),
              ]),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: 0.75 * part(0.55, 0.95),
                  minHeight: 8,
                  backgroundColor: c.primarySoft,
                  color: c.primary,
                ),
              ),
              const SizedBox(height: 12),
              Row(children: [
                Icon(Icons.auto_stories_rounded, size: 18, color: c.primary),
                const SizedBox(width: 8),
                Expanded(child: Text(t.demoPlan, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.text))),
                Opacity(
                  opacity: part(0.8, 1),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(99)),
                    child: Text(t.demoReview, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: c.primaryText)),
                  ),
                ),
              ]),
            ]),
          ),
        );
      },
    );
  }
}

/// A day of the week: filled with a tick as it is done ([done], 0 to 1); today outlined.
class _Day extends StatelessWidget {
  final double done;
  final bool today;
  const _Day({required this.done, required this.today});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: Color.lerp(c.cardHigh, c.primary, done),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: today ? c.primary : (done > 0 ? Colors.transparent : c.line), width: today ? 1.6 : 1),
      ),
      child: done > 0.5 ? Icon(Icons.check_rounded, size: 18, color: Colors.white.withValues(alpha: (done - 0.5) * 2)) : null,
    );
  }
}
