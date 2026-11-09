// The Quran page, where the app opens: the Mushaf pages (one list scrolling down from page to page, moving by itself
// as you recite: a page begun comes to the top),
// the marker on the word you are at, and the microphone, with two options: checking mistakes (reciting from memory,
// the words coloured by their verdicts; needs the server) or only following, and hiding the text (each word shows as
// it is said). It opens where the reader was, with the options as they left them. A reciter playing keeps the page on
// the ayah they read; the top bar sets the text size.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:go_router/go_router.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

import '../../data/library.dart';
import '../../data/settings.dart';
import '../../l10n/app_localizations.dart';
import '../../recite/ear.dart';
import '../../recite/haptics.dart';
import '../../recite/recitation.dart';
import '../../services.dart';
import '../../app.dart' show quranAddress;
import '../../platform/fullscreen.dart';
import '../ai_note.dart';
import '../ayah_sheet.dart';
import '../bookmarks_sheet.dart';
import '../errors.dart';
import '../mistakes_soon.dart';
import '../mushaf/mushaf_page.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/mic_button.dart';
import '../widgets/player_bar.dart';
import '../widgets/sheet.dart';
import '../word_sheet.dart';
import 'home_screen.dart' show SetupFailed;
import 'summary_sheet.dart';

/// For testing on a phone: `--dart-define=TALQIN_AUTOSTART=follow` (or memorize) starts that recitation by itself once
/// the phone's ear is ready, and TALQIN_AUTOSTOP=(seconds) stops it after that long.
const autoStart = String.fromEnvironment('TALQIN_AUTOSTART');
const autoStopS = int.fromEnvironment('TALQIN_AUTOSTOP');

class QuranScreen extends StatefulWidget {
  final int? start; // a word to open at (a surah chosen); null: where the reader was
  final bool auto; // the place is not given: found from the recitation
  final bool live; // the recitation is already going on (found on the find screen)

