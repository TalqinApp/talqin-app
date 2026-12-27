// The Quran page, where the app opens: the Mushaf pages (one list scrolling down from page to page, moving by itself
// as you recite: a page begun comes to the top),
// the marker on the word you are at, and the microphone, with two options: mistake detection
// (the words coloured by their verdicts; needs the server) or only following, and hiding the text (each word shows as
// it is said). It opens where the reader was (the page from its top, or its surah's title), with the options as they
// left them. Nothing is lit nor boxed until the reader is heard: a recitation finds them wherever they start (no place
// assumed: its first ayah, or where they stopped, may begin with the same words), unless they chose the ayah; an ayah
// asked for (a bookmark, an ayah found by reciting) is boxed. A reciter playing keeps the page on the ayah they read;
// the top bar sets the text size. The phone on its side, the pages (the page images too) scroll down, one as wide as
// the screen or two side by side (reading_mode.dart, rotation.dart).
import 'dart:async';
import 'dart:math' show max, min;

import 'package:flutter/gestures.dart' show PointerScrollEvent;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:go_router/go_router.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

import '../desk_keys.dart';
import '../frame.dart';
import '../../data/library.dart';
import '../../data/mushafs.dart';
import '../../data/settings.dart';
import '../../l10n/app_localizations.dart';
import '../../recite/ear.dart';
import '../../recite/haptics.dart';
import '../../recite/recitation.dart';
import '../../services.dart';
import '../../app.dart' show quranAddress;
import '../../platform/desk.dart';
import '../../platform/desk_window.dart';
import '../../platform/fullscreen.dart';
import '../../platform/online.dart';
import '../ai_note.dart';
import '../ayah_sheet.dart';
import '../bookmarks_sheet.dart';
import '../errors.dart';
import '../mistakes_soon.dart';
import '../mushaf/image_page.dart';
import '../mushaf/mushaf_page.dart';
import '../mushaf/paper.dart' show PaperLook, pageFramed, pageShown, textLabel, textMargin, textWider;
import '../page_look.dart';
import '../peek_ask.dart';
import '../checking_ui.dart';
import '../reading_mode.dart';
import '../rotation.dart';
import '../surah_info.dart' show showSurahInfo;
import '../theme.dart';
import '../tour.dart';
import '../widgets/common.dart';
import '../widgets/mic_button.dart';
import '../widgets/player_bar.dart';
import '../widgets/sheet.dart';
import '../word_sheet.dart';
import 'home_screen.dart' show SetupFailed;
import 'summary_sheet.dart';
import '../widgets/alert.dart';
import '../mic_choice.dart';

/// For testing on a phone: `--dart-define=TALQIN_AUTOSTART=follow` (or memorize) starts that recitation by itself once
/// the phone's ear is ready, and TALQIN_AUTOSTOP=(seconds) stops it after that long.
const autoStart = String.fromEnvironment('TALQIN_AUTOSTART');
const autoStopS = int.fromEnvironment('TALQIN_AUTOSTOP');

class QuranScreen extends StatefulWidget {
  final int? start; // a word to open at (a surah chosen, "continue"); null: where the reader was
  final bool mark; // ...an ayah asked for (a bookmark, an ayah found by reciting): boxed, and brought into view
  final int? markTo; // ...its last word: words start..markTo boxed exactly (similar ayahs, counted another way)
  final bool auto; // the place is not given: found from the recitation
  final bool live; // the recitation is already going on (found on the find screen)

