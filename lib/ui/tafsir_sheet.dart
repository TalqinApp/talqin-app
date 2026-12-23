// An ayah's tafsir (from the ayah's sheet), the whole screen's height: the ayah (with the one that is the same Hafs ayah
// as it, each with its number), the tafsir chosen from a list (kept for the next time), the ayahs before and after. A
// tafsir other than al-Muyassar is downloaded a surah at a time, the first time. The ayahs are counted as [index] counts
// them: in the Shathili Mushaf's own count (Kufan) they are the tafsir's own (Hafs counts so), none joined.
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
  late int _sura = widget.sura;
  late int _lo = widget.ayah, _hi = widget.ayah; // the ayahs shown (two when they are one Hafs ayah)
  late Future<_Shown> _shown = _load(widget.ayah);
  final _scroll = ScrollController();

  QuranIndex get index => widget.index;

  Future<_Shown> _load(int ayah) async {
    final hafs = await s.tafsirs
        .hafsOf(index.counted ? 'hafs' : s.library.riwayah, _sura, ayah, count: index.ayahCount(_sura));
    if (mounted) {
      setState(() {
        _lo = hafs.warsh.first;
        _hi = hafs.warsh.last;
      });
    }
    return (hafs: hafs, parts: await s.tafsirs.explain(s.settings.tafsir, hafs.sura, hafs.ayahs));
  }

  void _reload(int ayah) {
    final next = _load(ayah);
    setState(() {
      _shown = next;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  /// The ayah before the ones shown, or after them (the surah's basmala counts as its ayah 0 when it has one).
  (int, int)? _step(int by) {
    var sura = _sura, ayah = by < 0 ? _lo - 1 : _hi + 1;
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
    _lo = _hi = to.$2;
    _reload(to.$2);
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
    final q = index.q;
    final book = tafsirOf(s.settings.tafsir);
    final quran = TextStyle(fontFamily: quranFont, fontSize: 23, height: 1.9, color: c.quranText);
    return SizedBox(
      height: double.infinity, // the whole screen
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // the ayahs' name between the ayahs before and after; close
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(children: [
            const SizedBox(width: 48), // as wide as close: the name in the middle
            Expanded(
              child: Row(children: [
                IconButton(
                    tooltip: t.ayahBefore,
                    onPressed: _step(-1) == null ? null : () => _go(-1),
                    icon: const Icon(Icons.chevron_left_rounded)),
                // two ayahs: the surah's name alone (no room for «surah»), smaller if still too long
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                        _lo != _hi
                            ? '${context.surahName(_sura)} · ${t.ayahRange(_lo, _hi)}'
                            : '${t.surahName(context.surahName(_sura))} · ${_lo == 0 ? t.basmala : t.ayahN(_lo)}',
                        maxLines: 1,
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.soft)),
                  ),
                ),
                IconButton(
                    tooltip: t.ayahAfter,
                    onPressed: _step(1) == null ? null : () => _go(1),
                    icon: const Icon(Icons.chevron_right_rounded)),
              ]),
            ),
            // close at the line's end, as everywhere (left in Arabic, right in English)
            IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded)),
          ]),
        ),
        // the tafsir, from a list (small)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 2, 20, 2),
          child: TafsirChoice(onChanged: () => _reload(_lo)),
        ),
        Expanded(
          child: MoreBelow(
            inSheet: true,
            controller: _scroll,
            builder: (scroll) => SingleChildScrollView(
              controller: scroll,
              padding: EdgeInsets.fromLTRB(20, 10, 20, 20 + MediaQuery.paddingOf(context).bottom),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                // the ayahs themselves, each with its number
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
                  decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(16)),
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text.rich(
                      TextSpan(children: [
                        for (var a = _lo; a <= _hi; a++) ...[
                          if (a > _lo) const TextSpan(text: ' '),
                          TextSpan(text: [for (final w in ReciterPlayer.wordsOf(index, _sura, a)) q.text[w]].join(' ')),
                          if (a > 0 && q.markers['$_sura:$a'] != null)
                            TextSpan(text: ' ${q.markers['$_sura:$a']}', style: TextStyle(color: c.ayahMark)),
                        ],
                      ]),
                      textAlign: TextAlign.center,
                      style: quran,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                FutureBuilder<_Shown>(
                  future: _shown,
                  builder: (context, got) {
                    // another tafsir (or ayah) coming: the spinner, not the one before (a FutureBuilder keeps it)
                    if (got.connectionState != ConnectionState.done) return const TafsirLoading();
                    if (got.hasError) {
                      return TafsirOffline(
                          onRetry: () => _reload(_lo),
                          onMuyassar: book.inApp
                              ? null
                              : () {
                                  s.settings.tafsir = 'muyassar';
                                  _reload(_lo);
                                });
                    }
                    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      TafsirText(book: book, parts: got.data!.parts),
                      const SizedBox(height: 18),
                      TafsirCredit(book),
                    ]);
                  },
                ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

/// The tafsir read, chosen from a list and kept for the next time ([onChanged]: another one now).
class TafsirChoice extends StatelessWidget {
  final VoidCallback onChanged;
  const TafsirChoice({super.key, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final settings = context.talqin.settings;
    final lang = Localizations.localeOf(context).languageCode;
    final book = tafsirOf(settings.tafsir);
    return DropdownButtonFormField<String>(
      key: ValueKey(book.id), // changed from outside (al-Muyassar, no internet): shown
      initialValue: book.id,
      isExpanded: true,
      isDense: true,
      decoration: InputDecoration(
        isDense: true,
        contentPadding: const EdgeInsetsDirectional.fromSTEB(4, 10, 10, 10),
        prefixIcon: Icon(Icons.menu_book_rounded, color: c.primary, size: 20),
        prefixIconConstraints: const BoxConstraints(minWidth: 42, minHeight: 36),
      ),
      selectedItemBuilder: (context) => [
        for (final b in tafsirBooks)
          Text(b.nameIn(lang),
              overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text)),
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
        if (id == null || id == settings.tafsir) return;
        settings.tafsir = id;
        onChanged();
      },
    );
  }
}

/// A tafsir's [parts] as they are shown: the Quran's words in them coloured, their footnotes numbered, and those notes;
/// [most]: only the first so many letters; [size]: the text's (the quotes are drawn by it).
(List<InlineSpan>, List<String>) tafsirSpans(BuildContext context, TafsirBook book, List<TafsirPart> parts,
    {int? most, required double size}) {
  final c = context.colors;
  final notes = <String>[], spans = <InlineSpan>[];
  var left = most ?? 0;
  for (final (i, p) in parts.indexed) {
    if (i > 0) spans.add(const TextSpan(text: '\n\n'));
    final (bits, more) = parseTafsir(p.text, firstNote: notes.length + 1, underscores: book.id == 'mukhtasar');
    notes.addAll(more);
    String cut(String text) {
      if (most == null) return text;
      final shown = text.length <= left ? text : text.substring(0, left);
      left -= shown.length;
      return shown;
    }

    for (final b in bits) {
      if (most != null && left <= 0) return (spans, notes);
      spans.add(switch (b) {
        Plain(:final text) => TextSpan(text: cut(text)),
        QuranQuote(:final text) => quranQuote(cut(text), color: c.primaryText, size: size, height: 1.85),
        NoteMark(:final n) => TextSpan(text: ' ($n)', style: TextStyle(fontSize: 13, color: c.soft)),
      });
    }
  }
  return (spans, notes);
}

/// The tafsir's text, its footnotes listed under it.
class TafsirText extends StatelessWidget {
  final TafsirBook book;
  final List<TafsirPart> parts;
  final double size;
  const TafsirText({super.key, required this.book, required this.parts, this.size = 19});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final (spans, notes) = tafsirSpans(context, book, parts, size: size);
    final dir = book.english ? TextDirection.ltr : TextDirection.rtl;
    return SelectionArea(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Directionality(
          textDirection: dir,
          child: Text.rich(TextSpan(children: spans),
              textAlign: TextAlign.start, style: TextStyle(fontSize: size, height: 1.85, color: c.text)),
        ),
        if (notes.isNotEmpty) ...[
          const SizedBox(height: 14),
          Divider(color: c.line),
          Text(t.tafsirNotes, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: c.text)),
          const SizedBox(height: 4),
          for (final (i, n) in notes.indexed)
            Directionality(
              textDirection: dir,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('(${i + 1}) $n', style: TextStyle(fontSize: 14.5, height: 1.7, color: c.soft)),
              ),
            ),
        ],
      ]),
    );
  }
}

