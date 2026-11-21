// The launch's gift (until 2027): Pro free for the readers who ask for it on talqin.app/free. A seal (an eight-pointed
// star turning slowly, small stars around it) over a voucher: Pro, until when, and what it opens. Opened from the
// dashboard's gift (while it is not theirs yet), and once by itself after the first run. In the Google Play build the
// website is named, without a link (the plans are never sold or linked from it).
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:path_drawing/path_drawing.dart';

import '../../data/library.dart';
import '../../data/subscription.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../links.dart';
import '../plan_ui.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/fade_in.dart';

class GiftScreen extends StatefulWidget {
  const GiftScreen({super.key});

  @override
  State<GiftScreen> createState() => _GiftScreenState();
}

class _GiftScreenState extends State<GiftScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(vsync: this, duration: const Duration(seconds: 24))..repeat();

  @override
  void initState() {
    super.initState();
    final settings = context.talqin.settings;
    // seen: not opened by itself again (after this frame: the whole app listens to the settings)
    if (!settings.launchSeen) WidgetsBinding.instance.addPostFrameCallback((_) => settings.launchSeen = true);
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    final (gold, icon) = planLook('pro')!;
    final until = dayText(context, s.subscription.launchUntil, year: true);
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(children: [
            Align(
              alignment: AlignmentDirectional.centerEnd, // close at the end, as everywhere (left in Arabic)
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: IconButton(
                  onPressed: () => context.canPop() ? context.pop() : context.go('/'),
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
            ),
            Expanded(
              child: MoreBelow.list(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 16),
                children: [
                  // the seal
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.6, end: 1),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.elasticOut,
                    builder: (context, v, child) => Transform.scale(scale: v, child: child),
                    child: SizedBox(
                      height: 190,
                      child: AnimatedBuilder(
                        animation: _turn,
                        builder: (context, _) => CustomPaint(
                          painter: _Seal(turn: _turn.value, color: c.primary, gold: gold, sparkle: c.primarySoft),
                          child: Center(child: Icon(icon, size: 58, color: Colors.white)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FadeIn(
                    delay: const Duration(milliseconds: 150),
                    child: Text(t.giftTitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: c.text, height: 1.4)),
                  ),
                  const SizedBox(height: 8),
                  FadeIn(
                    delay: const Duration(milliseconds: 250),
                    child: Text(t.giftBody,
                        textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: c.soft, height: 1.7)),
                  ),
                  const SizedBox(height: 20),
                  FadeIn(delay: const Duration(milliseconds: 350), child: _Voucher(until: until, gold: gold)),
                  const SizedBox(height: 14),
                  FadeIn(
                    delay: const Duration(milliseconds: 450),
                    child: Text(t.giftFrom,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13.5, color: c.primaryText, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 4, 22, 14),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                if (playBuild)
                  Text(t.launchHow, textAlign: TextAlign.center, style: TextStyle(fontSize: 13.5, color: c.text, height: 1.6))
                else ...[
                  SizedBox(
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: () => openLink(context, launchPage),
                      icon: const Icon(Icons.redeem_rounded),
                      label: Text(t.giftAsk),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(t.giftSameAccount, textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
                ],
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

/// The voucher: Pro and until when above a dashed tear line (notched at both ends), what it opens below.
class _Voucher extends StatelessWidget {
  final String until;
  final Color gold;
  const _Voucher({required this.until, required this.gold});

  static const _cut = 118.0; // where the tear line is, from the top

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final tint = planTint(context, gold);
    Widget feature(IconData icon, String text) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(children: [
            Icon(icon, size: 19, color: c.primary),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: TextStyle(fontSize: 14, color: c.text, height: 1.4))),
          ]),
        );
    return ClipPath(
      clipper: const _Notched(_cut),
      child: CustomPaint(
        foregroundPainter: _TearLine(_cut, c.line),
        child: Container(
          decoration: BoxDecoration(
            color: c.card,
            border: Border.all(color: c.line),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(
              height: _cut,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [gold.withValues(alpha: 0.18), gold.withValues(alpha: 0.06)],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Row(children: [
                  Expanded(
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Pro', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w700, color: tint, height: 1.1)),
                      const SizedBox(height: 4),
                      Text(t.giftUntil(until), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.text)),
                    ]),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(99)),
                    child: Text(t.giftFree, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
                  ),
                ]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                feature(Icons.spellcheck_rounded, t.giftMistakes),
                feature(Icons.hearing_rounded, t.giftVoice),
                feature(Icons.bookmark_added_rounded, t.giftSaved),
                feature(Icons.auto_stories_rounded, t.giftPlans),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

/// The voucher's outline: a rounded card with a half circle cut from each side at the tear line.
class _Notched extends CustomClipper<Path> {
  final double at;
  const _Notched(this.at);

  @override
  Path getClip(Size size) {
    const r = 11.0;
    final card = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(22)));
    final notches = Path()
      ..addOval(Rect.fromCircle(center: Offset(0, at), radius: r))
      ..addOval(Rect.fromCircle(center: Offset(size.width, at), radius: r));
    return Path.combine(PathOperation.difference, card, notches);
  }

  @override
  bool shouldReclip(_Notched old) => old.at != at;
}

class _TearLine extends CustomPainter {
  final double at;
  final Color color;
  const _TearLine(this.at, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final line = Path()
      ..moveTo(18, at)
      ..lineTo(size.width - 18, at);
    canvas.drawPath(
      dashPath(line, dashArray: CircularIntervalList([6.0, 5.0])),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
  }

  @override
  bool shouldRepaint(_TearLine old) => old.at != at || old.color != color;
}

/// The seal: an eight-pointed star (two squares, one turned by 45°) in a gold ring, turning slowly, with small stars
/// twinkling around it.
class _Seal extends CustomPainter {
  final double turn; // 0 to 1, one full turn
  final Color color, gold, sparkle;
  _Seal({required this.turn, required this.color, required this.gold, required this.sparkle});

  @override
  void paint(Canvas canvas, Size size) {
    final o = size.center(Offset.zero);
    final r = math.min(size.width, size.height) * 0.36;
    // a soft glow
    canvas.drawCircle(o, r * 1.45, Paint()..shader = RadialGradient(colors: [gold.withValues(alpha: 0.28), gold.withValues(alpha: 0)]).createShader(Rect.fromCircle(center: o, radius: r * 1.45)));
    // the star, turning
    canvas.save();
    canvas.translate(o.dx, o.dy);
    canvas.rotate(turn * 2 * math.pi);
    final square = Rect.fromCircle(center: Offset.zero, radius: r * 0.72);
    final paint = Paint()
      ..shader = LinearGradient(colors: [Color.lerp(color, Colors.white, 0.15)!, Color.lerp(color, Colors.black, 0.3)!])
          .createShader(square);
    canvas.drawRRect(RRect.fromRectAndRadius(square, Radius.circular(r * 0.12)), paint);
    canvas.rotate(math.pi / 4);
    canvas.drawRRect(RRect.fromRectAndRadius(square, Radius.circular(r * 0.12)), paint);
    canvas.restore();
    // its ring
    canvas.drawCircle(
        o,
        r * 0.62,
        Paint()
          ..color = gold
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3);
    // small stars around, each twinkling in its turn
    for (var k = 0; k < 7; k++) {
      final a = k * 2 * math.pi / 7 - turn * 2 * math.pi * 0.5;
      final d = r * (1.18 + 0.12 * (k % 2));
      final p = o + Offset(math.cos(a) * d, math.sin(a) * d);
      final shine = 0.5 + 0.5 * math.sin((turn * 12 + k * 0.9) * 2 * math.pi);
      _star(canvas, p, 3.5 + 3 * shine, Color.lerp(sparkle, gold, shine)!);
    }
  }

  static void _star(Canvas canvas, Offset p, double r, Color color) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4 - math.pi / 2;
      final d = i.isEven ? r : r * 0.38;
      final q = p + Offset(math.cos(a) * d, math.sin(a) * d);
      i == 0 ? path.moveTo(q.dx, q.dy) : path.lineTo(q.dx, q.dy);
    }
    canvas.drawPath(path..close(), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Seal old) => old.turn != turn || old.color != color || old.gold != gold;
}

/// Around the dashboard: the gift opens by itself once (while the launch lasts and the reader does not have it yet).
class GiftOnce extends StatefulWidget {
  final Widget child;
  const GiftOnce({super.key, required this.child});

  @override
  State<GiftOnce> createState() => _GiftOnceState();
}

class _GiftOnceState extends State<GiftOnce> {
  Services? _s;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_s == null) {
      _s = context.talqin;
      _s!.library.addListener(_later);
      _s!.subscription.addListener(_later);
    }
    ModalRoute.isCurrentOf(context); // told again when a page over the dashboard closes
    _later();
  }

  void _later() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _check() {
    final s = _s;
    if (!mounted || s == null || s.settings.launchSeen || s.library.state != LibraryState.ready) return;
    if (ModalRoute.of(context)?.isCurrent == false || !giftOpen(s.subscription)) return;
    s.settings.launchSeen = true;
    context.push('/gift');
  }

  @override
  void dispose() {
    _s?.library.removeListener(_later);
    _s?.subscription.removeListener(_later);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The gift is there to ask for: the launch lasts, and this reader has not got it yet.
bool giftOpen(Subscription sub) => sub.launchOn && !sub.onLaunch && !sub.launchGiven;
