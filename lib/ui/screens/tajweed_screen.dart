// أحكام التجويد: published books on Warsh's rules by al-Azraq's way (the Shatibiyyah's), read in the app. The app writes
// no rules of its own.
import 'package:flutter/material.dart';

import '../../data/books.dart';
import '../../l10n/app_localizations.dart';
import '../learn_ui.dart';
import '../widgets/common.dart';

class TajweedScreen extends StatelessWidget {
  const TajweedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return LearnPage<bool>(
      title: (_) => t.tajweedTitle,
      actions: [AboutButton(t.tajweedNote)],
      data: (_) async => true,
      body: (context, _) => MoreBelow.list(padding: learnPadding(context), children: [
        if (inEnglish(context)) const LearnIntro(''),
        SectionLabel(t.learnAzraq),
        for (final b in [taii, rawd, nujum]) BookCard(b),
      ]),
    );
  }
}