  const QuranScreen({super.key, this.start, this.mark = false, this.markTo, this.auto = false, this.live = false});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> with WidgetsBindingObserver {
  late final Services s = context.talqin;
  late final Recitation r = s.recitation;
  QuranIndex get index => s.mushafs.reading ?? s.library.index!; // as the Mushaf read counts its ayat
  // The pages: a list from page 1 to the last, built around the page it was opened (or last jumped) at ([_anchor]:
  // at the list's offset 0), so any page is there at once whatever the pages' heights.
  int _anchor = 1;
  int _builds = 0; // times the list was built around a page: each time a new list, at its offset 0
  ScrollController _scroll = ScrollController(keepScrollOffset: false);
  PageController _turn = PageController(); // the pages turned by a swipe, one at a time (two side by side: a pair)
  final Map<int, GlobalKey> _pageKeys = {}; // each page built, to find the one in view
  final _listKey = GlobalKey();
  int? _inView; // the page in view (the top bar's title, the bookmarks)
  bool _dragging = false; // the reader is moving the list by hand
  bool _swipeHint = false; // swiped sideways (as to turn a page): an arrow says the pages go down
  bool _overflows = false; // pages swiped: one is taller than the screen (scrolled down inside)
  Timer? _hintTimer;
  double _swiped = 0; // ...how far, in this sideways drag
  // Where the page stays while a recitation looks for the reader (the place in view as it started), and where it
  // opened (null: found from the recitation, auto). A recitation starts from no place (the reader found as they
  // recite, wherever they start on the page) unless they chose its ayah ("recite from this ayah": [_fromHere]).
  int? _start;
  int? _fromHere;
  // What the page opened at, while nothing is lit and until the reader moves, recites or listens: the ayah asked for
  // ([_boxPlace]), else the place's surah when it starts lower on its page (its title in view); else the page's top.
  int? _opened;
  int? _followPage; // the page of where the reciter is
  int? _manualPage; // a page scrolled to by hand
  DateTime _manualAt = DateTime(0); // ...when
  int? _lastWhere; // the word the page follows, at the last marker change
  // Not reciting, the place is an ayah, nothing lit nor boxed (what the page follows, and keeps for "continue"):
  // opened at, a page turned to (its first ayah), an ayah held ("recite from this ayah"), where a reciter stopped, or
  // where the reader's recitation stopped (the ayah of the next word to say). Boxed only when asked for (_boxPlace).
  final Set<int> _revealed = {}; // hidden words tapped to peek at (hidden again at the next start)
  // The text hidden, not reciting: the words before this one show (where the last recitation got to: what was
  // recited, and all before where it started); null: none, nothing recited since the page opened (or hiding was
  // turned on again: a new test). Pages turned, an ayah held, a reciter heard: it stays as it is. Reciting: the
  // words before the marker show (from where the recitation starts on, hidden again: said again).
  int? _shownTo;
  bool _hiding = false; // hiding as last seen (turned on again: a new test)
  // The place's ayah boxed, not reciting: only an ayah asked for (a bookmark, an ayah found by reciting), until the
  // reader turns away, recites or listens. Reciting, the ayah is boxed once the reader is heard (with its word lit).
  late bool _boxPlace = widget.mark;
  bool _wasHeard = false; // [_heard] as last seen
  PageLook? _pageLook; // as the pages were last built
  Status _lastStatus = Status.idle;
  bool _summaryShown = false;
  bool _ready = false; // set up for this screen (once the Mushaf text is there, just after the first frame)
  final ValueNotifier<Marker> _played = ValueNotifier(const Marker(null, null)); // the word the reciter reads
  int? _playPage; // ...its page
  int? _lastPlace; // where the reader last was (an ayah's first word): a page turned to, the reciter's, their recitation's
  bool _full = false; // a tap on the page hid the bars: only the page
  // The phone on its side: each page as wide as the screen (the page images: two side by side, if chosen)
  bool _landscape = false;
  bool _big = false; // a big window (ui/frame.dart): the pages swiped are whole, one or an open Mushaf's two
  bool _wide = false; // ...full screen: the pages as wide as there is room, scrolled down
  final Map<int, ScrollController> _downs = {}; // the pages swiped that scroll down by themselves (by their place)
  int? _atEnd; // the place turned back to from its next one's top: it opens at its end
  DateTime _downAt = DateTime(0), _turnedAt = DateTime(0); // the page last scrolled by the wheel or the keys; turned
  (bool, bool, bool, bool, bool)? _layout; // on its side, two pages, swiped, a big window, full screen: as the pages were last laid out
  final _closed = <String>{}; // notes the reader closed in this recitation
  // The Quran page on the screen. A jump from it (a bookmark, a search, a link to an ayah) opens another one, which
  // keeps where the reader was ([_back], an ayah's first word) to go back to: the one it kept itself, if not used yet.
  static _QuranScreenState? _onScreen;
  int? _back;
  Object? _playError; // the last one told

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    windowFull.addListener(_onWindowFull);
    final was = _onScreen;
    if (was != null && was.mounted && was._ready && !widget.live && !widget.auto) _back = was._back ?? was._here();
    _onScreen = this;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      s.settings.addListener(_onSettings);
      s.library.addListener(_setUp);
      s.mushafs.addListener(_onMushaf);
      _setUp();
    });
  }

  /// Once the Mushaf text is there: the place to open at, the recitation's state.
  void _setUp() {
    if (_ready || !mounted || s.library.index == null) return;
    _hiding = s.settings.hideText;
    final start = widget.auto ? null : widget.start ?? s.settings.lastWord ?? index.startWord(1, 1);
    _start = start == null ? null : index.ayahStart(start.clamp(0, index.length - 1));
    if (!widget.live) {
      r.clear();
      if (autoStart.isNotEmpty) s.settings.checkMistakes = autoStart == Mode.memorize.name;
      r.mode = _wanted;
      if (_start != null) r.marker.value = Marker(_start! - 1, null, before: true);
      _opened = _start;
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
    // the King Fahd text chosen elsewhere, read here the first time: its size (after the page's walk, if not yet seen)
    if (!s.mushafs.current.images && s.settings.tourSeen('quran') && !widget.live && autoStart.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !r.busy) offerTextSize(context);
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    windowFull.removeListener(_onWindowFull);
    if (_onScreen == this) _onScreen = null;
    s.settings.removeListener(_onSettings);
    s.library.removeListener(_setUp);
    s.mushafs.removeListener(_onMushaf);
    if (_ready) {
      _savePlace();
      r.removeListener(_onChange);
      r.marker.removeListener(_onMarker);
      s.player.removeListener(_onPlayer);
      s.player.word.removeListener(_onPlayed);
      if (s.player.active) s.player.stop(); // the reciter stops with the page
    }
    if (_full || _wide) leaveFullscreen();
    _played.dispose();
    _hintTimer?.cancel();
    _scroll.dispose();
    _turn.dispose();
    super.dispose();
  }

  bool _lowTold = false; // the day's minutes nearly used up: said in this recitation

  /// Mistake checking on: the warning that mistakes are found by AI, once each time it is turned on (unless the
  /// reader asked not to see it again); its amber icon in the dock shows it again.
  void _aiNoteCheck() {
    if (!_mistakes) {
      aiNoteAgain();
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) aiNoteOnce(context);
    });
  }

  void _onSettings() {
    if (!mounted) return;
    _aiNoteCheck();
    if (!s.settings.hideText) _revealed.clear(); // hidden again later: a new test
    if (s.settings.hideText && !_hiding) _shownTo = null; // turned on: every word hidden until the reader recites
    _hiding = s.settings.hideText;
    setState(_checkLayout);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _landscape = isLandscape(context);
    _big = Frame.isBig(context);
    _wide = Frame.isFull(context);
    _checkLayout();
  }

  /// The screen turned, or the pages changed (swiped or scrolled, one or two on its side): built again around the page
  /// in view.
  void _checkLayout() {
    final now = (_landscape, _two, _swipe, _big, _wide);
    if (now == _layout) return;
    final was = _layout;
    _layout = now;
    if (was != null && _ready && s.library.index != null) _reanchor(_shownPage ?? _anchor);
  }

  /// Another Mushaf (its pages differ a little): the list built again around where the reader was, in its pages.
  void _onMushaf() {
    if (!mounted || !_ready) return;
    final w = _lastPlace ?? index.pageFirst[(_inView ?? _anchor).clamp(1, index.pageCount) - 1];
    setState(() => _reanchor(index.pageOf(w)));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // a phone cannot listen in the background: the recitation ends when the app leaves the screen
    if ((state == AppLifecycleState.paused || state == AppLifecycleState.hidden) && r.started) r.stop();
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
    final old = _scroll, oldTurn = _turn;
    _anchor = page.clamp(1, index.pageCount);
    _builds++;
    _scroll = ScrollController(keepScrollOffset: false);
    _turn = PageController(initialPage: _slotOf(_anchor) - 1);
    _pageKeys.clear();
    _inView = _anchor;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      old.dispose();
      oldTurn.dispose();
    });
  }

  /// The pages turn by a swipe to the side, as a book's (the setting), else they scroll down in one list.
  bool get _swipe => s.settings.swipePages;

  /// The page images are read.
  bool get _images => s.mushafs.current.images && s.mushafs.boxes != null;

  /// The page images swiped, upright: each fills the space, stretched to it as a printed page on a phone; in a big
  /// window, whole too ([_spread]), until it is full screen.
  bool get _fills => _swipe && _images && !_wide && (!_landscape || _big);

  /// The text alone has its page and juz under it, but in a big window while the top bar says them: more room for it.
  bool get _labels => !(_fills && _big) || _full || r.busy;

  /// The pages swiped, each scrolled down by itself when longer than the screen: the text, and the page images as wide
  /// as there is room.
  bool get _tall => _swipe && !_fills;

  /// The phone on its side, the page images two side by side (as chosen): each place in the list (or each swipe) a
  /// pair, the odd page on the right.
  bool get _two => _landscape && _images && s.settings.landscapeTwo;

  /// The place (a page, or a pair of pages) that [page] is in, from 1; [_firstOf] its first page; [_slots] how many.
  int _slotOf(int page) => _two ? (page + 1) ~/ 2 : page;
  int _firstOf(int slot) => _two ? 2 * slot - 1 : slot;
  int get _slots => _two ? (index.pageCount + 1) ~/ 2 : index.pageCount;

  /// The pages swiped to [page]: the next or the one before as a page turns, further at once.
  void _turnTo(int page) {
    if (!_turn.hasClients) return setState(() => _reanchor(page));
    final to = _slotOf(page);
    final now = (_turn.page ?? _slotOf(_anchor) - 1.0).round() + 1;
    if (now == to) return;
    if ((now - to).abs() <= 2) {
      _turn.animateToPage(to - 1, duration: const Duration(milliseconds: 380), curve: Curves.easeInOutCubic);
    } else {
      _turn.jumpToPage(to - 1);
    }
  }

  /// The next page ([way] 1) or the one before (-1), by the keyboard, the mouse's wheel or a side arrow: as turned by
  /// hand.
  Future<void> _turnBy(int way, {bool atEnd = false}) async {
    final at = _shownPage;
    if (at == null) return;
    final slot = _slotOf(at) + way;
    if (slot < 1 || slot > _slots) return;
    _manualAt = _turnedAt = DateTime.now();
    _atEnd = atEnd ? slot : null;
    if (_swipe && _turn.hasClients) {
      // from where a turn already going on is heading
      await _turn.animateToPage(((_turn.page ?? slot - 1.0 - way).round() + way).clamp(0, _slots - 1),
          duration: const Duration(milliseconds: 260), curve: Curves.easeOutCubic);
    } else {
      setState(() => _reanchor(_firstOf(slot)));
      await WidgetsBinding.instance.endOfFrame;
    }
    _atEnd = null;
    if (mounted) _movedByHand();
  }

  /// The page swiped to, as it scrolls down by itself.
  ScrollPosition? get _down {
    final at = _shownPage, c = at == null ? null : _downs[_slotOf(at)];
    return c != null && c.hasClients ? c.position : null;
  }

  /// A page that scrolls down by itself, at its end ([way] 1) or its top (-1): the wheel or the keys going on turn it.
  /// Not at once as they get there ([far]: at once).
  bool _pastEdge(int way, {bool far = false}) {
    final p = _down;
    if (p == null) return false;
    final now = DateTime.now();
    _manualAt = now; // the marker left where the reader put it a moment
    if (way > 0 ? p.pixels < p.maxScrollExtent - 1 : p.pixels > p.minScrollExtent + 1) {
      _downAt = now;
      return false;
    }
    if (now.difference(_turnedAt) > const Duration(milliseconds: 420) &&
        (far || now.difference(_downAt) > const Duration(milliseconds: 500))) {
      _turnBy(way, atEnd: way < 0);
    }
    return true;
  }

  void _onWheel(double by) {
    if (_tall && by.abs() >= 4) _pastEdge(by > 0 ? 1 : -1);
  }

  /// The list (or the page swiped to) scrolled by the keyboard: a little, or ([far]) nearly a screen.
  Future<void> _scrollBy(int way, {required bool far}) async {
    if (_tall && _pastEdge(way, far: far)) return;
    final p = _tall ? _down : (_scroll.hasClients ? _scroll.position : null);
    if (p == null) return;
    _manualAt = DateTime.now();
    await p.animateTo((p.pixels + way * (far ? p.viewportDimension * 0.85 : 110)).clamp(p.minScrollExtent, p.maxScrollExtent),
        duration: Duration(milliseconds: far ? 240 : 120), curve: Curves.easeOut);
    if (mounted) _movedByHand();
  }

  /// The page in the middle of the screen (the one that fills most of it: the one being read).
  void _findInView() {
    if (_swipe) {
      final p = _turn.hasClients ? _firstOf((_turn.page ?? 0).round() + 1) : _anchor;
      if (p != _inView) setState(() => _inView = p);
      return;
    }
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
      if (!r.busy && !s.player.active) {
        // its first ayah boxed at once; the page where the last recitation stopped: that ayah again
        final stop = _shownTo;
        _placeAt(stop != null && stop < index.length && index.pageOf(stop) == p ? stop : index.pageAyah(p));
        _boxPlace = false; // turned to: no box (it comes once the reader recites)
        _opened = null;
      } else {
        _lastPlace = index.pageAyah(p);
      }
      _savePlace();
    }
    if (_back != null && _slotOf(index.pageOf(_back!)) == _slotOf(p)) setState(() => _back = null);
  }

  /// Where the reader is, not reciting (for [_back]): the ayah they were at on the page in view, else its first.
  int? _here() {
    final p = _shownPage;
    if (p == null) return null;
    final w = _lastPlace;
    return w != null && index.pageOf(w) == p ? w : index.pageAyah(p);
  }

  /// Back to where the reader was before the jump that opened this page: as turned to by hand.
  Future<void> _goBack() async {
    final w = _back;
    if (w == null) return;
    setState(() => _back = null);
    final p = index.pageOf(w);
    _manualAt = DateTime.now();
    if (_swipe && _turn.hasClients) {
      _turn.jumpToPage(_slotOf(p) - 1);
    } else {
      setState(() => _reanchor(p));
    }
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    _movedByHand();
    if (index.pageOf(w) == _shownPage && !r.busy && !s.player.active) _placeAt(w);
    _savePlace();
  }

  /// The place, not reciting: the ayah of word [w] boxed, no word lit (what the hidden text shows stays: [_shownTo]).
  void _placeAt(int w) {
    final a = index.ayahStart(w.clamp(0, index.length - 1));
    _lastPlace = a;
    r.marker.value = Marker(a - 1, null, before: true);
  }

  /// Kept for the next time (the dashboard's "continue"): wherever the reader last was: the page they turned to, the
  /// word the reciter read, or where their own recitation got to.
  void _savePlace() {
    if (s.library.index == null || r.busy) return;
    final w = _lastPlace ?? _where();
    if (w != null) s.settings.setLastWord(index.ayahStart(w));
  }

  void _onMarker() {
    if (r.mode == Mode.find) return; // the search over this page reciting: not this page's place
    final heard = _heard;
    if (heard != _wasHeard) {
      _wasHeard = heard; // the reader just heard (or a new recitation): the hidden text and the box as they now are
      setState(() {});
    }
    final w = _where();
    // reciting from memory (the text hidden): a guess at the next word, as the voice comes back, does not turn the
    // page (they may be going back over the last ayah); a word heard there does. Read from the page, it turns at once:
    // the reader must see the next page's first word to say it
    final m = r.marker.value, heardLast = m.current;
    final held = s.settings.hideText && m.next != null && heardLast != null && index.pageOf(m.next!) != index.pageOf(heardLast);
    final page = w == null ? null : index.pageOf(held ? heardLast : w);
    final moved = w != _lastWhere;
    _lastWhere = w;
    final cur = r.marker.value.current;
    if (moved && w != null) {
      // after reciting: on from the ayah of the word after the last one heard (as the recitation keeps it); else
      // where it opened
      _lastPlace = index.ayahStart((r.busy || r.pieces.isNotEmpty) && cur != null ? (cur + 1).clamp(0, index.length - 1) : w);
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
    if (_swipe) {
      // the pages swiped: turned to the reciter's page (unless the reader is turning them by hand)
      if ((changed || (moved && r.status == Status.mic)) && _mayScroll()) _turnTo(page);
      if (changed) setState(() {});
      return;
    }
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
    if (w != null) {
      _lastPlace = index.ayahStart(w); // the reciter's ayah: the place where they stop
      _opened = null;
    }
    final page = w == null ? null : index.pageOf(w);
    if (page == null) return;
    final moved = page != _playPage;
    _playPage = page;
    if (_swipe) {
      if (_mayScroll()) _turnTo(page);
      if (moved) setState(() {});
      return;
    }
    if (!_isBuilt(page) && _mayScroll()) {
      setState(() => _reanchor(page));
    } else if (moved) {
      setState(() {}); // which page keeps the marker in view
    }
  }

  /// How the Quran is read, from the top bar (reading_mode.dart): the Mushaf, the pages with the phone on its side,
  /// turning the screen. Not while reciting.
  void _readingMode() {
    if (r.busy) return;
    showReadingMode(context,
        chosen: s.mushafs.chosen,
        onMushaf: (kind) {
          s.settings.mushaf = kind.name;
          if (kind == MushafKind.font) offerTextSize(context); // the first time: its size, its page going on below
        },
        onFullscreen: () => _full ? null : _toggleBars()); // a browser: the page alone, full screen
  }

  void _showPageLook() {
    if (r.busy) return;
    showPageLook(context, mushaf: s.mushafs.boxes?.mushaf);
  }

  /// The Mushaf's text size, from the top bar (mushaf_look.dart). Not while reciting.
  void _textSize() {
    if (r.busy) return;
    showTextSize(context);
  }

  void _onPlayer() {
    if (!mounted) return;
    final e = s.player.error;
    if (e != null && e != _playError) {
      _playError = e;
      showAlert(AppLocalizations.of(context).audioUnavailable);
    }
    if (!s.player.active && _playPage != null) {
      _playPage = null;
      // where the reciter stopped: its ayah is the place (the list does not move, no box), a recitation starts there
      final last = _lastPlace;
      if (!r.busy && last != null) {
        _placeAt(last);
        _boxPlace = false;
      }
      _savePlace();
    }
    setState(() {});
  }

  /// Not reciting: the ayah of word [w], to listen to, or to recite from its first word (the microphone opens at once,
  /// the recitation followed from there; the text hidden, the words before it show).
  void _ayahSheet(int w) => showAyahSheet(context, index: index, word: w, onFromHere: () {
        _placeAt(w);
        _fromHere = _shownTo = index.ayahStart(w.clamp(0, index.length - 1));
        _toggle();
      });

  /// The bookmarks: this page marked (or no longer), or one opened (its place, as from the surah list).
  void _bookmarks() {
    final page = _shownPage;
    if (page == null) return;
    showBookmarks(context,
        index: index, page: page, onOpen: (w, ayah) => context.go(quranAddress(word: w, mark: ayah)));
  }

  /// A tap on the page: the bars hide (reciting: the one at the bottom), the phone's own too (full screen); another tap
  /// shows them again.
  void _toggleBars() {
    if (_full) return _leaveFull();
    setState(() => _full = true);
    enterFullscreen(() {
      if (mounted && _full) setState(() => _full = false); // the browser's own full screen left (Esc)
    });
  }

  /// A computer's window made full screen: the page alone (a tap shows the bars); and back.
  void _onWindowFull() {
    if (!mounted || !onDesk) return;
    setState(() => _full = windowFull.value && !r.busy);
  }

  void _leaveFull() {
    leaveFullscreen();
    if (mounted) setState(() => _full = false);
  }

  void _onChange() {
    if (!mounted || r.mode == Mode.find) return; // the search over this page reciting: not this page's
    // mistake detection ended: the result
    if (_lastStatus != Status.idle && r.status == Status.idle && r.mode == Mode.memorize && r.verdicts.isNotEmpty && !_summaryShown) {
      _summaryShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showSummary(context, r, onAgain: _again);
      });
    }
    if (r.status == Status.mic) _summaryShown = false;
    if (r.status == Status.connecting) _lowTold = false;
    if (r.mode == Mode.memorize && r.status == Status.mic && r.checkOff == null && !_lowTold) {
      final low = timeLow(AppLocalizations.of(context), s.checking, r);
      if (low != null) {
        _lowTold = true;
        showAlert(low, duration: const Duration(seconds: 4));
      }
    }
    if ((r.status == Status.idle) != (_lastStatus == Status.idle)) {
      // a recitation started (from an ayah's sheet: the microphone in sight) or ended: the bars back
      if (_full) {
        if (!_wide) leaveFullscreen(); // a big window stays full screen
        _full = false;
      }
      if (r.busy) {
        _closed.clear(); // a new recitation: its notes shown again
      } else {
        // ended: the place is the ayah of the next word to say (stopped inside it: from its start again), no word lit;
        // the text hidden: the words before it show
        final cur = r.marker.value.current;
        if (cur != null) {
          final a = index.ayahStart((cur + 1).clamp(0, index.length - 1));
          _lastPlace = _shownTo = a;
          r.marker.value = Marker(a - 1, null, before: true);
        }
        _boxPlace = false; // as the words: no box once it ended
      }
    }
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
    _shownTo = null; // from the start again: nothing shown
    _boxPlace = false; // ...nor boxed: found again as the reader recites
    if (_start != null) r.marker.value = Marker(_start! - 1, null, before: true);
    _followPage = null;
    _onMarker();
  }

  Future<void> _toggle() async {
    // reciting, or the microphone opening: stopped (at once)
    if (r.status == Status.mic || r.status == Status.connecting) return r.stop();
    if (r.busy) return;
    if (!await _newOk()) return; // the last recitation's result: seen?
    if (s.player.active) await s.player.stop(); // reciting: the reciter is quiet
    if (!mounted || !await chooseMic(context) || !mounted) return; // Bluetooth earbuds: which microphone
    // the page stays on the place in view (a page turned to: its first ayah) until the reader is found as they recite,
    // wherever they start on it: nothing is lit nor boxed before. They are looked for on the page in view and the
    // pages around it first (a few words are enough there; elsewhere in the Quran only more, fitting clearly better).
    // The reader's own ayah ("recite from this ayah") is followed from there; the phone tests start at the place, as
    // they always did
    final page = _manualPage;
    if (page != null && page != _followPage) _placeAt(index.pageAyah(page));
    final at = _at();
    final here = at != null ? index.ayahStart(at) : _start;
    final from = _fromHere ?? (autoStart.isNotEmpty ? here : null);
    _fromHere = null;
    if (!mounted || (_wanted == Mode.memorize && !await mayCheck(context))) return; // signed in, some time left
    _start = here;
    _opened = null;
    _back = null; // reciting here: this is the place now
    _boxPlace = false;
    _revealed.clear(); // peeked words hide again for a new recitation
    final p = _shownPage ?? (here != null ? index.pageOf(here) : null);
    final near = p == null
        ? null
        : (index.pageFirst[(p - 1).clamp(1, index.pageCount) - 1], index.pageLast[(p + 1).clamp(1, index.pageCount) - 1]);
    await r.start(from == null ? null : index.recitedFrom(from), _wanted,
        near: near, fatihaBasmala: index.fatihaBasmala, fatihaInView: p != null && p == index.pageOf(0));
  }

  /// A word tapped: its verdict (mistake detection), else as a tap beside the words (the bars). A hidden word is
  /// seen only by holding it ([_onHold]): a tap for the full screen never shows one.
  void _onWord(int w) {
    final v = r.verdicts[w];
    if (_mode == Mode.memorize && v != null) {
      showWordSheet(context, r, WordOf(v, index.q.text[w])); // correct words too: to hear how you said them
      return;
    }
    _toggleBars(); // as a tap beside the words
  }

  /// A word held, or an ayah's number ([number]): a hidden word shows just that word (when the reciter is stuck,
  /// reciting or not); else, not reciting, its ayah, to listen to, bookmark, or recite from that word.
  void _onHold(int w, bool number) {
    final look = _pageLook;
    final before = look == null ? null : hiddenStart(look, (s.player.active ? _played : r.marker).value);
    if (!number && (look?.hides(w, index.q.ayah[w], before) ?? false) && !_revealed.contains(w)) {
      if (s.settings.haptics) buzz(Buzz.tick);
      askPeek(context).then((what) {
        if (what == null || !mounted) return;
        setState(() => what == Peek.word ? _revealed.add(w) : _revealed.addAll(ayahWordsOf(index, w)));
      });
      return;
    }
    if (r.busy) return;
    if (s.settings.haptics) buzz(Buzz.tick);
    _ayahSheet(w);
  }

  Future<void> _setMistakes(bool on) async {
    final t = AppLocalizations.of(context);
    s.settings.checkMistakes = on;
    r.dismissError();
    // on: said simply, unless there is no internet now (checking needs it)
    final offline = on && !await maybeOnline();
    showAlert(!on ? t.mistakesOffHint : (offline ? t.mistakesNeedInternet : t.mistakesOnHint),
        duration: const Duration(seconds: 2));
  }

  /// A new recitation clears the last one's result from the page: the reader is asked first, whether they saw it
  /// (their mistakes are saved anyway), unless they said not to be asked again.
  Future<bool> _newOk() async {
    if (r.mode != Mode.memorize || r.verdicts.isEmpty || !s.settings.askBeforeNew) return true;
    final t = AppLocalizations.of(context);
    var never = false;
    final go = await showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, set) => AlertDialog(
          title: Text(t.newTitle),
          content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.newBody),
            const SizedBox(height: 8),
            Text(t.newProSaved),
            const SizedBox(height: 4),
            CheckboxListTile(
              value: never,
              onChanged: (v) => set(() => never = v ?? false),
              title: Text(t.shareNoMore, style: const TextStyle(fontSize: 14)),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, 'result'), child: Text(t.showResult)),
            FilledButton(onPressed: () => Navigator.pop(context, 'new'), child: Text(t.newStart)),
          ],
        ),
      ),
    );
    if (never) s.settings.askBeforeNew = false;
    if (go == 'result' && mounted) showSummary(context, r, onAgain: _again);
    return go == 'new';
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

  @override
  Widget build(BuildContext context) {
    // the status bar's icons as the app's (the top bar is under the status bar, not behind it: it does not set them)
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: Theme.of(context).appBarTheme.systemOverlayStyle ?? SystemUiOverlayStyle.dark,
      child: _build(context),
    );
  }

  Widget _build(BuildContext context) {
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
    final banners = !_full || r.busy
        ? KeyedSubtree(
            key: const ValueKey('banners'),
            child: _Banners(
              r: r,
              guess: _guess,
              over: _fills,
              closed: _closed,
              onClose: (note) => setState(() => _closed.add(note)),
              // no server to check the words: follow from the same place instead
              onFollowInstead: () => _setMistakes(false),
            ),
          )
        : null;
    final (title, subtitle) = _pageTitle(t);
    final shown = _shownPage, backTo = _back == null ? null : index.pageOf(_back!);
    final backPage = backTo != null && shown != null && !r.busy && _slotOf(backTo) != _slotOf(shown) ? backTo : null;
    Widget action(String tip, IconData icon, VoidCallback onPressed) => IconButton(
          tooltip: tip,
          onPressed: onPressed,
          icon: Icon(icon, size: 19),
          style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap), // as small as drawn
          constraints: const BoxConstraints.tightFor(width: 34, height: 34),
          padding: EdgeInsets.zero,
        );
    return PageTour(
      id: 'quran',
      steps: _tour,
      // the page there, its bars shown, nothing recited
      ready: () => showPages && !_full && !r.busy,
      child: TurnsHere(
      child: PageKeys(
        onTurn: _turnBy,
        onScroll: _swipe && !_tall ? null : _scrollBy,
        onWheel: _onWheel,
        onStart: _toggle,
        onHide: () => s.settings.hideText = !s.settings.hideText,
        child: PopScope(
        canPop: !r.busy && !_full,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) return;
          if (_full) return _leaveFull(); // back: the bars shown again first
          // still waiting for the phone's model: nothing recited yet to ask about
          if (r.waiting) {
            await r.stop();
          } else if (!await _confirmStop()) {
            return;
          }
          if (context.mounted && context.canPop()) context.pop();
        },
        child: Backdrop(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            // on its side: clear of the phone's own bar and its camera, at the sides
            body: SafeArea(
              top: false,
              bottom: false,
              child: Column(children: [
                SizedBox(height: MediaQuery.paddingOf(context).top), // the status bar stays clear
                // while reciting (or hidden by a tap), no top bar: more room for the page
                if (!r.busy && !_full)
                  AppBar(
                    primary: false,
                    automaticallyImplyLeading: false,
                    titleSpacing: 0,
                    leading: IconButton(
                      tooltip: t.homeTitle,
                      onPressed: () => context.canPop() ? context.pop() : context.go('/'),
                      icon: const Icon(Icons.home_rounded),
                    ),
                    // a tap: the surah's introduction (the bar is hidden while reciting)
                    title: TourSpot('quran.surah', child: InkWell(
                      key: const ValueKey('surahInfo'),
                      borderRadius: BorderRadius.circular(12),
                      onTap: _shownPage == null ? null : () => showSurahInfo(context, _pageSuras()),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        // every surah of the page: smaller when there are several, shrunk to fit if still too long
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Text(title, maxLines: 1, style: title.contains(' · ') ? const TextStyle(fontSize: 16) : null),
                            if (_shownPage != null) ...[
                              const SizedBox(width: 4),
                              Icon(Icons.info_outline_rounded, size: 16, color: c.soft, semanticLabel: t.surahInfoOpen),
                            ],
                          ]),
                        ),
                        if (subtitle.isNotEmpty)
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(subtitle,
                                maxLines: 1, style: TextStyle(fontSize: 12.5, color: c.soft, fontWeight: FontWeight.w400)),
                          ),
                      ]),
                    )),
                    actions: [
                      // together on one background, joined to the screen's edge: they read as buttons
                      Center(
                        child: Container(
                          padding: const EdgeInsetsDirectional.only(start: 6, end: 8),
                          decoration: ShapeDecoration(
                            color: c.card,
                            shape: RoundedRectangleBorder(
                              side: BorderSide(color: c.line),
                              borderRadius: const BorderRadiusDirectional.horizontal(start: Radius.circular(99)),
                            ),
                          ),
                          child: TourSpot('quran.tools', child: _Actions(buttons: [
                            action(t.pageLook, Icons.palette_outlined, _showPageLook),
                            action(t.readingMode, Icons.menu_book_rounded, _readingMode),
                            if (s.mushafs.current == MushafKind.font)
                              action(t.quranTextSize, Icons.format_size_rounded, _textSize),
                            action(t.bookmarks, Icons.bookmarks_outlined, _bookmarks),
                            action(t.searchTitle, Icons.search_rounded, () => context.push('/search')),
                            action(t.settingsTitle, Icons.settings_outlined, () => context.push('/settings')),
                          ])),
                        ),
                      ),
                    ],
                  ),
                // each part keyed: as they come and go together (bars hidden), the page view stays the same, on its
                // page
                if (banners != null && !_fills) banners,
                Expanded(
                  key: const ValueKey('pages'),
                  // the King Fahd text in the colours chosen for it (the palette); the bars stay as the app
                  child: TextPageArea(
                    text: s.mushafs.current == MushafKind.font,
                    child: Stack(children: [
                      Positioned.fill(
                        key: _listKey,
                        child: TourSpot('quran.page',
                            child: showPages
                                ? _pagesView(context)
                                : _Empty(waiting: r.busy, guessing: r.candidates.isNotEmpty)),
                      ),
                      // a computer's: the mouse near a side shows the arrow that turns the page
                      if (showPages && _tall && _big) ...[
                        Positioned(
                            top: 0, bottom: 0, right: 0,
                            child: _SideArrow(
                                icon: Icons.chevron_right_rounded, tip: t.pageBefore, onTap: () => _turnBy(-1))),
                        Positioned(
                            top: 0, bottom: 0, left: 0,
                            child: _SideArrow(
                                icon: Icons.chevron_left_rounded, tip: t.pageAfter, onTap: () => _turnBy(1))),
                      ],
                      // the page images keep the whole room: the notes go over them
                      if (banners != null && _fills) Positioned(top: 0, left: 0, right: 0, child: banners),
                      // back to where the reader was before a jump: just over the page's label, not while reciting
                      if (showPages && backPage != null)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 10 + (_fills ? pillRoom() : 0) + (_full ? MediaQuery.paddingOf(context).bottom : 0),
                          child: Center(child: _BackPill(page: backPage, onBack: _goBack, onClose: () => setState(() => _back = null))),
                        ),
                    ]),
                  ),
                ),
                // the reciter reading (the bars hidden too): which ayah, the speed, the ayah before and after, pause,
                // stop
                if (s.player.active) KeyedSubtree(key: const ValueKey('playing'), child: PlayerBar(player: s.player)),
                if (!_full) // a tap hides it, reciting too (another shows it)
                  _Dock(
                    key: const ValueKey('dock'),
                    r: r,
                    mode: _mode,
                    mistakes: _mistakes,
                    hide: s.settings.hideText,
                    boxes: s.settings.ayahBoxes,
                    peek: s.settings.hideText,
                    onMistakes: () async {
                      if (!s.library.mistakes) return showMistakesSoon(context);
                      final on = !s.settings.checkMistakes;
                      if (on && !await mayCheck(context)) return; // signed in, some time left
                      _setMistakes(on);
                    },
                    onHide: () => s.settings.hideText = !s.settings.hideText,
                    onBoxes: () => s.settings.ayahBoxes = !s.settings.ayahBoxes,
                    onMic: _toggle,
                    onResult: () => showSummary(context, r, onAgain: _again),
                    onAiNote: () => showAiNote(context),
                  ),
              ]),
            ),
          ),
        ),
        ),
      ),
      ),
    );
  }

  /// The Quran page's walk: the microphone, the page, the options under it, the tools over it.
  List<TourStep> _tour(BuildContext context) {
    final t = AppLocalizations.of(context);
    return [
      TourStep('quran.mic', t.tourQuranMic, t.tourQuranMicText),
      // the page: a hand shows how to turn it, to see it in full screen, and an ayah's options
      if (s.settings.swipePages)
        TourStep('quran.page', t.tourQuranSwipe, t.tourQuranSwipeText, demo: TourDemo.swipe)
      else
        TourStep('quran.page', t.tourQuranSwipe, t.tourQuranScrollText, demo: TourDemo.scroll),
      TourStep('quran.page', t.tourQuranFull, t.tourQuranFullText, demo: TourDemo.tap),
      TourStep('quran.page', t.tourQuranHold, t.tourQuranHoldText, demo: TourDemo.hold, sheet: [
        (Icons.play_arrow_rounded, t.listenAyah),
        (Icons.menu_book_rounded, t.tafsirAction),
        (Icons.info_outline_rounded, t.surahInfoOpen),
      ]),
      TourStep('quran.options', t.tourQuranOptions, t.tourQuranOptionsText),
      TourStep('quran.tools', t.tourQuranTools, t.tourQuranToolsText),
      TourStep('quran.surah', t.tourQuranSurah, t.tourQuranSurahText),
    ];
  }

  /// Reciting, and the reader heard (the marker on what they said): from then on the page shows where they are.
  bool get _heard => r.busy && !(r.marker.value.before && r.marker.value.next == null);

  /// Nothing lit, the word the page keeps in view as it opened at it: the ayah asked for, else the start of the place's
  /// surah when it starts lower on its page (the title in view: "continue" in the second surah of a page); else none
  /// (the page's top).
  int? get _openAt {
    final w = _opened;
    if (w == null || r.busy || s.player.active) return null;
    if (_boxPlace) return w;
    final first = index.firstWord(index.q.sura[w], 1);
    return first != null && index.pageOf(first) == index.pageOf(w) ? first : null;
  }

  /// Every surah on the page on the screen (two side by side: on both), in order.
  List<int> _pageSuras() {
    final page = _shownPage;
    if (page == null) return const [];
    // two pages side by side: both pages' surahs
    final from = _firstOf(_slotOf(page)), to = _two ? (from + 1).clamp(1, index.pageCount) : from;
    final q = index.q, first = index.pageFirst[from - 1], last = index.pageLast[to - 1];
    final suras = <int>[];
    for (var w = first; w <= last; w++) {
      if (suras.isEmpty || suras.last != q.sura[w]) suras.add(q.sura[w]);
    }
    return suras;
  }

  /// The scroll-down note's place: above the «back to page» pill while it is shown.
  double get _noteBottom {
    final shown = _shownPage, backTo = _back == null ? null : index.pageOf(_back!);
    return backTo != null && shown != null && !r.busy && _slotOf(backTo) != _slotOf(shown) ? 84 : 28;
  }

  /// The page on the screen: its surah (or every surah on it) and its page, juz and hizb.
  (String, String) _pageTitle(AppLocalizations t) {
    final page = _shownPage;
    if (page == null) return (t.startAuto, '');
    final first = index.pageFirst[page - 1];
    final suras = _pageSuras();
    final names = [for (final sura in suras) context.surahName(sura)];
    final title = suras.length == 1 ? t.surahName(names.first) : names.join(' · ');
    return (title, pageEndLabel(t, index, page, first));
  }

  /// A big window's pages swiped: whole, as high as the window holds, one or two side by side as an open Mushaf; an arrow
  /// on each side turns them.
  Widget _spread(List<int> pages, Widget Function(int) page) {
    final boxes = s.mushafs.boxes!;
    final t = AppLocalizations.of(context);
    final c = context.colors;
    Widget arrow(int way, IconData icon, String tip) => SizedBox(
          width: 56,
          child: IconButton(
              tooltip: tip, onPressed: () => _turnBy(way), color: c.soft, iconSize: 30,
              icon: Icon(icon, textDirection: TextDirection.ltr)), // as drawn: towards its side
        );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _toggleBars, // beside the pages: as beside the words
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          // the page before on the right, the next on the left (this row goes from the right)
          arrow(-1, Icons.chevron_right_rounded, t.pageBefore),
          Expanded(
            child: LayoutBuilder(builder: (context, box) {
              final slot = _two ? 2 : 1;
              final line = !s.settings.pageFrame || boxes.mushaf.ink; // between the two, the text alone
              final fold = pageFold(context, boxes.mushaf, PaperLook.of(s.settings));
              final room = (box.maxWidth - (line ? PagePair.lineGap : 3) * (slot - 1)) / slot;
              final double w, h;
              if (s.settings.pageFrame) {
                // the whole page (in the frame the app draws: its page and juz under it, or in its cartouches)
                final p = pages.first, m = boxes.mushaf;
                final whole = pageShown(boxes, p, frame: true), aspect = whole.width / whole.height;
                final under = pageFramed(boxes, p, frame: true) ? !m.labelled(p) : m.cut;
                final pill = _labels && under ? pillRoom() : 0.0;
                w = min(room, (box.maxHeight - pill) * aspect);
                h = min(box.maxHeight, w / aspect * 1.06 + pill); // a little taller than printed at most
              } else {
                // the text alone: as large as the room lets it be, the paper around it close
                final aspect = [
                  for (final p in pages) pageShown(boxes, p, frame: false)
                ].fold(0.0, (a, r) => max(a, r.width / r.height));
                final side = textMargin.horizontal, around = textMargin.vertical + (_labels ? textLabel : 0);
                w = min(room, (box.maxHeight - around) * aspect * textWider + side);
                h = min(box.maxHeight, (w - side) / aspect * 1.06 + around);
              }
              Widget sized(int p) => SizedBox(width: w, height: h, child: page(p));
              if (!_two) return Center(child: sized(pages.first));
              return Center(
                child: pages.length > 1
                    ? PagePair(tight: true, line: line, fold: fold, right: sized(pages[0]), left: sized(pages[1]))
                    : PagePair(tight: true, line: line, right: Padding(padding: EdgeInsets.only(left: w), child: sized(pages[0]))),
              );
            }),
          ),
          arrow(1, Icons.chevron_left_rounded, t.pageAfter),
        ]),
      ),
    );
  }

  Widget _pagesView(BuildContext context) {
    final t = AppLocalizations.of(context);
    final mode = _mode;
    final look = _pageLook = PageLook(
      mode: mode,
      verdicts: r.verdicts,
      said: r.said,
      extras: r.extras,
      hidden: s.settings.hideText,
      basmalaHeard: false, // a basmala said is not shown on the page's basmala (only when placed there: its words said)
      // not reciting (nor a reciter reading), or the reader not heard yet: as the last recitation left it; else the
      // marker's
      hideAll: _shownTo == null && !_heard && !s.player.active,
      hiddenFrom: _heard || s.player.active ? null : _shownTo,
      revealed: _revealed,
      playing: s.player.active,
      // reciting (once the reader is heard) or a reciter reading, or an ayah asked for; only when the reader keeps them
      ayahBoxes: s.settings.ayahBoxes && (r.busy || s.player.active || _boxPlace),
      boxBefore: _boxPlace && !r.busy,
      openAt: _openAt,
      boxWords: _boxPlace && !r.busy && !s.player.active && widget.start != null && widget.markTo != null
          ? (widget.start!, widget.markTo!)
          : null,
      alike: alikeLit(s, onRead: () => mounted ? setState(() {}) : null), // the mutashabihat lit
    );
    final follows = s.player.active ? _playPage : _followPage;
    final boxes = s.mushafs.boxes; // the page images (null: the King Fahd text)
    Widget page(int p) {
      final label = pageEndLabel(t, index, p, index.pageFirst[p - 1]);
      if (boxes != null) {
        return KeyedSubtree(
          key: _pageKeys[p] ??= GlobalKey(),
          child: ImageMushafPage(
            fill: _fills, // swiped, upright: filling the space; else as wide as the screen, scrolled down
            paper: PaperLook.of(s.settings), // black ink, the text alone, a warmer paper (the top bar's palette)
            pageLabel: _labels ? label : null, // under the text alone
            index: index,
            boxes: boxes,
            page: p,
            look: look,
            marker: s.player.active ? _played : r.marker,
            waiting: s.player.active,
            follows: p == follows,
            mayScroll: _mayScroll,
            onWord: _onWord,
            onExtra: (x) => showWordSheet(context, r, ExtraOf(x)),
            onHold: _onHold,
            onTap: _toggleBars,
          ),
        );
      }
      return KeyedSubtree(
        key: _pageKeys[p] ??= GlobalKey(),
        child: MushafPage(
          index: index,
          page: p,
          look: look,
          marker: s.player.active ? _played : r.marker,
          waiting: s.player.active, // the reciter's word lit; else, before anything is heard, its ayah boxed only
          // full screen: larger as the page is wider
          fontSize: s.settings.quranSize * (_wide ? MediaQuery.sizeOf(context).width / maxAppWidth : 1),
          follows: p == follows,
          mayScroll: _mayScroll,
          surahTitle: (sura) => t.surahName(context.surahName(sura)),
          pageLabel: label,
          onWord: _onWord,
          onExtra: (x) => showWordSheet(context, r, ExtraOf(x)),
          onHold: _onHold,
          onTap: _toggleBars,
        ),
      );
    }

    // a place in the list (or a swipe): a page, or a pair (the page images on its side, as chosen; the odd on the right)
    Widget item(int n) => !_two
        ? page(n)
        : PagePair(
            line: !s.settings.pageFrame || (boxes?.mushaf.ink ?? false),
            fold: boxes == null ? null : pageFold(context, boxes.mushaf, PaperLook.of(s.settings)),
            right: page(2 * n - 1),
            left: 2 * n <= index.pageCount ? page(2 * n) : null);
    if (_swipe) {
      // the pages turned by a swipe as a book's (the next one from the left): the page images upright fill the space
      // between the bars (the whole screen without them), stretched to it as a printed page on a phone; the text, and
      // the phone on its side, as wide as the screen, each page scrolled down by itself when longer than the screen
      // nothing under the filling pages (the bars hidden, no reciter playing): they stop above the phone's own bar
      final below = _fills && _full && !s.player.active ? MediaQuery.paddingOf(context).bottom : 0.0;
      // a page taller than the screen, never scrolled yet (not while reciting): it goes on down
      final note = !_fills && _overflows && !s.settings.scrolledDown && !r.started;
      return Padding(
        padding: EdgeInsets.only(bottom: below),
        child: Stack(children: [
          Positioned.fill(child: Directionality(
          textDirection: TextDirection.rtl,
          child: NotificationListener<ScrollMetricsNotification>(
            // a page taller than the screen, never scrolled yet: a note says it goes on down (after this layout)
            onNotification: (n) {
              if (!_overflows && n.metrics.axis == Axis.vertical && n.metrics.maxScrollExtent > 0 && !s.settings.scrolledDown) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) setState(() => _overflows = true);
                });
              }
              return false;
            },
            child: NotificationListener<ScrollNotification>(
            onNotification: (n) {
              if (n.depth != 0) {
                // a page's own scrolling down, by hand: the marker left where the reader put it a moment
                if (n is ScrollUpdateNotification && n.dragDetails != null) _manualAt = DateTime.now();
                if (n is ScrollStartNotification && n.dragDetails != null && !s.settings.scrolledDown) {
                  setState(s.settings.setScrolledDown); // the first time: its note goes
                }
                return false;
              }
              if (n is ScrollStartNotification && n.dragDetails != null) _dragging = true;
              if (_dragging) _manualAt = DateTime.now();
              if (n is ScrollEndNotification && _dragging) {
                _dragging = false;
                _movedByHand();
              }
              return false;
            },
            child: PageView.builder(
              key: ValueKey(('swiped', _builds)),
              controller: _turn,
              itemCount: _slots,
              onPageChanged: (i) => setState(() => _inView = _firstOf(i + 1)),
              itemBuilder: (context, i) => _fills && _big
                  ? _spread(_two ? [2 * i + 1, if (2 * i + 2 <= index.pageCount) 2 * i + 2] : [i + 1], page)
                  : _fills
                  ? page(i + 1) // the whole space, as the page fills it
                  : GestureDetector(
                      onTap: _toggleBars, // beside the text (under a short page too): the bars hide or show
                      child: _TallPage(
                        place: i + 1,
                        downs: _downs,
                        atEnd: _atEnd == i + 1,
                        padding: EdgeInsets.only(bottom: 24 + (_full ? MediaQuery.paddingOf(context).bottom : 0)),
                        child: item(i + 1),
                      ),
                    ),
            ),
            ),
          ),
          )),
          if (note)
            Positioned(
              left: 0,
              right: 0,
              bottom: _noteBottom,
              child: IgnorePointer(child: Center(child: _ScrollDownHint(rest: !s.mushafs.current.images))),
            ),
        ]),
      );
    }
    final count = _slots;
    final at = _slotOf(_anchor); // the place the list is built around
    final list = Directionality(
      textDirection: TextDirection.rtl, // a Mushaf's text, whatever the app's language
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.depth != 0) return false;
          if (n is ScrollStartNotification && n.dragDetails != null) {
            _dragging = true;
            if (_swipeHint) setState(() => _swipeHint = false); // scrolling down: understood
            if (!s.settings.scrolledDown) setState(s.settings.setScrolledDown); // the first time: its note goes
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
            SliverList(delegate: SliverChildBuilderDelegate((_, i) => item(at - 1 - i), childCount: at - 1)),
            SliverList(
              key: const ValueKey('from-anchor'),
              delegate: SliverChildBuilderDelegate((_, i) => item(at + i), childCount: count - at + 1),
            ),
            SliverToBoxAdapter(child: SizedBox(height: 24 + MediaQuery.paddingOf(context).bottom)),
          ],
        ),
      ),
    );
    // a swipe to the side, as to turn a page in a book: an arrow shows the pages go down; a tap beside the text (a
    // surah's title, the page's number) hides or shows the bars, as on the text
    return GestureDetector(
      onTap: _toggleBars,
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
        Positioned.fill(
          child: Listener(
            // a mouse's wheel scrolls too (not a drag): the note goes the same
            onPointerSignal: (e) {
              if (e is PointerScrollEvent && !s.settings.scrolledDown) setState(s.settings.setScrolledDown);
            },
            child: list,
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: _noteBottom,
          // swiped sideways, or never scrolled yet (not while reciting): the pages go down
          child: IgnorePointer(
              child: _swipeHint || (!s.settings.scrolledDown && !r.started)
                  ? Center(child: _ScrollDownHint(rest: !_swipeHint && !s.mushafs.current.images))
                  : const SizedBox.shrink()),
        ),
      ]),
    );
  }
}

