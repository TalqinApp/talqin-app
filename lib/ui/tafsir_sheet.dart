// An ayah's tafsir (from the ayah's sheet): the ayah, the tafsir chosen from a list (kept for the next time), the ayahs
// before and after. A tafsir other than al-Muyassar is downloaded a surah at a time, the first time.
import 'package:flutter/material.dart';

import '../data/library.dart';
import '../data/tafsir.dart';
import '../l10n/app_localizations.dart';
import '../recite/listen.dart';
import '../services.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/sheet.dart';

Future<void> showTafsir(BuildContext context, {required QuranIndex index, required int sura, required int ayah}) =>
    showSheet<void>(context, builder: (_) => TafsirSheet(index: index, sura: sura, ayah: ayah));

class TafsirSheet extends StatefulWidget {
  final QuranIndex index;
  final int sura, ayah;
  const TafsirSheet({super.key, required this.index, required this.sura, required this.ayah});

  @override
  State<TafsirSheet> createState() => _TafsirSheetState();
}

typedef _Shown = ({HafsAyahs hafs, List<TafsirPart> parts});

class _TafsirSheetState extends State<TafsirSheet> {
  late final s = context.talqin;
  late int _sura = widget.sura, _ayah = widget.ayah;
  late Future<_Shown> _shown = _load();
  final _scroll = ScrollController();

  QuranIndex get index => widget.index;

  Future<_Shown> _load() async {
    final hafs = await s.tafsirs.hafsOf(s.library.riwayah, _sura, _ayah, count: index.ayahCount(_sura));
    return (hafs: hafs, parts: await s.tafsirs.explain(s.settings.tafsir, hafs.sura, hafs.ayahs));
  }

  void _reload() {
    setState(() => _shown = _load());
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  /// The ayah before or after (the surah's basmala counts as its ayah 0 when it has one).
  (int, int)? _step(int by) {
    var sura = _sura, ayah = _ayah + by;
    final first = index.firstWord(sura, 0) != null ? 0 : 1;
    if (ayah < first) {
      if (sura == 1) return null;
      sura--;
      ayah = index.ayahCount(sura);
    } else if (ayah > index.ayahCount(sura)) {
      if (sura == 114) return null;
      sura++;
      ayah = index.firstWord(sura, 0) != null ? 0 : 1;
    }
    return (sura, ayah);
  }

  void _go(int by) {
    final to = _step(by);
    if (to == null) return;
    _sura = to.$1;
    _ayah = to.$2;
    _reload();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final lang = Localizations.localeOf(context).languageCode;
    final q = index.q;
    final words = ReciterPlayer.wordsOf(index, _sura, _ayah);
    final book = tafsirOf(s.settings.tafsir);
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      // the ayah's name, the ayahs before and after beside it
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(children: [
          IconButton(
              tooltip: t.ayahBefore,
              onPressed: _step(-1) == null ? null : () => _go(-1),
              icon: const Icon(Icons.chevron_left_rounded)),
          Expanded(
            child: Text('${t.surahName(context.surahName(_sura))} · ${_ayah == 0 ? t.basmala : t.ayahN(_ayah)}',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.soft)),
          ),
          IconButton(
              tooltip: t.ayahAfter,
              onPressed: _step(1) == null ? null : () => _go(1),
              icon: const Icon(Icons.chevron_right_rounded)),
        ]),
      ),
      // the tafsir, from a list
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 4),
        child: DropdownButtonFormField<String>(
          key: ValueKey(book.id), // changed from outside (al-Muyassar, no internet): shown
          initialValue: book.id,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: t.tafsirTitle,
            prefixIcon: Icon(Icons.menu_book_rounded, color: c.primary),
          ),
          selectedItemBuilder: (context) => [
            for (final b in tafsirBooks) Text(b.nameIn(lang), overflow: TextOverflow.ellipsis),
          ],
          items: [
            for (final b in tafsirBooks)
              DropdownMenuItem(
                value: b.id,
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(b.nameIn(lang), style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(b.inApp ? '${b.byIn(lang)} · ${t.tafsirInApp}' : b.byIn(lang),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: c.soft)),
                ]),
              ),
          ],
          onChanged: (id) {
            if (id == null || id == s.settings.tafsir) return;
            s.settings.tafsir = id;
            _reload();
          },
        ),
      ),
      Flexible(
        child: MoreBelow(
          inSheet: true,
          controller: _scroll,
          builder: (scroll) => SingleChildScrollView(
            controller: scroll,
            padding: EdgeInsets.fromLTRB(20, 10, 20, 20 + MediaQuery.paddingOf(context).bottom),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              // the ayah itself
              Container(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
                decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(16)),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text([for (final w in words) q.text[w]].join(' '),
                      textAlign: TextAlign.center,
                      style: TextStyle(fontFamily: quranFont, fontSize: 23, height: 1.9, color: c.quranText)),
                ),
              ),
              const SizedBox(height: 14),
              FutureBuilder<_Shown>(
                future: _shown,
                builder: (context, got) {
                  if (got.hasError) {
                    return _Offline(
                        onRetry: _reload,
                        onMuyassar: book.inApp
                            ? null
                            : () {
                                s.settings.tafsir = 'muyassar';
                                _reload();
                              });
                  }
                  final shown = got.data;
                  if (shown == null) {
                    return const Padding(padding: EdgeInsets.all(28), child: Center(child: LoadingDot()));
                  }
                  return _Text(book: book, shown: shown, lang: lang);
                },
              ),
            ]),
          ),
        ),
      ),
    ]);
  }
}

