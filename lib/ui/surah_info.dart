// A surah's introduction: its names, Makki or Madani, its goal and its virtues, from Tafsir Center
// (tool/make_surah_intro.py): in a sheet from the surah's name (the Quran page's and the lesson's bar, never while
// reciting), and on its own page among the learn part's (/surahs).
import 'package:flutter/material.dart';

import '../data/learn.dart';
import '../data/tafsir.dart';
import '../l10n/app_localizations.dart';
import '../services.dart';
import 'learn_ui.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/sheet.dart';

/// The introduction of [suras]' first, in a sheet; the others a tap away (a page with more than one surah).
Future<void> showSurahInfo(BuildContext context, List<int> suras) =>
    showSheet<void>(context, builder: (_) => _InfoSheet(suras.toSet().toList()));

class _InfoSheet extends StatefulWidget {
  final List<int> suras;
  const _InfoSheet(this.suras);

  @override
  State<_InfoSheet> createState() => _InfoSheetState();
}

class _InfoSheetState extends State<_InfoSheet> {
  late int _sura = widget.suras.first;
  late final Future<List<SurahIntro>> _all = context.talqin.learn.surahs;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return SizedBox(
      height: double.infinity, // the whole screen, as the tafsir's
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(children: [
            const SizedBox(width: 48),
            Expanded(
              child: Text(t.surahName(context.surahName(_sura)),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.text)),
            ),
            IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded)),
          ]),
        ),
        // the page's other surahs
        if (widget.suras.length > 1)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Wrap(spacing: 8, runSpacing: 6, alignment: WrapAlignment.center, children: [
              for (final s in widget.suras)
                ChoiceChip(
                  key: ValueKey('infoSura$s'),
                  label: Text(context.surahName(s)),
                  selected: s == _sura,
                  onSelected: (_) => setState(() => _sura = s),
                ),
            ]),
          ),
        Expanded(
          child: FutureBuilder<List<SurahIntro>>(
            future: _all,
            builder: (context, got) {
              final all = got.data;
              if (all == null) return const Center(child: LoadingDot(size: 12));
              return MoreBelow(
                key: ValueKey(_sura), // another surah: from its top
                inSheet: true,
                builder: (scroll) => SingleChildScrollView(
                  controller: scroll,
                  padding: EdgeInsets.fromLTRB(16, 4, 16, 20 + MediaQuery.paddingOf(context).bottom),
                  child: SurahInfoView(key: ValueKey(_sura), intro: all[_sura - 1]),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }
}

/// التعريف بالسور: a surah chosen, its introduction.
class SurahInfoScreen extends StatelessWidget {
  final int sura;
  const SurahInfoScreen({super.key, this.sura = 1});

  @override
  Widget build(BuildContext context) => LearnPage<List<SurahIntro>>(
        title: (_) => AppLocalizations.of(context).surahInfoTitle,
        actions: [AboutButton(AppLocalizations.of(context).surahInfoNote)],
        data: (context) => context.talqin.learn.surahs,
        body: (context, all) => _InfoPage(all, sura),
      );
}

class _InfoPage extends StatefulWidget {
  final List<SurahIntro> all;
  final int first;
  const _InfoPage(this.all, this.first);

  @override
  State<_InfoPage> createState() => _InfoPageState();
}

class _InfoPageState extends State<_InfoPage> {
  late int _sura = widget.first.clamp(1, 114);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return MoreBelow(
      key: ValueKey(_sura),
      end: learnPadding(context).bottom,
      builder: (scroll) => SingleChildScrollView(
        controller: scroll,
        padding: learnPadding(context),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (inEnglish(context)) const LearnIntro(''),
          ChooseField<int>(
            name: t.mutSurah,
            icon: Icons.menu_book_rounded,
            items: [for (var s = 1; s <= 114; s++) s],
            value: _sura,
            label: (s) => '$s · ${context.surahName(s)}',
            onChanged: (s) => setState(() => _sura = s),
          ),
          const SizedBox(height: 14),
          SurahInfoView(key: ValueKey(_sura), intro: widget.all[_sura - 1]),
        ]),
      ),
    );
  }
}