/// A page swiped to that scrolls down by itself: its controller kept in [downs] at its [place] while it is there;
/// [atEnd]: it opens at its end.
class _TallPage extends StatefulWidget {
  final int place;
  final Map<int, ScrollController> downs;
  final bool atEnd;
  final EdgeInsets padding;
  final Widget child;
  const _TallPage(
      {required this.place, required this.downs, required this.atEnd, required this.padding, required this.child});

  @override
  State<_TallPage> createState() => _TallPageState();
}

class _TallPageState extends State<_TallPage> {
  final _down = ScrollController(keepScrollOffset: false);

  @override
  void initState() {
    super.initState();
    widget.downs[widget.place] = _down;
    if (!widget.atEnd) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _down.hasClients) _down.jumpTo(_down.position.maxScrollExtent);
    });
  }

  @override
  void dispose() {
    if (widget.downs[widget.place] == _down) widget.downs.remove(widget.place);
    _down.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      SingleChildScrollView(controller: _down, padding: widget.padding, child: widget.child);
}

/// At a side of the pages as wide as the screen: an arrow that turns them, shown while the mouse is near.
class _SideArrow extends StatefulWidget {
  final IconData icon;
  final String tip;
  final VoidCallback onTap;
  const _SideArrow({required this.icon, required this.tip, required this.onTap});