  const QuranScreen({super.key, this.start, this.auto = false, this.live = false});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> with WidgetsBindingObserver {
  late final Services s = context.talqin;
  late final Recitation r = s.recitation;
  QuranIndex get index => s.library.index!;
  // The pages: a list from page 1 to the last, built around the page it was opened (or last jumped) at ([_anchor]:
  // at the list's offset 0), so any page is there at once whatever the pages' heights.
  int _anchor = 1;
  int _builds = 0; // times the list was built around a page: each time a new list, at its offset 0
  ScrollController _scroll = ScrollController(keepScrollOffset: false);
  final Map<int, GlobalKey> _pageKeys = {}; // each page built, to find the one in view
  final _listKey = GlobalKey();
  int? _inView; // the page in view (the top bar's title, the bookmarks)
  bool _dragging = false; // the reader is moving the list by hand
  bool _swipeHint = false; // swiped sideways (as to turn a page): an arrow says the pages go down
  Timer? _hintTimer;
  double _swiped = 0; // ...how far, in this sideways drag
  int? _start; // where a recitation starts when nothing else says (null: found from the recitation)
  int? _followPage; // the page of where the reciter is
  int? _manualPage; // a page scrolled to by hand
  DateTime _manualAt = DateTime(0); // ...when
  int? _lastWhere; // the word the page follows, at the last marker change
  int? _tapped; // following, not reciting: a word tapped to start from
  final Set<int> _revealed = {}; // hidden words tapped to peek at (hidden again at the next start)
  final Set<int> _recited = {}; // hidden: words recited in the earlier recitations here, still shown at the next start
  int? _foundShown;
  bool _showFound = false;
  Timer? _foundTimer;
  Status _lastStatus = Status.idle;
  bool _summaryShown = false;
  bool _ready = false; // set up for this screen (once the Mushaf text is there, just after the first frame)
  final ValueNotifier<Marker> _played = ValueNotifier(const Marker(null, null)); // the word the reciter reads
  int? _playPage; // ...its page
  int? _lastPlace; // where the reader last was: a page turned to, the reciter's word, their recitation's next word
  bool _full = false; // full screen: only the page (and the microphone while reciting)
  Object? _playError; // the last one told

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      s.settings.addListener(_onSettings);
      s.library.addListener(_setUp);
      _setUp();
    });
  }

  /// Once the Mushaf text is there: the place to open at, the recitation's state.
  void _setUp() {
    if (_ready || !mounted || s.library.index == null) return;
    _start = widget.auto ? null : widget.start ?? s.settings.lastWord ?? index.startWord(1, 1);
    if (_start != null) _start = _start!.clamp(0, index.length - 1);
    if (!widget.live) {
      r.clear();
      if (autoStart.isNotEmpty) s.settings.checkMistakes = autoStart == Mode.memorize.name;
      r.mode = _wanted;
      if (_start != null) r.marker.value = Marker(_start! - 1, null, before: true);
    }
    if (s.player.active) s.player.stop(); // a reciter still reading on the page before (this is another place)
    r.addListener(_onChange);
    r.marker.addListener(_onMarker);
    s.player.addListener(_onPlayer);
    s.player.word.addListener(_onPlayed);
    _ready = true;
    _onMarker();
    _onChange();
    _aiNoteCheck();
    if (autoStart.isNotEmpty && !widget.live) _autoStart();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    s.settings.removeListener(_onSettings);
    s.library.removeListener(_setUp);
    if (_ready) {
      _savePlace();
      r.removeListener(_onChange);
      r.marker.removeListener(_onMarker);
      s.player.removeListener(_onPlayer);
      s.player.word.removeListener(_onPlayed);
      if (s.player.active) s.player.stop(); // the reciter stops with the page
    }
    if (_full) leaveFullscreen();
    _played.dispose();
    _foundTimer?.cancel();
    _hintTimer?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  static bool _aiNoted = false; // the AI warning shown since mistake checking was last turned on (this run)

  /// Mistake checking on: the warning that mistakes are found by AI, once each time it is turned on (unless the
  /// reader asked not to see it again); its amber icon in the dock shows it again.
  void _aiNoteCheck() {
    if (!_mistakes) {
      _aiNoted = false;
      return;
    }
    if (_aiNoted || s.settings.aiNoteHidden) return;
    _aiNoted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) showAiNote(context);
    });
  }

  void _onSettings() {
    if (!mounted) return;
    _aiNoteCheck();
    if (!s.settings.hideText) {
      _revealed.clear();
      _recited.clear(); // hidden again later: a new test, from nothing shown
    }
    setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // a phone cannot listen in the background: the recitation ends when the app leaves the screen
    if ((state == AppLifecycleState.paused || state == AppLifecycleState.hidden) && r.status == Status.mic) r.stop();
    if (state == AppLifecycleState.paused && _ready) _savePlace();
  }

  /// Checking mistakes (the setting; during a recitation, how it was started).
  /// How the next recitation starts: checking mistakes or only following (the option).
  Mode get _wanted => _mistakes ? Mode.memorize : Mode.follow;

  /// Mistakes checked: chosen, and the server can (the production server cannot yet).
  bool get _mistakes => s.settings.checkMistakes && s.library.mistakes;

  /// How the page shows what was heard: as the recitation on it was started (its results are its own: a recitation
  /// only followed has no verdicts to show, whatever the option says now), else as the next one will start.
  Mode get _mode => r.busy || r.pieces.isNotEmpty ? r.mode : _wanted;

  /// Where the reciter is (App.tsx's `at`): the word being started (a guess after a pause), the word just heard, or
  /// before anything is heard the word they are about to say.
  int? _at() {
    final m = r.marker.value;
    if (m.next != null) return m.next;
    final cur = m.current;
    if (cur == null) return null;
    return m.before ? (cur + 1).clamp(0, index.length - 1) : cur; // before: nothing heard yet since the start or a tap
  }

  Candidate? get _guess =>
      r.marker.value.current == null && r.found == null && _start == null && r.candidates.isNotEmpty
          ? r.candidates.first
          : null;

  int? _where() => _at() ?? r.found ?? _start ?? _guess?.w0;

  /// The page on the screen.
  int? get _shownPage => _inView ?? _manualPage ?? _followPage;

  /// The list moves by itself (to the reciter's word) only when the reader is not moving it, nor did a moment ago.
  bool _mayScroll() => !_dragging && DateTime.now().difference(_manualAt) >= const Duration(seconds: 2);

  /// Page [page] is built (in view or near it): the page itself moves the list to its marker, smoothly.
  bool _isBuilt(int page) => _pageKeys[page]?.currentContext != null;

  /// The list built again around [page], its top at the top of the screen (in a setState): far pages at once.
  void _reanchor(int page) {
    final old = _scroll;
    _anchor = page.clamp(1, index.pageCount);
    _builds++;
    _scroll = ScrollController(keepScrollOffset: false);
    _pageKeys.clear();
    _inView = _anchor;
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  /// The page in the middle of the screen (the one that fills most of it: the one being read).
  void _findInView() {
    final list = _listKey.currentContext?.findRenderObject();
    if (list is! RenderBox || !list.hasSize) return;
    final y = list.size.height * 0.5;
    for (final MapEntry(key: page, value: key) in _pageKeys.entries) {
      final box = key.currentContext?.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize) continue;
      final top = box.localToGlobal(Offset.zero, ancestor: list).dy;
      if (top <= y && top + box.size.height > y) {
        if (page != _inView) setState(() => _inView = page);
        return;
      }
    }
  }

  /// The reader stopped moving the list: the page they moved to is where a recitation starts and where they were.
  void _movedByHand() {
    _findInView();
    final p = _inView;
    if (p == null) return;
    setState(() => _manualPage = p == _followPage ? null : p);
    if (_manualPage != null) {
      _lastPlace = index.pageFirst[p - 1];
      _savePlace();
    }
  }

  /// Kept for the next time (the dashboard's "continue"): wherever the reader last was: the page they turned to, the
  /// word the reciter read, or where their own recitation got to.
  void _savePlace() {
    if (s.library.index == null || r.busy) return;
    final w = _lastPlace ?? _where();
    if (w != null) s.settings.setLastWord(w);
  }

  void _onMarker() {
    final w = _where();
    final page = w == null ? null : index.pageOf(w);
    final moved = w != _lastWhere;
    _lastWhere = w;
    final cur = r.marker.value.current;
    if (moved && w != null) {
      // after reciting: on from the word after the last one heard (as the recitation keeps it); else where it opened
      _lastPlace = (r.busy || r.pieces.isNotEmpty) && cur != null ? (cur + 1).clamp(0, index.length - 1) : w;
    }
    if (page == null) {
      if (_followPage == null) setState(() {});
      return;
    }
    final first = _followPage == null;
    final changed = page != _followPage;
    _followPage = page;
    if (first) {
      setState(() => _reanchor(page)); // the pages open at this one
      return;
    }
    if (changed) _manualPage = null;
    // a page near the one in view moves the list itself (mushaf_page.dart); one further away (a place found
    // elsewhere, or the list moved far by hand while reciting): there at once, once the reader leaves the list alone
    if ((changed || (moved && r.status == Status.mic)) && !_isBuilt(page) && _mayScroll()) {
      setState(() => _reanchor(page));
      return;
    }
    if (changed) setState(() {});
  }

  /// The reciter reading: the marker on their word, and the list kept on it (their page moves it, as the reciter's
  /// own; a page far from the one in view comes at once), unless the reader is moving it by hand (or just did). It
  /// stays where it is when they stop.
  void _onPlayed() {
    final w = s.player.word.value;
    _played.value = w == null ? const Marker(null, null) : Marker(w - 1, null, before: true);
    if (w != null) _lastPlace = w;
    final page = w == null ? null : index.pageOf(w);
    if (page == null) return;
    final moved = page != _playPage;
    _playPage = page;
    if (!_isBuilt(page) && _mayScroll()) {
      setState(() => _reanchor(page));
    } else if (moved) {
      setState(() {}); // which page keeps the marker in view
    }
  }

  /// The Mushaf's text size, from the top bar: the page grows or shrinks as the slider moves.
  void _textSize() {
    final t = AppLocalizations.of(context);
    showSheet<void>(
      context,
      scrollControlled: false,
      barrierColor: Colors.black12, // the page stays in sight
      builder: (context) => ListenableBuilder(
        listenable: s.settings,
        builder: (context, _) {
          final c = context.colors;
          final size = s.settings.quranSize;
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(t.quranTextSize, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: c.text)),
              const SizedBox(height: 6),
              Row(children: [
                IconButton(
                  onPressed: size > Settings.minQuranSize ? () => s.settings.quranSize = size - 2 : null,
                  icon: const Icon(Icons.text_decrease_rounded),
                ),
                Expanded(
                  child: Slider(
                    value: size,
                    min: Settings.minQuranSize,
                    max: Settings.maxQuranSize,
                    divisions: 13,
                    onChanged: (v) => s.settings.quranSize = v,
                  ),
                ),
                IconButton(
                  onPressed: size < Settings.maxQuranSize ? () => s.settings.quranSize = size + 2 : null,
                  icon: const Icon(Icons.text_increase_rounded),
                ),
              ]),
            ]),
          );
        },
      ),
    );
  }

  void _onPlayer() {
    if (!mounted) return;
    final e = s.player.error;
    if (e != null && e != _playError) {
      _playError = e;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).audioUnavailable)));
    }
    if (!s.player.active && _playPage != null) {
      _playPage = null;
      // where the reciter stopped: the marker stays on that word (the list does not move), a recitation starts there
      final last = _lastPlace;
      if (!r.busy && last != null) {
        _tapped = null;
        r.marker.value = Marker(last - 1, null, before: true);
      }
      _savePlace();
    }
    setState(() {});
  }

  /// Not reciting: the ayah of word [w], to listen to, or to recite from that word (the microphone opens at once).
  void _ayahSheet(int w) => showAyahSheet(context, index: index, word: w, onFromHere: () {
        _tapped = w;
        r.seek(w);
        _toggle();
      });

  /// The bookmarks: this page marked (or no longer), or one opened (its place, as from the surah list).
  void _bookmarks() {
    final page = _shownPage;
    if (page == null) return;
    showBookmarks(context, index: index, page: page, onOpen: (w) => context.go(quranAddress(word: w)));
  }

  void _enterFull() {
    setState(() => _full = true);
    enterFullscreen(() {
      if (mounted && _full) setState(() => _full = false); // the browser's own full screen left (Esc)
    });
  }

  void _leaveFull() {
    leaveFullscreen();
    if (mounted) setState(() => _full = false);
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
    if (_lastStatus != Status.idle && r.status == Status.idle) {
      _savePlace();
    }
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
    _revealed.clear();
    _recited.clear(); // from the start again: nothing shown
    _tapped = null;
    if (_start != null) r.marker.value = Marker(_start! - 1, null, before: true);
    _followPage = null;
    _onMarker();
  }

  Future<void> _toggle() async {
    if (r.status == Status.mic) return r.stop();
    if (r.busy) return;
    if (s.player.active) await s.player.stop(); // reciting: the reciter is quiet
    // from a word tapped, else the page turned to by hand, else on from where the last recitation stopped, else the
    // place the page opened at (or found)
    final cur = r.marker.value.current;
    final page = _manualPage;
    final int? from;
    if (_tapped != null) {
      from = _tapped;
    } else if (page != null && page != _followPage) {
      from = index.pageFirst[page - 1];
    } else if (r.pieces.isNotEmpty && cur != null) {
      from = cur + 1;
    } else {
      from = _at() ?? _start;
    }
    _tapped = null;
    _revealed.clear(); // peeked words hide again for a new recitation; recited ones stay shown
    _recited.addAll({
      ...r.said,
      for (final MapEntry(key: w, value: v) in r.verdicts.entries)
        if (v.v != Verdict.missing) w,
    });
    await r.start(from, _wanted);
  }

  void _onWord(int w) {
    // the text hidden: a tap on a word not said yet shows just that word (when the reciter is stuck)
    final heard = r.verdicts.containsKey(w) || r.said.contains(w) || _recited.contains(w);
    if (s.settings.hideText && index.q.ayah[w] != 0 && !heard && !_revealed.contains(w)) {
      setState(() => _revealed.add(w));
      if (s.settings.haptics) buzz(Buzz.tick);
      return;
    }
    final v = r.verdicts[w];
    if (_mode == Mode.memorize && v != null) {
      showWordSheet(context, r, WordOf(v, index.q.text[w])); // correct words too: to hear how you said them
      return;
    }
    if (r.busy) {
      if (_mode != Mode.memorize) r.seek(w); // "I am here": follow on from this word
      return;
    }
    _ayahSheet(w); // not reciting: listen to the ayah, or recite from here
  }

  void _setMistakes(bool on) {
    final t = AppLocalizations.of(context);
    s.settings.checkMistakes = on;
    r.dismissError();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(on ? t.mistakesOnHint : t.mistakesOffHint), duration: const Duration(seconds: 2)));
  }

  Future<bool> _confirmStop() async {
    final t = AppLocalizations.of(context);
    final stop = await showDialog<bool>(
      context: context,
      barrierDismissible: false, // answered with its buttons, not closed by a tap beside it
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

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    if (s.library.index == null) {
      return Backdrop(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: ListenableBuilder(
              listenable: s.library,
              builder: (context, _) =>
                  s.library.state == LibraryState.failed ? const SetupFailed() : const SizedBox.shrink(),
            ),
          ),
        ),
      );
    }
    final showPages = _ready && (_followPage != null || _manualPage != null);
    final (title, subtitle) = _pageTitle(t);
    Widget action(String tip, IconData icon, VoidCallback onPressed) => IconButton(
          tooltip: tip,
          onPressed: onPressed,
          icon: Icon(icon),
          visualDensity: VisualDensity.compact,
          constraints: const BoxConstraints.tightFor(width: 40, height: 40),
          padding: EdgeInsets.zero,
        );
    return PopScope(
      canPop: !r.busy && !_full,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (_full) return _leaveFull(); // back: out of full screen first
        if (await _confirmStop() && context.mounted && context.canPop()) context.pop();
      },
      child: Backdrop(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Column(children: [
            SizedBox(height: MediaQuery.paddingOf(context).top), // the status bar stays clear
            // while reciting (and in full screen), the top bar slides up out of the way: more room for the page
            ClipRect(
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
                alignment: Alignment.bottomCenter,
                heightFactor: r.busy || _full ? 0 : 1,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 220),
                  opacity: r.busy || _full ? 0 : 1,
                  child: AppBar(
                    primary: false,
                    automaticallyImplyLeading: false,
                    titleSpacing: 0,
                    leading: IconButton(
                      tooltip: t.homeTitle,
                      onPressed: () => context.canPop() ? context.pop() : context.go('/'),
                      icon: const Icon(Icons.home_rounded),
                    ),
                    title: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Column(key: ValueKey(title + subtitle), crossAxisAlignment: CrossAxisAlignment.start, children: [
                        // every surah of the page: smaller when there are several, shrunk to fit if still too long
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(title, maxLines: 1, style: title.contains(' · ') ? const TextStyle(fontSize: 16) : null),
                        ),
                        if (subtitle.isNotEmpty)
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(subtitle,
                                maxLines: 1, style: TextStyle(fontSize: 12.5, color: c.soft, fontWeight: FontWeight.w400)),
                          ),
                      ]),
                    ),
                    actions: [
                      action(t.quranTextSize, Icons.format_size_rounded, _textSize),
                      action(t.bookmarks, Icons.bookmarks_outlined, _bookmarks),
                      action(t.fullscreen, Icons.fullscreen_rounded, _enterFull),
                      action(t.searchSurah, Icons.search_rounded, () => context.push('/search')),
                      action(t.settingsTitle, Icons.settings_outlined, () => context.push('/settings')),
                      const SizedBox(width: 6),
                    ],
                  ),
                ),
              ),
            ),
            // full screen: a thin strip with the small button out of it, above the page (never over its text)
            // each part keyed: as they come and go together (full screen), the page view stays the same one, on its page
            if (_full)
              Padding(
                key: const ValueKey('full-strip'),
                padding: const EdgeInsetsDirectional.fromSTEB(0, 4, 8, 2),
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Material(
                    color: c.card.withValues(alpha: 0.85),
                    shape: CircleBorder(side: BorderSide(color: c.line)),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: _leaveFull,
                      child: Tooltip(
                        message: t.fullscreenExit,
                        child: Padding(
                          padding: const EdgeInsets.all(5),
                          child: Icon(Icons.fullscreen_exit_rounded, size: 17, color: c.soft),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            if (!_full || r.busy)
              KeyedSubtree(
                key: const ValueKey('banners'),
                child: _Banners(
                  r: r,
                  guess: _guess,
                  showFound: _showFound,
                  // no server to check the words: follow from the same place instead
                  onFollowInstead: () => _setMistakes(false),
                ),
              ),
            Expanded(
              key: const ValueKey('pages'),
              child: Stack(children: [
                Positioned.fill(
                  key: _listKey,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    child: showPages ? _pagesView(context) : _Empty(waiting: r.busy, guessing: r.candidates.isNotEmpty),
                  ),
                ),
              ]),
            ),
            // the reciter reading (also in full screen): which ayah, the speed, the ayah before and after, pause, stop
            if (s.player.active) KeyedSubtree(key: const ValueKey('playing'), child: PlayerBar(player: s.player)),
            if (!_full || r.busy) // full screen: the microphone only while reciting
              _Dock(
                key: const ValueKey('dock'),
                r: r,
                mode: _mode,
                mistakes: _mistakes,
                hide: s.settings.hideText,
                peek: s.settings.hideText,
                onMistakes: () => s.library.mistakes ? _setMistakes(!s.settings.checkMistakes) : showMistakesSoon(context),
                onHide: () => s.settings.hideText = !s.settings.hideText,
                onMic: _toggle,
                onResult: () => showSummary(context, r, onAgain: _again),
                onAiNote: () => showAiNote(context),
              ),
          ]),
        ),
      ),
    );
  }

  /// The page on the screen: its surah (or every surah on it) and its page and juz.
  (String, String) _pageTitle(AppLocalizations t) {
    final page = _shownPage;
    if (page == null) return (t.startAuto, '');
    final q = index.q, first = index.pageFirst[page - 1], last = index.pageLast[page - 1];
    final suras = <int>[];
    for (var w = first; w <= last; w++) {
      if (suras.isEmpty || suras.last != q.sura[w]) suras.add(q.sura[w]);
    }
    final names = [for (final sura in suras) context.surahName(sura)];
    final title = suras.length == 1 ? t.surahName(names.first) : names.join(' · ');
    return (title, '${t.pageN(page)} · ${t.juzN(index.pageJuz(q.sura[first], q.ayah[first]).$2)}');
  }

  Widget _pagesView(BuildContext context) {
    final t = AppLocalizations.of(context);
    final mode = _mode;
    final look = PageLook(
      mode: mode,
      verdicts: r.verdicts,
      said: r.said,
      extras: r.extras,
      hidden: s.settings.hideText,
      basmalaHeard: r.pieces.any((p) => p.special == 'basmala'),
      revealed: _revealed,
      recited: _recited,
    );
    final follows = s.player.active ? _playPage : _followPage;
    Widget page(int p) {
      final first = index.pageFirst[p - 1];
      return KeyedSubtree(
        key: _pageKeys[p] ??= GlobalKey(),
        child: MushafPage(
          index: index,
          page: p,
          look: look,
          marker: s.player.active ? _played : r.marker,
          fontSize: s.settings.quranSize,
          follows: p == follows,
          mayScroll: _mayScroll,
          surahTitle: (sura) => t.surahName(context.surahName(sura)),
          pageLabel: '${t.pageN(p)} · ${t.juzN(index.pageJuz(index.q.sura[first], index.q.ayah[first]).$2)}',
          onWord: _onWord,
          onExtra: (x) => showWordSheet(context, r, ExtraOf(x)),
          onAyahEnd: (w) {
            if (!r.busy) _ayahSheet(w);
          },
        ),
      );
    }

    final list = Directionality(
      textDirection: TextDirection.rtl, // a Mushaf's text, whatever the app's language
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.depth != 0) return false;
          if (n is ScrollStartNotification && n.dragDetails != null) {
            _dragging = true;
            if (_swipeHint) setState(() => _swipeHint = false); // scrolling down: understood
          }
          if (_dragging) _manualAt = DateTime.now();
          if (n is ScrollUpdateNotification) _findInView();
          if (n is ScrollEndNotification) {
            if (_dragging) {
              _dragging = false;
              _movedByHand();
            } else {
              _findInView();
            }
          }
          return false;
        },
        child: CustomScrollView(
          key: ValueKey(_builds), // built again around a page far away (or the same one): at its top at once
          controller: _scroll,
          center: const ValueKey('from-anchor'),
          scrollCacheExtent: const ScrollCacheExtent.viewport(1), // the next page is ready before the reciter gets to it
          slivers: [
            // the pages before the anchor, going up
            SliverList(delegate: SliverChildBuilderDelegate((_, i) => page(_anchor - 1 - i), childCount: _anchor - 1)),
            SliverList(
              key: const ValueKey('from-anchor'),
              delegate: SliverChildBuilderDelegate((_, i) => page(_anchor + i), childCount: index.pageCount - _anchor + 1),
            ),
            SliverToBoxAdapter(child: SizedBox(height: 24 + MediaQuery.paddingOf(context).bottom)),
          ],
        ),
      ),
    );
    // a swipe to the side, as to turn a page in a book: an arrow shows the pages go down
    return GestureDetector(
      onHorizontalDragStart: (_) => _swiped = 0,
      onHorizontalDragUpdate: (d) => _swiped += d.delta.dx.abs(),
      onHorizontalDragEnd: (d) {
        if (_swiped < 60 && (d.primaryVelocity ?? 0).abs() < 300) return;
        _hintTimer?.cancel();
        setState(() => _swipeHint = true);
        _hintTimer = Timer(const Duration(seconds: 5), () {
          if (mounted) setState(() => _swipeHint = false);
        });
      },
      child: Stack(children: [
        Positioned.fill(child: list),
        Positioned(
          left: 0,
          right: 0,
          bottom: 28,
          child: IgnorePointer(
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 250),
              opacity: _swipeHint ? 1 : 0,
              child: Center(child: _ScrollDownHint(on: _swipeHint)),
            ),
          ),
        ),
      ]),
    );
  }
}

