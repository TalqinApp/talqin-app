// The reader's bookmarks, from the top bar of the Quran page and of the dashboard: every bookmark in two tabs (pages,
// ayahs), the newest first, to go to, name, or delete (bookmarks.dart). On the Quran page also the page on the screen
// marked (or no longer), and a page's bookmark can take that page instead of its own (the place read to: "save this
// page here"), with an undo. An ayah is marked from its sheet (ayah_sheet.dart).
import 'dart:async';

import 'package:flutter/material.dart';

import '../data/bookmarks.dart';
import '../data/library.dart';
import '../l10n/app_localizations.dart';
import '../services.dart';
import 'mushaf/mushaf_page.dart' show juzHizb;
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/sheet.dart';

/// [page]: the page on the screen (none on the dashboard); [onOpen]: go to a bookmark's word ([ayah]: an ayah's, boxed
/// there; else a page's).
Future<void> showBookmarks(BuildContext context,
        {required QuranIndex index, int? page, required void Function(int word, bool ayah) onOpen}) =>
    showSheet<void>(context, builder: (_) => _BookmarksSheet(index: index, page: page, onOpen: onOpen));

/// A bookmark's place: its surah and ayah (an ayah's), its page, and its juz and hizb.
(String, String, String) _place(BuildContext context, QuranIndex index, Bookmark m) {
  final t = AppLocalizations.of(context);
  final q = index.q;
  final w = m.word.clamp(0, q.sura.length - 1);
  final sura = t.surahName(context.surahName(q.sura[w]));
  final where = m.page ? sura : '$sura · ${q.ayah[w] == 0 ? t.basmala : t.ayahN(q.ayah[w])}';
  return (where, t.pageN(index.pageOf(w)), juzHizb(t, index, w));
}

class _BookmarksSheet extends StatefulWidget {
  final QuranIndex index;
  final int? page;
  final void Function(int word, bool ayah) onOpen;
  const _BookmarksSheet({required this.index, required this.page, required this.onOpen});

  @override
  State<_BookmarksSheet> createState() => _BookmarksSheetState();
}

class _BookmarksSheetState extends State<_BookmarksSheet> {
  bool _pages = true; // the tab shown: pages, or ayahs
  (String, int, String)? _undo; // a bookmark just moved to this page: its id, where it was, its name
  Timer? _undoTimer;

  @override
  void dispose() {
    _undoTimer?.cancel();
    super.dispose();
  }

  Bookmarks get _marks => context.talqin.bookmarks;
  int get _pageWord => widget.index.pageFirst[widget.page! - 1]; // only with a page on the screen

  /// The page on the screen, in bookmark [m] instead of its own page (undone from the note it leaves).
  Future<void> _saveHere(Bookmark m, String label) async {
    final was = await _marks.moveTo(m.id, _pageWord);
    if (was == null || !mounted) return;
    _undoTimer?.cancel();
    setState(() => _undo = (m.id, was, label));
    _undoTimer = Timer(const Duration(seconds: 8), () {
      if (mounted) setState(() => _undo = null);
    });
  }

  Future<void> _undoMove() async {
    final u = _undo;
    if (u == null) return;
    _undoTimer?.cancel();
    setState(() => _undo = null);
    await _marks.moveTo(u.$1, u.$2);
  }

