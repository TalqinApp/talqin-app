// A lesson of a memorization plan, or a review. Listen to the reciter (so many times; the speed, the ayah before or
// after); repeat with the text showing (each pass the tracker hears to the last word counts, and following starts
// again from the first); then recite from memory with the text hidden: the words show as they are heard, and a word
// tapped shows at the cost of a star. While reciting, the marker shows where the reader is (on a hidden word too, and
// going back to repeat). The microphone pauses (or stops by itself, with no recitation heard for a while): the words
// heard stay shown, and it goes on from where the reader stopped (an ayah skipped first). Words the tracker heard left
// out are shown in red, to recite before the lesson is done. A review is the last step alone. Done: the stars and the
// points, and the next review planned.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:talqin_tracker/talqin_tracker.dart' show Marker, Verdict, WordVerdict;

import '../../data/challenges.dart' show wholeAyah;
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
import '../badges.dart';
import '../errors.dart';
import '../mistakes_soon.dart';
import '../../data/library.dart' show QuranIndex;
import '../../data/mushafs.dart';
import '../mushaf/image_page.dart' show LessonImages;
import '../mushaf/mushaf_page.dart' show markerWord;
import '../mushaf/paper.dart' show PaperLook;
import '../page_look.dart';
import '../plan_ui.dart';
import '../reading_mode.dart';
import '../rotation.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/lesson_text.dart';
import '../widgets/mic_button.dart';
import '../widgets/player_bar.dart';
import '../word_sheet.dart';
import '../widgets/alert.dart';

enum _Step { listen, repeat, recite }

/// A lesson's name: An-Naba, ayahs 1–5.
String lessonTitle(BuildContext context, Lesson l) {
  final t = AppLocalizations.of(context);
  final name = context.surahName(l.sura);
  return l.from == l.to ? t.lessonAyah(name, l.from) : t.lessonAyahs(name, l.from, l.to);
}

/// Reciting from memory: the words a reader may see (each costs a star), no more.
const maxPeeks = 3;

