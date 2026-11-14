// "Contact us", floating at the bottom of the dashboard: a round button that bounces a little now and then, so it is
// seen without being in the way (it was an icon in the top bar).
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../screens/contact_screen.dart' show openContact;
import '../theme.dart';

class ContactButton extends StatefulWidget {
  const ContactButton({super.key});

  @override
  State<ContactButton> createState() => _ContactButtonState();
}

class _ContactButtonState extends State<ContactButton> with SingleTickerProviderStateMixin {
  // every 5 s: two small hops in the first second, then still
  late final AnimationController _a = AnimationController(vsync: this, duration: const Duration(seconds: 5))..repeat();

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  double _lift(double v) {
    final t = v * 5; // seconds into the cycle
    if (t >= 1) return 0;
    final hop = (t < 0.5 ? t / 0.5 : (t - 0.5) / 0.5); // two hops, the second smaller
    final height = t < 0.5 ? 9.0 : 4.0;
    return height * 4 * hop * (1 - hop);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return AnimatedBuilder(
      animation: _a,
      builder: (context, child) => Transform.translate(offset: Offset(0, -_lift(_a.value)), child: child),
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
