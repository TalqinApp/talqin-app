// Reciting: the Mushaf pages (swiped right to left, turning by themselves as you recite), the marker on the word you
// are at, and the microphone. Reciting from memory, the words appear as they are said, coloured by their verdicts.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

import '../../data/library.dart';
import '../../data/settings.dart';
import '../../l10n/app_localizations.dart';
import '../../recite/ear.dart';
import '../../recite/recitation.dart';
import '../../services.dart';
import '../mushaf/mushaf_page.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/mic_button.dart';
import '../errors.dart';
import '../word_sheet.dart';
import 'summary_sheet.dart';

/// For testing on a phone: `--dart-define=TALQIN_AUTOSTART=follow` (or memorize) starts that recitation by itself once
/// the phone's ear is ready, and TALQIN_AUTOSTOP=(seconds) stops it after that long.
const autoStart = String.fromEnvironment('TALQIN_AUTOSTART');
const autoStopS = int.fromEnvironment('TALQIN_AUTOSTOP');

class ReciteScreen extends StatefulWidget {
  final Mode mode;
  final int? start; // the first word chosen (null: found from the recitation)
  final bool live; // the recitation is already going on (found on the find screen)

  const ReciteScreen({super.key, required this.mode, this.start, this.live = false});

  @override
  State<ReciteScreen> createState() => _ReciteScreenState();
}

