// A lesson of a memorization plan, or a review, step by step as the plan's way of memorizing says (methods.dart: the
// whole lesson, or in parts, each linked to those before...; the step's words in full, the lesson's others faded). Listen
// to the reciter (so many times; the speed, the ayah before or after); repeat with the text showing (each pass the
// tracker hears to the last word counts, and following starts again from the first); a part recited from memory as
// practice (the text hidden, a word held shown at no cost); then the whole lesson recited from memory with the text
// hidden: the words show as they are heard, and a word
// tapped shows at the cost of a star. While reciting, the marker shows where the reader is (on a hidden word too, and
// going back to repeat). The microphone pauses (or stops by itself, with no recitation heard for a while): the words
// heard stay shown, and it goes on from where the reader stopped (an ayah skipped first). Words the tracker heard left
// out are shown in red, to recite before the lesson is done. A review is the last step alone. Done: the stars and the
// points, and the next review planned. Listening or repeating, an ayah held: its sheet (heard alone, its tafsir), what
// was going on paused for it (the reciter on again after; heard alone, the step's listening goes on later from the ayah
// it was at); heard alone counts nothing.
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:talqin_tracker/talqin_tracker.dart' show Marker, Verdict, WordVerdict;

import '../../data/challenges.dart' show wholeAyah;
import '../../data/methods.dart';
import '../../data/plans.dart';
import '../../data/reciters.dart';
import '../../data/settings.dart';
import '../../data/stats.dart' show dateOf, dayOf;
import '../../l10n/app_localizations.dart';
import '../../platform/fullscreen.dart';
import '../../recite/haptics.dart';
import '../../recite/listen.dart';
import '../../recite/recitation.dart';
import '../../services.dart';
import '../ayah_sheet.dart' show showLessonAyahSheet;
import '../badges.dart';
import '../desk_keys.dart';
import '../errors.dart';
import '../mistakes_soon.dart';
import '../../data/library.dart' show QuranIndex;
import '../../data/mushafs.dart';
import '../mushaf/image_page.dart' show PageTurner, LessonImages, LessonPages;
import '../mushaf/mushaf_page.dart' show markerWord;
import '../mushaf/paper.dart' show PaperLook;
import '../page_look.dart';
import '../parts_editor.dart';
import '../peek_ask.dart';
import '../checking_ui.dart';
import '../reading_mode.dart';
import '../rotation.dart';
import '../surah_info.dart' show showSurahInfo;
import '../theme.dart';
import '../tour.dart';
import '../way_ui.dart';
import '../widgets/common.dart';
import '../widgets/how_sheet.dart';
import '../widgets/lesson_text.dart';
import '../widgets/mic_button.dart';
import '../widgets/player_bar.dart';
import '../word_sheet.dart';
import '../widgets/alert.dart';
import '../mic_choice.dart';

/// A lesson's name: An-Naba, ayahs 1–5; short surahs on a page: Al-Ikhlas، Al-Falaq، An-Nas (whole), or each one's
/// ayahs.
String lessonTitle(BuildContext context, Lesson l) => partsTitle(context, l.pieces);

/// Some ayahs in a line: «البقرة 1-20»; whole surahs by their names.
String partsTitle(BuildContext context, List<Part> pieces) {
  final t = AppLocalizations.of(context);
  String one(Part p) {
    final name = context.surahName(p.sura);
    return p.from == p.to ? t.lessonAyah(name, p.from) : t.lessonAyahs(name, p.from, p.to);
  }

  if (pieces.isEmpty) return '';
  if (pieces.length == 1) return one(pieces.first);
  final index = context.talqin.library.index;
  final whole = index != null && pieces.every((p) => p.from == 1 && p.to == index.ayahCount(p.sura));
  return [for (final p in pieces) whole ? context.surahName(p.sura) : one(p)].join('، ');
}

/// A lesson recited from memory: the words a reader may see (two cost a star), no more.
const maxPeeks = 6;

/// A review's stars, from what was shown: all lost at 10 words or 3 ayahs (a word 3 points, an ayah 10, a star 10);
/// anything shown costs one at least.
int reviewStars(int words, int ayahs) {
  final points = words * 3 + ayahs * 10;
  return points == 0 ? 3 : (3 - points ~/ 10).clamp(0, 2);
}

class LessonScreen extends StatefulWidget {
  final String planId;
  final int? review; // the lesson to review (else the plan's next lesson)
  final String? part, partKey; // ...or a part of what the reader memorized to review (hifz.dart: its kind and name)
  const LessonScreen({super.key, required this.planId, this.review, this.part, this.partKey});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

/// The step cards after a lesson's first one hidden by the reader: until the app is opened again (not kept).
bool stepCardsHidden = false;

class _LessonScreenState extends State<LessonScreen> with WidgetsBindingObserver {
  final _turner = PageTurner(); // the keyboard's arrows
  late final Services s = context.talqin;
  late Plan? _plan = widget.part != null ? _partPlan(_mushafName) : s.plans.byId(widget.planId);
  late Lesson? _lesson = _plan == null
      ? null
      : widget.part != null
          ? _plan!.lessons.first
          : (widget.review != null && widget.review! < _plan!.lessons.length ? _plan!.lessons[widget.review!] : _plan!.current);

  /// A review: of a plan's lesson, or of a part of what the reader memorized.
  bool get _isReview => widget.review != null || widget.part != null;

  /// The part of what the reader memorized as a plan of one lesson, in [mushaf].
  Plan? _partPlan(String mushaf) => s.library.index == null
      ? null
      : s.plans.reviewPlan(widget.part!, widget.partKey ?? '',
          text: s.library.index!.text, mushaf: mushaf, reciter: s.settings.reciter);

  /// The Mushaf a part of what they memorized is reviewed in: the one chosen for reviews (the Review page asks), else
  /// the one the reader reads in.
  String get _mushafName {
    final k = MushafKind.named(s.settings.reviewMushaf);
    return k != null && k.offered ? k.name : s.mushafs.chosen.name;
  }
  late (int, int) _words = lessonWords(_index, _lesson!);

  /// The text as the plan's Mushaf counts its ayahs (the Warsh 6236 one's own count: Kufan), its lessons so numbered.
  QuranIndex get _index => s.plans.countOf?.call(_plan?.mushaf ?? 'font') ?? s.library.index!;
  bool _passCounted = false; // repeating: this pass reached the end (until following starts again from the top)
  final Set<int> _passSeen = {}; // repeating: the words the marker went through in this pass
  int? _recStage; // the step the microphone was started in: a recitation's late news is never another step's
  bool _side = false; // the reciter reads an ayah held, alone (not the step's listening: it counts nothing)
  (int, int)? _resume; // the step's listening left for it: the step, and where in its ayahs it was
  final Set<int> _tried = {}; // reciting a part from memory: the words held to be seen (free: practice)
  final Set<int> _stale = {}; // said in a pass before (the recitation keeps them): heard again once reached in this one
  int _reach = -1; // reciting from memory: the furthest word heard
  final Set<int> _peeked = {};
  int _wordPeeks = 0, _ayahPeeks = 0; // a review: how many times a word, an ayah, was shown
  final Set<int> _heard = {}; // the words heard: in this pass (repeating), or so far (from memory), across pauses
  final Set<int> _skipped = {}; // ...and those heard left out (until said again)
  final Map<int, WordVerdict> _judged = {}; // reciting from memory with mistakes checked: each word's verdict
  int _lastHeard = -1; // repeating: the last word heard in this pass
  bool _paused = false; // the reader paused: the microphone goes on from where they stopped
  int _restarts = 0; // started over so many times (each brings the first word into view again)
  bool _done = false;
  bool _mine = false; // this page started the recitation (another page may have one going as this one closes)
  bool _full = false; // a tap on the page hid the bars and the controls: only the text (as on the Quran page)
  final Set<int> _introSeen = {}; // the steps whose card was closed on this page (begun, or the text asked for)
  int? _hiddenAt; // the step whose card had the box ticked (stepCardsHidden): that card still shown
  // the plan's lessons in the page-image Mushaf: its words' boxes (null: the King Fahd text), from the first frame when
  // read already (not the whole text laid out first, for nothing: a hizb's took a second on a small phone)
  late WordBoxes? _boxes = _kind.images ? s.mushafs.boxesOf(_kind) : null;
  late bool _boxesRead = _boxes != null || !_kind.images; // ...or tried (none: the text after all)

  Recitation get _r => s.recitation;
  bool get _reciting => _mine && _r.busy;
  ReciterPlayer get _player => s.player;
  // the current step's words (reciting it all: the lesson's)
  int get _first => _cur.first;
  int get _last => _cur.last;

