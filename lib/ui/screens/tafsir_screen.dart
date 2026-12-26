// التفسير: a surah's ayahs, from the one chosen, each with its tafsir under it: the same tafsirs as an ayah's sheet
// (tafsir_sheet.dart), the one chosen kept for both. Ayahs that are one in the Hafs count, as the tafsirs are numbered,
// are together in one card. A long tafsir: its first lines, the rest when asked for.
import 'package:flutter/material.dart';

import '../../data/library.dart';
import '../../data/tafsir.dart';
import '../../l10n/app_localizations.dart';
import '../../recite/listen.dart' show ReciterPlayer;
import '../../services.dart';
import '../learn_ui.dart';
import '../tafsir_sheet.dart';
import '../theme.dart';
import '../widgets/common.dart';

class TafsirScreen extends StatelessWidget {
  final int sura, ayah; // where it opens
  const TafsirScreen({super.key, this.sura = 1, this.ayah = 1});

  @override
  Widget build(BuildContext context) => LearnPage<bool>(
        title: (_) => AppLocalizations.of(context).tafsirTitle,
        data: (_) async => true,
        body: (_, _) => _Tafsir(sura: sura, ayah: ayah),
      );
}

typedef _Group = ({List<int> ayahs, List<TafsirPart> parts});

class _Tafsir extends StatefulWidget {
  final int sura, ayah;
  const _Tafsir({required this.sura, required this.ayah});

  @override
  State<_Tafsir> createState() => _TafsirState();
}

class _TafsirState extends State<_Tafsir> {
  late final s = context.talqin;
  late final index = indexOf(context);
  late int _sura = widget.sura.clamp(1, 114); // the surah, and the ayah the list starts at
  late int _from = widget.ayah.clamp(1, index.ayahCount(_sura));
  late Future<List<_Group>> _groups = _load();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// The surah's ayahs, each with its tafsir (two that are one Hafs ayah: together).
  Future<List<_Group>> _load() async {
    final sura = _sura, count = index.ayahCount(sura), id = s.settings.tafsir;
    final riwayah = index.counted ? 'hafs' : s.library.riwayah;
    final out = <_Group>[];
    for (var a = sura == 1 && index.firstWord(1, 0) != null ? 0 : 1; a <= count;) {
      final hafs = await s.tafsirs.hafsOf(riwayah, sura, a, count: count);
      out.add((ayahs: hafs.warsh, parts: await s.tafsirs.explain(id, hafs.sura, hafs.ayahs)));
      a = hafs.warsh.last + 1;
    }
    return out;
  }

  void _top() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _go(int sura, int from) {
    setState(() {
      _from = from;
      if (sura != _sura) {
        _sura = sura;
        _groups = _load();
      }
    });
    _top();
  }

  void _reload() {
    setState(() {
      _groups = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final ayahs = index.ayahCount(_sura);
    final book = tafsirOf(s.settings.tafsir);
    final head = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      TafsirChoice(onChanged: _reload),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(
          flex: 3,
          child: ChooseField<int>(
            name: t.mutSurah,
            icon: Icons.menu_book_rounded,
            items: [for (var s = 1; s <= 114; s++) s],
            value: _sura,
            label: (s) => '$s · ${context.surahName(s)}',
            onChanged: (s) => _go(s, 1),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: ChooseField<int>(
            name: t.learnAyah,
            items: [for (var a = 1; a <= ayahs; a++) a],
            value: _from,
            label: (a) => '$a',
            onChanged: (a) => _go(_sura, a),
          ),
        ),
      ]),
      const SizedBox(height: 14),
    ]);
    return FutureBuilder<List<_Group>>(
      future: _groups,
      builder: (context, got) {
        final done = got.connectionState == ConnectionState.done;
        final groups = done && got.hasData
            ? [for (final g in got.data!) if (_from == 1 || g.ayahs.last >= _from) g]
            : const <_Group>[];
        return MoreBelow(
          controller: _scroll,
          end: learnPadding(context).bottom,
          builder: (scroll) => ListView.builder(
            controller: scroll,
            padding: learnPadding(context),
            itemCount: groups.length + 2,
            itemBuilder: (context, i) {
              if (i == 0) return head;
              if (!done) return const TafsirLoading();
              if (got.hasError) {
                return TafsirOffline(
                    onRetry: _reload,
                    onMuyassar: book.inApp
                        ? null
                        : () {
                            s.settings.tafsir = 'muyassar';
                            _reload();
                          });
              }
              if (i > groups.length) {
                return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  TafsirCredit(book),
                  if (_sura < 114) NextButton(t.surahName(context.surahName(_sura + 1)), onTap: () => _go(_sura + 1, 1)),
                ]);
              }
              final g = groups[i - 1];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _Entry(key: ValueKey((book.id, _sura, g.ayahs.first)), index: index, sura: _sura, group: g, book: book),
              );
            },
          ),
        );
      },
    );
  }
}

/// The ayah (or two), and its tafsir: whole when it is short, else its first lines until asked for.
class _Entry extends StatefulWidget {
  final QuranIndex index;
  final int sura;
  final _Group group;
  final TafsirBook book;
  const _Entry({super.key, required this.index, required this.sura, required this.group, required this.book});

  @override
  State<_Entry> createState() => _EntryState();
}

class _EntryState extends State<_Entry> with AutomaticKeepAliveClientMixin {
  static const _lines = 8, _most = 1400; // the first lines; letters enough for them (some tafsirs of an ayah are a book)
  static const _size = 17.0;
  bool _open = false;

  @override
  bool get wantKeepAlive => _open; // read far down: not closed when it scrolls away

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final c = context.colors;
    final parts = widget.group.parts, book = widget.book;
    final words = [for (final a in widget.group.ayahs) ...ReciterPlayer.wordsOf(widget.index, widget.sura, a)];
    final dir = book.english ? TextDirection.ltr : TextDirection.rtl;
    final (spans, notes) = tafsirSpans(context, book, parts, most: _most, size: _size);
    final first = TextSpan(
        style: DefaultTextStyle.of(context).style.merge(TextStyle(fontSize: _size, height: 1.85, color: c.text)), children: spans);
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AyahsHead(index: widget.index, words: words, surah: false),
        QuranWords(index: widget.index, words: words),
        Divider(color: c.line, thickness: 1, height: 17),
        LayoutBuilder(builder: (context, box) {
          final p = TextPainter(text: first, textDirection: dir, maxLines: _lines, textScaler: MediaQuery.textScalerOf(context))
            ..layout(maxWidth: box.maxWidth);
          final long = p.didExceedMaxLines || notes.isNotEmpty || parts.fold(0, (n, x) => n + x.text.length) > _most;
          p.dispose();
          if (!long) return TafsirText(book: book, parts: parts, size: _size);
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (_open)
              TafsirText(book: book, parts: parts, size: _size)
            else
              Text.rich(first, textDirection: dir, maxLines: _lines, overflow: TextOverflow.ellipsis),
            MoreButton(
              open: _open,
              onTap: () {
                setState(() => _open = !_open);
                updateKeepAlive();
              },
            ),
          ]);
        }),
      ]),
    );
  }
}