/// The tafsir's text: the Quran's words in it coloured, its footnotes numbered and listed under it, the source.
class _Text extends StatelessWidget {
  final TafsirBook book;
  final _Shown shown;
  final String lang;
  const _Text({required this.book, required this.shown, required this.lang});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final hafs = shown.hafs;
    final notes = <String>[];
    final spans = <InlineSpan>[];
    for (final (i, p) in shown.parts.indexed) {
      if (i > 0) spans.add(const TextSpan(text: '\n\n'));
      final (bits, more) = parseTafsir(p.text, firstNote: notes.length + 1, underscores: book.id == 'mukhtasar');
      notes.addAll(more);
      for (final b in bits) {
        spans.add(switch (b) {
          Plain(:final text) => TextSpan(text: text),
          QuranQuote(:final text) => TextSpan(text: text, style: TextStyle(color: c.primaryText, fontWeight: FontWeight.w700)),
          NoteMark(:final n) => TextSpan(text: ' ($n)', style: TextStyle(fontSize: 11.5, color: c.soft)),
        });
      }
    }
    final dir = book.english ? TextDirection.ltr : TextDirection.rtl;
    return SelectionArea(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // more than this ayah explained: why (the tafsirs count the ayahs as Hafs does)
        if (hafs.ayahs.length > 1 || hafs.split)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Note(kind: NoteKind.info, child: Text(hafs.split ? t.tafsirSplit : t.tafsirJoined)),
          ),
        Directionality(
          textDirection: dir,
          child: Text.rich(TextSpan(children: spans),
              textAlign: TextAlign.start, style: TextStyle(fontSize: 16, height: 1.9, color: c.text)),
        ),
        if (notes.isNotEmpty) ...[
          const SizedBox(height: 14),
          Divider(color: c.line),
          Text(t.tafsirNotes, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: c.soft)),
          const SizedBox(height: 4),
          for (final (i, n) in notes.indexed)
            Directionality(
              textDirection: dir,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('(${i + 1}) $n', style: TextStyle(fontSize: 12.5, height: 1.7, color: c.soft)),
              ),
            ),
        ],
        const SizedBox(height: 16),
        Text('${book.nameIn(lang)}: ${book.byIn(lang)}\n${t.tafsirSource}',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 11.5, height: 1.6, color: c.faint)),
      ]),
    );
  }
}

/// Not downloaded and no internet: try again, or read al-Muyassar (in the app).
class _Offline extends StatelessWidget {
  final VoidCallback onRetry;
  final VoidCallback? onMuyassar;
  const _Offline({required this.onRetry, this.onMuyassar});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Note(kind: NoteKind.warn, child: Text(t.tafsirOffline)),
        const SizedBox(height: 10),
        OutlinedButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh_rounded), label: Text(t.retry)),
        if (onMuyassar != null) ...[
          const SizedBox(height: 6),
          TextButton.icon(
              onPressed: onMuyassar, icon: const Icon(Icons.menu_book_rounded, size: 19), label: Text(t.tafsirUseMuyassar)),
        ],
      ]),
    );
  }
}
