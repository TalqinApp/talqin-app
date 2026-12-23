// What the reader memorized, on the statistics page: a square for each juz, filled by what is memorized of it (firm, memorized
// lately, to review: each its colour); a tap on one shows its surahs so, and a button to the review page when some of
// it is to review. Nothing memorized: none.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/hifz.dart';
import '../data/stats.dart' show dayOf;
import '../l10n/app_localizations.dart';
import '../services.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/sheet.dart';

class HifzMap extends StatelessWidget {
  const HifzMap({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.talqin;
    // listened to here: const in its parent, it is not built again with it
    return ListenableBuilder(listenable: Listenable.merge([s.plans, s.library]), builder: (context, _) => _build(context));
  }

  Widget _build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    final text = s.library.index;
    if (text == null) return const SizedBox.shrink();
    final f = s.plans.firmness(text, dayOf(DateTime.now()));
    if (f.all.isEmpty) return const SizedBox.shrink();
    // the ayahs counted as the Mushaf read numbers them (its plans say them so)
    final map = hifzMap(text, f.all, fresh: f.fresh, weak: f.weak, count: s.mushafs.reading);
    // its name above it, as the page's other parts
    return Column(key: const ValueKey('hifzMap'), crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionLabel(t.mapTitle),
      SoftCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(t.mapHelp, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.45)),
        const SizedBox(height: 12),
        // six a row, the first juz first (as the page reads)
        for (var row = 0; row < 5; row++)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(children: [
              for (var col = 0; col < 6; col++) ...[
                if (col > 0) const SizedBox(width: 6),
                Expanded(
                  child: _JuzTile(
                    juz: row * 6 + col + 1,
                    share: map.juzs[row * 6 + col],
                    onTap: () => _showJuz(context, row * 6 + col + 1, map.surahs[row * 6 + col + 1] ?? const [], f.today),
                  ),
                ),
              ],
            ]),
          ),
        const SizedBox(height: 4),
        const _Legend(),
      ]),
      ),
    ]);
  }

  /// A juz's surahs (those of it in it), each with what is memorized of it; one on today's review ([today]): a button
  /// to the review page (one recited with peeks is to review too, but from the next day: not there yet).
  void _showJuz(BuildContext context, int juz, List<(int, HifzShare)> surahs, Map<int, Set<int>> today) {
    final t = AppLocalizations.of(context);
    final weak = surahs.any((x) => x.$2.weak > 0 && (today[x.$1]?.isNotEmpty ?? false));
    // the sheet opened at the first surah memorized (juz 30: its last surahs, below the others)
    final firstKept = surahs.where((x) => x.$2.ayahsMemorized > 0).firstOrNull?.$1;
    showSheet<void>(context, builder: (context) {
      final c = context.colors;
      return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Flexible(
          child: MoreBelow(
            inSheet: true,
            builder: (scroll) => SingleChildScrollView(
              controller: scroll,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(t.juzN(juz),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.text)),
                const SizedBox(height: 12),
                for (final (sura, share) in surahs)
                  _InView(
                    on: sura == firstKept && sura != surahs.first.$1,
                    child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Row(children: [
                        Expanded(
                          child: Text(t.surahName(context.surahName(sura)),
                              style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: c.text)),
                        ),
                        Text(share.ayahsMemorized == 0 ? t.mapNone : t.wirdOfAyahs('${share.ayahsMemorized}', share.ayahs),
                            style: TextStyle(fontSize: 12.5, color: c.soft)),
                      ]),
                      const SizedBox(height: 6),
                      _ShareBar(share: share, height: 8),
                    ]),
                    ),
                  ),
                const _Legend(),
              ]),
            ),
          ),
        ),
        if (weak)
          Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 20, 16 + MediaQuery.paddingOf(context).bottom),
            child: SizedBox(
              height: 52,
              child: FilledButton.icon(
                key: const ValueKey('mapReview'),
                onPressed: () {
                  Navigator.pop(context);
                  context.push('/review');
                },
                icon: const Icon(Icons.replay_rounded),
                label: Text(t.mapReviewNow),
              ),
            ),
          )
        else
          SizedBox(height: 16 + MediaQuery.paddingOf(context).bottom),
      ]);
    });
  }
}

/// A juz's square: its number, and a bar of what is memorized of it.
class _JuzTile extends StatelessWidget {
  final int juz;
  final HifzShare share;
  final VoidCallback onTap;
  const _JuzTile({required this.juz, required this.share, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final some = share.memorized > 0;
    return Material(
      color: some ? c.primarySoft : c.card,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10), side: BorderSide(color: some ? c.primary.withValues(alpha: 0.4) : c.line)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey('juz$juz'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 7, 6, 7),
          child: Column(children: [
            Text('$juz',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: some ? c.primaryText : c.faint)),
            const SizedBox(height: 5),
            _ShareBar(share: share, height: 5),
          ]),
        ),
      ),
    );
  }
}

/// What is memorized of a stretch, in a bar: firm, memorized lately, to review, then the rest.
class _ShareBar extends StatelessWidget {
  final HifzShare share;
  final double height;
  const _ShareBar({required this.share, required this.height});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final all = share.all == 0 ? 1 : share.all;
    final parts = [
      (share.firm, c.primary),
      (share.fresh, c.primary.withValues(alpha: 0.45)),
      (share.weak, Palette.amber400),
      (all - share.memorized, c.line),
    ];
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: SizedBox(
        height: height,
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final (n, colour) in parts)
            if (n > 0) Expanded(flex: n, child: ColoredBox(color: colour)),
        ]),
      ),
    );
  }
}

/// The bars' colours, said.
class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    Widget one(Color colour, String label) => Row(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 10, height: 10, decoration: BoxDecoration(color: colour, shape: BoxShape.circle)),
          const SizedBox(width: 5),
          Text(label, style: TextStyle(fontSize: 12, color: c.soft)),
        ]);
    return Wrap(spacing: 14, runSpacing: 4, alignment: WrapAlignment.center, children: [
      one(c.primary, t.mapFirm),
      one(c.primary.withValues(alpha: 0.45), t.mapFresh),
      one(Palette.amber400, t.mapWeak),
    ]);
  }
}

/// [child], brought into view once shown when [on] (near the top: the surahs before it above).
class _InView extends StatefulWidget {
  final bool on;
  final Widget child;
  const _InView({required this.on, required this.child});

  @override
  State<_InView> createState() => _InViewState();
}

class _InViewState extends State<_InView> {
  @override
  void initState() {
    super.initState();
    if (!widget.on) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Scrollable.ensureVisible(context, alignment: 0.15);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