  /// The lesson's steps by its plan's way (a review: reciting it all from memory alone).
  List<LessonStep> get _steps {
    final p = _plan!, key = (p.method, _words, _index, p.cuts[_words.$1]);
    if (_stepsKey != key || _stepsMemo == null) {
      _stepsKey = key;
      _stepsMemo = _isReview
          ? [LessonStep(StepKind.recite, _words.$1, _words.$2, 1, 1, 1, 1)]
          : p.stepsIn(_index, _words);
    }
    return _stepsMemo!;
  }

  List<LessonStep>? _stepsMemo;
  Object? _stepsKey;

  /// The step the lesson is at (a review: its only one; done: the last, as the plan is already at the next lesson).
  int get _stage => _isReview ? 0 : (_ended?.$1 ?? _plan!.stage).clamp(0, _steps.length - 1);

  /// The step and count the lesson ended at (kept while its result shows, and its marks after).
  (int, int)? _ended;
  LessonStep get _cur => _steps[_stage];
  StepKind get _step => _cur.kind;

  /// The step is a part of the lesson (its other words faded).
  bool get _partly => !_cur.whole;

  /// Times the step was done so far.
  int get _count => _isReview ? 0 : _ended?.$2 ?? _plan!.count;

  /// A lesson's step not begun yet: its card on the page (what to do, and a button that begins it).
  bool get _intro =>
      !_isReview &&
      !_done &&
      !_busy &&
      !_paused &&
      !_full &&
      _count == 0 &&
      !_introSeen.contains(_stage) &&
      (_stage == 0 || !stepCardsHidden || _hiddenAt == _stage) &&
      !_tourWaits &&
      !Tours.running;

  // the page's walk, the first time: the step's card waits for it (a few seconds at most), and is hidden while a walk
  // is shown (it would cover the page the walk points to)
  late bool _tourWaits = !_isReview && Tours.on && !s.settings.tourSeen('lesson');
  void _onTour() {
    if (!mounted) return;
    setState(() {
      if (Tours.running) _tourWaits = false;
    });
  }

  /// The step begun (its card, the controls or a key): its card closed; the reciter, or the microphone.
  void _begin() {
    _introSeen.add(_stage);
    _step == StepKind.listen ? _listen() : _mic();
    _redraw();
  }

  int get _stars =>
      _isReview ? reviewStars(_wordPeeks, _ayahPeeks) : max(0, 3 - (_peeked.length + 1) ~/ 2);

  /// A review: a hidden word held, the reader chooses to see it or its whole ayah (no limit; it costs stars).
  Future<void> _reviewPeek(int w) async {
    final what = await askPeek(context);
    if (what == null || !mounted) return;
    setState(() {
      if (what == Peek.word) {
        _wordPeeks++;
        _peeked.add(w);
      } else {
        _ayahPeeks++;
        _peeked.addAll(ayahWordsOf(_index, w, from: _first, to: _last).where((x) => !_heard.contains(x)));
      }
    });
    if (s.settings.haptics) buzz(Buzz.light);
  }

  /// A seventh word to see: not shown, the reader is told to go over the ayahs again.
  void _peekLimit() {
    if (s.settings.haptics) buzz(Buzz.medium);
    showAlert(AppLocalizations.of(context).peekLimit(maxPeeks));
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (_lesson == null) return;
    Tours.active.addListener(_onTour);
    if (_tourWaits) {
      Timer(const Duration(seconds: 4), () {
        if (mounted && _tourWaits) setState(() => _tourWaits = false);
      });
    }
    _r.marker.addListener(_onMarker);
    _r.addListener(_onRecitation);
    _player.addListener(_onPlayer);
    _player.word.addListener(_redraw); // the word the reciter reads
    s.settings.addListener(_redraw); // the page's look, changed from its sheet
    s.plans.addListener(_onPlans);
    _loadMushaf();
  }

  /// The plans read again (what the server had, merged: new objects): this lesson's plan as it is now, so that the
  /// steps done from here on are kept in it. Its lesson the same, unless it changed elsewhere (its words then too).
  void _onPlans() {
    if (widget.part != null) return _redraw(); // a part of what was memorized: its ayahs stay
    final now = s.plans.byId(widget.planId);
    final l = _lesson, was = _plan;
    if (identical(now, was)) return _redraw(); // a step done or gone to (here, or by the reciter's rounds)
    if (now == null || l == null) return;
    _plan = now;
    final same = l.index < now.lessons.length ? now.lessons[l.index] : null;
    if (same == null) return _redraw();
    // another lesson there now, or read in another Mushaf (chosen on another device): its words afresh, the
    // microphone off (it listens for the words it started with)
    final other = !same.sameAyahs(l) || now.mushaf != was?.mushaf;
    _lesson = same;
    if (other) {
      if (_mine && _r.started) _r.stop();
      _words = lessonWords(_index, same);
      _fresh();
      _loadMushaf();
    } else if (was != null && !now.method.sameSteps(was.method)) {
      // its way changed on another device: other steps, the microphone and the reciter off (they were this one's)
      if (_mine && _r.started) _r.stop();
      if (_player.active) _player.stop();
      _paused = false;
      _resume = null;
      _fresh();
    }
    _redraw();
  }

  /// The plan's Mushaf: its page images' word boxes (else the King Fahd text, nothing to load).
  void _loadMushaf() {
    final kind = _kind;
    if (kind.images) {
      final now = s.mushafs.boxesOf(kind); // read already: at once
      if (now != null) {
        if (!identical(now, _boxes) || !_boxesRead) {
          setState(() {
            _boxes = now;
            _boxesRead = true;
          });
        }
        return;
      }
      // else nothing shown until they are
      if (_boxes != null || _boxesRead) {
        setState(() {
          _boxes = null;
          _boxesRead = false;
        });
      }
      s.mushafs.loadBoxes(kind).then((b) {
        if (!mounted || _kind != kind) return;
        setState(() {
          _boxes = b;
          _boxesRead = true;
        });
      });
    } else if (_boxes != null || !_boxesRead) {
      setState(() {
        _boxes = null;
        _boxesRead = true;
      });
    }
  }

  /// How the lesson is read (reading_mode.dart): the Mushaf (the plan keeps it for its next lessons), the pages with
  /// the phone on its side, turning the screen. Not while reciting.
  void _readingMode() {
    if (_reciting) return;
    showReadingMode(context,
        turning: _images, // the page images: one at a time (a swipe) or one under the other, as on the Quran page
        chosen: _kind,
        onFullscreen: () => _full ? null : _toggleBars(), // a browser: the lesson's page alone, full screen
        onMushaf: (kind) async {
      if (kind == MushafKind.font) offerTextSize(context); // the first time: its size, its page going on below
      if (widget.part != null) {
        // a part of what was memorized: the same ayahs in that Mushaf (as it counts them), the reviews' Mushaf now
        s.settings.reviewMushaf = kind.name;
        final now = _partPlan(kind.name);
        if (now != null && mounted) {
          setState(() {
            _plan = now;
            _lesson = now.lessons.first;
            _words = lessonWords(_index, _lesson!);
            _fresh();
          });
        }
        _loadMushaf();
        return;
      }
      final was = _plan!;
      final now = await s.plans.setMushaf(was, kind.name);
      if (!mounted) return;
      if (!identical(now, was)) {
        // counted otherwise there (the Warsh 6236 Mushaf's Kufan count): the same lesson, its ayahs as numbered now
        setState(() {
          _plan = now;
          _lesson = now.lessons[_lesson!.index];
          _words = lessonWords(_index, _lesson!);
          _fresh();
        });
      }
      _loadMushaf();
    }).then((_) => _redraw()); // one page or two on its side, as just chosen
  }

  /// The page's look (page_look.dart), as on the Quran page: the page images' colours, frame and paper, or the text's
  /// colours. Not while reciting.
  void _pageLook() {
    if (_reciting) return;
    showPageLook(context, mushaf: _images ? _boxes?.mushaf : null);
  }

  /// The plan's Mushaf (the font one while its own is not offered).
  MushafKind get _kind {
    final k = MushafKind.named(_plan?.mushaf) ?? MushafKind.font;
    return k.offered ? k : MushafKind.font;
  }

  bool get _images => _kind.images;

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    Tours.active.removeListener(_onTour);
    _r.marker.removeListener(_onMarker);
    _r.removeListener(_onRecitation);
    if (_mine && _r.started) _r.stop();
    _player.removeListener(_onPlayer);
    _player.word.removeListener(_redraw);
    s.settings.removeListener(_redraw);
    s.plans.removeListener(_onPlans);
    if (_player.active) _player.stop();
    if (_full) leaveFullscreen();
    super.dispose();
  }

  /// The reciter reading the lesson (or paused), or the reader reciting it: no title and no steps, the controls
  /// smaller under the page (as on the Quran page); all back when it stops.
  bool get _busy => _reciting || _player.active;
  bool _wasBusy = false;

  /// Listening or reciting started, or ended: the bars back if a tap had hidden them (the controls in sight).
  void _checkBusy() {
    if (_busy == _wasBusy) return;
    _wasBusy = _busy;
    if (_full) {
      leaveFullscreen();
      _full = false;
    }
  }

