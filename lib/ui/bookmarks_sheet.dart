// The reader's bookmarks, from the Quran page's top bar: the page on the screen marked (or no longer), and every
// bookmark, the newest first, to go to or delete (bookmarks.dart). An ayah is marked from its sheet (ayah_sheet.dart).
import 'package:flutter/material.dart';
import 'package:talqin_tracker/talqin_tracker.dart' show QuranData;

import '../data/bookmarks.dart';
import '../data/library.dart';
import '../l10n/app_localizations.dart';
import '../services.dart';
import 'theme.dart';

/// [page]: the page on the screen; [onOpen]: go to a bookmark's word.
Future<void> showBookmarks(BuildContext context,
        {required QuranIndex index, required int page, required void Function(int word) onOpen}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _BookmarksSheet(index: index, page: page, onOpen: onOpen),
    );

class _BookmarksSheet extends StatelessWidget {
  final QuranIndex index;
  final int page;
  final void Function(int word) onOpen;
  const _BookmarksSheet({required this.index, required this.page, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final marks = context.talqin.bookmarks;
    final q = index.q;
    final pageWord = index.pageFirst[page - 1];
    return ListenableBuilder(
      listenable: marks,
      builder: (context, _) {
        final all = marks.all;
        final here = marks.ofPage(pageWord) != null;
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: Text(t.bookmarks,
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.text)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: here
                  ? FilledButton.tonalIcon(
                      onPressed: () => marks.toggle(pageWord, page: true),
                      icon: const Icon(Icons.bookmark_rounded),
                      label: Text(t.bookmarkedPage),
                    )
                  : FilledButton.icon(
                      onPressed: () => marks.toggle(pageWord, page: true),
                      icon: const Icon(Icons.bookmark_add_outlined),
                      label: Text('${t.bookmarkPage} · ${t.pageN(page)}'),
                    ),
            ),
            const SizedBox(height: 8),
            if (all.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 18, 28, 28),
                child: Text(t.bookmarksEmpty,
                    textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: c.soft, height: 1.6)),
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: EdgeInsets.fromLTRB(8, 4, 8, 16 + MediaQuery.paddingOf(context).bottom),
                  children: [
                    for (final m in all)
                      ListTile(
                        leading: Icon(m.page ? Icons.auto_stories_outlined : Icons.bookmark_rounded, color: c.primary),
                        title: Text(_title(context, t, q, m), style: TextStyle(fontWeight: FontWeight.w700, color: c.text)),
                        subtitle: Text(_where(t, m), style: TextStyle(color: c.soft)),
                        trailing: IconButton(
                          tooltip: t.bookmarkDelete,
                          icon: Icon(Icons.delete_outline_rounded, color: c.soft),
                          onPressed: () => marks.remove(m.id),
                        ),
                        onTap: () {
                          Navigator.pop(context);
                          onOpen(m.word);
                        },
                      ),
                  ],
                ),
              ),
          ]),
        );
      },
    );
  }

  /// An ayah's surah and number; a page's surah (the one it starts in).
  String _title(BuildContext context, AppLocalizations t, QuranData q, Bookmark m) {
    final w = m.word.clamp(0, q.sura.length - 1);
    final sura = t.surahName(context.surahName(q.sura[w]));
    if (m.page) return sura;
    return '$sura · ${q.ayah[w] == 0 ? t.basmala : t.ayahN(q.ayah[w])}';
  }

  /// Its page and juz.
  String _where(AppLocalizations t, Bookmark m) {
    final w = m.word.clamp(0, index.q.sura.length - 1);
    final page = index.pageOf(w);
    return '${t.pageN(page)} · ${t.juzN(index.pageJuz(index.q.sura[w], index.q.ayah[w]).$2)}';
  }
}