class _ReciteScreenState extends State<ReciteScreen> with WidgetsBindingObserver {
  late final Services s = context.talqin;
  late final Recitation r = s.recitation;
  late final QuranIndex index = s.library.index!;
  PageController? _pages;
  int? _followPage; // the page of where the reciter is
  int? _manualPage; // a page turned by hand
  bool _turning = false; // the page view moving by itself
  int? _tapped; // following, not reciting: a word tapped to start from
  int? _foundShown;
  bool _showFound = false;
  Timer? _foundTimer;
  Status _lastStatus = Status.idle;
  bool _summaryShown = false;
  bool _ready = false; // the recitation was set up for this screen (just after its first frame)

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!widget.live) {
        r.clear();
        r.mode = widget.mode;
        if (widget.start != null) r.marker.value = Marker(widget.start! - 1, null);
      } else {
        r.mode = widget.mode;
      }
      r.addListener(_onChange);
      r.marker.addListener(_onMarker);
      _ready = true;
      _onMarker();
      _onChange();
      if (autoStart == widget.mode.name && !widget.live) _autoStart();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    r.removeListener(_onChange);
    r.marker.removeListener(_onMarker);
    _foundTimer?.cancel();
    _pages?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // a phone cannot listen in the background: the recitation ends when the app leaves the screen
    if ((state == AppLifecycleState.paused || state == AppLifecycleState.hidden) && r.status == Status.mic) r.stop();
  }

  /// Where the reciter is (App.tsx's `at`): the word being started (a guess after a pause), the word just heard, or
  /// before anything is heard the word after the one before the chosen start.
  int? _at() {
    final m = r.marker.value;
    if (m.next != null) return m.next;
    final cur = m.current;
    if (cur == null) return null;
    final heard = r.verdicts.containsKey(cur) || r.said.contains(cur);
    return heard ? cur : (cur + 1).clamp(0, index.length - 1);
  }

  Candidate? get _guess =>
      r.marker.value.current == null && r.found == null && widget.start == null && r.candidates.isNotEmpty
          ? r.candidates.first
          : null;

  int? _where() => _at() ?? r.found ?? widget.start ?? _guess?.w0;

  void _onMarker() {
    final w = _where();
    final page = w == null ? null : index.pageOf(w);
    if (page == _followPage) return;
    final first = _followPage == null;
    _followPage = page;
    _manualPage = null;
    if (page == null) return setState(() {});
    if (_pages == null || !_pages!.hasClients) {
      // the pages are not on the screen yet: they will open at this one
      _pages?.dispose();
      setState(() => _pages = PageController(initialPage: page - 1));
      return;
    }
    final now = _pages!.page?.round() ?? page - 1;
    _turning = true;
    final done = (now - (page - 1)).abs() == 1 && !first
        ? _pages!.animateToPage(page - 1, duration: const Duration(milliseconds: 380), curve: Curves.easeInOutCubic)
        : Future(() => _pages!.jumpToPage(page - 1));
    done.whenComplete(() => _turning = false);
    setState(() {});
  }

  void _onChange() {
    if (!mounted) return;
    // the place was just found: a banner for a few seconds
    if (r.found != null && r.found != _foundShown) {
      _foundShown = r.found;
      _showFound = true;
      _foundTimer?.cancel();
      _foundTimer = Timer(const Duration(seconds: 4), () {
        if (mounted) setState(() => _showFound = false);
      });
    }
    // reciting from memory ended: the result
    if (_lastStatus != Status.idle && r.status == Status.idle && r.mode == Mode.memorize && r.verdicts.isNotEmpty && !_summaryShown) {
      _summaryShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showSummary(context, r, onAgain: _again);
      });
    }
    if (r.status == Status.mic) _summaryShown = false;
    _lastStatus = r.status;
    _onMarker();
    setState(() {});
  }

  Future<void> _autoStart() async {
    while (mounted && (s.ear.status.kind == EarKind.loading || s.ear.status.kind == EarKind.starting)) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }
    if (!mounted) return;
    await _toggle();
    if (autoStopS > 0) Timer(Duration(seconds: autoStopS), () => r.stop());
  }

  void _again() {
    r.clear();
    _tapped = null;
    if (widget.start != null) r.marker.value = Marker(widget.start! - 1, null);
    _followPage = null;
    _onMarker();
  }

  Future<void> _toggle() async {
    if (r.status == Status.mic) return r.stop();
    if (r.busy) return;
    // from a word tapped, else on from where the last recitation stopped, else the chosen start (or found)
    final cur = r.marker.value.current;
    final from = _tapped ?? (r.pieces.isNotEmpty && cur != null ? cur + 1 : widget.start);
    _tapped = null;
    await r.start(from, widget.mode);
  }

  void _onWord(int w) {
    if (widget.mode != Mode.memorize) {
      // "I am here": follow on from this word
      if (!r.busy) _tapped = w;
      r.seek(w);
      return;
    }
    final v = r.verdicts[w];
    if (v != null) showWordSheet(context, r, WordOf(v, index.q.text[w])); // correct words too: to hear how you said them
  }

  Future<bool> _confirmStop() async {
    final t = AppLocalizations.of(context);
    final stop = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.stopTitle),
        content: Text(t.stopBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.keepReciting)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t.stop)),
        ],
      ),
    );
    if (stop == true) await r.stop();
    return stop == true;
  }

  Future<void> _textSize() async {
    final t = AppLocalizations.of(context);
    await showModalBottomSheet<void>(
      context: context,
      builder: (context) => ListenableBuilder(
        listenable: s.settings,
        builder: (context, _) {
          final c = context.colors;
          return Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 24 + MediaQuery.paddingOf(context).bottom),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(t.textSize, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.text)),
              const SizedBox(height: 10),
              SizedBox(
                height: 110,
                child: Center(
                  child: Text(index.q.text.take(4).join(' '),
                      textDirection: TextDirection.rtl,
                      maxLines: 1,
                      overflow: TextOverflow.fade,
                      softWrap: false,
                      style: TextStyle(fontFamily: quranFont, fontSize: s.settings.quranSize, color: c.quranText, height: 2)),
                ),
              ),
              Row(children: [
                Text('A', style: TextStyle(fontSize: 14, color: c.soft)),
                Expanded(
                  child: Slider(
                    value: s.settings.quranSize,
                    min: Settings.minQuranSize,
                    max: Settings.maxQuranSize,
                    divisions: 13,
                    onChanged: (v) => s.settings.quranSize = v,
                  ),
                ),
                Text('A', style: TextStyle(fontSize: 22, color: c.soft, fontWeight: FontWeight.w700)),
              ]),
            ]),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final memorize = widget.mode == Mode.memorize;
    final showPages = _ready && (_followPage != null || _manualPage != null);
    return PopScope(
      canPop: !r.busy,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmStop() && context.mounted) context.pop();
      },
      child: Backdrop(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Column(children: [
            SizedBox(height: MediaQuery.paddingOf(context).top), // the status bar stays clear
            // while reciting, the top bar slides up out of the way: more room for the page
            ClipRect(
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
                alignment: Alignment.bottomCenter,
                heightFactor: r.busy ? 0 : 1,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 220),
                  opacity: r.busy ? 0 : 1,
                  child: AppBar(
            primary: false,
            titleSpacing: 0,
            title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(memorize ? t.modeMemorizeShort : t.modeFollowTitle),
              ValueListenableBuilder(
                valueListenable: r.marker,
                builder: (context, _, _) => AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Text(_placeText(t), key: ValueKey(_placeText(t)),
                      style: TextStyle(fontSize: 12.5, color: c.soft, fontWeight: FontWeight.w400)),
                ),
              ),
            ]),
            actions: [
              if (memorize)
                ListenableBuilder(
                  listenable: s.settings,
                  builder: (context, _) => IconButton(
                    tooltip: t.hideText,
                    isSelected: s.settings.hideText,
                    onPressed: () => s.settings.hideText = !s.settings.hideText,
                    icon: const Icon(Icons.visibility_rounded),
                    selectedIcon: Icon(Icons.visibility_off_rounded, color: c.primary),
                  ),
                ),
              IconButton(tooltip: t.textSize, onPressed: _textSize, icon: const Icon(Icons.format_size_rounded)),
              const SizedBox(width: 4),
            ],
                  ),
                ),
              ),
            ),
            _Banners(
              r: r,
              guess: _guess,
              showFound: _showFound,
              // no server to check the words: follow the recitation from the same place instead
              onFollowInstead: () => context.pushReplacement('/recite/${Mode.follow.name}?word=${_at() ?? widget.start ?? index.startWord(1, 1)}'),
            ),
            Expanded(
              child: Stack(children: [
                Positioned.fill(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    child: showPages ? _pagesView(context) : _Empty(waiting: r.busy, guessing: r.candidates.isNotEmpty),
                  ),
                ),
                if (_manualPage != null && _followPage != null && _manualPage != _followPage)
                  Positioned(
                    bottom: 12,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: FilledButton.tonalIcon(
                        onPressed: () {
                          _turning = true;
                          _pages?.animateToPage(_followPage! - 1,
                              duration: const Duration(milliseconds: 380), curve: Curves.easeInOutCubic)
                              .whenComplete(() => _turning = false);
                          setState(() => _manualPage = null);
                        },
                        style: FilledButton.styleFrom(backgroundColor: c.warnBg, foregroundColor: c.warnText),
                        icon: const Icon(Icons.my_location_rounded, size: 18),
                        label: Text('${t.backToPlace} · ${t.pageN(_followPage!)}'),
                      ),
                    ),
                  ),
              ]),
            ),
            _Dock(r: r, mode: widget.mode, onMic: _toggle, onResult: () => showSummary(context, r, onAgain: _again)),
          ]),
        ),
      ),
    );
  }

  String _placeText(AppLocalizations t) {
    final at = _at() ?? r.found ?? widget.start;
    if (at == null) return t.startAuto;
    final sura = index.q.sura[at], ayah = index.q.ayah[at];
    return '${t.surahName(context.surahName(sura))} · ${ayah == 0 ? t.basmala : t.ayahN(ayah)} · ${t.pageN(index.pageOf(at))}';
  }

  Widget _pagesView(BuildContext context) {
    final t = AppLocalizations.of(context);
    _pages ??= PageController(initialPage: (_followPage ?? _manualPage ?? 1) - 1);
    return ListenableBuilder(
      listenable: s.settings,
      builder: (context, _) {
        final look = PageLook(
          mode: widget.mode,
          verdicts: r.verdicts,
          said: r.said,
          extras: r.extras,
          hidden: widget.mode == Mode.memorize && s.settings.hideText,
          basmalaHeard: r.pieces.any((p) => p.special == 'basmala'),
        );
        return Directionality(
          textDirection: TextDirection.rtl, // a Mushaf's pages turn right to left, whatever the app's language
          child: PageView.builder(
            controller: _pages,
            itemCount: index.pageCount,
            onPageChanged: (i) {
              if (_turning) return;
              setState(() => _manualPage = i + 1 == _followPage ? null : i + 1);
            },
            itemBuilder: (context, i) {
              final first = index.pageFirst[i];
              return MushafPage(
                index: index,
                page: i + 1,
                look: look,
                marker: r.marker,
                fontSize: s.settings.quranSize,
                follows: i + 1 == _followPage,
                surahTitle: (sura) => t.surahName(context.surahName(sura)),
                pageLabel: '${t.pageN(i + 1)} · ${t.juzN(index.pageJuz(index.q.sura[first], index.q.ayah[first]).$2)}',
                onWord: _onWord,
                onExtra: (x) => showWordSheet(context, r, ExtraOf(x)),
              );
            },
          ),
        );
      },
    );
  }
}

