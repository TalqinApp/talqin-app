// One hadith: its words, who narrated it and its grade, its explanation and what it teaches; the next one at the end.
// Its words can be selected and copied.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/learn.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../learn_ui.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'hadith_screen.dart' show hadithText;

class HadithPageScreen extends StatelessWidget {
  final int id;
  const HadithPageScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return LearnPage<(HadithChapter, int)>(
      title: (d) => d == null ? t.hadithTitle : (inEnglish(context) ? d.$1.english : d.$1.title),
      data: (context) async {
        final all = await context.talqin.learn.hadiths;
        for (final c in all) {
          final i = c.items.indexWhere((h) => h.id == id);
          if (i >= 0) return (c, i);
        }
        return (all.first, 0);
      },
      body: (context, d) {
        final (chapter, i) = d;
        final hadith = chapter.items[i], h = hadithText(context, hadith);
        final c = context.colors;
        final english = inEnglish(context);
        final body = TextStyle(fontSize: 16, height: 1.85, color: c.text);
        Widget heading(String text) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(text, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.primaryText)),
            );
        return SelectionArea(
          child: MoreBelow.list(padding: learnPadding(context), children: [
            if (english && hadith.english == null) const LearnIntro(''),
            Directionality(
              textDirection: english && hadith.english != null ? TextDirection.ltr : TextDirection.rtl,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(h.title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: c.text, height: 1.6)),
                const SizedBox(height: 10),
                SoftCard(
                  color: c.primarySoft,
                  borderColor: c.primary.withValues(alpha: 0.25),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Text(h.text, style: TextStyle(fontSize: 18.5, height: 1.95, color: c.text)),
                    const SizedBox(height: 10),
                    Text('${h.by} · ${h.grade}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.primaryText)),
                  ]),
                ),
                const SizedBox(height: 12),
                SoftCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    heading(t.hadithExplain),
                    Text(h.explanation, style: body),
                  ]),
                ),
                const SizedBox(height: 12),
                if (h.lessons.isNotEmpty)
                  SoftCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      heading(t.hadithLessons),
                      for (final x in h.lessons)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Padding(
                              padding: const EdgeInsetsDirectional.only(top: 11, end: 10),
                              child: StatusDot(color: c.primary),
                            ),
                            Expanded(child: Text(x, style: body.copyWith(fontSize: 15))),
                          ]),
                        ),
                    ]),
                  ),
              ]),
            ),
            if (i + 1 < chapter.items.length)
              NextButton(t.hadithNext, onTap: () => context.pushReplacement('/hadith/${chapter.items[i + 1].id}')),
            LearnCredit(t.hadithCredit),
          ]),
        );
      },
    );
  }
}