  @override
  State<_SideArrow> createState() => _SideArrowState();
}

class _SideArrowState extends State<_SideArrow> {
  bool _near = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return MouseRegion(
      opaque: false, // the words under it stay the reader's to tap
      onEnter: (_) => setState(() => _near = true),
      onExit: (_) => setState(() => _near = false),
      child: SizedBox(
        width: 72,
        child: Center(
          child: IgnorePointer(
            ignoring: !_near,
            child: AnimatedOpacity(
              opacity: _near ? 1 : 0,
              duration: const Duration(milliseconds: 160),
              child: IconButton(
                tooltip: widget.tip,
                onPressed: widget.onTap,
                color: c.text,
                iconSize: 30,
                style: IconButton.styleFrom(backgroundColor: c.card, side: BorderSide(color: c.line)),
                icon: Icon(widget.icon, textDirection: TextDirection.ltr), // as drawn: towards its side
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// An arrow down, and what it means: the pages go down, not to the side ([rest]: the King Fahd text, its page goes on
/// below the screen).
class _ScrollDownHint extends StatelessWidget {
  final bool rest;
  const _ScrollDownHint({this.rest = false});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.primary, width: 1.5), // seen over the text
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(rest ? t.scrollDownRest : t.scrollDownHint, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.text)),
        Icon(Icons.keyboard_double_arrow_down_rounded, size: 30, color: c.primary),
      ]),
    );
  }
}

/// The notes above the text (over the page images): an error, the likely place while unsure (the place found: the
/// marker says it, no note).
class _Banners extends StatelessWidget {
  final Recitation r;
  final Candidate? guess;
  final bool over; // over the page: a shadow sets them apart from it
  final Set<String> closed; // notes closed by the reader in this recitation
  final ValueChanged<String> onClose;
  final VoidCallback onFollowInstead;
  const _Banners(
      {required this.r,
      required this.guess,
      required this.over,
      required this.closed,
      required this.onClose,
      required this.onFollowInstead});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final notes = <Widget>[];
    final e = r.error;
    if (e != null) {
      notes.add(Note(
        key: const ValueKey('error'),
        kind: e is QuietStop ? NoteKind.info : NoteKind.danger, // stopped by itself: not a fault
        icon: e is QuietStop ? Icons.mic_off_rounded : null,
        onClose: r.dismissError,
        action: e is ConnectError && r.mode == Mode.memorize
            ? TextButton.icon(
                onPressed: onFollowInstead,
                icon: const Icon(Icons.menu_book_rounded, size: 18),
                label: Text(t.followInstead),
              )
            : null,
        child: Text(errorText(context, e, r.mode)),
      ));
    }
    final q = r.queue;
    if (q != null && !closed.contains('queue')) {
      // waiting for a place at the judge: following goes on meanwhile
      notes.add(Note(
          key: const ValueKey('queue'),
          kind: NoteKind.info,
          icon: Icons.hourglass_top_rounded,
          onClose: () => onClose('queue'),
          child: Text(queueText(AppLocalizations.of(context), q))));
    }
    final off = r.checkOff;
    if (off != null && !r.checkOffHidden) {
      // checking stopped (or never started): following goes on, and why
      notes.add(Note(
        key: const ValueKey('checkOff'),
        kind: NoteKind.warn,
        icon: Icons.spellcheck_rounded,
        onClose: r.hideCheckOff,
        action: off.why == 'sign-in'
            ? TextButton(onPressed: () => context.push('/account'), child: Text(t.signIn))
            : null,
        child: Text(checkOffText(context, off)),
      ));
    }
    final there = r.elsewhere;
    if (there != null) {
      // heard in another surah: nothing moved; go there, or stay (asked again at the next phrase from there)
      notes.add(Note(
        key: const ValueKey('elsewhere'),
        kind: NoteKind.warn,
        icon: Icons.swap_horiz_rounded,
        onClose: r.stayHere,
        action: Wrap(spacing: 8, children: [
          FilledButton.tonal(onPressed: r.goElsewhere, child: Text(t.goThere)),
          TextButton(onPressed: r.stayHere, child: Text(t.stayHere)),
        ]),
        child: Text(t.elsewhereAsk(t.surahName(context.surahName(there.sura)), there.ayah == 0 ? 1 : there.ayah)),
      ));
    }
    final g = guess;
    if (g != null && r.busy && !closed.contains('guess')) {
      notes.add(Note(
        key: const ValueKey('guess'),
        kind: NoteKind.warn,
        icon: Icons.manage_search_rounded,
        onClose: () => onClose('guess'),
        child: Text('${t.surahName(context.surahName(g.sura))} · ${g.ayah == 0 ? t.basmala : t.ayahN(g.ayah)}\n'
            '${t.placeGuess((g.score * 100).round())}'),
      ));
    }
    return notes.isEmpty
        ? const SizedBox(width: double.infinity)
        : Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (final n in notes)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: !over
                      ? n
                      : DecoratedBox(
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), boxShadow: [
                            BoxShadow(color: Colors.black.withValues(alpha: 0.14), blurRadius: 12, offset: const Offset(0, 3)),
                          ]),
                          child: n,
                        ),
                ),
            ]),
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
/// mistake detection).
class _Dock extends StatelessWidget {
  final Recitation r;
  final Mode mode;
  final bool mistakes, hide;
  final bool boxes; // a box around the ayah being recited
  final bool peek; // the text is hidden: say that a tap shows a word
  final VoidCallback onMistakes, onHide, onBoxes, onMic, onResult, onAiNote;
  const _Dock(
      {super.key,
      required this.r,
      required this.mode,
      required this.mistakes,
      required this.hide,
      required this.boxes,
      required this.peek,
      required this.onMistakes,
      required this.onHide,
      required this.onBoxes,
      required this.onMic,
      required this.onResult,
      required this.onAiNote});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final memorize = mode == Mode.memorize;
    final left = leftText(t, context.talqin.checking, r);
    final mic = switch (r.status) {
      Status.idle => MicState.idle,
      Status.connecting => MicState.connecting,
      Status.mic => MicState.listening,
      Status.finishing => MicState.finishing,
    };
    final Widget end;
    if (r.busy) {
      // the place not known yet: told it is looked for (the words heard so far, or to recite), dots moving
      final searching = r.searching;
      final heard = r.said.isNotEmpty || r.candidates.isNotEmpty;
      final (statusText, dot) = switch (r.status) {
        Status.connecting => (r.loadingModel ? t.statusLoadingModel : t.statusConnecting, Palette.amber500),
        Status.finishing => (t.statusFinishing, Palette.amber500),
        _ when searching => (heard ? t.statusSearching : t.statusSearchStart, Palette.red500),
        _ => (t.statusListening, Palette.red500),
      };
      end = Row(mainAxisSize: MainAxisSize.min, children: [
        Flexible(
          child: Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
            Row(mainAxisSize: MainAxisSize.min, children: [
              searching ? SearchingDots(color: dot, size: 5) : StatusDot(color: dot),
              const SizedBox(width: 6),
              Flexible(child: Text(statusText, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: c.text))),
            ]),
            if (memorize && r.checkOff == null && left != null) // what checking has left today, or this week
              Text(left, style: TextStyle(fontSize: 11.5, color: c.soft)),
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
          textAlign: TextAlign.end, style: TextStyle(fontSize: 11.5, color: c.soft, height: 1.4));
    }
    return Container(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: c.line)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 18, offset: const Offset(0, -4))],
      ),
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      // a big window: the same bar, in the middle
      child: Center(heightFactor: 1, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: maxAppWidth), child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              // on a narrow phone, a little smaller rather than cut
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: TourSpot('quran.options', child: Row(mainAxisSize: MainAxisSize.min, children: [
                  // checking mistakes is chosen before reciting: the server is told when the recitation starts
                  DockOption(
                      icon: Icons.spellcheck_rounded,
                      label: t.optionMistakes,
                      tooltip: t.modeMemorizeTitle,
                      on: mistakes,
                      onTap: r.busy ? null : onMistakes,
                      // mistakes are found by AI: the warning again, from an amber badge beside it
                      badge: mistakes ? (t.aiNoteIcon, onAiNote) : null),
                  const SizedBox(width: 4),
                  DockOption(
                      icon: Icons.visibility_off_rounded,
                      label: t.optionHide,
                      tooltip: t.hideText,
                      on: hide,
                      onTap: onHide),
                  const SizedBox(width: 4),
                  // the box around the ayah, or only the word lit (some readers prefer it)
                  DockOption(
                      icon: Icons.highlight_alt_rounded,
                      label: t.optionAyahBox,
                      tooltip: t.ayahBoxTip,
                      on: boxes,
                      onTap: onBoxes),
                ])),
              ),
            ),
          ),
          // while the place is looked for: rings that grow with the voice (it is heard), gone once found
          TourSpot('quran.mic', child: Column(mainAxisSize: MainAxisSize.min, children: [
            VoiceRings(
              voice: r.voice,
              on: r.searching,
              size: 50,
              child: MicButton(
                state: mic,
                size: 50,
                halo: 1.36,
                tooltip: r.status == Status.mic ? t.stop : t.startReciting,
                onPressed: r.status == Status.finishing ? null : onMic, // stops as it opens too
                progress: r.modelProgress,
              ),
            ),
            // the first recitations: what a tap on it does, under it (as the options have their names)
            if (r.status == Status.idle && _firstTimes(context))
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(t.micRead, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: c.primaryText)),
              ),
          ])),
          Expanded(child: Align(alignment: AlignmentDirectional.centerEnd, child: end)),
        ]),
      ))),
    );
  }
}