  /// A tap on the page: the bars and the controls hide, the phone's own too (full screen), reciting too; another tap
  /// shows them again.
  void _toggleBars() {
    if (_full) return _leaveFull();
    setState(() => _full = true);
    enterFullscreen(() {
      if (mounted && _full) setState(() => _full = false); // the browser's own full screen left (Esc)
    });
  }

  void _leaveFull() {
    leaveFullscreen();
    if (mounted) setState(() => _full = false);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      if (_mine && _r.status == Status.mic) {
        _paused = true; // a phone cannot listen in the background: on from here when the reader is back
        _r.stop();
      } else if (_mine && _r.waiting) {
        _r.stop(); // nothing heard yet: as it was
      }
      _player.pause();
    }
  }

  void _redraw() {
    if (mounted) setState(() {});
  }

  /// The reciter starts or stops.
  void _onPlayer() {
    _checkBusy();
    _redraw();
  }

  /// The words the tracker heard (said live, or in a phrase placed), kept for this lesson: a new recitation (after a
  /// pause) starts with none of its own.
  void _onRecitation() {
    _checkBusy();
    // stopped by itself (no recitation heard for a while): a pause, on from where the reader stopped
    if (_mine && _r.error is QuietStop && _r.status != Status.mic && !_paused) _paused = true;
    // the words of the recitation started in this step only: the repeat step's last pass, still ending as the step
    // turns to reciting from memory, shows none of its words there
    if (_mine && !_done && _step != StepKind.listen && _recStage == _stage) _takeHeard();
    _redraw();
  }

  /// The words the tracker heard in this step taken (each heard, or left out); those of a pass before only once
  /// reached in this one. From memory: done, maybe.
  void _takeHeard() {
    final before = (_heard.length, _skipped.length);
    if (_r.mode == Mode.memorize) {
      for (final MapEntry(key: w, value: v) in _r.verdicts.entries) {
        if (w >= _first && w <= _last && v.v != Verdict.missing) _judged[w] = v;
      }
    }
    for (final MapEntry(key: w, value: v) in _r.verdicts.entries) {
      if (w < _first || w > _last || (_stale.contains(w) && w > _reach)) continue;
      if (v.v == Verdict.missing) {
        _heard.remove(w); // left out of a phrase (it may have looked said while the phrase went on)
        _skipped.add(w);
      } else {
        _heard.add(w);
        _skipped.remove(w);
      }
    }
    for (final w in _r.unsaid) {
      if (!_r.said.contains(w) && _r.verdicts[w] == null) _heard.remove(w); // shown said on a guess, taken back
    }
    for (final w in _r.said) {
      if (_stale.contains(w) && w > _reach) continue; // a pass before's, not reached yet in this one
      if (w >= _first && w <= _last && _r.verdicts[w]?.v != Verdict.missing) {
        _heard.add(w);
        _skipped.remove(w);
      }
    }
    if ((_heard.length, _skipped.length) != before && _fromMemory) _checkDone();
  }

  /// The text hidden: reciting a part from memory (practice), or the whole lesson (its stars).
  bool get _fromMemory => _step == StepKind.recite || _step == StepKind.test;

  /// Stretches of three words or more neither heard nor peeked at (an ayah skipped; a word or two missed is the
  /// tracker's), or a whole ayah however short («والضحى», «مدهامتان»: skipped, not missed): first word and last.
  List<(int, int)> _gaps() {
    final out = <(int, int)>[];
    int? from;
    for (var w = _first; w <= _last + 1; w++) {
      final open = w <= _last && !_heard.contains(w) && !_peeked.contains(w) && !_tried.contains(w);
      if (open) {
        from ??= w;
      } else if (from != null) {
        if (w - from >= 3 || wholeAyah(_index, from, w - 1)) out.add((from, w - 1));
        from = null;
      }
    }
    return out;
  }

  /// From memory: done once the reader got to the end with nothing skipped (a part: once more, as practice). Only with
  /// what was heard in this step: a pass done may have just turned the lesson to the next one (a whole lesson practised
  /// from memory, then recited: the same words, not heard for it yet).
  void _checkDone() {
    if (_done || _recStage != _stage || !_fromMemory) return;
    if (_reach < _last || _gaps().isNotEmpty || _skipped.isNotEmpty) return;
    if (_step == StepKind.recite) {
      _finish();
      return;
    }
    if (!_passCounted) {
      _passCounted = true;
      _passDone();
    }
  }

  /// Where the microphone goes on after a pause: from memory, the first stretch skipped (if the reader got past it),
  /// else the word after the furthest heard; repeating, the word after the last heard.
  int get _resumeAt {
    if (_fromMemory) {
      final gap = _gaps().where((g) => g.$1 <= _reach).firstOrNull?.$1;
      final skipped = _skipped.isEmpty ? null : _skipped.reduce(min);
      final from = [?gap, ?skipped];
      return from.isEmpty ? min(_reach + 1, _last) : from.reduce(min);
    }
    return min(max(_lastHeard + 1, _first), _last);
  }

  /// Where the reciter is: a pass counted (repeating), words shown (reciting from memory), the lesson done.
  void _onMarker() {
    final m = _r.marker.value;
    if (!_mine || _r.status != Status.mic || _done || m.current == null || m.before || _recStage != _stage) {
      // following starts again (from the top, or on from a pause: the words seen before it still count)
      if (m.before) _passCounted = false;
      return;
    }
    final at = m.current!;
    switch (_step) {
      case StepKind.repeat:
        if (at >= _first && at <= _last) {
          // the words gone over on a short step forward count too (a reader going fast is heard a few words at a time);
          // a longer jump (an ayah skipped) does not
          final from = at > _lastHeard && at - _lastHeard <= 3 ? max(_lastHeard + 1, _first) : at;
          for (var x = from; x <= at; x++) {
            _passSeen.add(x);
          }
          _lastHeard = at;
          if (at > _reach) {
            _reach = at; // this pass's furthest word (a pass before's words count again from there)
            if (_stale.isNotEmpty) _takeHeard();
          }
        }
        // a pass: the end reached after going through at least half the words (the follower, sent back to the first
        // word, may still tell the last one once: not a second pass)
        final n = _last - _first + 1, need = n <= 2 ? n : (n / 2).ceil();
        if (at >= _last && !_passCounted && at <= _last + 3 && _passSeen.length >= need) {
          _passCounted = true;
          _passDone();
        }
      case StepKind.recite || StepKind.test:
        if (at >= _first && at > _reach) {
          setState(() => _reach = min(at, _last));
          if (_stale.isNotEmpty) _takeHeard(); // a pass before's words, reached again: heard (no news of them came)
          _checkDone();
        }
      case StepKind.listen:
        break;
    }
  }

  /// One more pass of the step (repeated with the text, or a part recited from memory): again from its first word, or,
  /// done its times, on to the next step (a recitation of its own).
  Future<void> _passDone() async {
    final p = _plan!, stage = _stage, first = _first;
    if (s.settings.haptics) buzz(Buzz.medium);
    await s.plans.stepDone(p, _steps, stage);
    if (!mounted) return;
    final from = _first; // the step's (the next one's, done)
    // the words said so far stay the recitation's: this step's next pass counts them again only once reached
    _stale
      ..clear()
      ..addAll(_r.said);
    _heard.clear(); // a new pass (or the next step): nothing heard yet
    _skipped.clear();
    _passSeen.clear();
    _tried.clear();
    _lastHeard = from - 1;
    _reach = from - 1;
    if (p.stage != stage) {
      _paused = false;
      if (_r.status == Status.mic) await _r.stop();
    } else {
      _passCounted = false;
      if (_r.status == Status.mic) _r.seek(_index.recitedFrom(first)); // again from the first word
    }
    _redraw();
  }

  /// The microphone: listening, a pause (on from there later); paused, on from where the reader stopped; else from
  /// the first word.
  Future<void> _mic() async {
    if (_r.status == Status.connecting) {
      await _r.stop(); // the microphone opening: nothing begun
      return _redraw();
    }
    if (_r.status == Status.mic) {
      _paused = true;
      await _r.stop();
      return _redraw();
    }
    if (_r.status != Status.idle) return;
    await _player.stop();
    if (!mounted || !await chooseMic(context) || !mounted) return; // Bluetooth earbuds: which microphone
    final int from;
    if (_paused) {
      from = _resumeAt;
    } else {
      _fresh();
      from = _first;
    }
    final check = _checks;
    if (check && (!mounted || !await mayCheck(context))) return; // signed in, some time left
    _paused = false;
    _mine = true;
    _recStage = _stage; // what this recitation hears is this step's
    // only the step's words are searched (from the surah's basmala when the lesson starts at ayah 1, so that a basmala
    // said first is taken for the basmala, not for alike words of the lesson): the reciter is never taken elsewhere
    final l = _lesson!;
    await _r.start(_index.recitedFrom(from), check ? Mode.memorize : Mode.follow,
        within: (_first == _words.$1 ? (_index.startWord(l.sura, l.from) ?? _first) : _first, _last),
        fatihaBasmala: _index.fatihaBasmala, // said first, lit as the lesson's first ayah
        // its shared recording says it was a lesson (or a review), and which step
        at: RecitedAt(_isReview ? 'review' : 'lesson', {'step': _step.name}));
    _redraw();
  }

  /// Mistakes checked as the reader recites from memory: the option on, and the server can (the day's time decides).
  bool get _checks => _step == StepKind.recite && s.settings.checkMistakes && s.library.mistakes;

  /// The option shown at all: reciting from memory, with a server that checks mistakes.
  bool get _canCheck => _step == StepKind.recite && s.library.mistakes;

  /// The mistakes judged in this step (an unsure word is not one).
  int get _mistakes => _judged.values.where((v) => v.v == Verdict.tashkeel || v.v == Verdict.letter).length;

  /// A word judged: its sheet (what was expected and heard; its sound only from this recitation's audio). Another
  /// word: as a tap on the page (the bars hide, or show again).
  void _onWord(int w) {
    final v = _judged[w];
    if (v == null) return _toggleBars();
    showWordSheet(context, _r, WordOf(v, _index.q.text[w]), playable: identical(_r.verdicts[w], v));
  }

  /// Nothing heard yet in this step (the words peeked at stay shown: the stars they cost are spent).
  void _fresh() {
    _passCounted = false;
    _passSeen.clear();
    _heard.clear();
    _skipped.clear();
    _judged.clear();
    _tried.clear();
    _stale.clear();
    _lastHeard = _first - 1;
    _reach = _first - 1;
  }

  /// From the first word again, after a pause.
  void _restart() {
    if (_r.busy) return;
    _paused = false;
    _fresh();
    _restarts++; // its first word brought into view again (its page turned to)
    _redraw();
  }

  /// The step's listening: its ayahs, so many times (those done not again); playing, a pause (or on again). Left for
  /// an ayah heard alone: on from the ayah it was at.
  Future<void> _listen() async {
    final p = _plan!, l = _lesson!, st = _cur, stage = _stage, steps = _steps;
    if (_player.playing) return _player.paused ? _player.resume() : _player.pause();
    if (_r.started) await _r.stop();
    final index = _index, q = index.q;
    // the step's ayahs (a lesson of short surahs: each one's, its basmala first)
    final ayahs = <(int, int)>[
      for (var w = st.first; w <= st.last; w++)
        if (w == st.first || q.ayah[w] != q.ayah[w - 1] || q.sura[w] != q.sura[w - 1]) (q.sura[w], q.ayah[w]),
    ];
    // the lesson from ayah 1: the basmala first, in the first step it is heard in (its first round), not after
    final firstHeard = steps.indexWhere((x) => x.kind == StepKind.listen && x.first == _words.$1);
    final basmala = st.first == _words.$1 && l.from == 1 && (firstHeard < 0 || stage <= firstHeard)
        ? index.firstWord(l.sura, 0)
        : null;
    // a part cut inside an ayah (at a pause): only its words
    final s0 = q.sura[st.first], s1 = q.sura[st.last];
    final inside = st.first != index.firstWord(s0, q.ayah[st.first]) ||
        (st.last + 1 < index.length && q.sura[st.last + 1] == s1 && q.ayah[st.last + 1] == q.ayah[st.last]);
    var start = _resume?.$1 == stage ? _resume!.$2 : 0;
    _resume = null;
    // a round of it heard already (the step left and opened again): not the basmala again
    if (basmala != null && start == 0 && p.stage == stage && p.count > 0) start = 1;
    _side = false;
    await _player.play(
      index: index,
      riwayah: s.library.riwayah,
      reciter: s.settings.reciter, // the reader's reciter (changed in the listen step, as on the Quran page)
      ayahs: [
        if (basmala != null) (l.sura, 0),
        // each ayah as many times running as the plan wants (a basmala once)
        for (final a in ayahs)
          for (var k = 0; k < (a.$2 == 0 ? 1 : p.ayahRepeats); k++) a,
      ],
      clip: inside ? (basmala ?? st.first, st.last) : null,
      start: start,
      lead: basmala != null ? 1 : 0,
      times: max(1, st.times - (p.stage == stage ? p.count : 0)),
      // the plan as it is now (it may be read again); a round of a step left meanwhile counts nothing
      onRound: () => s.plans.stepDone(_plan ?? p, steps, stage).then((_) => _redraw()),
    );
  }

  /// Listening or repeating, an ayah held ([w] a word of it): its sheet; the reciter paused for it (on again after),
  /// the microphone paused (on from there with its button). Heard alone: the step's listening later from where it was.
  Future<void> _holdAyah(int w) async {
    if (_done || (_step != StepKind.listen && _step != StepKind.repeat)) return;
    final reading = _player.playing && !_player.paused;
    if (reading) await _player.pause();
    if (_mine && _r.status == Status.mic) {
      _paused = true;
      await _r.stop();
    }
    if (!mounted) return;
    if (s.settings.haptics) buzz(Buzz.light);
    final stage = _stage, at = _player.at, lesson = !_side && _player.active;
    var alone = false;
    await showLessonAyahSheet(context, index: _index, word: w, onListen: (sura, ayah) async {
      alone = true;
      if (lesson) _resume = (stage, at); // on from there later
      if (_r.started) await _r.stop();
      _side = true;
      await _player.play(index: _index, riwayah: s.library.riwayah, reciter: s.settings.reciter, ayahs: [(sura, ayah)]);
      if (mounted) setState(() => _side = false);
    });
    if (!mounted) return;
    if (reading && !alone && _player.paused) await _player.resume(); // as it was
    _redraw();
  }

  /// Another reciter: kept for the next time (the Quran page's too); playing, it goes on with them from the start.
  Future<void> _changeReciter(String id) async {
    if (id == s.settings.reciter) return;
    final playing = _player.active;
    s.settings.reciter = id;
    if (playing) {
      await _player.stop();
      await _listen();
    }
    _redraw();
  }

  /// To the lesson's next step (this one skipped), or [back] to the one before (to do it again); or to step [to].
  Future<void> _go({bool back = false, int? to}) async {
    await _player.stop();
    if (_r.started) await _r.stop();
    _resume = null;
    await s.plans.goStep(_plan!, _steps, to ?? (back ? _stage - 1 : _stage + 1));
    _paused = false;
    _fresh(); // nothing heard yet in that step
    _redraw();
  }

  Future<void> _finish() async {
    if (_done) return;
    _done = true;
    if (!_isReview) _ended = (_plan!.stage, _plan!.count + 1);
    if (_r.started) _r.stop();
    if (s.settings.haptics) buzz(Buzz.heavy);
    final t = AppLocalizations.of(context);
    final title = lessonTitle(context, _lesson!);
    final index = s.library.index!;
    final stats = s.activity.stats(index, s.library.riwayah);
    final before = s.plans.points(stats);
    final List<String> badges;
    String? next; // when it comes back: later as it was recited well, sooner with peeks, tomorrow when forgotten
    final own = widget.part == 'lesson' ? s.plans.planLesson(widget.partKey ?? '') : null;
    if (own != null) {
      // a plan's lesson reviewed in another Mushaf than its plan's: its plan's review
      badges = await s.plans.reviewed(own.$1, own.$2, _stars, index: index, stats: stats);
      next = own.$1.reviews[own.$2.index]?.$2;
    } else if (widget.part != null) {
      (badges, next) = await s.plans.reviewedPart(widget.part!, widget.partKey ?? '', _stars, index: index, stats: stats);
    } else {
      badges = _isReview
          ? await s.plans.reviewed(_plan!, _lesson!, _stars, index: index, stats: stats)
          : await s.plans.learned(_plan!, _lesson!, _stars, index: index, stats: stats);
      next = _plan!.reviews[_lesson!.index]?.$2;
    }
    if (!mounted) return;
    final checked = _judged.isNotEmpty, mistakes = _mistakes;
    final days = next == null ? null : dateOf(next).difference(dateOf(dayOf(DateTime.now()))).inDays;
    await celebrate(context,
        title: _isReview ? t.reviewDone(title) : t.lessonDone(title),
        stars: _stars,
        points: s.plans.points(stats) - before,
        badges: badges,
        note: [
          !checked
              ? (s.library.mistakesSoon ? t.lessonCheckSoon : t.lessonNotChecked)
              : (mistakes == 0 ? t.lessonClean : t.lessonMistakes(mistakes)),
          if (days != null && days > 0) t.reviewNext(days),
        ].join('\n'));
    // with mistakes the page stays: they show on the text (a tap on one: what was expected and heard)
    if (mounted && mistakes == 0) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final p = _plan, l = _lesson;
    if (p == null || l == null) {
      return Backdrop(child: Scaffold(backgroundColor: Colors.transparent, appBar: AppBar(actions: const [HomeButton()])));
    }
    final index = _index;
    final step = _step;
    final partly = _partly;
    // the text hidden pass by pass (repeating as it fades; hints from memory, fewer each time)
    final hide = hiddenIn(index, _cur, _count);
    // the words heard, not every word up to the marker: an ayah skipped stays as it was; the lesson's words outside the
    // step faded
    WordLook look(int w) => switch (step) {
          _ when partly && (w < _first || w > _last) => WordLook.faded,
          StepKind.listen => WordLook.plain,
          _ when _skipped.contains(w) => WordLook.skipped,
          StepKind.repeat => _heard.contains(w)
              ? WordLook.heard
              : (hide.contains(w) && !_tried.contains(w) ? WordLook.hidden : WordLook.plain),
          StepKind.test => _heard.contains(w) || _tried.contains(w)
              ? WordLook.heard
              : (_cur.fade && !hide.contains(w) ? WordLook.plain : WordLook.hidden),
          StepKind.recite => _peeked.contains(w)
              ? WordLook.peeked
              : _heard.contains(w) || _done
                  ? switch (_judged[w]?.v) {
                      Verdict.tashkeel => WordLook.tashkeel,
                      Verdict.letter => WordLook.letter,
                      Verdict.unsure => WordLook.unsure,
                      _ => WordLook.heard,
                    }
                  : WordLook.hidden,
        };
    final idle = _r.status == Status.idle;
    // listening or reciting: no title and steps (more room for the text), the controls smaller under the page, as on
    // the Quran page; a tap on the page hides them all (another shows them)
    final top = !_full && !_busy;
    final compact = _busy;
    final landscape = isLandscape(context);
    // paused: the last word heard lit, its ayah boxed (where the reader stopped, on from there)
    final stoppedAt = _paused && _mine && idle && step != StepKind.listen ? (_fromMemory ? _reach : _lastHeard) : null;
    // the lesson's ayahs (the text, or the page images) and the notes under them; a tap beside the words hides the bars
    // the page: the King Fahd text in the colours chosen for it (the palette), the notes under it with it; the bars
    // stay as the app
    Widget page(BuildContext context) {
      // under the words: a little room; the page images in full screen, none
      final below = _full && _boxes != null ? 0.0 : 16.0;
      // a step begun: its first word brought near the top (its page turned to)
      final focus = (_first, (l.index, _stage, _restarts));
      // the lesson's words: the page images (or their pages one at a time), or the text
      Widget words({double? fill, bool pages = false}) =>
          ValueListenableBuilder<Marker>(
              valueListenable: _r.marker,
              builder: (context, m, _) {
                // the marker: on the reciter's word (listening, or an ayah held heard alone), else where the
                // reader is while the microphone is on (the text hidden or not, going back to repeat too)
                final reciter = step == StepKind.listen || (_side && _player.active);
                final at = reciter
                    ? (_player.now != null && _player.now!.$1 >= l.sura && _player.now!.$1 <= l.lastSura
                        ? _player.word.value
                        : null)
                    : (_mine && _r.busy ? markerWord(m, Mode.follow) : stoppedAt);
                final marker = at != null && at >= (reciter ? _words.$1 : _first) && at <= (reciter ? _words.$2 : _last)
                    ? at
                    : null;
                final guess = !reciter && _mine && _r.busy && m.next != null;
                void Function(int)? peek = switch (step) {
                  StepKind.recite when _isReview => _reviewPeek,
                  StepKind.recite => (w) {
                      if (_peeked.length >= maxPeeks) return _peekLimit();
                      setState(() => _peeked.add(w));
                      if (s.settings.haptics) buzz(Buzz.light);
                    },
                  // a part from memory, as practice (or a word hidden as the text fades): a word held shown, at no
                  // cost
                  StepKind.test || StepKind.repeat when step == StepKind.test || hide.isNotEmpty => (w) {
                      if (w < _first || w > _last) return;
                      setState(() => _tried.add(w));
                      if (s.settings.haptics) buzz(Buzz.light);
                    },
                  _ => null,
                };
                final alike = alikeLit(s, onRead: _redraw); // the mutashabihat lit (held, as any ayah: its sheet)
                final onWord = step == StepKind.recite ? _onWord : null;
                // listening or repeating: an ayah held, its sheet
                final hold = step == StepKind.listen || step == StepKind.repeat ? _holdAyah : null;
                // the plan's Mushaf: its page images (the lesson's lines of each page), or the text
                final boxes = _boxes;
                // the page images' boxes still read: nothing yet (not the text, laid out for nothing)
                if (boxes == null && !_boxesRead) return const SizedBox(height: 240, child: Center(child: LoadingDot()));
                if (boxes != null) {
                  final images = LessonImages(
                      index: index,
                      boxes: boxes,
                      first: _words.$1,
                      last: _words.$2,
                      look: look,
                      marker: marker,
                      guess: guess,
                      onPeek: peek,
                      onWord: onWord,
                      onHold: hold,
                      // on its side: two pages side by side, if the reader chose so
                      two: isLandscape(context) && s.settings.landscapeTwo,
                      paper: PaperLook.of(s.settings), // as the reader chose on the Quran page
                      // a page alone: the screen's height, if it is shorter (the bars hidden), as the Quran page
                      fill: fill,
                      focus: focus,
                      alike: alike,
                      onTapPage: _toggleBars); // beside the words: the bars hide (or show again)
                  return pages
                      ? LessonPages(lesson: images, bottom: below, turner: _turner, live: _busy)
                      : images;
                }
                return LessonText(
                  index: index,
                  words: _words,
                  look: look,
                  marker: marker,
                  guess: guess,
                  onPeek: peek,
                  onWord: onWord,
                  onHold: hold,
                  focus: focus,
                  follow: true,
                  alike: alike,
                );
              },
            );
      if (_boxes != null && s.settings.swipePages) {
        // the page images one at a time, turned by a swipe (as the reader chose for the Quran page)
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _toggleBars,
          child: Padding(padding: const EdgeInsets.only(top: 8), child: words(pages: true)),
        );
      }
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _toggleBars,
        child: LayoutBuilder(builder: (context, box) => ListView(
          // the page images: the screen's whole width (their words as big as can be); the rest as usual
          padding: EdgeInsets.fromLTRB(_boxes != null ? 0 : 16, 8, _boxes != null ? 0 : 16, below),
          children: [
            // the text on the page itself, as on the Quran page (no card around it); a page alone: the screen's
            // height, if it is shorter (the bars hidden), as the Quran page
            words(fill: box.maxHeight - 8 - below),
          ],
        )),
      );
    }

    // what the reader is told (words left out, waiting, a fault): just above the controls, always in sight (under a
    // page image's text it would be off the screen). Paused: the controls say so (go on, or from the start)
    final notes = <Widget>[
      if (step != StepKind.listen &&
          (idle || _reach >= _last) &&
          (_skipped.isNotEmpty || (_fromMemory && _reach >= _last && _gaps().isNotEmpty))) ...[
        // words left out (in red), or the end reached with an ayah skipped: not done until they are recited. Told
        // once the microphone is off, or at the end (not while reciting on: the red words say it)
        const SizedBox(height: 8),
        Note(kind: NoteKind.warn, child: Text(t.lessonSkipped)),
      ],
      if (_mine && _r.queue != null) ...[
        const SizedBox(height: 8),
        Note(
            kind: NoteKind.info,
            icon: Icons.hourglass_top_rounded,
            child: Text(queueText(AppLocalizations.of(context), _r.queue!))),
      ],
      if (_mine && _r.checkOff != null && !_r.checkOffHidden) ...[
        const SizedBox(height: 8),
        Note(
            kind: NoteKind.warn,
            icon: Icons.spellcheck_rounded,
            onClose: _r.hideCheckOff,
            child: Text(checkOffText(context, _r.checkOff!))),
      ],
      if ((step == StepKind.listen || _side) && _player.error != null) ...[
        const SizedBox(height: 8),
        Note(kind: NoteKind.warn, child: Text(t.audioUnavailable)),
      ],
      if (_r.error != null && step != StepKind.listen) ...[
        const SizedBox(height: 8),
        _r.error is QuietStop // stopped by itself: not a fault, the words heard stay
            ? Note(
                kind: NoteKind.info,
                icon: Icons.mic_off_rounded,
                onClose: _r.dismissError,
                child: Text(errorText(context, _r.error!, Mode.follow)))
            : Note(
                kind: NoteKind.danger, child: Text(errorText(context, _r.error!, Mode.follow))),
      ],
    ];
    final noteBox = notes.isEmpty || _full
        ? null
        : Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: notes.skip(1).toList()),
          );

    final page0 = TourSpot('lesson.page', child: TextPageArea(text: !_images, child: Builder(builder: page)));
    // a step not begun: its card over the page (its other button: the text)
    final reading = !_intro
        ? page0
        : Stack(children: [
            Positioned.fill(child: page0),
            Positioned.fill(
              child: _StepIntro(
                key: ValueKey('stepIntro$_stage'),
                step: _cur,
                review: _isReview,
                where: stepPlace(t, _steps, _stage),
                index: index,
                onGo: _begin,
                onText: () => setState(() => _introSeen.add(_stage)),
                onHide: _stage == 0
                    ? null
                    : (v) => setState(() {
                          stepCardsHidden = v;
                          _hiddenAt = _stage; // this one stays until it is begun
                        }),
              ),
            ),
          ]);
    // the step's controls: under the page, or (on its side) beside it; a tap on the page hides them (another shows
    // them)
    final showDock = !_full;
    final dock = TourSpot('lesson.dock', child: _Dock(
      compact: compact,
      step: step,
      count: _count,
      times: _cur.times,
      first: _stage == 0,
      review: _isReview,
      player: _player,
      recitation: _r,
      stars: _stars,
      paused: _paused,
      onListen: _begin,
      onMic: _begin,
      onRestart: _restart,
      onNext: () => _go(),
      onBack: () => _go(back: true),
      onReciter: _changeReciter,
      // mistakes checked while reciting from memory (signed in, some of the day's time left): a choice; closed for
      // now (coming soon): shown off, a tap says so
      mistakes: _canCheck ? s.settings.checkMistakes : (_step == StepKind.recite && s.library.mistakesSoon ? false : null),
      onMistakes: () async {
        if (!s.library.mistakes) return showMistakesSoon(context);
        final on = !s.settings.checkMistakes;
        if (on && !await mayCheck(context)) return;
        s.settings.checkMistakes = on;
        _redraw();
      },
      place: landscape ? _DockPlace.side : _DockPlace.bottom,
    ));
    // a review: one step, nothing to choose; what to do in a line (a lesson's steps say it)
    final steps = !top
        ? null
        : TourSpot('lesson.steps', child: _isReview
            ? const Padding(padding: EdgeInsets.fromLTRB(16, 0, 16, 4), child: _StepLine(StepKind.recite))
            : Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                _Steps(
                    steps: _steps,
                    stage: _stage,
                    count: _count,
                    index: index,
                    onAll: () => showLessonSteps(context,
                        steps: _steps, index: index, stage: _stage, count: _count, onGo: (i) => _go(to: i))),
                // a way that cuts the lesson: its parts, as the reader wants them (this lesson only)
                if (_plan!.method.cut)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton.icon(
                        key: const ValueKey('partsEdit'),
                        style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                        onPressed: () async {
                          await editParts(context, _plan!, l, _index, _words);
                          _redraw();
                        },
                        icon: const Icon(Icons.content_cut_rounded, size: 18),
                        label: Text('${t.partsEdit} (${_steps.first.parts})'),
                      ),
                    ),
                  ),
              ]));
    return PageTour(
      // a lesson's own, and a review's (one step)
      id: _isReview ? 'reviewRecite' : 'lesson',
      steps: (context) => _tour(context),
      ready: () => !_full && !_busy,
      child: TurnsHere(
      child: PageKeys(
        onTurn: (way) => _turner.turn?.call(way),
        scrolls: true,
        onStart: _begin,
        child: PopScope(
        canPop: !_full,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && _full) _leaveFull(); // back: the bars shown again first
        },
        child: Backdrop(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: top
                ? AppBar(
                    toolbarHeight: landscape ? 48 : null, // on its side: lower, on one line
                    // a tap: its surahs' introduction (the bar is hidden while reciting)
                    title: InkWell(
                      key: const ValueKey('surahInfo'),
                      borderRadius: BorderRadius.circular(12),
                      onTap: _reciting ? null : () => showSurahInfo(context, [for (final p in l.pieces) p.sura]),
                      child: landscape
                          ? Text('${_isReview ? t.reviewTitle : t.planLesson(l.index + 1)} · '
                              '${lessonTitle(context, l)}', style: const TextStyle(fontSize: 17))
                          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(_isReview ? t.reviewTitle : t.planLesson(l.index + 1)),
                              // its ayahs in full, smaller if the buttons leave little room (never cut)
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: AlignmentDirectional.centerStart,
                                child: Row(mainAxisSize: MainAxisSize.min, children: [
                                  Text(lessonTitle(context, l),
                                      maxLines: 1,
                                      style: TextStyle(fontSize: 13, color: c.soft, fontWeight: FontWeight.w400)),
                                  const SizedBox(width: 4),
                                  Icon(Icons.info_outline_rounded,
                                      size: 14, color: c.soft, semanticLabel: t.surahInfoOpen),
                                ]),
                              ),
                            ]),
                    ),
                    actions: [
                      IconButton(tooltip: t.pageLook, onPressed: _pageLook, icon: const Icon(Icons.palette_outlined)),
                      IconButton(
                          tooltip: t.readingMode, onPressed: _readingMode, icon: const Icon(Icons.menu_book_rounded)),
                      // the King Fahd text: its size, as on the Quran page (not while reciting)
                      if (!_images)
                        IconButton(
                            key: const ValueKey('textSize'),
                            tooltip: t.quranTextSize,
                            onPressed: _reciting ? null : () => showTextSize(context),
                            icon: const Icon(Icons.format_size_rounded)),
                      const HomeButton(),
                    ],
                  )
                : null,
            // on its side: clear of the phone's own bar and its camera, at the sides
            body: SafeArea(
              top: false,
              bottom: false,
              child: landscape
                  // on its side: the page the whole height, the steps and the controls in a panel beside it
                  ? Column(children: [
                      if (!top) SizedBox(height: MediaQuery.paddingOf(context).top), // the status bar stays clear
                      Expanded(
                        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          Expanded(key: const ValueKey('page'), child: reading),
                          if (steps != null || showDock)
                            SizedBox(
                                width: 320,
                                child: _Panel(
                                    steps: steps,
                                    dock: showDock ? Column(mainAxisSize: MainAxisSize.min, children: [?noteBox, dock]) : null)),
                        ]),
                      ),
                    ])
                  // each part keyed: as they come and go (reciting, or a tap), the page stays the same, where it was
                  : Column(children: [
                      if (!top) SizedBox(key: const ValueKey('status'), height: MediaQuery.paddingOf(context).top),
                      if (steps != null) KeyedSubtree(key: const ValueKey('steps'), child: steps),
                      Expanded(key: const ValueKey('page'), child: reading),
                      if (noteBox != null) KeyedSubtree(key: const ValueKey('notes'), child: noteBox),
                      if (showDock) KeyedSubtree(key: const ValueKey('dock'), child: dock),
                    ]),
            ),
          ),
        ),
      ),
      ),
      ),
    );
  }

  /// The lesson's walk: its steps, what to do now, where to begin, the page; a review's: what to do, the
  /// microphone, peeking.
  List<TourStep> _tour(BuildContext context) {
    final t = AppLocalizations.of(context);
    if (_isReview) {
      return [
        TourStep('lesson.steps', t.tourReviewReciteWhat, t.tourReviewReciteWhatText),
        TourStep('lesson.dock', t.tourLessonMic, t.tourReviewReciteMicText),
        TourStep('lesson.page', t.tourReviewRecitePeek, t.reviewPeekCost),
      ];
    }
    return [
      TourStep('lesson.steps', t.tourLessonSteps, t.tourLessonStepsText),
      TourStep('lesson.dock', t.tourLessonMic, t.tourLessonMicText),
      TourStep('lesson.page', t.tourLessonPage, t.tourLessonPageText),
    ];
  }
}

