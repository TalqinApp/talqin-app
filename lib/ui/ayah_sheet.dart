// Tap a word (not reciting) or an ayah's number: the ayah, to hear from a reciter (it alone, or on to the surah's end,
// the words lit as they are read), to recite from that word, or to bookmark. For everyone, signed in or not.
import 'package:flutter/material.dart';

import '../data/library.dart';
import '../data/reciters.dart';
import '../l10n/app_localizations.dart';
import '../recite/listen.dart';
import '../services.dart';
import 'theme.dart';

Future<void> showAyahSheet(BuildContext context, {required QuranIndex index, required int word, required VoidCallback onFromHere}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _AyahSheet(index: index, word: word, onFromHere: onFromHere),
    );

/// [ayah] of [sura] by the reader's reciter: it alone, or ([on]) on to the surah's end, the basmala first at ayah 1.
void listenTo(Services s, QuranIndex index, int sura, int ayah, {bool on = false}) {
  final last = on ? index.ayahCount(sura) : ayah;
  s.player.play(
    index: index,
    riwayah: s.library.riwayah,
    reciter: s.settings.reciter,
    ayahs: [
      if (on && ayah == 1 && index.firstWord(sura, 0) != null) (sura, 0),
      for (var a = ayah; a <= last; a++) (sura, a),
    ],
  );
}

class _AyahSheet extends StatefulWidget {
  final QuranIndex index;
  final int word;
  final VoidCallback onFromHere;
  const _AyahSheet({required this.index, required this.word, required this.onFromHere});

  @override
  State<_AyahSheet> createState() => _AyahSheetState();
}

class _AyahSheetState extends State<_AyahSheet> {
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    final q = widget.index.q;
    final sura = q.sura[widget.word], ayah = q.ayah[widget.word];
    final words = ReciterPlayer.wordsOf(widget.index, sura, ayah);
    final lang = Localizations.localeOf(context).languageCode;
    void listen({bool on = false}) {
      Navigator.pop(context);
      listenTo(s, widget.index, sura, ayah, on: on);
    }

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.paddingOf(context).bottom),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('${t.surahName(context.surahName(sura))} · ${ayah == 0 ? t.basmala : t.ayahN(ayah)}',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.soft)),
        const SizedBox(height: 6),
        Directionality(
          textDirection: TextDirection.rtl,
          child: Text(
            [for (final w in words) q.text[w]].join(' '),
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontFamily: quranFont, fontSize: 26, height: 1.9, color: c.quranText),
          ),
        ),
        const SizedBox(height: 14),
        Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
          for (final r in reciters)
            ChoiceChip(
              avatar: Icon(Icons.record_voice_over_rounded, size: 18, color: s.settings.reciter == r.id ? c.primaryText : c.soft),
              label: Text(r.name(lang)),
              selected: s.settings.reciter == r.id,
              showCheckmark: false,
              selectedColor: c.primarySoft,
              side: BorderSide(color: s.settings.reciter == r.id ? c.primary : c.line),
              labelStyle: TextStyle(fontWeight: FontWeight.w700, color: s.settings.reciter == r.id ? c.primaryText : c.soft),
              onSelected: (_) => setState(() => s.settings.reciter = r.id),
            ),
        ]),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: listen,
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(ayah == 0 ? t.listenBasmala : t.listenAyah),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => listen(on: true),
          icon: const Icon(Icons.playlist_play_rounded),
          label: Text(t.listenFromHere),
        ),
        const SizedBox(height: 8),
        ListenableBuilder(
          listenable: s.bookmarks,
          builder: (context, _) {
            final first = widget.index.firstWord(sura, ayah) ?? widget.word;
            final marked = s.bookmarks.ofAyah(first) != null;
            return OutlinedButton.icon(
              onPressed: () => s.bookmarks.toggle(first, page: false),
              style: marked ? OutlinedButton.styleFrom(backgroundColor: c.primarySoft, side: BorderSide(color: c.primary)) : null,
              icon: Icon(marked ? Icons.bookmark_rounded : Icons.bookmark_add_outlined),
              label: Text(marked ? t.bookmarkedAyah : t.bookmarkAyah),
            );
          },
        ),
        const SizedBox(height: 6),
        TextButton.icon(
          onPressed: () {
            Navigator.pop(context);
            widget.onFromHere();
          },
          icon: const Icon(Icons.mic_rounded, size: 19),
          label: Text(t.reciteFromHere),
        ),
      ]),
    );
  }
}