class LessonScreen extends StatefulWidget {
  final String planId;
  final int? review; // the lesson to review (else the plan's next lesson)
  const LessonScreen({super.key, required this.planId, this.review});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> with WidgetsBindingObserver {
  late final Services s = context.talqin;
  late Plan? _plan = s.plans.byId(widget.planId);
  late Lesson? _lesson = _plan == null
      ? null
      : (widget.review != null && widget.review! < _plan!.lessons.length ? _plan!.lessons[widget.review!] : _plan!.current);
  late (int, int) _words = lessonWords(_index, _lesson!);

  /// The text as the plan's Mushaf counts its ayahs (the Shathili one's own count: Kufan), its lessons so numbered.
  QuranIndex get _index => s.plans.countOf?.call(_plan?.mushaf ?? 'font') ?? s.library.index!;
  bool _passCounted = false; // repeating: this pass reached the end (until following starts again from the top)
  final Set<int> _passSeen = {}; // repeating: the words the marker went through in this pass
  _Step? _recStep; // the step the microphone was started in: a recitation's late news is never another step's
  int _reach = -1; // reciting from memory: the furthest word heard
  final Set<int> _peeked = {};
  final Set<int> _heard = {}; // the words heard: in this pass (repeating), or so far (from memory), across pauses
  final Set<int> _skipped = {}; // ...and those heard left out (until said again)
  final Map<int, WordVerdict> _judged = {}; // reciting from memory with mistakes checked: each word's verdict
  int _lastHeard = -1; // repeating: the last word heard in this pass
  bool _paused = false; // the reader paused: the microphone goes on from where they stopped
  bool _done = false;
  bool _mine = false; // this page started the recitation (another page may have one going as this one closes)
  bool _full = false; // a tap on the page hid the bars: only the text (and the controls while listening or reciting)
  WordBoxes? _boxes; // the plan's lessons in the page-image Mushaf: its words' boxes (null: the King Fahd text)

  Recitation get _r => s.recitation;
  bool get _reciting => _mine && _r.busy;
  ReciterPlayer get _player => s.player;
  int get _first => _words.$1;
  int get _last => _words.$2;

  _Step get _step {
    final p = _plan!;
    if (widget.review != null) return _Step.recite;
    if (p.listened < p.listens) return _Step.listen;
    if (p.repeated < p.repeats) return _Step.repeat;
    return _Step.recite;
  }

  int get _stars => max(0, maxPeeks - _peeked.length);

  /// A fourth word to see: not shown, the reader is told to go over the ayahs again.
  void _peekLimit() {
    if (s.settings.haptics) buzz(Buzz.medium);
    showAlert(AppLocalizations.of(context).peekLimit(maxPeeks));
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (_lesson == null) return;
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
    final now = s.plans.byId(widget.planId);
    final l = _lesson, was = _plan;
    if (now == null || identical(now, was) || l == null) return;
    _plan = now;
    final same = l.index < now.lessons.length ? now.lessons[l.index] : null;
    if (same == null) return _redraw();
    // another lesson there now, or read in another Mushaf (chosen on another device): its words afresh, the
    // microphone off (it listens for the words it started with)
    final other = (same.sura, same.from, same.to) != (l.sura, l.from, l.to) || now.mushaf != was?.mushaf;
    _lesson = same;
    if (other) {
      if (_mine && _r.status == Status.mic) _r.stop();
      _words = lessonWords(_index, same);
      _fresh();
      _loadMushaf();
    }
    _redraw();
  }

  /// The plan's Mushaf: its page images' word boxes (else the King Fahd text, nothing to load).
  void _loadMushaf() {
    final kind = _kind;
    if (kind.images) {
      s.mushafs.loadBoxes(kind).then((b) {
        if (mounted && b != null && _kind == kind) setState(() => _boxes = b);
      });
    } else if (_boxes != null) {
      setState(() => _boxes = null);
    }
  }

  /// How the lesson is read (reading_mode.dart): the Mushaf (the plan keeps it for its next lessons), the pages with
  /// the phone on its side, turning the screen. Not while reciting.
  void _readingMode() {
    if (_reciting) return;
    showReadingMode(context,
        turning: false,
        chosen: _kind,
        onFullscreen: () => _full ? null : _toggleBars(), // a browser: the lesson's page alone, full screen
        onMushaf: (kind) async {
      final was = _plan!;
      final now = await s.plans.setMushaf(was, kind.name);
      if (!mounted) return;
      if (!identical(now, was)) {
        // counted otherwise there (the Shathili Mushaf's Kufan count): the same lesson, its ayahs as numbered now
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

  /// The plan's Mushaf (a page-image one only when they are offered).
  MushafKind get _kind {
    final k = MushafKind.named(_plan?.mushaf) ?? MushafKind.font;
    return k.images && !maarifahOn ? MushafKind.font : k;
  }

  bool get _images => _kind.images;

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _r.marker.removeListener(_onMarker);
    _r.removeListener(_onRecitation);
    if (_mine && _r.status == Status.mic) _r.stop();
    _player.removeListener(_onPlayer);
    _player.word.removeListener(_redraw);
    s.settings.removeListener(_redraw);
    s.plans.removeListener(_onPlans);
    if (_player.active) _player.stop();
    if (_full) leaveFullscreen();
    super.dispose();
  }

  /// The reciter reading the lesson (or paused), or the reader reciting it: the page alone (no title, no steps), the
  /// controls smaller, floating over it; all back when it stops, or for a moment with a tap on the page.
  bool get _busy => _reciting || _player.active;
  bool _barsBack = false; // ...a tap brought the bars back while busy (another hides them again)
  bool _wasBusy = false;

  /// Busy again (listening or reciting started): the page alone, whatever a tap did before.
  void _checkBusy() {
    if (_busy && !_wasBusy) _barsBack = false;
    _wasBusy = _busy;
  }

  /// A tap on the page: the bars hide, the phone's own too (full screen); another tap shows them again. Listening or
  /// reciting (the page alone already): the bars back, another tap hides them again.
  void _toggleBars() {
    if (_busy) return setState(() => _barsBack = !_barsBack);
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
      }
      _player.pause();
    }
  }

  void _redraw() {
    if (mounted) setState(() {});
  }

  /// The reciter starts or stops. Started with the bars hidden by a tap: as reciting, all back when it stops.
  void _onPlayer() {
    if (_full && _player.active) {
      leaveFullscreen();
      _full = false;
    }
    _checkBusy();
    _redraw();
  }

  /// The words the tracker heard (said live, or in a phrase placed), kept for this lesson: a new recitation (after a
  /// pause) starts with none of its own.
  void _onRecitation() {
    if (_full && _reciting) {
      leaveFullscreen(); // reciting: the bars as while reciting, all back when it ends
      _full = false;
    }
    _checkBusy();
    // stopped by itself (no recitation heard for a while): a pause, on from where the reader stopped
    if (_mine && _r.error is QuietStop && _r.status != Status.mic && !_paused) _paused = true;
    // the words of the recitation started in this step only: the repeat step's last pass, still ending as the step
    // turns to reciting from memory, shows none of its words there
    if (_mine && !_done && _step != _Step.listen && _recStep == _step) {
      final before = (_heard.length, _skipped.length);
      if (_r.mode == Mode.memorize) {
        for (final MapEntry(key: w, value: v) in _r.verdicts.entries) {
          if (w >= _first && w <= _last && v.v != Verdict.missing) _judged[w] = v;
        }
      }
      for (final MapEntry(key: w, value: v) in _r.verdicts.entries) {
        if (w < _first || w > _last) continue;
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
        if (w >= _first && w <= _last && _r.verdicts[w]?.v != Verdict.missing) {
          _heard.add(w);
          _skipped.remove(w);
        }
      }
      if ((_heard.length, _skipped.length) != before && _step == _Step.recite) _checkDone();
    }
    _redraw();
  }

  /// Stretches of three words or more neither heard nor peeked at (an ayah skipped; a word or two missed is the
  /// tracker's), or a whole ayah however short («الحاقة», «مدهامتان»: skipped, not missed): first word and last.
  List<(int, int)> _gaps() {
    final out = <(int, int)>[];
    int? from;
    for (var w = _first; w <= _last + 1; w++) {
      final open = w <= _last && !_heard.contains(w) && !_peeked.contains(w);
      if (open) {
        from ??= w;
      } else if (from != null) {
        if (w - from >= 3 || wholeAyah(_index, from, w - 1)) out.add((from, w - 1));
        from = null;
      }
    }
    return out;
  }

  /// From memory: done once the reader got to the end with nothing skipped.
  void _checkDone() {
    if (_reach >= _last && _gaps().isEmpty && _skipped.isEmpty) _finish();
  }

  /// Where the microphone goes on after a pause: from memory, the first stretch skipped (if the reader got past it),
  /// else the word after the furthest heard; repeating, the word after the last heard.
  int get _resumeAt {
    if (_step == _Step.recite) {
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
    if (!_mine || _r.status != Status.mic || _done || m.current == null || m.before || _recStep != _step) {
      // following starts again (from the top, or on from a pause: the words seen before it still count)
      if (m.before) _passCounted = false;
      return;
    }
    final at = m.current!;
    switch (_step) {
      case _Step.repeat:
        if (at >= _first && at <= _last) {
          // the words gone over on a short step forward count too (a reader going fast is heard a few words at a time);
          // a longer jump (an ayah skipped) does not
          final from = at > _lastHeard && at - _lastHeard <= 3 ? max(_lastHeard + 1, _first) : at;
          for (var x = from; x <= at; x++) {
            _passSeen.add(x);
          }
          _lastHeard = at;
        }
        // a pass: the end reached after going through at least half the words (the follower, sent back to the first
        // word, may still tell the last one once: not a second pass)
        final n = _last - _first + 1, need = n <= 2 ? n : (n / 2).ceil();
        if (at >= _last && !_passCounted && at <= _last + 3 && _passSeen.length >= need) {
          _passCounted = true;
          _repeated();
        }
      case _Step.recite:
        if (at >= _first && at > _reach) {
          setState(() => _reach = min(at, _last));
          _checkDone();
        }
      case _Step.listen:
        break;
    }
  }

  /// One more pass with the text (heard to the end).
  Future<void> _repeated() async {
    final p = _plan!;
    if (s.settings.haptics) buzz(Buzz.medium);
    await s.plans.repeated(p);
    if (!mounted) return;
    _heard.clear(); // a new pass (or the next step): nothing heard yet
    _skipped.clear();
    _passSeen.clear();
    _lastHeard = _first - 1;
    if (p.repeated >= p.repeats) {
      _paused = false;
      if (_r.status == Status.mic) await _r.stop(); // next: from memory, a recitation of its own
    } else if (_r.status == Status.mic) {
      _r.seek(_index.recitedFrom(_first)); // again from the first word
    }
    _redraw();
  }

  /// The microphone: listening, a pause (on from there later); paused, on from where the reader stopped; else from
  /// the first word.
  Future<void> _mic() async {
    if (_r.status == Status.mic) {
      _paused = true;
      await _r.stop();
      return _redraw();
    }
    if (_r.status != Status.idle) return;
    await _player.stop();
    final int from;
    if (_paused) {
      from = _resumeAt;
    } else {
      _fresh();
      from = _first;
    }
    final check = _checks;
    if (check && (!mounted || !await mayCheck(context))) return; // signed in, a plan, something left
    _paused = false;
    _mine = true;
    _recStep = _step; // what this recitation hears is this step's
    // only the lesson's ayahs are searched (from the surah's basmala when it starts at ayah 1, so that a basmala said
    // first is taken for the basmala, not for alike words of the lesson): the reciter is never taken elsewhere
    final l = _lesson!;
    await _r.start(_index.recitedFrom(from), check ? Mode.memorize : Mode.follow,
        within: (_index.startWord(l.sura, l.from) ?? _first, _last),
        fatihaBasmala: _index.fatihaBasmala, // said first, lit as the lesson's first ayah
        // its shared recording says it was a lesson (or a review), and which step
        at: RecitedAt(widget.review != null ? 'review' : 'lesson', {'step': _step.name}));
    _redraw();
  }

  /// Mistakes checked as the reader recites from memory: the option on, and the server can (the plan decides).
  bool get _checks => _step == _Step.recite && s.settings.checkMistakes && s.library.mistakes;

  /// The option shown at all: reciting from memory, with a plan that checks mistakes.
  bool get _canCheck => _step == _Step.recite && s.library.mistakes && s.subscription.checks;

  /// The mistakes judged in this step (an unsure word is not one).
  int get _mistakes => _judged.values.where((v) => v.v == Verdict.tashkeel || v.v == Verdict.letter).length;

  /// A word judged: its sheet (what was expected and heard; its sound only from this recitation's audio).
  void _onWord(int w) {
    final v = _judged[w];
    if (v == null) return;
    showWordSheet(context, _r, WordOf(v, _index.q.text[w]), playable: identical(_r.verdicts[w], v));
  }

  /// Nothing heard yet in this step (the words peeked at stay shown: the stars they cost are spent).
  void _fresh() {
    _passCounted = false;
    _passSeen.clear();
    _heard.clear();
    _skipped.clear();
    _judged.clear();
    _lastHeard = _first - 1;
    _reach = _first - 1;
  }

  /// From the first word again, after a pause.
  void _restart() {
    if (_r.busy) return;
    _paused = false;
    _fresh();
    _redraw();
  }

  Future<void> _listen() async {
    final p = _plan!, l = _lesson!;
    if (_player.playing) return _player.paused ? _player.resume() : _player.pause();
    if (_r.status == Status.mic) await _r.stop();
    final index = _index;
    await _player.play(
      index: index,
      riwayah: s.library.riwayah,
      reciter: s.settings.reciter, // the reader's reciter (changed in the listen step, as on the Quran page)
      ayahs: [
        if (l.from == 1 && index.firstWord(l.sura, 0) != null) (l.sura, 0),
        // each ayah as many times running as the plan wants (the basmala once)
        for (var a = l.from; a <= l.to; a++)
          for (var k = 0; k < p.ayahRepeats; k++) (l.sura, a),
      ],
      times: max(1, p.listens - p.listened),
      onRound: () => s.plans.listened(_plan ?? p).then((_) => _redraw()), // the plan as it is now (it may be read again)
    );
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

  /// To the lesson's next step (this one skipped), or [back] to the one before (to do it again).
  Future<void> _go({bool back = false}) async {
    await _player.stop();
    if (_r.status == Status.mic) await _r.stop();
    await (back ? s.plans.previousStep(_plan!) : s.plans.nextStep(_plan!));
    _paused = false;
    _fresh(); // nothing heard yet in that step
    _redraw();
  }

  Future<void> _finish() async {
    if (_done) return;
    _done = true;
    if (_r.status == Status.mic) _r.stop();
    if (s.settings.haptics) buzz(Buzz.heavy);
    final t = AppLocalizations.of(context);
    final title = lessonTitle(context, _lesson!);
    final index = s.library.index!;
    final stats = s.activity.stats(index, s.library.riwayah);
    final before = s.plans.points(stats);
    final badges = widget.review != null
        ? await s.plans.reviewed(_plan!, _lesson!, _stars, index: index, stats: stats)
        : await s.plans.learned(_plan!, _lesson!, _stars, index: index, stats: stats);
    if (!mounted) return;
    final checked = _judged.isNotEmpty, mistakes = _mistakes;
    // when it comes back: later as it was recited well, sooner with peeks, tomorrow when forgotten
    final next = _plan!.reviews[_lesson!.index]?.$2;
    final days = next == null ? null : dateOf(next).difference(dateOf(dayOf(DateTime.now()))).inDays;
    await celebrate(context,
        title: widget.review != null ? t.reviewDone(title) : t.lessonDone(title),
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
    // the words heard, not every word up to the marker: an ayah skipped stays as it was
    WordLook look(int w) => switch (step) {
          _Step.listen => WordLook.plain,
          _ when _skipped.contains(w) => WordLook.skipped,
          _Step.repeat => _heard.contains(w) ? WordLook.heard : WordLook.plain,
          _Step.recite => _peeked.contains(w)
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
    // listening or reciting, or a tap on the page: no title and steps (more room for the text), the controls smaller
    // (listening or reciting: floating over the page); a tap hides the controls too
    final alone = _busy && !_barsBack; // listening or reciting: the page alone
    final top = !_full && !alone;
    final compact = _full || alone;
    final floating = alone;
    final landscape = isLandscape(context);
    // the lesson's ayahs (the text, or the page images) and the notes under them; a tap beside the words hides the bars
    // the page: the King Fahd text in the colours chosen for it (the palette), the notes under it with it; the bars
    // stay as the app
    Widget page(BuildContext context) {
      final c = context.colors;
      // under the words: room to scroll them above the floating controls; the page images in full screen, none
      final below = floating ? 96.0 : (_full && _boxes != null ? 0.0 : 16.0);
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _toggleBars,
        child: LayoutBuilder(builder: (context, box) => ListView(
          // the page images: the screen's whole width (their words as big as can be); the rest as usual
          // (the controls floating: room under the last words to scroll them above them)
          padding: EdgeInsets.fromLTRB(_boxes != null ? 0 : 16, 8, _boxes != null ? 0 : 16, below),
          children: [
            _TextCard(
              wide: _boxes != null,
              child: ValueListenableBuilder<Marker>(
                valueListenable: _r.marker,
                builder: (context, m, _) {
                  // the marker: on the reciter's word (listening), else where the reader is while the
                  // microphone is on (the text hidden or not, going back to repeat too)
                  final at = step == _Step.listen
                      ? (_player.now?.$1 == l.sura ? _player.word.value : null)
                      : (_mine && _r.busy ? markerWord(m, Mode.follow) : null);
                  final marker = at != null && at >= _first && at <= _last ? at : null;
                  final guess = step != _Step.listen && m.next != null;
                  void Function(int)? peek = step == _Step.recite
                      ? (w) {
                          if (_peeked.length >= maxPeeks) return _peekLimit();
                          setState(() => _peeked.add(w));
                          if (s.settings.haptics) buzz(Buzz.light);
                        }
                      : null;
                  final onWord = step == _Step.recite ? _onWord : null;
                  // the plan's Mushaf: its page images (the lesson's lines of each page), or the text
                  final boxes = _boxes;
                  if (boxes != null) {
                    return LessonImages(
                        index: index,
                        boxes: boxes,
                        first: _first,
                        last: _last,
                        look: look,
                        marker: marker,
                        guess: guess,
                        onPeek: peek,
                        onWord: onWord,
                        // on its side: two pages side by side, if the reader chose so
                        two: isLandscape(context) && s.settings.landscapeTwo,
                        paper: PaperLook.of(s.settings), // as the reader chose on the Quran page
                        // a page alone: the screen's height, if it is shorter (the bars hidden), as the Quran page
                        fill: widget.review == null ? box.maxHeight - 8 - below : null,
                        onTapPage: _toggleBars); // beside the words: the bars hide (or show again)
                  }
                  return LessonText(
                    index: index,
                    words: _words,
                    look: look,
                    marker: marker,
                    guess: guess,
                    onPeek: peek,
                    onWord: onWord,
                  );
                },
              ),
            ),
            if (widget.review != null)
              // a review (no steps above, where a lesson says what to do): what to do, here
              Padding(
                padding: EdgeInsets.fromLTRB(_boxes != null ? 16 : 0, 12, _boxes != null ? 16 : 0, 0),
                child: Text(t.reciteHint,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: c.soft, height: 1.6)),
              ),
          ],
        )),
      );
    }

    // what the reader is told (paused, words left out, waiting, a fault): just above the controls, always in sight
    // (under a page image's text it would be off the screen)
    final notes = <Widget>[
      if (_paused && idle && step != _Step.listen && _r.error is! QuietStop) ...[
        const SizedBox(height: 8),
        Note(kind: NoteKind.info, icon: Icons.pause_circle_outline_rounded, child: Text(t.lessonPaused)),
      ],
      if (step != _Step.listen &&
          (_skipped.isNotEmpty || (step == _Step.recite && _reach >= _last && _gaps().isNotEmpty))) ...[
        // words left out (in red), or the end reached with an ayah skipped: not done until they
        // are recited
        const SizedBox(height: 8),
        Note(kind: NoteKind.warn, child: Text(t.lessonSkipped)),
      ],
      if (_mine && _r.queue != null) ...[
        const SizedBox(height: 8),
        Note(
            kind: NoteKind.info,
            icon: Icons.hourglass_top_rounded,
            child: Text(queueText(context, _r.queue!))),
      ],
      if (_mine && _r.checkOff != null && !_r.checkOffHidden) ...[
        const SizedBox(height: 8),
        Note(
            kind: NoteKind.warn,
            icon: Icons.spellcheck_rounded,
            onClose: _r.hideCheckOff,
            child: Text(checkOffText(context, _r.checkOff!))),
      ],
      if (step == _Step.listen && _player.error != null) ...[
        const SizedBox(height: 8),
        Note(kind: NoteKind.warn, child: Text(t.audioUnavailable)),
      ],
      if (_r.error != null && step != _Step.listen) ...[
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
    final noteBox = notes.isEmpty
        ? null
        : Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: notes.skip(1).toList()),
          );

    final reading = TextPageArea(text: !_images, child: Builder(builder: page));
    // the step's controls: under the page, or (on its side) beside it; listening or reciting, floating over it
    final showDock = !_full || _busy;
    final dock = _Dock(
      compact: compact,
      step: step,
      plan: p,
      review: widget.review != null,
      player: _player,
      recitation: _r,
      stars: _stars,
      paused: _paused,
      onListen: _listen,
      onMic: _mic,
      onRestart: _restart,
      onNext: () => _go(),
      onBack: () => _go(back: true),
      onReciter: _changeReciter,
      // mistakes checked while reciting from memory (with a plan that has it): on with the plan, a choice; closed for
      // now (coming soon): shown off, a tap says so
      mistakes: _canCheck ? s.settings.checkMistakes : (_step == _Step.recite && s.library.mistakesSoon ? false : null),
      onMistakes: () async {
        if (!s.library.mistakes) return showMistakesSoon(context);
        final on = !s.settings.checkMistakes;
        if (on && !await mayCheck(context)) return;
        s.chooseChecking(on);
        _redraw();
      },
      place: floating ? _DockPlace.floating : (landscape ? _DockPlace.side : _DockPlace.bottom),
    );
    Widget under(Widget page) => !floating
        ? page
        : Stack(children: [
            Positioned.fill(child: page),
            Positioned(left: 0, right: 0, bottom: 0, child: Column(mainAxisSize: MainAxisSize.min, children: [?noteBox, dock])),
          ]);
    final steps = top && widget.review == null ? _Steps(step: step, plan: p) : null;
    return TurnsHere(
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
                    title: landscape
                        ? Text('${widget.review != null ? t.reviewTitle : t.planLesson(l.index + 1)} · '
                            '${lessonTitle(context, l)}', style: const TextStyle(fontSize: 17))
                        : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(widget.review != null ? t.reviewTitle : t.planLesson(l.index + 1)),
                            Text(lessonTitle(context, l),
                                style: TextStyle(fontSize: 13, color: c.soft, fontWeight: FontWeight.w400)),
                          ]),
                    actions: [
                      IconButton(tooltip: t.pageLook, onPressed: _pageLook, icon: const Icon(Icons.palette_outlined)),
                      IconButton(
                          tooltip: t.readingMode, onPressed: _readingMode, icon: const Icon(Icons.menu_book_rounded)),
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
                          Expanded(child: under(reading)),
                          if (!floating && (steps != null || showDock))
                            SizedBox(
                                width: 320,
                                child: _Panel(
                                    steps: steps,
                                    dock: showDock ? Column(mainAxisSize: MainAxisSize.min, children: [?noteBox, dock]) : null)),
                        ]),
                      ),
                    ])
                  : Column(children: [
                      if (!top) SizedBox(height: MediaQuery.paddingOf(context).top), // the status bar stays clear
                      ?steps,
                      Expanded(child: under(reading)),
                      if (!floating) ?noteBox,
                      if (showDock && !floating) dock,
                    ]),
            ),
          ),
        ),
      ),
    );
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