/// The notes above the text: an error, the place just found, the likely place while unsure, the isti'adha and basmala.
class _Banners extends StatelessWidget {
  final Recitation r;
  final Candidate? guess;
  final bool showFound;
  final VoidCallback onFollowInstead;
  const _Banners({required this.r, required this.guess, required this.showFound, required this.onFollowInstead});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final notes = <Widget>[];
    if (r.loadingModel) {
      notes.add(Note(key: const ValueKey('loading'), kind: NoteKind.info, icon: Icons.memory_rounded, child: Text(t.loadingModelHint)));
    }
    final e = r.error;
    if (e != null) {
      notes.add(Note(
        key: const ValueKey('error'),
        kind: NoteKind.danger,
        action: e is ConnectError
            ? Wrap(spacing: 4, children: [
                if (r.mode == Mode.memorize)
                  TextButton.icon(
                    onPressed: onFollowInstead,
                    icon: const Icon(Icons.menu_book_rounded, size: 18),
                    label: Text(t.followInstead),
                  ),
                TextButton.icon(
                  onPressed: () => context.push('/settings'),
                  icon: const Icon(Icons.tune_rounded, size: 18),
                  label: Text(t.openSettings),
                ),
              ])
            : null,
        child: Text(errorText(context, e, r.mode)),
      ));
    }
    final found = r.found;
    if (found != null && showFound) {
      final q = context.talqin.library.index!.q;
      notes.add(Note(
        key: const ValueKey('found'),
        kind: NoteKind.success,
        child: Text('${t.placeFound}: ${t.surahName(context.surahName(q.sura[found]))} · ${t.ayahN(q.ayah[found] == 0 ? 1 : q.ayah[found])}'),
      ));
    }
    final g = guess;
    if (g != null && r.busy) {
      notes.add(Note(
        key: const ValueKey('guess'),
        kind: NoteKind.warn,
        icon: Icons.manage_search_rounded,
        child: Text('${t.surahName(context.surahName(g.sura))} · ${g.ayah == 0 ? t.basmala : t.ayahN(g.ayah)}\n'
            '${t.placeGuess((g.score * 100).round())}'),
      ));
    }
    final ist = r.pieces.any((p) => p.special == 'istiadha'), bas = r.pieces.any((p) => p.special == 'basmala');
    if (ist || bas) {
      notes.add(Wrap(key: const ValueKey('special'), spacing: 8, children: [
        if (ist) Pill(background: c.primarySoft, foreground: c.primaryText, leading: const Icon(Icons.check_rounded), child: Text(t.istiadha)),
        if (bas) Pill(background: c.primarySoft, foreground: c.primaryText, leading: const Icon(Icons.check_rounded), child: Text(t.basmala)),
      ]));
    }
    return AnimatedSize(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: notes.isEmpty
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                for (final n in notes) Padding(padding: const EdgeInsets.only(bottom: 6), child: n),
              ]),
            ),
    );
  }
}