/// The phone on its side: the steps at the top and the controls at the bottom of a column beside the page (scrolled
/// if the phone is too short for both).
class _Panel extends StatelessWidget {
  final Widget? steps, dock;
  const _Panel({this.steps, this.dock});

  @override
  Widget build(BuildContext context) {
    final pad = EdgeInsets.fromLTRB(8, 6, 8, 8 + MediaQuery.paddingOf(context).bottom);
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: pad,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: max(0, box.maxHeight - pad.vertical)),
          child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            steps ?? const SizedBox.shrink(),
            if (dock != null) Padding(padding: const EdgeInsets.only(top: 10), child: dock),
          ]),
        ),
      ),
    );
  }
}

/// The reciter to listen to: a small button with their name, the others in its menu.
class _ReciterChoice extends StatelessWidget {
  final ValueChanged<String> onChanged;
  const _ReciterChoice({required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final lang = Localizations.localeOf(context).languageCode;
    final now = reciterOf(context.talqin.settings.reciter);
    return PopupMenuButton<String>(
      tooltip: t.planReciter,
      initialValue: now.id,
      onSelected: onChanged,
      itemBuilder: (context) => [for (final r in reciters) PopupMenuItem(value: r.id, child: Text(r.name(lang)))],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
            color: c.primarySoft, borderRadius: BorderRadius.circular(99), border: Border.all(color: c.line)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.record_voice_over_rounded, size: 16, color: c.primary),
          const SizedBox(width: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 110),
            child: Text(now.shortName(lang),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: c.primaryText)),
          ),
          Icon(Icons.arrow_drop_down_rounded, size: 18, color: c.primaryText),
        ]),
      ),
    );
  }
}