/// The three steps, the current one in green, with how far each has come: each on one line, low.
class _Steps extends StatelessWidget {
  final _Step step;
  final Plan plan;
  const _Steps({required this.step, required this.plan});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    // each step's number (done: its check), the one now in green: what to do, in order
    Widget one(_Step s, String name, String? count) {
      final now = s == step, past = s.index < step.index;
      return Expanded(
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: now ? c.primarySoft : null,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: now ? c.primary : c.line),
          ),
          // a narrow phone: smaller, never cut
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (past)
                Icon(Icons.check_circle_rounded, size: 18, color: c.primary)
              else
                StepNumber(s.index + 1, size: 18, muted: !now),
              const SizedBox(width: 5),
              Text(name,
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: now ? c.primaryText : c.soft)),
              if (count != null) ...[
                const SizedBox(width: 5),
                Text(count, textDirection: TextDirection.ltr, style: TextStyle(fontSize: 11.5, color: c.soft)),
              ],
            ]),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          one(_Step.listen, t.stepListen, '${min(plan.listened, plan.listens)}/${plan.listens}'),
          const SizedBox(width: 8),
          one(_Step.repeat, t.stepRepeat, '${min(plan.repeated, plan.repeats)}/${plan.repeats}'),
          const SizedBox(width: 8),
          one(_Step.recite, t.stepRecite, null),
        ]),
        // what to do now, in one line under the steps
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
              switch (step) {
                _Step.listen => t.listenHint,
                _Step.repeat => t.repeatHint,
                _Step.recite => t.reciteHint,
              },
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: c.text, height: 1.5)),
        ),
      ]),
    );
  }
}

