// المتون: the poem on Warsh, in its edited book (the web's typed copies have mistakes; its explanation, al-Nujum, is
// with the tajweed books), and the two on tajweed, read here (poem_screen.dart).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/books.dart';
import '../../data/learn.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../learn_ui.dart';
import '../theme.dart';
import '../widgets/common.dart';

class MutunScreen extends StatelessWidget {
  const MutunScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return LearnPage<List<Poem>>(
      title: (_) => t.mutunTitle,
      data: (context) => context.talqin.learn.poems,
      body: (context, all) => MoreBelow.list(padding: learnPadding(context), children: [
        if (inEnglish(context)) const LearnIntro(''),
        SectionLabel(t.learnAzraq),
        BookCard(durar),
        SectionLabel(t.mutunAll),
        for (final p in all) ...[
          SoftCard(
            onTap: () => context.push('/mutun/${p.id}'),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              ArabicText(p.title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: c.text, height: 1.5)),
              ArabicText(p.by, style: TextStyle(fontSize: 13, color: c.soft, height: 1.6)),
              const SizedBox(height: 4),
              Text(t.mutunVerses(p.count), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: c.faint)),
            ]),
          ),
          const SizedBox(height: 10),
        ],
        LearnCredit(t.mutunCredit),
      ]),
    );
  }
}