/// The lesson's steps: three or fewer (the whole lesson: listen, repeat, recite), each on one line, low, the current
/// one in green, with how far each has come; more (the lesson in parts), the one it is at (its number of all, what it
/// asks, how far it has come) and a bar of them all, a tap showing them all (to go to one). Under them, what to do.
class _Steps extends StatelessWidget {
  final List<LessonStep> steps;
  final int stage, count;
  final QuranIndex index;
  final VoidCallback onAll;
  const _Steps({required this.steps, required this.stage, required this.count, required this.index, required this.onAll});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final now = steps[stage];
    String done(int i) => '${i < stage ? steps[i].times : (i == stage ? min(count, steps[i].times) : 0)}/${steps[i].times}';
    // each step's number (done: its check), the one now in green: what to do, in order
    Widget one(int i) {
      final st = steps[i];
      final current = i == stage, past = i < stage;
      final name = switch (st.kind) {
        StepKind.listen => t.stepListen,
        StepKind.repeat => t.stepRepeat,
        StepKind.test || StepKind.recite => t.stepRecite,
      };
      return Expanded(
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: current ? c.primarySoft : null,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: current ? c.primary : c.line),
          ),
          // a narrow phone: smaller, never cut
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (past)
                Icon(Icons.check_circle_rounded, size: 18, color: c.primary)
              else
                StepNumber(i + 1, size: 18, muted: !current),
              const SizedBox(width: 5),
              Text(name,
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: current ? c.primaryText : c.soft)),
              if (st.kind != StepKind.recite) ...[
                const SizedBox(width: 5),
                Text(done(i), textDirection: TextDirection.ltr, style: TextStyle(fontSize: 11.5, color: c.soft)),
              ],
            ]),
          ),
        ),
      );
    }

    final few = steps.length <= 3 && steps.every((x) => x.whole && x.kind != StepKind.test);
    final Widget top;
    if (few) {
      top = Row(children: [
        for (var i = 0; i < steps.length; i++) ...[if (i > 0) const SizedBox(width: 8), one(i)],
      ]);
    } else {
      // the step it is at, of all; a tap: them all
      top = Material(
        color: c.primarySoft,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: c.primary)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onAll,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 7, 6, 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                StepNumber(stage + 1, size: 26),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text([t.stepOf(stage + 1, steps.length), if (!now.whole) stepAyahs(t, index, now, context.surahName)].join(' · '),
                        style: TextStyle(fontSize: 11.5, color: c.soft)),
                    Text(stepTitle(t, now),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: c.primaryText)),
                  ]),
                ),
                Icon(Icons.format_list_numbered_rounded, size: 22, color: c.primary, semanticLabel: t.stepsAll),
              ]),
              const SizedBox(height: 7),
              // all the steps: those done, the one now, the rest
              SizedBox(
                height: 4,
                child: Row(children: [
                  for (var i = 0; i < steps.length; i++)
                    Expanded(
                      child: Container(
                        margin: EdgeInsets.symmetric(horizontal: steps.length > 30 ? 0 : 1),
                        decoration: BoxDecoration(
                          color: i < stage ? c.primary : (i == stage ? c.primary.withValues(alpha: 0.45) : c.line),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                ]),
              ),
            ]),
          ),
        ),
      );
    }
    // what to do: the step's card, before it begins (and its name in the bar)
    return Padding(padding: const EdgeInsets.fromLTRB(16, 2, 16, 6), child: top);
  }
}

