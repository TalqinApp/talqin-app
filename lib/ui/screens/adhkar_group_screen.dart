// The adhkar of one time or occasion: each with how many times it is said and its hadiths, to be read whole. A
// tap on one counts it; said as many times as it should be, it is marked and the page goes on to the next. How far the
// reader is stays while the app is open (learn.dart).
import 'package:flutter/material.dart';

import '../../data/learn.dart';
import '../../l10n/app_localizations.dart';
import '../../recite/haptics.dart';
import '../../services.dart';
import '../learn_ui.dart';
import '../theme.dart';
import '../tour.dart';
import '../widgets/common.dart';

class AdhkarGroupScreen extends StatelessWidget {
  final String id;
  const AdhkarGroupScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return LearnPage<AdhkarGroup>(
      title: (g) => g == null ? t.adhkarTitle : (inEnglish(context) ? g.english : g.title),
      data: (context) async {
        final all = await context.talqin.learn.adhkar;
        return all.firstWhere((g) => g.id == id, orElse: () => all.first);
      },
      body: (context, g) => _Group(g),
    );
  }
}

class _Group extends StatefulWidget {
  final AdhkarGroup group;
  const _Group(this.group);

  @override
  State<_Group> createState() => _GroupState();
}

class _GroupState extends State<_Group> {
  late final AdhkarCounts _counts = context.talqin.learn.counts;
  late List<int> _said = _counts.open(widget.group);
  late final _cards = [for (final _ in widget.group.items) GlobalKey()];

  bool _done(int i) => _said[i] >= widget.group.items[i].times;

  void _say(int i) {
    if (_done(i)) return;
    setState(() => _said[i]++);
    if (context.talqin.settings.haptics) buzz(_done(i) ? Buzz.medium : Buzz.tick);
    if (!_done(i) || !widget.group.inOrder) return;
    // on to the next one, its top at the top of the page
    final next = [for (var k = i + 1; k < _said.length; k++) if (!_done(k)) k].firstOrNull;
    final card = next == null ? null : _cards[next].currentContext;
    if (card != null) {
      Scrollable.ensureVisible(card, duration: const Duration(milliseconds: 350), curve: Curves.easeInOutCubic, alignment: 0.02);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final g = widget.group;
    final done = [for (var i = 0; i < _said.length; i++) if (_done(i)) i].length;
    final counted = g.inOrder || g.items.any((d) => d.times > 1);
    // its walk (one step): counting by tapping, where there is counting
    return PageTour(
      id: 'adhkar',
      steps: (context) => counted ? [TourStep('adhkar.card', t.tourAdhkar, t.tourAdhkarText)] : const [],
      child: Column(children: [
      if (g.inOrder)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 2, 12, 6),
          child: Row(children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: LinearProgressIndicator(value: done / g.items.length, minHeight: 6, backgroundColor: c.line),
              ),
            ),
            const SizedBox(width: 12),
            Text(t.adhkarSaid(done, g.items.length), style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: c.soft)),
            IconButton(
              tooltip: t.adhkarAgain,
              visualDensity: VisualDensity.compact,
              onPressed: _said.every((n) => n == 0) ? null : () => setState(() => _said = _counts.again(g)),
              icon: const Icon(Icons.replay_rounded, size: 20),
            ),
          ]),
        ),
      Expanded(
        child: MoreBelow(
          end: learnPadding(context).bottom,
          // all laid out (17 at most): the page goes to the next one wherever it is
          builder: (scroll) => SingleChildScrollView(
            controller: scroll,
            padding: learnPadding(context),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (counted || inEnglish(context)) LearnIntro(counted ? t.adhkarTap : ''),
              for (final (i, d) in g.items.indexed) ...[
                TourSpot(i == 0 ? 'adhkar.card' : 'adhkar.other', child: _DhikrCard(
                  key: _cards[i],
                  dhikr: d,
                  said: _said[i],
                  counted: g.inOrder || d.times > 1,
                  onTap: () => _say(i),
                )),
                const SizedBox(height: 10),
              ],
              if (g.inOrder && done == g.items.length) ...[
                const SizedBox(height: 4),
                Note(kind: NoteKind.success, child: Text(t.adhkarAllSaid)),
              ],
              LearnCredit(t.adhkarCredit),
            ]),
          ),
        ),
      ),
    ]),
    );
  }
}