/// An arrow that bounces down, and what it means: the pages go down, not to the side.
class _ScrollDownHint extends StatefulWidget {
  final bool on;
  const _ScrollDownHint({required this.on});

  @override
  State<_ScrollDownHint> createState() => _ScrollDownHintState();
}

class _ScrollDownHintState extends State<_ScrollDownHint> with SingleTickerProviderStateMixin {
  late final AnimationController _bounce = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));

  @override
  void initState() {
    super.initState();
    if (widget.on) _bounce.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(_ScrollDownHint old) {
    super.didUpdateWidget(old);
    if (widget.on && !_bounce.isAnimating) _bounce.repeat(reverse: true);
    if (!widget.on && _bounce.isAnimating) _bounce.stop();
  }

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.line),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(t.scrollDownHint, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.text)),
        AnimatedBuilder(
          animation: _bounce,
          builder: (context, child) =>
              Transform.translate(offset: Offset(0, 6 * Curves.easeInOut.transform(_bounce.value)), child: child),
          child: Icon(Icons.keyboard_double_arrow_down_rounded, size: 30, color: c.primary),
        ),
      ]),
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
        kind: e is QuietStop ? NoteKind.info : NoteKind.danger, // stopped by itself: not a fault
        icon: e is QuietStop ? Icons.mic_off_rounded : null,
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
                  icon: const Icon(Icons.settings_outlined, size: 18),
                  label: Text(t.openSettings),
                ),
              ])
            : null,
        child: Text(errorText(context, e, r.mode)),
      ));
    }
    final there = r.elsewhere;
    if (there != null) {
      // heard in another surah: nothing moved; go there, or stay (asked again at the next phrase from there)
      notes.add(Note(
        key: const ValueKey('elsewhere'),
        kind: NoteKind.warn,
        icon: Icons.swap_horiz_rounded,
        action: Wrap(spacing: 8, children: [
          FilledButton.tonal(onPressed: r.goElsewhere, child: Text(t.goThere)),
          TextButton(onPressed: r.stayHere, child: Text(t.stayHere)),
        ]),
        child: Text(t.elsewhereAsk(t.surahName(context.surahName(there.sura)), there.ayah == 0 ? 1 : there.ayah)),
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

/// The bottom: the two options (check mistakes, hide the text), the microphone, and the status (with the counts while
/// reciting from memory).
class _Dock extends StatelessWidget {
  final Recitation r;
  final Mode mode;
  final bool mistakes, hide;
  final bool peek; // the text is hidden: say that a tap shows a word
  final VoidCallback onMistakes, onHide, onMic, onResult, onAiNote;
  const _Dock(
      {super.key,
      required this.r,
      required this.mode,
      required this.mistakes,
      required this.hide,
      required this.peek,
      required this.onMistakes,
      required this.onHide,
      required this.onMic,
      required this.onResult,
      required this.onAiNote});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final memorize = mode == Mode.memorize;
    final mic = switch (r.status) {
      Status.idle => MicState.idle,
      Status.connecting => MicState.connecting,
      Status.mic => MicState.listening,
      Status.finishing => MicState.finishing,
    };
    final Widget end;
    if (r.busy) {
      final (statusText, dot) = switch (r.status) {
        Status.connecting => (r.loadingModel ? t.statusLoadingModel : t.statusConnecting, Palette.amber500),
        Status.finishing => (t.statusFinishing, Palette.amber500),
        _ => (t.statusListening, Palette.red500),
      };
      end = Row(mainAxisSize: MainAxisSize.min, children: [
        Flexible(
          child: Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
            Row(mainAxisSize: MainAxisSize.min, children: [
              StatusDot(color: dot, pulse: true),
              const SizedBox(width: 6),
              Flexible(child: Text(statusText, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: c.text))),
            ]),
            if (r.tracking != null) ...[
              const SizedBox(height: 4),
              // who follows: an icon only (its words for screen readers)
              Icon(
                r.tracking == Tracking.server
                    ? Icons.cloud_outlined
                    : kIsWeb
                        ? Icons.computer_rounded
                        : Icons.smartphone_rounded,
                size: 15,
                color: c.soft,
                semanticLabel: r.tracking == Tracking.device ? t.trackedByDevice : t.trackedByServer,
              ),
            ],
          ]),
        ),
        if (memorize) ...[const SizedBox(width: 4), _CountsButton(r: r)],
      ]);
    } else if (memorize && r.verdicts.isNotEmpty) {
      end = FilledButton.tonalIcon(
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
      );
    } else {
      end = Text(peek ? t.peekHint : (mistakes ? t.memorizeTapHint : t.followTapHint),
          textAlign: TextAlign.end, style: TextStyle(fontSize: 11.5, color: c.faint, height: 1.4));
    }
    return Container(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: c.line)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 18, offset: const Offset(0, -4))],
      ),
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                // checking mistakes is chosen before reciting: the server is told when the recitation starts
                _Option(
                    icon: Icons.spellcheck_rounded,
                    label: t.optionMistakes,
                    tooltip: t.modeMemorizeTitle,
                    on: mistakes,
                    onTap: r.busy ? null : onMistakes,
                    // mistakes are found by AI: the warning again, from an amber badge on it
                    badge: mistakes ? (t.aiNoteIcon, onAiNote) : null),
                const SizedBox(width: 6),
                _Option(
                    icon: Icons.visibility_off_rounded,
                    label: t.optionHide,
                    tooltip: t.hideText,
                    on: hide,
                    onTap: onHide),
              ]),
            ),
          ),
          MicButton(
            state: mic,
            level: r.mic.level,
            size: 50,
            halo: 1.36,
            tooltip: r.status == Status.mic ? t.stop : t.startReciting,
            onPressed: r.status == Status.idle || r.status == Status.mic ? onMic : null,
          ),
          Expanded(child: Align(alignment: AlignmentDirectional.centerEnd, child: end)),
        ]),
      ),
    );
  }
}