/// The tafsir and where it comes from (its license: on the licenses page).
class TafsirCredit extends StatelessWidget {
  final TafsirBook book;
  const TafsirCredit(this.book, {super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final lang = Localizations.localeOf(context).languageCode;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: c.cardHigh, borderRadius: BorderRadius.circular(14)),
      child: Text('${book.nameIn(lang)}: ${book.byIn(lang)}\n${t.tafsirSource}\n${t.tafsirHafs}',
          textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, height: 1.6, color: c.soft)),
    );
  }
}

/// The tafsir coming (another one chosen, downloaded the first time): a spinner and «loading».
class TafsirLoading extends StatelessWidget {
  const TafsirLoading({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(children: [
        SizedBox.square(dimension: 30, child: CircularProgressIndicator(strokeWidth: 3, color: c.primary)),
        const SizedBox(height: 12),
        Text(AppLocalizations.of(context).tafsirLoading, style: TextStyle(fontSize: 15, color: c.soft)),
      ]),
    );
  }
}

/// Not downloaded and no internet: try again, or read al-Muyassar (in the app).
class TafsirOffline extends StatelessWidget {
  final VoidCallback onRetry;
  final VoidCallback? onMuyassar;
  const TafsirOffline({super.key, required this.onRetry, this.onMuyassar});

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