  Future<void> _rename(Bookmark m) async {
    final t = AppLocalizations.of(context);
    final text = TextEditingController(text: m.name ?? '');
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.bookmarkRename),
        content: TextField(
          controller: text,
          autofocus: true,
          maxLength: 40,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(hintText: t.bookmarkNameHint),
          onSubmitted: (v) => Navigator.pop(context, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(MaterialLocalizations.of(context).cancelButtonLabel)),
          FilledButton(onPressed: () => Navigator.pop(context, text.text), child: Text(t.save)),
        ],
      ),
    );
    text.dispose();
    if (name != null) await _marks.rename(m.id, name);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return ListenableBuilder(
      listenable: _marks,
      builder: (context, _) {
        final all = _marks.all;
        final shown = [for (final m in all) if (m.page == _pages) m];
        final at = widget.page;
        final here = at != null && _marks.ofPage(_pageWord) != null;
        final pages = all.where((m) => m.page).length, ayahs = all.length - pages;
        final u = _undo;
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: Text(t.bookmarks,
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.text)),
            ),
            if (at != null) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: here
                    ? FilledButton.tonalIcon(
                        onPressed: () => _marks.toggle(_pageWord, page: true),
                        icon: const Icon(Icons.bookmark_rounded),
                        label: Text(t.bookmarkedPage),
                      )
                    : FilledButton.icon(
                        onPressed: () => _marks.toggle(_pageWord, page: true),
                        icon: const Icon(Icons.bookmark_add_outlined),
                        label: Text('${t.bookmarkPage} · ${t.pageN(at)}'),
                      ),
              ),
              const SizedBox(height: 12),
            ],
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: true, icon: const Icon(Icons.auto_stories_outlined, size: 18), label: Text('${t.bookmarkPages} ($pages)')),
                  ButtonSegment(value: false, icon: const Icon(Icons.bookmark_outline_rounded, size: 18), label: Text('${t.bookmarkAyahs} ($ayahs)')),
                ],
                selected: {_pages},
                onSelectionChanged: (v) => setState(() => _pages = v.first),
              ),
            ),
            if (u != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Container(
                  padding: const EdgeInsetsDirectional.fromSTEB(14, 4, 4, 4),
                  decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(14)),
                  child: Row(children: [
                    Icon(Icons.check_circle_rounded, size: 18, color: c.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(t.bookmarkMoved(u.$3, at ?? 0),
                          style: TextStyle(fontSize: 13, color: c.primaryText, fontWeight: FontWeight.w700)),
                    ),
                    TextButton(onPressed: _undoMove, child: Text(t.undo)),
                  ]),
                ),
              ),
            const SizedBox(height: 6),
            if (shown.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 18, 28, 28),
                child: Text(_pages ? (at != null ? t.bookmarksEmptyPages : t.bookmarksEmptyPagesHome) : t.bookmarksEmptyAyahs,
                    textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: c.soft, height: 1.6)),
              )
            else
              Flexible(
                child: MoreBelow(
                  inSheet: true,
                  builder: (scroll) => ListView(
                    controller: scroll,
                    shrinkWrap: true,
                    padding: EdgeInsets.fromLTRB(8, 4, 8, 16 + MediaQuery.paddingOf(context).bottom),
                    children: [for (final m in shown) _row(context, m)],
                  ),
                ),
              ),
          ]),
        );
      },
    );
  }

  /// A bookmark: its name (or its place) and its place under it; this page saved in it instead (a page's, when on
  /// another page), named, or deleted.
  Widget _row(BuildContext context, Bookmark m) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final (where, page, juz) = _place(context, widget.index, m);
    final name = m.name;
    final label = name ?? where;
    final at = widget.page;
    final saveHere = m.page && at != null && widget.index.pageOf(m.word.clamp(0, widget.index.length - 1)) != at;
    return ListTile(
      contentPadding: const EdgeInsetsDirectional.only(start: 12, end: 0),
      leading: Icon(m.page ? Icons.auto_stories_outlined : Icons.bookmark_rounded, color: c.primary),
      // named: the name, and under it the surah, the ayah (an ayah's) and the page
      title: Text(name ?? where,
          maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w700, color: c.text)),
      subtitle: Text(name != null ? '$where · $page' : '$page · $juz', style: TextStyle(color: c.soft)),
      onTap: () {
        Navigator.pop(context);
        widget.onOpen(m.word, !m.page);
      },
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        if (saveHere)
          IconButton(
            tooltip: t.bookmarkSaveHere(at),
            onPressed: () => _saveHere(m, label),
            icon: Icon(Icons.bookmark_added_outlined, color: c.primary),
          ),
        PopupMenuButton<String>(
          tooltip: t.more,
          icon: Icon(Icons.more_vert_rounded, color: c.soft),
          onSelected: (v) => switch (v) {
            'rename' => _rename(m),
            'here' => _saveHere(m, label),
            _ => _marks.remove(m.id),
          },
          itemBuilder: (context) => [
            PopupMenuItem(value: 'rename', child: ListTile(leading: const Icon(Icons.edit_outlined), title: Text(t.bookmarkRename))),
            if (saveHere)
              PopupMenuItem(
                  value: 'here',
                  child: ListTile(leading: const Icon(Icons.bookmark_added_outlined), title: Text(t.bookmarkSaveHere(at)))),
            PopupMenuItem(
                value: 'delete', child: ListTile(leading: const Icon(Icons.delete_outline_rounded), title: Text(t.bookmarkDelete))),
          ],
        ),
      ]),
    );
  }
}