class _Empty extends StatelessWidget {
  final bool waiting, guessing;
  const _Empty({required this.waiting, required this.guessing});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TalqinMark(size: 130, color: c.primary.withValues(alpha: Theme.of(context).brightness == Brightness.dark ? 0.35 : 0.18)),
          const SizedBox(height: 28),
          Text(waiting || guessing ? t.notPlacedYet : t.startToShowText,
              textAlign: TextAlign.center, style: TextStyle(fontSize: 15.5, color: c.soft, height: 1.7)),
        ]),
      ),
    );
  }
}

/// The bottom: the counts (reciting from memory), the status, the microphone, who follows you.
class _Dock extends StatelessWidget {
  final Recitation r;
  final Mode mode;
  final VoidCallback onMic;
  final VoidCallback onResult;
  const _Dock({required this.r, required this.mode, required this.onMic, required this.onResult});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final memorize = mode == Mode.memorize;
    final (statusText, dot, pulse) = switch (r.status) {
      Status.idle => (t.statusIdle, c.faint, false),
      Status.connecting => (r.loadingModel ? t.statusLoadingModel : t.statusConnecting, Palette.amber500, true),
      Status.mic => (t.statusListening, Palette.red500, true),
      Status.finishing => (t.statusFinishing, Palette.amber500, true),
    };
    final mic = switch (r.status) {
      Status.idle => MicState.idle,
      Status.connecting => MicState.connecting,
      Status.mic => MicState.listening,
      Status.finishing => MicState.finishing,
    };
    return Container(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: c.line)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 18, offset: const Offset(0, -4))],
      ),
      padding: EdgeInsets.only(top: 2, bottom: MediaQuery.paddingOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Row(mainAxisSize: MainAxisSize.min, children: [
                  StatusDot(color: dot, pulse: pulse),
                  const SizedBox(width: 8),
                  Flexible(child: Text(statusText, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: c.text))),
                ]),
                if (r.busy && r.tracking != null) ...[
                  const SizedBox(height: 6),
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(r.tracking == Tracking.device ? Icons.smartphone_rounded : Icons.cloud_outlined, size: 14, color: c.soft),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(r.tracking == Tracking.device ? t.trackedByDevice : t.trackedByServer,
                          style: TextStyle(fontSize: 12, color: c.soft)),
                    ),
                  ]),
                ],
              ]),
            ),
            MicButton(
              state: mic,
              level: r.mic.level,
              size: 58,
              tooltip: r.status == Status.mic ? t.stop : t.startReciting,
              onPressed: r.status == Status.idle || r.status == Status.mic ? onMic : null,
            ),
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: memorize && !r.busy && r.verdicts.isNotEmpty
                    ? FilledButton.tonalIcon(
                        onPressed: onResult,
                        style: FilledButton.styleFrom(
                          backgroundColor: c.primarySoft,
                          foregroundColor: c.primaryText,
                          minimumSize: const Size(40, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          visualDensity: VisualDensity.compact,
                        ),
                        icon: const Icon(Icons.insights_rounded, size: 18),
                        label: Text(t.showResult, maxLines: 1, softWrap: false, overflow: TextOverflow.fade),
                      )
                    : memorize
                        ? _CountsButton(r: r)
                        : Text(t.followTapHint,
                            textAlign: TextAlign.end, style: TextStyle(fontSize: 11.5, color: c.faint, height: 1.4)),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

/// Reciting from memory: how many words were right or flagged so far, behind a small button (a dot on it counts the
/// flagged ones).
class _CountsButton extends StatelessWidget {
  final Recitation r;
  const _CountsButton({required this.r});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final flagged = r.verdicts.values.where((v) => v.v != Verdict.ok).length + r.extras.length;
    return IconButton.filledTonal(
      tooltip: t.countsTitle,
      style: IconButton.styleFrom(backgroundColor: c.cardHigh, foregroundColor: c.text),
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        builder: (context) => ListenableBuilder(listenable: r, builder: (context, _) => _Counts(r: r)),
      ),
      icon: Badge(
        isLabelVisible: flagged > 0,
        backgroundColor: c.danger,
        label: Text('$flagged'),
        child: const Icon(Icons.info_outline_rounded),
      ),
    );
  }
}

