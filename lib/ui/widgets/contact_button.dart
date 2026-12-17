// "Contact us", floating at the bottom of the dashboard: a round button (it was an icon in the top bar). It does not
// move: an animation that never ends draws the whole window again and again.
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
    return FloatingActionButton.small(
      heroTag: 'contact',
      tooltip: t.contactTitle,
      backgroundColor: c.primary,
      foregroundColor: Colors.white,
      shape: const CircleBorder(),
      elevation: 3,
      onPressed: () => openContact(context),
      child: const Icon(Icons.mail_rounded),
    );
  }
}