class _DhikrCard extends StatefulWidget {
  final Dhikr dhikr;
  final int said;
  final bool counted; // a tap counts it
  final VoidCallback onTap;
  const _DhikrCard({super.key, required this.dhikr, required this.said, required this.counted, required this.onTap});

  @override
  State<_DhikrCard> createState() => _DhikrCardState();
}

class _DhikrCardState extends State<_DhikrCard> {
  bool _open = false; // its hadiths shown whole

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final d = widget.dhikr, counted = widget.counted;
    final done = counted && widget.said >= d.times;
    return SoftCard(
      onTap: counted && !done ? widget.onTap : null,
      color: done ? c.primarySoft : null,
      borderColor: done ? c.primary.withValues(alpha: 0.35) : null,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (d.note.isNotEmpty) ...[
          ArabicText(d.note, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.primaryText, height: 1.5)),
          const SizedBox(height: 4),
        ],
        if (d.text.isNotEmpty) ArabicText(d.text, style: TextStyle(fontSize: 19, height: 1.95, color: c.text)),
        for (final q in d.quran) _Passage(q),
        const SizedBox(height: 6),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ArabicText([for (final h in d.hadiths) h.$1].join('، '), style: TextStyle(fontSize: 12, color: c.faint, height: 1.6)),
              TextButton.icon(
                onPressed: () => setState(() => _open = !_open),
                style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4), visualDensity: VisualDensity.compact),
                icon: Icon(_open ? Icons.expand_less_rounded : Icons.expand_more_rounded, size: 20),
                label: Text(t.adhkarHadith),
              ),
            ]),
          ),
          if (counted) ...[const SizedBox(width: 12), _Counter(said: widget.said, times: d.times)],
        ]),
        if (_open)
          for (final (source, text) in d.hadiths) ...[
            const SizedBox(height: 6),
            ArabicText(source, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: c.primaryText, height: 1.6)),
            ArabicText(text, style: TextStyle(fontSize: 14.5, color: c.soft, height: 1.8)),
          ],
      ]),
    );
  }
}

/// How many times it was said, of how many; a check once done.
class _Counter extends StatelessWidget {
  final int said, times;
  const _Counter({required this.said, required this.times});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final done = said >= times;
    return Semantics(
      label: '${t.adhkarTimes(times)} · $said / $times',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: 54,
        child: Stack(alignment: Alignment.center, children: [
          SizedBox.square(
            dimension: 50,
            child: CircularProgressIndicator(
                value: said / times, strokeWidth: 3.5, strokeCap: StrokeCap.round, color: c.primary, backgroundColor: c.line),
          ),
          if (done)
            Icon(Icons.check_rounded, color: c.primary, size: 26)
          else
            Padding(
              padding: const EdgeInsets.all(7),
              child: FittedBox(
                child: Text(said == 0 ? '×$times' : '$said/$times',
                    textDirection: TextDirection.ltr,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.primaryText, height: 1.2)),
              ),
            ),
        ]),
      ),
    );
  }
}

/// A passage of the Quran in the app's own (Warsh) text: a whole surah with its basmala over it.
class _Passage extends StatelessWidget {
  final Passage passage;
  const _Passage(this.passage);

  @override
  Widget build(BuildContext context) {
    final index = indexOf(context);
    final p = passage;
    final whole = p.from == 1 && p.to == index.text.ayahCount(p.sura);
    final basmala = whole ? ayahWords(index, p.sura, 0, 0) : const <int>[];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (basmala.isNotEmpty) QuranWords(index: index, words: basmala, size: 19, align: TextAlign.center, numbers: false),
      QuranWords(index: index, words: ayahWords(index, p.sura, p.from, p.to).skip(p.skip).toList()),
      const SizedBox(height: 6),
    ]);
  }
}
