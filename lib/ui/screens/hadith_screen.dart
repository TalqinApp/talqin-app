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
        SectionLabel(t.hadithChoose),
        for (var i = 0; i < widget.all.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (var k = i; k < i + 2; k++) ...[
                if (k > i) const SizedBox(width: 10),
                Expanded(
                  child: k < widget.all.length
                      ? _ChapterTile(widget.all[k], chosen: k == _chapter, onTap: () => setState(() => _chapter = k))
                      : const SizedBox.shrink(),
                ),
              ],
            ]),
          ),
        ],
        SectionLabel(english ? chapter.english : chapter.title),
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

/// A chapter to choose: its name and how many hadiths it has; the chosen one green, with a tick.
class _ChapterTile extends StatelessWidget {
  final HadithChapter chapter;
  final bool chosen;
  final VoidCallback onTap;
  const _ChapterTile(this.chapter, {required this.chosen, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return Semantics(
      selected: chosen,
      button: true,
      child: SoftCard(
        onTap: onTap,
        color: chosen ? c.primarySoft : null,
        borderColor: chosen ? c.primary : null,
        padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
        child: Row(children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(inEnglish(context) ? chapter.english : chapter.title,
                    style: TextStyle(
                        fontSize: 14.5, height: 1.4, fontWeight: FontWeight.w700, color: chosen ? c.primaryText : c.text)),
                const SizedBox(height: 2),
                Text(t.hadithCount(chapter.items.length), style: TextStyle(fontSize: 12.5, color: c.soft)),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Icon(chosen ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
              size: 22, color: chosen ? c.primary : c.faint),
        ]),
      ),
    );
  }
}
