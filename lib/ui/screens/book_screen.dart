// A book read inside the app (data/books.dart): downloaded once, when the reader asks, then its pages, turned as an
// Arabic book's, zoomed with two fingers. It opens where it was left. Full screen (a button, or a phone turned on its
// side: the page then as wide as the screen, scrolled down), a tap shows the bars again; a button turns a phone's screen.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';

import '../../data/books.dart';
import '../../l10n/app_localizations.dart';
import '../../platform/book_file.dart';
import '../../platform/desk.dart';
import '../../platform/desk_window.dart';
import '../../services.dart';
import '../desk_keys.dart';
import '../frame.dart';
import '../learn_ui.dart';
import '../rotation.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/sheet.dart';

class BookScreen extends StatefulWidget {
  final Book book;
  const BookScreen(this.book, {super.key});

  @override
  State<BookScreen> createState() => _BookScreenState();
}

class _BookScreenState extends State<BookScreen> {
  String? _file; // where the book is (data/books.dart's kept)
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
                      if (!kIsWeb) ...[ // a browser keeps it for the visit only
                        const SizedBox(height: 10),
                        Text(t.bookOnce, textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: c.faint, height: 1.6)),
                      ],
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
  final String file; // where the book is (data/books.dart's kept)
  const BookPages(this.book, this.file, {super.key});

  @override
  State<BookPages> createState() => _BookPagesState();
}

class _BookPagesState extends State<BookPages> {
  late int _page = context.talqin.settings.bookPage(widget.book.id) ?? widget.book.firstPage;
  late final _pages = PdfController(document: openBook(widget.file), initialPage: _page);
  int? _all;
  final _held = <int, (PhotoViewController, PhotoViewScaleStateController)>{}; // each page's place and zoom
  bool _full = false; // the page alone
  bool? _side; // a phone on its side

  @override
  void initState() {
    super.initState();
    windowFull.addListener(_onWindowFull);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final side = isLandscape(context) && !onDesk && !isBigWindow(MediaQuery.sizeOf(context));
    // turned on its side: the page alone, the screen being short; upright again: the bars back
    if (side != (_side ?? false)) {
      _full = side;
      // every page from its start, once laid out anew: one scrolled down on its side would be off the upright screen
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        for (final (place, zoom) in _held.values) {
          zoom.scaleState = PhotoViewScaleState.initial;
          place.position = Offset.zero;
        }
      });
    }
    _side = side;
  }

  /// A computer's window made full screen, or back (F11, Esc).
  void _onWindowFull() {
    if (mounted) setState(() => _full = windowFull.value);
  }

  void _setFull(bool full) {
    setState(() => _full = full);
    if (onDesk) unawaited(setWindowFull(full));
  }

  @override
  void dispose() {
    windowFull.removeListener(_onWindowFull);
    _pages.dispose();
    for (final (place, zoom) in _held.values) {
      place.dispose();
      zoom.dispose();
    }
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
    final chosen = await showSheet<int>(context, builder: (_) => BookPageChoice(page: _page, all: all));
    if (chosen != null && mounted) _pages.jumpToPage(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final all = _all;
    // still: on a computer with no graphics card, a moving dot kept the page's picture waiting for good
    final loading = Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.auto_stories_outlined, size: 40, color: c.line),
        const SizedBox(height: 10),
        Text(t.pageLoading, style: TextStyle(fontSize: 13.5, color: c.faint)),
      ]),
    );
    final side = _side ?? false;
    final turnIcon = onDesk
        ? null
        : IconButton(
            tooltip: isLandscape(context) ? t.turnUpright : t.turnSideways,
            onPressed: () => turnScreen(context),
            icon: const Icon(Icons.screen_rotation_rounded));
    // turned as an Arabic book in every language: the next page is to the left
    final pages = Directionality(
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
          pageBuilder: (_, image, i, document) {
            // whole; on a phone's side as wide as the screen, from its top
            final fit = side ? PhotoViewComputedScale.covered : PhotoViewComputedScale.contained;
            final (place, zoom) = _held[i] ??= (PhotoViewController(), PhotoViewScaleStateController());
            return PhotoViewGalleryPageOptions(
              controller: place,
              scaleStateController: zoom,
              imageProvider: PdfPageImageProvider(image, i, document.id),
              minScale: PhotoViewComputedScale.contained,
              initialScale: fit,
              maxScale: fit * 3.0,
              basePosition: side ? Alignment.topCenter : Alignment.center,
              onTapUp: (_, _, _) => setState(() => _full = !_full),
            );
          },
        ),
      ),
    );
    return TurnsHere(
      child: PopScope(
        canPop: !_full,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && _full) _setFull(false); // back: the bars shown again first
        },
        child: Backdrop(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: _full
                ? null
                : AppBar(
                    title: Text(widget.book.title,
                        textDirection: TextDirection.rtl, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16)),
                    actions: [
                      ?turnIcon,
                      IconButton(
                          tooltip: t.fullScreen, onPressed: () => _setFull(true), icon: const Icon(Icons.fullscreen_rounded)),
                      const HomeButton(),
                    ],
                  ),
            body: PageKeys(
              onTurn: _turn,
              child: Column(children: [
                Expanded(
                  child: SafeArea(
                    top: _full,
                    bottom: _full,
                    child: Stack(children: [
                      Positioned.fill(child: pages),
                      if (_full)
                        PositionedDirectional(
                          top: 6,
                          end: 6,
                          child: Material(
                            color: c.card.withValues(alpha: 0.88),
                            shape: StadiumBorder(side: BorderSide(color: c.line)),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              ?turnIcon,
                              IconButton(
                                  tooltip: t.leaveFullScreen,
                                  onPressed: () => _setFull(false),
                                  icon: const Icon(Icons.fullscreen_exit_rounded)),
                            ]),
                          ),
                        ),
                    ]),
                  ),
                ),
                if (!_full)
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
          ),
        ),
      ),
    );
  }
}

