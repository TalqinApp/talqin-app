// أحكام التجويد: published books on Warsh's rules, opened in the browser: al-Azraq's way first, then al-Asbahani's. The
// app writes no rules of its own.
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../learn_ui.dart';
import '../links.dart';
import '../widgets/common.dart';

class TajweedScreen extends StatelessWidget {
  const TajweedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return LearnPage<bool>(
      title: (_) => t.tajweedTitle,
      data: (_) async => true,
      body: (context, _) => MoreBelow.list(padding: learnPadding(context), children: [
        LearnIntro(t.tajweedNote),
        SectionLabel(t.learnAzraq),
        const BookCard(
            title: 'أحكام التجويد للمبتدئين برواية ورش عن نافع من طريق الشاطبية',
            by: 'يوسف عبد الدائم',
            address: beginnersBook),
        const BookCard(
            title: 'النجوم الطوالع على الدرر اللوامع في أصل مقرأ الإمام نافع',
            by: 'إبراهيم المارغني (ت 1349هـ)',
            address: nujumBook),
        SectionLabel(t.learnAsbahani),
        const BookCard(
            title: 'القول الأصدق في بيان ما خالف فيه الأصبهاني الأزرق', by: 'علي محمد الضباع', address: asbahaniBook),
      ]),
    );
  }
}
