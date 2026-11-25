// "Contact us", floating at the bottom of the dashboard: a round button that bounces a little now and then, so it is
// seen without being in the way (it was an icon in the top bar). The launch's gift floats above it, bouncing the same
// way (Hop).
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../screens/contact_screen.dart' show openContact;
import '../theme.dart';

class ContactButton extends StatelessWidget {
  const ContactButton({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return Hop(
      child: FloatingActionButton.small(
        heroTag: 'contact',
        tooltip: t.contactTitle,
        backgroundColor: c.primary,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        elevation: 3,
        onPressed: () => openContact(context),
        child: const Icon(Icons.mail_rounded),
      ),
    );
  }
}

/// [child] lifted in two small hops every 5 s, [delay] seconds into each turn, then still.
class Hop extends StatefulWidget {
  final Widget child;
  final double delay;
  const Hop({super.key, required this.child, this.delay = 0});

  @override
  State<Hop> createState() => _HopState();
}

class _HopState extends State<Hop> with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(vsync: this, duration: const Duration(seconds: 5))..repeat();

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  double _lift(double v) {
    final t = v * 5 - widget.delay; // seconds into the hops
    if (t < 0 || t >= 1) return 0;
    final hop = (t < 0.5 ? t / 0.5 : (t - 0.5) / 0.5); // two hops, the second smaller
    final height = t < 0.5 ? 9.0 : 4.0;
    return height * 4 * hop * (1 - hop);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _a,
        builder: (context, child) => Transform.translate(offset: Offset(0, -_lift(_a.value)), child: child),
        child: widget.child,
      );
}
