// أسباب النزول: a surah's ayahs with what was narrated about why they were revealed, and its sources. From Tafsir Center
// (tool/make_learn.py); only the surahs that have some are listed.
import 'package:flutter/material.dart';

import '../../data/learn.dart';
import '../../data/library.dart';
import '../../data/tafsir.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../learn_ui.dart';
import '../theme.dart';
import '../widgets/common.dart';

class AsbabScreen extends StatelessWidget {
  const AsbabScreen({super.key});

  @override
  Widget build(BuildContext context) => LearnPage<List<List<Revelation>>>(
        title: (_) => AppLocalizations.of(context).asbabTitle,
        data: (context) => context.talqin.learn.asbab,
        body: (context, all) => _Asbab(all),
      );
}

class _Asbab extends StatefulWidget {
  final List<List<Revelation>> all;
  const _Asbab(this.all);

  @override
  State<_Asbab> createState() => _AsbabState();
}

class _AsbabState extends State<_Asbab> {
  late final _suras = [for (final (i, s) in widget.all.indexed) if (s.isNotEmpty) i + 1];
  late int _sura = _suras.first;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final index = indexOf(context);
    final entries = widget.all[_sura - 1];
    return MoreBelow(
      key: ValueKey(_sura), // another surah: from its top
      end: learnPadding(context).bottom,
      builder: (scroll) => ListView.builder(
        controller: scroll,
        padding: learnPadding(context),
        itemCount: entries.length + 2,
        itemBuilder: (context, i) {
          if (i == 0) {
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              LearnIntro(t.asbabNote),
              ChooseField<int>(
                name: t.mutSurah,
                icon: Icons.menu_book_rounded,
                items: _suras,
                value: _sura,
                label: (s) => '$s · ${context.surahName(s)} (${t.asbabCount(widget.all[s - 1].length)})',
                onChanged: (s) => setState(() => _sura = s),
              ),
              const SizedBox(height: 14),
            ]);
          }
          if (i > entries.length) return LearnCredit(t.tafsirSource);
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _Entry(key: ValueKey((_sura, i)), index: index, sura: _sura, entry: entries[i - 1]),
          );
        },
      ),
    );
  }
}

/// Ayahs, and what was narrated: its first lines, all of it with its sources when asked for.
class _Entry extends StatefulWidget {
  final QuranIndex index;
  final int sura;
  final Revelation entry;
  const _Entry({super.key, required this.index, required this.sura, required this.entry});

  @override
  State<_Entry> createState() => _EntryState();
}

class _EntryState extends State<_Entry> with AutomaticKeepAliveClientMixin {
  bool _open = false;

  @override
  bool get wantKeepAlive => _open; // read far down: not closed when it scrolls away

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final e = widget.entry;
    final words = ayahWords(widget.index, widget.sura, e.from, e.to);
    const most = 45; // a long run of ayahs: its first words
    final style = TextStyle(fontSize: 16.5, height: 1.9, color: c.text);
    final stories = <Widget>[];
    for (final (i, story) in e.stories.indexed) {
      final (bits, notes) = parseTafsir(story);
      if (i > 0) stories.add(Divider(color: c.line, thickness: 1, height: 25));
      stories.add(SizedBox(
        width: double.infinity,
        child: Text.rich(
          TextSpan(children: [
            for (final b in bits)
              switch (b) {
                Plain(:final text) => TextSpan(text: text),
                QuranQuote(:final text) => TextSpan(text: text, style: TextStyle(color: c.primaryText, fontWeight: FontWeight.w700)),
                NoteMark(:final n) => TextSpan(text: ' ($n)', style: TextStyle(fontSize: 12, color: c.soft)),
              },
          ]),
          textDirection: TextDirection.rtl,
          maxLines: _open ? null : 4,
          overflow: _open ? null : TextOverflow.ellipsis,
          style: style,
        ),
      ));
      if (!_open) break;
      for (final (n, note) in notes.indexed) {
        stories.add(Padding(
          padding: const EdgeInsets.only(top: 6),
          child: ArabicText('(${n + 1}) $note', style: TextStyle(fontSize: 12.5, height: 1.65, color: c.soft)),
        ));
      }
    }
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AyahsHead(index: widget.index, words: words, surah: false),
        QuranWords(index: widget.index, words: _open ? words : words.take(most).toList()),
        if (!_open && words.length > most) Text('…', style: TextStyle(color: c.faint)),
        Divider(color: c.line, thickness: 1, height: 17),
        ...stories,
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () {
              setState(() => _open = !_open);
              updateKeepAlive();
            },
            icon: Icon(_open ? Icons.expand_less_rounded : Icons.expand_more_rounded, size: 20),
            label: Text(_open ? t.learnLess : t.learnMore),
          ),
        ),
      ]),
    );
  }
}
