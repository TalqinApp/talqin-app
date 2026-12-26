// Hold a word (not reciting) or an ayah's number: the ayah, to hear from a reciter (it alone, or on to the surah's end,
// the words lit as they are read), its tafsir, its surah's introduction, the ayahs like it (mutashabihat_screen.dart), to recite from its first
// word, or to bookmark. For everyone, signed in or not. The ayah is as the Mushaf read counts it ([index]: in the
// Warsh 6236 one, Kufan); the ayahs like it are the text's (its first word's ayah there).
import 'package:flutter/material.dart';

import '../data/library.dart';
import '../data/reciters.dart';
import '../l10n/app_localizations.dart';
import '../recite/listen.dart';
import '../services.dart';
import 'screens/mutashabihat_screen.dart' show showMutashabihat, textAyahsOf;
import 'mushaf/strip.dart';
import 'surah_info.dart' show showSurahInfo;
import 'tafsir_sheet.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/sheet.dart';

Future<void> showAyahSheet(BuildContext context, {required QuranIndex index, required int word, required VoidCallback onFromHere}) =>
    showSheet<void>(context, builder: (_) => _AyahSheet(index: index, word: word, onFromHere: onFromHere));

/// [ayah] of [sura] by the reader's reciter: it alone, or ([on]) on to the surah's end, the basmala first at ayah 1.
void listenTo(Services s, QuranIndex index, int sura, int ayah, {bool on = false}) {
  final last = on ? index.ayahCount(sura) : ayah;
  s.player.play(
    index: index,
    riwayah: s.library.riwayah,
    reciter: s.settings.reciter,
    free: true, // the ayahs before and after can be gone to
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

    return MoreBelow(
      inSheet: true,
      builder: (scroll) => SingleChildScrollView(
        controller: scroll,
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.paddingOf(context).bottom),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('${t.surahName(context.surahName(sura))} · ${ayah == 0 ? t.basmala : t.ayahN(ayah)}',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.soft)),
          const SizedBox(height: 6),
          // the ayah as the Warsh 6236 Mushaf prints it (a long one scrolled inside its box, at the word held)
          if (words.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: QuranStrip(from: words.first, to: words.last, lines: 4, focus: widget.word),
            ),
          const SizedBox(height: 14),
          // the reciter, from a list (kept for the next time)
          DropdownButtonFormField<String>(
            initialValue: reciterOf(s.settings.reciter).id,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: t.planReciter,
              prefixIcon: Icon(Icons.record_voice_over_rounded, color: c.primary),
            ),
            items: [
              for (final r in reciters)
                DropdownMenuItem(value: r.id, child: Text(r.name(lang), overflow: TextOverflow.ellipsis)),
            ],
            onChanged: (id) {
              if (id != null) setState(() => s.settings.reciter = id);
            },
          ),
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
          OutlinedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              showTafsir(context, index: widget.index, sura: sura, ayah: ayah);
            },
            icon: const Icon(Icons.menu_book_rounded),
            label: Text(t.tafsirAction),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              showSurahInfo(context, [sura]);
            },
            icon: const Icon(Icons.info_outline_rounded),
            label: Text(t.surahInfoOpen),
          ),
          const SizedBox(height: 8),
          _AlikeButton(index: widget.index, word: widget.word),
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
      ),
    );
  }
}

/// In a lesson, listening or repeating, an ayah held ([word] a word of it): the ayah, the reciter to hear it from, to
/// hear it alone ([onListen]: the sheet closes first), its tafsir and the ayahs like it (their sheets over this one).
/// Nothing that leaves the lesson.
Future<void> showLessonAyahSheet(BuildContext context,
        {required QuranIndex index, required int word, required void Function(int sura, int ayah) onListen}) =>
    showSheet<void>(context, builder: (_) => _LessonAyahSheet(index: index, word: word, onListen: onListen));

class _LessonAyahSheet extends StatefulWidget {
  final QuranIndex index;
  final int word;
  final void Function(int sura, int ayah) onListen;
  const _LessonAyahSheet({required this.index, required this.word, required this.onListen});

