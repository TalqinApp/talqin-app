// A poem (matn), a chapter at a time, its verses numbered in the whole poem. To memorize it: the second half of each
// verse hidden until tapped.
import 'package:flutter/material.dart';

import '../../data/learn.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../learn_ui.dart';
import '../theme.dart';
import '../widgets/common.dart';

class PoemScreen extends StatelessWidget {
  final String id;
  const PoemScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context) => LearnPage<Poem>(
        title: (p) => p?.title ?? AppLocalizations.of(context).mutunTitle,
        data: (context) async {
          final all = await context.talqin.learn.poems;
          return all.firstWhere((p) => p.id == id, orElse: () => all.first);
        },
        body: (context, p) => _Poem(p),
      );
}

class _Poem extends StatefulWidget {
  final Poem poem;
  const _Poem(this.poem);

  @override
  State<_Poem> createState() => _PoemState();
}

class _PoemState extends State<_Poem> {
  int _chapter = 0;
  bool _hide = false;
  final _shown = <int>{}; // the verses shown again, by their numbers

  void _go(int chapter) => setState(() {
        _chapter = chapter;
        _shown.clear();
      });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final p = widget.poem, chapter = p.chapters[_chapter];
    return MoreBelow.list(
      key: ValueKey(_chapter), // another chapter: from its top
      padding: learnPadding(context),
      children: [
        ArabicText(p.by, style: TextStyle(fontSize: 13.5, color: c.soft, height: 1.6)),
        const SizedBox(height: 10),
        if (p.chapters.length > 1)
          ChooseField<int>(
            name: t.mutunChapter,
            icon: Icons.list_rounded,
            items: [for (var i = 0; i < p.chapters.length; i++) i],
            value: _chapter,
            label: (i) => '${i + 1} · ${p.chapters[i].title.isEmpty ? p.title : p.chapters[i].title} (${t.mutunVerses(p.chapters[i].verses.length)})',
            onChanged: _go,
          ),
        SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          title: Text(t.mutunHide, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: c.text)),
          subtitle: Text(t.mutunHideHelp, style: TextStyle(fontSize: 12.5, color: c.soft)),
          value: _hide,
          onChanged: (v) => setState(() {
            _hide = v;
            _shown.clear();
          }),
        ),
        const SizedBox(height: 4),
        SoftCard(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (final (i, v) in chapter.verses.indexed) ...[
              if (i > 0) Divider(color: c.line, thickness: 1, height: 1),
              InkWell(
                onTap: !_hide
                    ? null
                    : () => setState(() {
                          final n = chapter.first + i;
                          if (!_shown.remove(n)) _shown.add(n);
                        }),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
                  child: VerseLines(v, number: chapter.first + i, hidden: _hide && !_shown.contains(chapter.first + i)),
                ),
              ),
            ],
          ]),
        ),
        if (_chapter + 1 < p.chapters.length)
          NextButton(t.mutunNext(p.chapters[_chapter + 1].title), onTap: () => _go(_chapter + 1)),
        LearnCredit(t.mutunCredit),
      ],
    );
  }
}
