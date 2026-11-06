// Where to start: found from the recitation, or a surah and an ayah.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app.dart' show quranAddress;
import '../../data/settings.dart';
import '../../data/surah_names.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Arabic as people type it: no harakat, any alif the same, ta marbuta as ha, alif maqsura as ya.
String _plain(String s) => s
    .replaceAll(RegExp('[ؐ-ًؚ-ٰٟۖ-ۭـ]'), '')
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll('ة', 'ه')
    .replaceAll('ى', 'ي')
    .replaceAll(RegExp(r"[\s'\-]"), '')
    .toLowerCase();

class StartScreen extends StatefulWidget {
  final Mode? mode; // from a dashboard card: check mistakes or only follow; null: the Quran page's search
  const StartScreen({super.key, this.mode});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  String _query = '';

  /// To the Quran page at that word (null: found from the recitation), with the card's option.
  void _go(int? word) {
    final mode = widget.mode;
    if (mode != null) context.talqin.settings.checkMistakes = mode == Mode.memorize;
    context.go(quranAddress(word: word, auto: word == null));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final index = context.talqin.library.index!;
    final q = _plain(_query.replaceAllMapped(RegExp('[٠-٩]'), (m) => '${m[0]!.codeUnitAt(0) - 0x660}'));
    final n = int.tryParse(q);
    final page = n != null && n >= 1 && n <= index.pageCount ? n : null; // a number: that page too
    final surahs = [
      for (var s = 1; s <= index.surahCount; s++)
        if (q.isEmpty ||
            '$s' == q ||
            _plain(index.surahName(s)).contains(q) ||
            _plain(surahNameIn('en', s) ?? '').contains(q))
          s
    ];
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: widget.mode == null
              ? Text(t.searchSurah)
              : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t.startTitle),
                  Text(widget.mode == Mode.memorize ? t.modeMemorizeTitle : t.modeFollowTitle,
                      style: TextStyle(fontSize: 12.5, color: c.soft, fontWeight: FontWeight.w400)),
                ]),
        ),
        body: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            if (widget.mode != null)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              sliver: SliverToBoxAdapter(
                child: SoftCard(
                  onTap: () => _go(null),
                  borderColor: c.primary.withValues(alpha: 0.35),
                  child: Row(children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(15)),
                      child: Icon(Icons.auto_awesome_rounded, color: c.primary),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(t.startAuto, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: c.text)),
                        const SizedBox(height: 2),
                        Text(t.startAutoHelp, style: TextStyle(fontSize: 13, color: c.soft)),
                      ]),
                    ),
                    Icon(Icons.chevron_right_rounded, color: c.faint),
                  ]),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
              sliver: SliverToBoxAdapter(
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: t.searchHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                  ),
                ),
              ),
            ),
            if (page != null)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                sliver: SliverToBoxAdapter(child: _PageRow(page: page, onTap: () => _go(index.pageFirst[page - 1]))),
              ),
            if (surahs.isEmpty && page == null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: Text(t.noSurahFound, style: TextStyle(color: c.soft))),
              ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(12, 4, 12, 24 + MediaQuery.paddingOf(context).bottom),
              sliver: SliverList.builder(
                itemCount: surahs.length,
                itemBuilder: (context, i) => _SurahRow(
                  sura: surahs[i],
                  onTap: () => _chooseAyah(surahs[i]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _chooseAyah(int sura) async {
    final index = context.talqin.library.index!;
    final word = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: index.ayahCount(sura) > 30 ? 0.7 : 0.5,
        maxChildSize: 0.92,
        minChildSize: 0.35,
        builder: (context, scroll) => _AyahSheet(sura: sura, scroll: scroll),
      ),
    );
    if (word != null) _go(word);
  }
}

/// A page by its number: the surahs on it and its juz.
class _PageRow extends StatelessWidget {
  final int page;
  final VoidCallback onTap;
  const _PageRow({required this.page, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final index = context.talqin.library.index!;
    final first = index.pageFirst[page - 1], last = index.pageLast[page - 1];
    final suras = {for (var w = first; w <= last; w++) index.q.sura[w]};
    return SoftCard(
      onTap: onTap,
      borderColor: c.primary.withValues(alpha: 0.35),
      child: Row(children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(14)),
          child: Icon(Icons.auto_stories_rounded, color: c.primary, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.goToPage(page), style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: c.text)),
            const SizedBox(height: 2),
            Text('${suras.map(context.surahName).join(' · ')} · ${t.juzN(index.juzOf(first))}',
                maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: c.soft)),
          ]),
        ),
        Icon(Icons.chevron_right_rounded, color: c.faint),
      ]),
    );
  }
}

class _SurahRow extends StatelessWidget {
  final int sura;
  final VoidCallback onTap;
  const _SurahRow({required this.sura, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final index = context.talqin.library.index!;
    final arabic = index.surahName(sura);
    final name = context.surahName(sura);
    final page = index.pageJuz(sura, 1).$1;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        child: Row(children: [
          NumberBadge(sura, size: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: c.text, height: 1.35)),
              Text('${t.ayahCount(index.ayahCount(sura))} · ${t.pageN(page)}',
                  style: TextStyle(fontSize: 12.5, color: c.soft)),
            ]),
          ),
          if (name != arabic)
            Text(arabic, textDirection: TextDirection.rtl, style: TextStyle(fontSize: 15, color: c.primaryText, fontWeight: FontWeight.w700)),
        ]),
      ),
    );
  }
}

class _AyahSheet extends StatelessWidget {
  final int sura;
  final ScrollController scroll;
  const _AyahSheet({required this.sura, required this.scroll});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final index = context.talqin.library.index!;
    final n = index.ayahCount(sura);
    return CustomScrollView(controller: scroll, slivers: [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        sliver: SliverToBoxAdapter(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(t.surahName(context.surahName(sura)),
                textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: c.text)),
            const SizedBox(height: 2),
            Text(t.chooseAyah, textAlign: TextAlign.center, style: TextStyle(color: c.soft)),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => Navigator.pop(context, index.startWord(sura, 1)),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(t.fromStart),
            ),
          ]),
        ),
      ),
      SliverPadding(
        padding: EdgeInsets.fromLTRB(16, 4, 16, 24 + MediaQuery.paddingOf(context).bottom),
        sliver: SliverGrid.builder(
          gridDelegate:
              const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 64, mainAxisSpacing: 8, crossAxisSpacing: 8),
          itemCount: n,
          itemBuilder: (context, i) => Material(
            color: c.cardHigh,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => Navigator.pop(context, index.startWord(sura, i + 1)),
              child: Center(
                child: Text('${i + 1}', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: c.text)),
              ),
            ),
          ),
        ),
      ),
    ]);
  }
}
