// المتون: the poems on Warsh, in their printed books (opened in the browser: the web's typed copies have mistakes), and
// the two on tajweed, read here (poem_screen.dart).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/learn.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../learn_ui.dart';
import '../links.dart';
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
        const BookCard(
            title: 'الدرر اللوامع في أصل مقرأ الإمام نافع', by: 'علي بن محمد ابن بري (ت 730هـ)', address: durarBook),
        const BookCard(
            title: 'فتح المعطي وغنية المقري في شرح مقدمة ورش المصري',
            by: 'محمد بن أحمد المتولي (ت 1313هـ)',
            address: warshPoemBook),
        SectionLabel(t.learnAsbahani),
        const BookCard(
            title: 'القول الأصدق في بيان ما خالف فيه الأصبهاني الأزرق', by: 'علي محمد الضباع', address: asbahaniBook),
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