/// A page chosen: all of them by number, the one read now marked and in view; in a long book, typed too.
class BookPageChoice extends StatefulWidget {
  final int page, all;
  const BookPageChoice({super.key, required this.page, required this.all});

  @override
  State<BookPageChoice> createState() => _BookPageChoiceState();
}

class _BookPageChoiceState extends State<BookPageChoice> {
  static const _tall = 48.0, _gap = 8.0, _wide = 68.0;
  final _scroll = ScrollController();
  String _typed = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final p = _scroll.position, across = (context.size!.width - 36 + _gap) / (_wide + _gap);
      final row = (widget.page - 1) ~/ across.ceil();
      _scroll.jumpTo((row * (_tall + _gap) - p.viewportDimension / 2 + _tall / 2).clamp(0, p.maxScrollExtent));
    });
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
    // a number typed: the pages that begin with it
    final pages = [for (var n = 1; n <= widget.all; n++) if ('$n'.startsWith(_typed)) n];
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(t.bookGoTo,
              textAlign: TextAlign.center, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.text)),
          const SizedBox(height: 14),
          if (widget.all > 60) ...[
            TextField(
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.go,
              decoration: InputDecoration(hintText: t.bookPageNumber, prefixIcon: Icon(Icons.search_rounded, color: c.primary)),
              onChanged: (v) => setState(() => _typed = v
                  .replaceAllMapped(RegExp('[٠-٩]'), (m) => '${m[0]!.codeUnitAt(0) - 0x660}')
                  .replaceAll(RegExp('[^0-9]'), '')
                  .replaceFirst(RegExp('^0+'), '')),
              onSubmitted: (_) {
                final n = int.tryParse(_typed);
                if (n != null && n <= widget.all) Navigator.pop(context, n);
              },
            ),
            const SizedBox(height: 12),
          ],
          Flexible(
            child: GridView.builder(
              controller: _scroll,
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: 18),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: _wide, mainAxisExtent: _tall, mainAxisSpacing: _gap, crossAxisSpacing: _gap),
              itemCount: pages.length,
              itemBuilder: (context, i) {
                final n = pages[i], now = n == widget.page;
                return Material(
                  color: now ? c.primary : c.card,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12), side: BorderSide(color: now ? c.primary : c.line)),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => Navigator.pop(context, n),
                    child: Center(
                      child: Text('$n',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700, color: now ? c.onPrimary : c.text)),
                    ),
                  ),
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}