/// Where the controls are: along the bottom, beside the page (the phone on its side), or floating over the page
/// (listening or reciting).
enum _DockPlace { bottom, side, floating }

/// The step's controls: the reciter's (listening: the speed, the ayah before and after, play and pause), or the
/// microphone (it pauses; paused, a button starts again from the first word) with the passes (repeating) or the stars
/// (from memory).
class _Dock extends StatelessWidget {
  final _Step step;
  final Plan plan;
  final bool review;
  final ReciterPlayer player;
  final Recitation recitation;
  final int stars;
  final bool paused;
  final VoidCallback onListen, onMic, onRestart, onNext, onBack;
  final ValueChanged<String> onReciter; // listening: another reciter chosen
  final bool compact; // reciting, or the bars hidden: smaller, without the steps before and after
  final bool? mistakes; // reciting from memory: mistakes checked (null: not offered)
  final VoidCallback? onMistakes;
  final _DockPlace place;

  const _Dock({
    required this.compact,
    required this.step,
    required this.plan,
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
    final next = review || step == _Step.recite ? null : go(t.skipSteps, back: false);
    final back = review || step == _Step.listen ? null : go(t.stepBack, back: true);
    final Widget body;
    if (step == _Step.listen) {
      body = Column(mainAxisSize: MainAxisSize.min, children: [
        PlayerControls(player: player, onPlay: onListen, onStop: player.stop),
        if (!compact)
          ends([
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 6),
              child: Text('${t.stepListen} ${min(plan.listened, plan.listens)}/${plan.listens}',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.text)),
            ),
            _ReciterChoice(onChanged: onReciter),
            ?next,
          ]),
      ]);
    } else {
      final listening = r.status == Status.mic;
      final mic = MicButton(
        state: switch (r.status) {
          Status.idle => MicState.idle,
          Status.connecting => MicState.connecting,
          Status.mic => MicState.listening,
          Status.finishing => MicState.finishing,
        },
        size: compact ? 46 : 50,
        pause: true,
        tooltip: listening ? t.pause : (paused ? t.resume : t.startReciting),
        onPressed: r.status == Status.idle || listening ? onMic : null,
      );
      // paused: from the first word again
      final restart = paused && r.status == Status.idle
          ? IconButton(
              tooltip: t.startOver,
              onPressed: onRestart,
              icon: Icon(Icons.replay_rounded, color: c.soft),
            )
          : null;
      // reciting from memory: the mistakes' option on one side of the microphone, what a peek costs on the other, the
      // stars left under it (the step before at the line's other end)
      final Widget start = switch (step) {
        _Step.repeat => Row(mainAxisSize: MainAxisSize.min, children: [?restart]),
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
      final Widget end = switch (step) {
        // each pass the microphone hears to the end counts (no counting by hand)
        _Step.repeat => Text('${min(plan.repeated, plan.repeats)}/${plan.repeats}',
            textDirection: TextDirection.ltr, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text)),
        _ => Text(t.peekCost, textAlign: TextAlign.end, style: TextStyle(fontSize: 10.5, color: c.faint, height: 1.35)),
      };
      final starsLeft = Padding(
        padding: const EdgeInsetsDirectional.only(end: 6, bottom: 2),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < 3; i++)
            Icon(i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
                size: 18, color: i < stars ? Palette.amber400 : c.faint),
        ]),
      );
      body = Column(mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          Expanded(child: Align(alignment: AlignmentDirectional.centerStart, child: start)),
          mic,
          Expanded(child: Align(alignment: AlignmentDirectional.centerEnd, child: end)),
        ]),
        if (step == _Step.recite)
          Row(children: [if (!compact && back != null) back, const Spacer(), starsLeft])
        else if (!compact && (back != null || next != null))
          ends([?back, ?next]),
      ]);
    }
    if (place == _DockPlace.floating) {
      // over the page: a card of its own with a shadow, not as wide as a tablet
      return Padding(
        padding: EdgeInsets.fromLTRB(12, 0, 12, 10 + MediaQuery.paddingOf(context).bottom),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Material(
              color: c.card,
              elevation: 3,
              shadowColor: Colors.black26,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: BorderSide(color: c.line)),
              child: Padding(padding: const EdgeInsets.fromLTRB(10, 4, 10, 4), child: body),
            ),
          ),
        ),
      );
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

/// The lesson's ayahs: in a card (the text), or the page images across the screen's whole width.
class _TextCard extends StatelessWidget {
  final bool wide;
  final Widget child;
  const _TextCard({required this.wide, required this.child});

  @override
  Widget build(BuildContext context) =>
      wide ? child : SoftCard(padding: const EdgeInsets.fromLTRB(12, 18, 12, 18), child: child);
}