/// A step not begun yet, over the page: where it is in the lesson, what it asks and with which ayahs, what to do (how
/// many times; the text fading, or hints), a big button that begins it, and the text first.
class _StepIntro extends StatelessWidget {
  final LessonStep step;
  final String where;
  final QuranIndex index;
  final VoidCallback onGo, onText;
  // ticked: the cards of the steps after this one not shown, until the app is opened again (never on a lesson's first)
  final ValueChanged<bool>? onHide;
  final bool review; // a review: what showing words costs there
  const _StepIntro(
      {super.key,
      required this.step,
      this.review = false,
      required this.where,
      required this.index,
      required this.onGo,
      required this.onText,
      this.onHide});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final times = t.introTimes(step.times);
    final (icon, what, go, long) = switch (step.kind) {
      StepKind.listen => (Icons.headphones_rounded, t.introListen(times), t.introGoListen, '${t.listenHint}\n${t.holdAyahTip}'),
      StepKind.repeat => (
          Icons.record_voice_over_rounded,
          step.fade ? t.introRepeatFade(times) : t.introRepeat(times),
          t.introGoRepeat,
          '${t.repeatHint}\n${t.holdAyahTip}'
        ),
      StepKind.test => (
          Icons.visibility_off_rounded,
          step.fade ? t.introTestHints(times) : t.introTest(times),
          t.introGoRecite,
          t.testHint
        ),
      StepKind.recite =>
        (Icons.visibility_off_rounded, t.introRecite, t.introGoRecite, '${t.reciteHint}\n${review ? t.reviewPeekCost : t.peekCost}'),
    };
    final help = IconButton(
      key: const ValueKey('stepHow'),
      tooltip: t.stepHow,
      visualDensity: VisualDensity.compact,
      onPressed: () => showHowSheet(context, t.stepHow, [(icon, stepTitle(t, step), long)]),
      icon: Icon(Icons.help_outline_rounded, size: 20, color: c.soft),
    );
    final named = [
      Text(where, textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: c.primaryText)),
      const SizedBox(height: 2),
      Text(stepTitle(t, step),
          textAlign: TextAlign.center, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: c.text, height: 1.35)),
    ];
    // a small phone (the space between the steps and the controls short): no big icon, the help beside the name
    Widget card(bool small) => Container(
          constraints: const BoxConstraints(maxWidth: 440),
          padding: small ? const EdgeInsets.fromLTRB(12, 8, 12, 4) : const EdgeInsets.fromLTRB(18, 12, 18, 10),
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: c.line),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 24, offset: const Offset(0, 6))],
          ),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (small)
              Row(children: [
                const SizedBox(width: 40),
                Expanded(child: Column(children: named)),
                help,
              ])
            else ...[
              Align(alignment: AlignmentDirectional.centerEnd, child: help),
              Center(
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(color: c.primarySoft, shape: BoxShape.circle),
                  child: Icon(icon, size: 30, color: c.primary),
                ),
              ),
              const SizedBox(height: 10),
              ...named,
            ],
            SizedBox(height: small ? 6 : 8),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(99)),
                child: Text(stepAyahs(t, index, step, context.surahName),
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.primaryText)),
              ),
            ),
            SizedBox(height: small ? 8 : 14),
            Container(
              padding: small ? const EdgeInsets.fromLTRB(12, 6, 12, 8) : const EdgeInsets.fromLTRB(14, 10, 14, 12),
              decoration: BoxDecoration(
                color: c.primarySoft.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: c.line),
              ),
              child: Column(children: [
                Text(t.introWhat, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: c.soft)),
                const SizedBox(height: 4),
                Text(what,
                    key: const ValueKey('introWhat'),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, color: c.text, height: 1.45)),
              ]),
            ),
            SizedBox(height: small ? 8 : 14),
            SizedBox(
              height: small ? 46 : 52,
              child: FilledButton.icon(
                key: const ValueKey('introGo'),
                onPressed: onGo,
                icon: Icon(step.kind == StepKind.listen ? Icons.headphones_rounded : Icons.mic_rounded),
                label: Text(go, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ),
            SizedBox(height: small ? 6 : 8),
            // the other way on: the text first, on a light ground (not the green of beginning)
            SizedBox(
              height: small ? 42 : 46,
              child: TextButton(
                  key: const ValueKey('introText'),
                  style: TextButton.styleFrom(backgroundColor: c.primarySoft, foregroundColor: c.primaryText),
                  onPressed: onText,
                  child: Text(t.introText, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700))),
            ),
            if (onHide != null)
              InkWell(
                key: const ValueKey('introHide'),
                borderRadius: BorderRadius.circular(10),
                onTap: () => onHide!(!stepCardsHidden),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Checkbox(
                        value: stepCardsHidden,
                        visualDensity: VisualDensity.compact,
                        onChanged: (v) => onHide!(v ?? false)),
                    Flexible(child: Text(t.introHide, style: TextStyle(fontSize: 13.5, color: c.soft))),
                  ]),
                ),
              ),
            SizedBox(height: small ? 4 : 6),
          ]),
        );
    // a tap beside it does nothing (one of its buttons is the choice); the page under it is not touched
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: ColoredBox(
        color: c.card.withValues(alpha: 0.78),
        child: LayoutBuilder(
          builder: (context, box) {
            final small = box.maxHeight < 450;
            return Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(small ? 10 : 16),
                child: card(small),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// How many times a step was done of so many: a dot each (those done filled, the one now ringed); more than ten, in
/// numbers.
class PassDots extends StatelessWidget {
  final int done, times;
  const PassDots({super.key, required this.done, required this.times});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final n = min(done, times);
    if (times > 10) {
      return Text('$n/$times',
          textDirection: TextDirection.ltr, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text));
    }
    return Semantics(
      label: '$n/$times',
      child: ExcludeSemantics(
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < times; i++)
            Container(
              width: 10,
              height: 10,
              margin: const EdgeInsets.symmetric(horizontal: 2.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < n ? c.primary : null,
                border: Border.all(color: i < n || i == n ? c.primary : c.line, width: i == n ? 2 : 1.5),
              ),
            ),
        ]),
      ),
    );
  }
}