/// A round option button with its name under it: tinted emerald when on.
class _Option extends StatelessWidget {
  final IconData icon;
  final String label, tooltip;
  final bool on;
  final VoidCallback? onTap; // null: cannot change now
  final (String, VoidCallback)? badge; // a small amber "!" on its corner, and what it opens (even while reciting)
  const _Option(
      {required this.icon, required this.label, required this.tooltip, required this.on, required this.onTap, this.badge});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final option = Semantics(
      toggled: on,
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: Opacity(
          opacity: onTap == null ? 0.45 : 1,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: on ? c.primarySoft : c.cardHigh,
                    border: Border.all(color: on ? c.primary : c.line, width: on ? 1.5 : 1),
                  ),
                  child: Icon(icon, size: 18, color: on ? c.primary : c.soft),
                ),
                const SizedBox(height: 2),
                Text(label,
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: on ? c.primaryText : c.soft)),
              ]),
            ),
          ),
        ),
      ),
    );
    final b = badge;
    if (b == null) return option;
    return Stack(clipBehavior: Clip.none, children: [
      option,
      PositionedDirectional(
        top: -4,
        end: -6,
        child: Tooltip(
          message: b.$1,
          child: InkResponse(
            onTap: b.$2,
            radius: 18,
            child: Padding(
              padding: const EdgeInsets.all(4), // a larger place to tap than the badge
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                    color: c.warnBg, shape: BoxShape.circle, border: Border.all(color: c.warnIcon, width: 1.2)),
                child: Icon(Icons.priority_high_rounded, size: 12, color: c.warnIcon),
              ),
            ),
          ),
        ),
      ),
    ]);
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
      onPressed: () => showSheet<void>(
        context,
        scrollControlled: false,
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