class _Counts extends StatelessWidget {
  final Recitation r;
  const _Counts({required this.r});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final n = <Verdict, int>{};
    for (final v in r.verdicts.values) {
      n[v.v] = (n[v.v] ?? 0) + 1;
    }
    Widget tile(String label, int count, Color bg, Color fg) => Container(
          width: 98,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
          child: Column(children: [
            Text('$count', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: fg)),
            Text(label, style: TextStyle(fontSize: 12, color: fg)),
          ]),
        );
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 24 + MediaQuery.paddingOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(t.countsTitle, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: c.text)),
        const SizedBox(height: 16),
        Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
          tile(t.countOk, n[Verdict.ok] ?? 0, c.primarySoft, c.primaryText),
          tile(t.countTashkeel, n[Verdict.tashkeel] ?? 0, c.tashkeelBg, c.tashkeelText),
          tile(t.countLetter, n[Verdict.letter] ?? 0, c.letterBg, c.letterText),
          tile(t.countMissing, n[Verdict.missing] ?? 0, c.missingBg, c.missingText),
          tile(t.countUnsure, n[Verdict.unsure] ?? 0, c.unsureBg, c.unsureText),
          tile(t.countExtra, r.extras.length, Palette.orange50.withValues(alpha: dark ? 0.12 : 1), dark ? Palette.orange200 : Palette.orange800),
        ]),
        const SizedBox(height: 14),
        Text(t.tapWordHint, textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: c.soft)),
      ]),
    );
  }
}