/// A round option button with its name under it: tinted emerald when on.

/// Mistake detection: how many words were right or flagged so far, behind a small button (a dot on it counts the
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

/// The top bar's buttons on their background: four in sight, the others behind an arrow (or a swipe along them); the
/// arrow brings them, and back again.
class _Actions extends StatefulWidget {
  final List<Widget> buttons; // each [_width] wide
  const _Actions({required this.buttons});

  @override
  State<_Actions> createState() => _ActionsState();
}

class _ActionsState extends State<_Actions> {
  static const _inSight = 4, _width = 34.0;
  final _scroll = ScrollController();
  bool _end = false; // the last ones in sight

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final end = _scroll.offset > _scroll.position.maxScrollExtent / 2;
      if (end != _end) setState(() => _end = end);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final buttons = widget.buttons, c = context.colors;
    if (buttons.length <= _inSight || Frame.isBig(context)) return Row(mainAxisSize: MainAxisSize.min, children: buttons);
    return Row(mainAxisSize: MainAxisSize.min, children: [
      SizedBox(
        width: _inSight * _width,
        child: SingleChildScrollView(
          controller: _scroll,
          scrollDirection: Axis.horizontal,
          child: Row(children: buttons),
        ),
      ),
      // not one of them: on its own tint, a little apart
      Padding(
        padding: const EdgeInsetsDirectional.only(start: 4),
        child: IconButton(
          tooltip: AppLocalizations.of(context).otherButtons,
          onPressed: () => _scroll.animateTo(_end ? 0 : _scroll.position.maxScrollExtent,
              duration: const Duration(milliseconds: 260), curve: Curves.easeOutCubic),
          // towards the others (it turns in Arabic by itself), the other way once they are in sight
          icon: AnimatedRotation(
            turns: _end ? 0.5 : 0,
            duration: const Duration(milliseconds: 200),
            child: const Icon(Icons.chevron_right_rounded, size: 20),
          ),
          style: IconButton.styleFrom(
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            backgroundColor: c.primarySoft,
            foregroundColor: c.primaryText,
            shape: const CircleBorder(),
          ),
          constraints: const BoxConstraints.tightFor(width: 28, height: 28),
          padding: EdgeInsets.zero,
        ),
      ),
    ]);
  }
}