/// What to do in a step, in one short line, and a (?) that says it at more length (what holding a word or an ayah
/// does too).
class _StepLine extends StatelessWidget {
  final StepKind kind;
  const _StepLine(this.kind);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final (icon, name, short, long) = switch (kind) {
      StepKind.listen => (Icons.headphones_rounded, t.stepListen, t.listenShort, '${t.listenHint}\n${t.holdAyahTip}'),
      StepKind.repeat => (Icons.record_voice_over_rounded, t.stepRepeat, t.repeatShort, '${t.repeatHint}\n${t.holdAyahTip}'),
      StepKind.test => (Icons.visibility_off_rounded, t.stepRecite, t.testShort, t.testHint),
      StepKind.recite => (Icons.visibility_off_rounded, t.stepRecite, t.reciteShort, '${t.reciteHint}\n${t.reviewPeekCost}'),
    };
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      Flexible(
        child: Text(short,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.text, height: 1.4)),
      ),
      IconButton(
        key: const ValueKey('stepHow'),
        tooltip: t.stepHow,
        visualDensity: VisualDensity.compact,
        onPressed: () => showHowSheet(context, t.stepHow, [(icon, name, long)]),
        icon: Icon(Icons.help_outline_rounded, size: 20, color: c.soft),
      ),
    ]);
  }
}

