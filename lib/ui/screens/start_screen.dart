// Where to start: a surah (from its first ayah) or a page; the search's microphone finds an ayah by reciting it (the
// find page). Reciting to have the place found is the find page's, not this one's: here the reader picks a place.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app.dart' show quranAddress;
import '../../data/settings.dart';
import '../../data/surah_names.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../mushaf/mushaf_page.dart' show juzHizb;
import '../theme.dart';
import '../tour.dart';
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

  /// To the Quran page at that word, with the card's option (the search: checking as the reader left it).
  void _go(int word) {
    final mode = widget.mode;
    if (mode != null) {
      context.talqin.settings.checkMistakes = mode == Mode.memorize; // the card chosen
    } else {
      context.talqin.checkAsTimeAllows();
    }
    context.go(quranAddress(word: word));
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
    return PageTour(
      id: 'index',
      steps: (context) => [TourStep('index.search', t.tourIndex, t.tourIndexText)],
      child: Backdrop(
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
          actions: const [HomeButton()],
        ),
        body: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
              sliver: SliverToBoxAdapter(
                child: TourSpot('index.search', child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: t.searchHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    // or find it by reciting it (the find page)
                    suffixIcon: IconButton(
                      tooltip: t.modeFindTitle,
                      onPressed: () => context.push('/find'),
                      icon: Icon(Icons.mic_rounded, color: c.primary),
                    ),
                  ),
                )),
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
                  onTap: () => _go(index.startWord(surahs[i], 1) ?? index.firstWord(surahs[i], 1)!), // from its first ayah
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

/// A page by its number: the surahs on it and its juz and hizb.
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
            Text('${suras.map(context.surahName).join(' · ')} · ${juzHizb(t, index, first)}',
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
    final page = index.pageOf(index.firstWord(sura, 1)!); // the Mushaf being read's page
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
              // its ayat as the Mushaf being read counts them (the Shathili's Kufan count)
              Text('${t.ayahCount((context.talqin.mushafs.reading ?? index).ayahCount(sura))} · ${t.pageN(page)}',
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
