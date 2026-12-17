// الأحاديث: chosen hadiths in four chapters (the Quran's virtue, its surahs', the manners of reciting it, al-Nawawi's
// forty); a tap opens one with its explanation (hadith_page_screen.dart). From HadeethEnc.com (tool/make_hadith.py).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/learn.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../learn_ui.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// [h] in the app's language; in Arabic when the encyclopedia has no translation of it.
HadithText hadithText(BuildContext context, Hadith h) => inEnglish(context) ? h.english ?? h.arabic : h.arabic;

class HadithScreen extends StatelessWidget {
  const HadithScreen({super.key});

  @override
  Widget build(BuildContext context) => LearnPage<List<HadithChapter>>(
        title: (_) => AppLocalizations.of(context).hadithTitle,
        data: (context) => context.talqin.learn.hadiths,
        body: (context, all) => _Chapters(all),
      );
}

class _Chapters extends StatefulWidget {
  final List<HadithChapter> all;
  const _Chapters(this.all);

  @override
  State<_Chapters> createState() => _ChaptersState();
}

class _ChaptersState extends State<_Chapters> {
  int _chapter = 0;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final english = inEnglish(context);
    final chapter = widget.all[_chapter];
    return MoreBelow.list(
      key: ValueKey(_chapter),
      padding: learnPadding(context),
      children: [
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final (i, x) in widget.all.indexed)
            ChoiceChip(
              label: Text(english ? x.english : x.title),
              selected: i == _chapter,
              showCheckmark: false,
              onSelected: (_) => setState(() => _chapter = i),
            ),
        ]),
        const SizedBox(height: 12),
        SoftCard(
          padding: EdgeInsets.zero,
          child: Column(children: [
            for (final (i, h) in chapter.items.indexed) ...[
              if (i > 0) Divider(color: c.line, thickness: 1, height: 1),
              InkWell(
                onTap: () => context.push('/hadith/${h.id}'),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: DashRow(
                    leading: SizedBox(
                      width: 26,
                      child: Text('${i + 1}',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: c.primaryText)),
                    ),
                    title: hadithText(context, h).title,
                    subtitle: Text(hadithText(context, h).by, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ),
              ),
            ],
          ]),
        ),
        LearnCredit(t.hadithCredit),
      ],
    );
  }
}