/// Where the controls are: along the bottom, or beside the page (the phone on its side).
enum _DockPlace { bottom, side }

/// The step's controls: the reciter's (listening: the speed, the ayah before and after, play and pause), or the
/// microphone (it pauses; paused, a button starts again from the first word) with the passes (repeating) or the stars
/// (from memory).
class _Dock extends StatelessWidget {
  final StepKind step;
  final int count, times; // the step done so many times of so many
  final bool first; // the lesson's first step (none before it)
  final bool review;
  final ReciterPlayer player;
  final Recitation recitation;
  final int stars;
  final bool paused;
  final VoidCallback onListen, onMic, onRestart, onNext, onBack;
  final ValueChanged<String> onReciter; // listening: another reciter chosen
  final bool compact; // listening or reciting: one small row, without the steps before and after
  final bool? mistakes; // reciting from memory: mistakes checked (null: not offered)
  final VoidCallback? onMistakes;
  final _DockPlace place;

  const _Dock({
    required this.compact,
    required this.step,
    required this.count,
    required this.times,
    required this.first,
    required this.review,
    required this.player,
    required this.recitation,
    required this.stars,
    required this.paused,
    required this.onListen,
    required this.onMic,
    required this.onRestart,
    required this.onNext,
    required this.onBack,
    required this.onReciter,
    this.mistakes,
    this.onMistakes,
    this.place = _DockPlace.bottom,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final r = recitation;
    // a lesson's steps (not a review): the one before (back towards the start), the next (on towards the end)
    Widget go(String label, {required bool back}) => TextButton.icon(
          onPressed: back ? onBack : onNext,
          iconAlignment: back ? IconAlignment.start : IconAlignment.end,
          icon: Icon(back ? Icons.chevron_left_rounded : Icons.chevron_right_rounded, size: 20),
          label: Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
          style: TextButton.styleFrom(
            foregroundColor: c.soft,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            visualDensity: VisualDensity.compact,
          ),
        );
    // the ends of a row, whole (on two lines when the phone is too narrow for both)
    Widget ends(List<Widget> children) => SizedBox(
          width: double.infinity,
          child: Wrap(
              alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, children: children),
        );
    final next = review || step == StepKind.recite ? null : go(t.skipSteps, back: false);
    final back = review || first ? null : go(t.stepBack, back: true);
    // under the button, what a tap on it does now: begins (each step its own word), or goes on after a pause
    Widget tapTo(String text) => Text(text, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: c.primaryText));
    final Widget body;
    if (step == StepKind.listen) {
      body = Column(mainAxisSize: MainAxisSize.min, children: [
        PlayerControls(player: player, onPlay: onListen, onStop: player.stop),
        if (!player.playing) tapTo(t.micListen) else if (player.paused) tapTo(t.resume),
        if (!compact)
          ends([
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 6),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(t.stepListen, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.text)),
                const SizedBox(width: 6),
                PassDots(done: count, times: times),
              ]),
            ),
            _ReciterChoice(onChanged: onReciter),
            ?next,
          ]),
      ]);
    } else {
      final listening = r.status == Status.mic;
      final resumes = paused && r.status == Status.idle;
      final button = MicButton(
        key: const ValueKey('lessonMic'),
        state: switch (r.status) {
          Status.idle => MicState.idle,
          Status.connecting => MicState.connecting,
          Status.mic => MicState.listening,
          Status.finishing => MicState.finishing,
        },
        size: compact ? 46 : 50,
        halo: compact ? 1.3 : 1.45,
        pause: true,
        resume: resumes, // paused: a play sign, «go on», under it
        tooltip: listening ? t.pause : (resumes ? t.resume : t.startReciting),
        onPressed: r.status == Status.finishing ? null : onMic, // stops as it opens too
      );
      final mic = r.status == Status.idle
          ? Column(mainAxisSize: MainAxisSize.min, children: [
              button,
              tapTo(resumes ? t.resume : (step == StepKind.repeat ? t.micRepeat : t.micRecite)),
            ])
          : button;
      // paused: from the first word again
      final restart = resumes
          ? TextButton.icon(
              key: const ValueKey('lessonRestart'),
              onPressed: onRestart,
              icon: const Icon(Icons.replay_rounded, size: 18),
              label: Text(t.startOver, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
              style: TextButton.styleFrom(
                foregroundColor: c.soft,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                visualDensity: VisualDensity.compact,
              ),
            )
          : null;
      // reciting from memory: the mistakes' option on one side of the microphone, what a peek costs on the other, the
      // stars left under it (the step before at the line's other end)
      final Widget start = switch (step) {
        StepKind.repeat || StepKind.test => Row(mainAxisSize: MainAxisSize.min, children: [?restart]),
        _ => Row(mainAxisSize: MainAxisSize.min, children: [
            ?restart,
            if (mistakes != null)
              DockOption(
                  icon: Icons.spellcheck_rounded,
                  label: t.optionMistakes,
                  tooltip: t.modeMemorizeTitle,
                  on: mistakes!,
                  onTap: r.busy ? null : onMistakes),
          ]),
      };
      final starsLeft = Padding(
        padding: const EdgeInsetsDirectional.only(end: 6, bottom: 2),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < 3; i++)
            Icon(i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
                size: 18, color: i < stars ? Palette.amber400 : c.faint),
        ]),
      );
      final Widget end = switch (step) {
        // each pass the microphone hears to the end counts (no counting by hand); a part from memory, each time through
        StepKind.repeat || StepKind.test =>
          FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerEnd, child: PassDots(done: count, times: times)),
        // reciting: the stars left beside the microphone (one row, the page keeps the room)
        _ when compact => starsLeft,
        _ => Text(review ? t.reviewPeekCost : t.peekCost, textAlign: TextAlign.end, style: TextStyle(fontSize: 10.5, color: c.soft, height: 1.35)),
      };
      body = Column(mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          // a narrow phone: a little smaller rather than cut
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: start),
            ),
          ),
          mic,
          Expanded(child: Align(alignment: AlignmentDirectional.centerEnd, child: end)),
        ]),
        if (step == StepKind.recite && !compact)
          Row(children: [?back, const Spacer(), starsLeft])
        else if (!compact && (back != null || next != null))
          ends([?back, ?next]),
      ]);
    }
    if (place == _DockPlace.side) {
      return Container(
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: c.line),
        ),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: body,
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: c.line)),
      ),
      padding: EdgeInsets.fromLTRB(14, 4, 14, 4 + MediaQuery.paddingOf(context).bottom),
      child: body,
    );
  }
}
