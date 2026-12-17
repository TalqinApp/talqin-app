// A book read inside the app (data/books.dart): downloaded once, when the reader asks, then its pages, turned as an
// Arabic book's, zoomed with two fingers. It opens where it was left.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';

import '../../data/books.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../learn_ui.dart';
import '../theme.dart';
import '../widgets/common.dart';

class BookScreen extends StatefulWidget {
  final Book book;
  const BookScreen(this.book, {super.key});

  @override
  State<BookScreen> createState() => _BookScreenState();
}

class _BookScreenState extends State<BookScreen> {
  File? _file;
  bool _looked = false, _failed = false;
  double? _done; // of the download, while it goes

  Book get _book => widget.book;

  @override
  void initState() {
    super.initState();
    unawaited(_look());
  }

  Future<void> _look() async {
    final f = await context.talqin.books.kept(_book).catchError((_) => null);
    if (mounted) await slidIn(context);
    if (!mounted) return;
    setState(() {
      _file = f;
      _looked = true;
    });
  }

  Future<void> _download() async {
    setState(() {
      _failed = false;
      _done = 0;
    });
    try {
      final f = await context.talqin.books.download(_book, (d) {
        if (mounted && (d >= 1 || d - (_done ?? 0) >= 0.01)) setState(() => _done = d);
      }, stopped: () => !mounted);
      if (mounted) setState(() => _file = f);
    } on Object catch (e) {
      debugPrint('book: $e');
      if (mounted) setState(() => _failed = true);
    }
    if (mounted) setState(() => _done = null);
  }

  @override
  Widget build(BuildContext context) {
    final f = _file;
    if (f != null) return BookPages(_book, f);
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final done = _done;
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(actions: const [HomeButton()]),
        body: !_looked
            ? const Center(child: LoadingDot(size: 12))
            : Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(28),
                  child: Column(children: [
                    Icon(Icons.auto_stories_outlined, size: 56, color: c.primary),
                    const SizedBox(height: 16),
                    ArabicText(_book.title,
                        align: TextAlign.center,
                        style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: c.text, height: 1.6)),
                    ArabicText(_book.by, align: TextAlign.center, style: TextStyle(fontSize: 14, color: c.soft, height: 1.6)),
                    Text(t.bookPages(_book.pages), style: TextStyle(fontSize: 13, color: c.faint, height: 1.8)),
                    const SizedBox(height: 24),
                    if (done != null) ...[
                      LinearProgressIndicator(value: done, minHeight: 6, borderRadius: BorderRadius.circular(9), backgroundColor: c.line),
                      const SizedBox(height: 10),
                      Text('${(done * 100).round()}%', style: TextStyle(fontSize: 13, color: c.soft)),
                    ] else ...[
                      if (_failed) ...[
                        Note(kind: NoteKind.warn, child: Text(t.bookFailed)),
                        const SizedBox(height: 14),
                      ],
                      FilledButton.icon(
                        onPressed: _download,
                        icon: const Icon(Icons.download_rounded),
                        label: Text(t.bookDownload(_book.megabytes)),
                      ),
                      const SizedBox(height: 10),
                      Text(t.bookOnce, textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: c.faint, height: 1.6)),
                    ],
                  ]),
                ),
              ),
      ),
    );
  }
}

/// The book's pages.
class BookPages extends StatefulWidget {
  final Book book;
  final File file;
  const BookPages(this.book, this.file, {super.key});

  @override
  State<BookPages> createState() => _BookPagesState();
}

class _BookPagesState extends State<BookPages> {
  late int _page = context.talqin.settings.bookPage(widget.book.id) ?? widget.book.firstPage;
  late final _pages = PdfController(document: PdfDocument.openFile(widget.file.path), initialPage: _page);
  int? _all;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _turn(int by) {
    final to = _page + by;
    if (to < 1 || to > (_all ?? 0)) return;
    unawaited(_pages.animateToPage(to, duration: const Duration(milliseconds: 220), curve: Curves.easeOut));
  }

  Future<void> _choose() async {
    final all = _all;
    if (all == null) return;
    final t = AppLocalizations.of(context);
    var to = _page.toDouble();
    final chosen = await showDialog<int>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, set) => AlertDialog(
          title: Text(t.bookPage(to.round(), all), textAlign: TextAlign.center),
          content: Slider(value: to, min: 1, max: all.toDouble(), divisions: all - 1, onChanged: (v) => set(() => to = v)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(MaterialLocalizations.of(context).cancelButtonLabel)),
            FilledButton(
                onPressed: () => Navigator.pop(context, to.round()), child: Text(MaterialLocalizations.of(context).okButtonLabel)),
          ],
        ),
      ),
    );
    if (chosen != null && mounted) _pages.jumpToPage(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final all = _all;
    // still: on a computer with no graphics card, a moving dot kept the page's picture waiting for good
    final loading = Center(child: Icon(Icons.auto_stories_outlined, size: 40, color: c.line));
    // turned as an Arabic book in every language: the next page is to the left
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: FittedBox(fit: BoxFit.scaleDown, child: Text(widget.book.title, textDirection: TextDirection.rtl)),
          actions: const [HomeButton()],
        ),
        body: Column(children: [
          Expanded(
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: PdfView(
                controller: _pages,
                reverse: true,
                renderer: (p) => p.render(
                    width: p.width * 2.5, height: p.height * 2.5, format: PdfPageImageFormat.jpeg, backgroundColor: '#ffffff'),
                onDocumentLoaded: (d) => setState(() => _all = d.pagesCount),
                onDocumentError: (e) => debugPrint('book: $e'),
                onPageChanged: (n) {
                  setState(() => _page = n);
                  context.talqin.settings.setBookPage(widget.book.id, n);
                },
                builders: PdfViewBuilders<DefaultBuilderOptions>(
                  options: const DefaultBuilderOptions(),
                  documentLoaderBuilder: (_) => loading,
                  pageLoaderBuilder: (_) => loading,
                  errorBuilder: (_, _) => Center(child: Text(t.bookUnreadable, style: TextStyle(color: c.soft))),
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                IconButton(
                    tooltip: t.bookBefore,
                    onPressed: _page > 1 ? () => _turn(-1) : null,
                    icon: const Icon(Icons.chevron_left_rounded)),
                TextButton(onPressed: all == null ? null : _choose, child: Text(all == null ? '…' : t.bookPage(_page, all))),
                IconButton(
                    tooltip: t.bookNext,
                    onPressed: all != null && _page < all ? () => _turn(1) : null,
                    icon: const Icon(Icons.chevron_right_rounded)),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}