  @override
  State<_LessonAyahSheet> createState() => _LessonAyahSheetState();
}

class _LessonAyahSheetState extends State<_LessonAyahSheet> {
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    final q = widget.index.q;
    final sura = q.sura[widget.word], ayah = q.ayah[widget.word];
    final words = ReciterPlayer.wordsOf(widget.index, sura, ayah);
    final lang = Localizations.localeOf(context).languageCode;
    return MoreBelow(
      inSheet: true,
      builder: (scroll) => SingleChildScrollView(
        controller: scroll,
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.paddingOf(context).bottom),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('${t.surahName(context.surahName(sura))} · ${ayah == 0 ? t.basmala : t.ayahN(ayah)}',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.soft)),
          const SizedBox(height: 6),
          // the ayah as the Warsh 6236 Mushaf prints it (a long one scrolled inside its box, at the word held)
          if (words.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: QuranStrip(from: words.first, to: words.last, lines: 4, focus: widget.word),
            ),
          const SizedBox(height: 14),
          // the reciter, from a list (kept for the next time, the lesson's listening too)
          DropdownButtonFormField<String>(
            initialValue: reciterOf(s.settings.reciter).id,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: t.planReciter,
              prefixIcon: Icon(Icons.record_voice_over_rounded, color: c.primary),
            ),
            items: [
              for (final r in reciters)
                DropdownMenuItem(value: r.id, child: Text(r.name(lang), overflow: TextOverflow.ellipsis)),
            ],
            onChanged: (id) {
              if (id != null) setState(() => s.settings.reciter = id);
            },
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(context);
              widget.onListen(sura, ayah);
            },
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(ayah == 0 ? t.listenBasmala : t.listenAyah),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => showTafsir(context, index: widget.index, sura: sura, ayah: ayah),
            icon: const Icon(Icons.menu_book_rounded),
            label: Text(t.tafsirAction),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => showSurahInfo(context, [sura]), // over this sheet: the lesson stays
            icon: const Icon(Icons.info_outline_rounded),
            label: Text(t.surahInfoOpen),
          ),
          const SizedBox(height: 8),
          _AlikeButton(index: widget.index, word: widget.word, lesson: true),
        ]),
      ),
    );
  }
}

/// The ayahs like the one [word] is in, how many (none: said, nothing to open); tapped, their sheet (in a lesson,
/// [lesson]: over this one, nothing in it leaving the lesson; else in place of this one). They are the text's: the
/// surah, the first and last of the text's ayahs it holds (one ayah of the Kufan count may be two of the text's, or
/// part of one).
class _AlikeButton extends StatefulWidget {
  final QuranIndex index;
  final int word;
  final bool lesson;
  const _AlikeButton({required this.index, required this.word, this.lesson = false});

  @override
  State<_AlikeButton> createState() => _AlikeButtonState();
}

class _AlikeButtonState extends State<_AlikeButton> {
  late final (int, int, int) _textAyahs = textAyahsOf(widget.index, widget.word);

  late final Future<int> _similar = () async {
    final (sura, from, to) = _textAyahs;
    final m = context.talqin.mutashabihat;
    return {
      for (var a = from; a <= to; a++)
        for (final g in await m.of(sura, a)) ...g.muts,
    }.length;
  }();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return FutureBuilder<int>(
      future: _similar,
      builder: (context, n) {
        final count = n.data;
        return OutlinedButton.icon(
          key: const ValueKey('ayahAlike'),
          onPressed: count == null || count == 0
              ? null
              : () {
                  if (!widget.lesson) Navigator.pop(context);
                  final (sura, from, to) = _textAyahs;
                  showMutashabihat(context, index: widget.index, sura: sura, from: from, to: to, leave: !widget.lesson);
                },
          icon: const Icon(Icons.compare_arrows_rounded),
          label: Text(switch (count) { null => t.mutTitle, 0 => t.mutNoneAyah, _ => t.mutAction(count) }),
        );
      },
    );
  }
}