/// A surah's introduction, every part as the source has it; its source at the end.
class SurahInfoView extends StatelessWidget {
  final SurahIntro intro;
  const SurahInfoView({super.key, required this.intro});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final i = intro;
    Widget head(String text) => Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 8),
          child: Text(text, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: c.primaryText)),
        );
    Widget tag(String text) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: c.cardHigh, borderRadius: BorderRadius.circular(99)),
          child: Text(text, style: TextStyle(fontSize: 13, color: c.soft)),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Wrap(spacing: 8, runSpacing: 6, children: [
        tag(i.makki ? t.surahInfoMakki : t.surahInfoMadani),
        tag(t.surahInfoOrder(i.order)),
      ]),
      head(t.surahInfoGoal),
      Container(
        key: const ValueKey('infoGoal'),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(16)),
        child: _Text(i.goal, size: 17, weight: FontWeight.w600),
      ),
      if (i.names.isNotEmpty) ...[
        head(t.surahInfoNames),
        for (final (label, names) in i.names)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              ArabicText(label, style: TextStyle(fontSize: 13, color: c.soft)),
              const SizedBox(height: 2),
              _Text(names),
            ]),
          ),
      ],
      if (i.virtues.isNotEmpty) ...[
        head(t.surahInfoVirtues),
        for (final g in i.virtues) ...[
          _Group(g),
          const SizedBox(height: 10),
        ],
      ],
      LearnCredit('${t.tafsirSource}\n${t.surahInfoHadiths}'),
    ]);
  }
}

/// A heading of the virtues, its first hadith, the others when asked for.
class _Group extends StatefulWidget {
  final VirtueGroup group;
  const _Group(this.group);

  @override
  State<_Group> createState() => _GroupState();
}

class _GroupState extends State<_Group> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final g = widget.group;
    final shown = _open ? g.hadiths : g.hadiths.take(1);
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _Text(g.title, size: 15.5, weight: FontWeight.w700),
        for (final (n, h) in shown.indexed) ...[
          if (n > 0) Divider(color: c.line, thickness: 1, height: 21) else const SizedBox(height: 6),
          // its number in the study (its grades refer to the others by them)
          _Text(h.text, number: h.n),
          const SizedBox(height: 4),
          ArabicText(
            switch (h.by) {
              'both' => t.surahInfoBoth,
              'bukhari' => t.surahInfoBukhari,
              'muslim' => t.surahInfoMuslim,
              _ => t.surahInfoGrade(h.grade ?? ''),
            },
            style: TextStyle(fontSize: 12.5, height: 1.6, color: c.soft),
          ),
        ],
        if (g.hadiths.length > 1)
          MoreButton(
              open: _open,
              label: t.surahInfoMore(g.hadiths.length - 1),
              onTap: () => setState(() => _open = !_open)),
        if (g.hadiths.length == 1) const SizedBox(height: 4),
      ]),
    );
  }
}

/// Arabic text with its Quran quotes ({...}) in the Mushaf's letters.
class _Text extends StatelessWidget {
  final String text;
  final double size;
  final FontWeight? weight;
  final int? number;
  const _Text(this.text, {this.size = 16, this.weight, this.number});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bits, _) = parseTafsir(text);
    return SizedBox(
      width: double.infinity,
      child: Text.rich(
        TextSpan(children: [
          if (number != null) TextSpan(text: '[$number] ', style: TextStyle(fontSize: 12.5, color: c.soft)),
          for (final b in bits)
            switch (b) {
              Plain(:final text) => TextSpan(text: text),
              QuranQuote(:final text) => quranQuote(text, color: c.primaryText, size: size, height: 1.9),
              NoteMark() => const TextSpan(),
            },
        ]),
        textDirection: TextDirection.rtl,
        style: TextStyle(fontSize: size, height: 1.9, color: c.text, fontWeight: weight),
      ),
    );
  }
}