/// The reader's first few recitations on this device: the microphone says what it does under it.
bool _firstTimes(BuildContext context) {
  final st = context.talqin.settings;
  return st.followedOnDevice + st.followedOnServer < 3;
}

/// Back to the page the reader was on before a jump (a bookmark, a search, a link to an ayah); x: no longer offered.
class _BackPill extends StatelessWidget {
  final int page;
  final VoidCallback onBack, onClose;
  const _BackPill({required this.page, required this.onBack, required this.onClose});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return Material(
      color: c.card,
      shape: StadiumBorder(side: BorderSide(color: c.primary.withValues(alpha: 0.4), width: 1.2)),
      clipBehavior: Clip.antiAlias,
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        InkWell(
          key: const ValueKey('quranBack'),
          onTap: onBack,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 14, end: 4, top: 7, bottom: 7),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.undo_rounded, size: 18, color: c.primary),
              const SizedBox(width: 6),
              Text(t.quranBack(page), style: TextStyle(fontSize: 14, color: c.primary, fontWeight: FontWeight.w600)),
            ]),
          ),
        ),
        IconButton(
          key: const ValueKey('quranBackHide'),
          tooltip: t.noticeHide,
          onPressed: onClose,
          icon: Icon(Icons.close_rounded, size: 18, color: c.soft),
          style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
          constraints: const BoxConstraints.tightFor(width: 36, height: 36),
          padding: EdgeInsets.zero,
        ),
      ]),
    );
  }
}
