// A passage recited from memory (challenges.dart's Passage): «اختبر حفظك» (a stretch picked, its words hidden as the
// level says: easy each ayah's first and last word shown, medium its first, hard none), «اعرض ثم أخفِ» (a few ayahs of
// what the reader memorizes shown for some seconds, then hidden), and a weak spot practised. In the Mushaf being read:
// its page images page by page (the page look the reader chose), or the text in runs of ayahs that fit the screen; it
// turns as the reader goes on. The words show as they are heard; a hidden word held shows (it counts against the
// score); words the tracker heard left out are red until recited. Silence pauses the microphone, never the game: a tap
// goes on from where the reader stopped (an ayah left out first). Done: the stars, the ayahs that needed help (kept as
// weak spots), the badges.
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:talqin_tracker/talqin_tracker.dart' show Marker, Verdict;

import '../../data/challenges.dart';
import '../../data/library.dart';
import '../../data/settings.dart' show Mode;
import '../../platform/fullscreen.dart';
import '../../l10n/app_localizations.dart';
import '../../recite/haptics.dart';
import '../../recite/recitation.dart';
import '../../services.dart';
import '../challenge_ui.dart';
import '../errors.dart';
import '../mushaf/mushaf_page.dart' show markerWord;
import '../page_look.dart';
import '../reading_mode.dart';
import '../rotation.dart';
import '../theme.dart';
import '../tour.dart';
import '../widgets/common.dart';
import '../widgets/lesson_text.dart' show WordLook;
import '../widgets/mic_button.dart';
import '../mic_choice.dart';

/// Seconds of silence before the microphone pauses (the Quran page's: 25): a reader thinking is part of the game.
const challengeQuietS = 60.0;

class PassageScreen extends StatefulWidget {
  final GameSetup setup;
  const PassageScreen({super.key, required this.setup});

  @override
  State<PassageScreen> createState() => _PassageScreenState();
}

class _PassageScreenState extends State<PassageScreen> with WidgetsBindingObserver {
  late final Services s = context.talqin;
  Recitation get _r => s.recitation;
  Passage? _p;
  List<(int, int)> _sheets = const [];
  final _pages = PageController();
  int _sheet = 0;
  bool _mine = false, _paused = false, _done = false, _started = false;
  // «اعرض ثم أخفِ»: the passage shown for [_previewS] seconds first, then hidden
  Timer? _timer;
  int _left = 0, _previewS = 0;
  bool _previewing = false;
  bool _full = false; // a tap on the page hid the bars (as on the Quran page): the words and the controls
  bool? _laidTwo; // the sheets cut for two pages side by side (the phone on its side), or one

  Game get _game => widget.setup.game;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _r.addListener(_onRecitation);
    _r.marker.addListener(_onMarker);
    s.settings.addListener(_redraw); // the page's look
    s.mushafs.addListener(_layout); // another Mushaf chosen
    s.account.addListener(_onAccount); // signed out meanwhile: asked to sign in
    WidgetsBinding.instance.addPostFrameCallback((_) => _begin());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _r.removeListener(_onRecitation);
    _r.marker.removeListener(_onMarker);
    s.settings.removeListener(_redraw);
    s.account.removeListener(_onAccount);
    s.mushafs.removeListener(_layout);
    if (_mine && _r.started) _r.stop();
    _timer?.cancel();
    _pages.dispose();
    if (_full) leaveFullscreen();
    super.dispose();
  }

  /// A tap on the page: the bars hide (a browser: full screen); another tap shows them again.
  void _toggleBars() {
    if (_full) {
      leaveFullscreen();
      return setState(() => _full = false);
    }
    setState(() => _full = true);
    enterFullscreen(() {
      if (mounted && _full) setState(() => _full = false); // the browser's own full screen left (Esc)
    });
  }

  void _redraw() {
    if (mounted) setState(() {});
  }

  void _onAccount() => _redraw();

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if ((state == AppLifecycleState.paused || state == AppLifecycleState.hidden) && _mine && _r.started) {
      // a phone cannot listen in the background: on from here when the reader is back (nothing heard yet: as it was)
      if (_r.status == Status.mic) _paused = true;
      _r.stop();
    }
  }

  /// The passage: the stretch picked, or (a flash) a few ayahs of what the reader memorizes.
  Future<void> _begin() async {
    final index = s.mushafs.reading;
    if (index == null) return _redraw();
    (int, int)? words;
    if (_game == Game.flash) {
      words = _flashPassage(index, MemoRange(widget.setup.spans).words(index));
    } else {
      words = widget.setup.spans.firstOrNull?.words(index);
    }
    if (words == null) return _redraw();
    final p = Passage(index, words, _game == Game.flash ? Level.hard : widget.setup.level);
    _p = p;
    _layout();
    if (_game == Game.flash) {
      // shown for a moment: longer on easy, about a second for each word to recite there
      final perWord = [1.0, 0.7, 0.45][widget.setup.level.index];
      _previewS = max(5, (p.toRecite * perWord).round());
      _left = _previewS;
      _previewing = true;
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) return t.cancel();
        if (Tours.running) return; // its walk open: the seconds wait for it
        setState(() => _left--);
        if (_left <= 0) {
          t.cancel();
          _endPreview();
        }
      });
    }
    _redraw();
  }

  /// A few ayahs (one to three, twelve words at least, forty-five at most) from what the reader memorizes.
  (int, int)? _flashPassage(QuranIndex index, List<(int, int)> ranges) {
    final ayahs = ayahsIn(index, ranges);
    if (ayahs.isEmpty) return null;
    final rnd = Random();
    final from = ayahs[rnd.nextInt(ayahs.length)];
    var to = ayahEnd(index, from);
    for (var n = 1; n < 3 && to - from + 1 < 12; n++) {
      final next = to + 1;
      if (next >= index.length || !inRanges(ranges, next) || index.q.sura[next] != index.q.sura[from]) break;
      final end = ayahEnd(index, next);
      if (end - from + 1 > 45 || !inRanges(ranges, end)) break;
      to = end;
    }
    return (from, to);
  }

  /// The preview is over: hidden, and the microphone on.
  void _endPreview() {
    _timer?.cancel();
    setState(() => _previewing = false);
    if (s.settings.haptics) buzz(Buzz.medium);
    _mic();
  }

  /// On its side, two pages side by side, if the reader chose so (as in a lesson).
  bool get _two => readsImages(s) && isLandscape(context) && s.settings.landscapeTwo;

  /// The passage cut for the screen (the Mushaf being read decides how; on its side, two pages a sheet if so chosen),
  /// on the sheet where the reader is.
  void _layout() {
    var p = _p;
    final index = s.mushafs.reading;
    if (p == null || index == null || !mounted) return;
    if (p.index != index) {
      // another Mushaf counting the ayahs otherwise (the Warsh 6236 one: Kufan): the same words, its ayahs so counted
      p = _p = Passage(index, p.words, p.level)
        ..heard.addAll(p.heard)
        ..peeked.addAll(p.peeked)
        ..skipped.addAll(p.skipped)
        ..reach = p.reach;
    }
    var sheets = sheetsOf(index, p.words, images: readsImages(s));
    final two = _two;
    if (two) {
      sheets = [
        for (var i = 0; i < sheets.length; i += 2) (sheets[i].$1, sheets[min(i + 1, sheets.length - 1)].$2),
      ];
    }
    _laidTwo = two;
    setState(() => _sheets = sheets);
    final at = max(p.reach, p.first);
    final i = sheets.indexWhere((x) => at >= x.$1 && at <= x.$2);
    if (i >= 0) _goTo(i, jump: true);
  }

  void _goTo(int i, {bool jump = false}) {
    if (i == _sheet && !jump) return;
    _sheet = i;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_pages.hasClients) return;
      jump ? _pages.jumpToPage(i) : _pages.animateToPage(i, duration: const Duration(milliseconds: 380), curve: Curves.easeOut);
    });
  }

  /// What the tracker heard: the words shown, those left out (red), the passage done.
  void _onRecitation() {
    final p = _p;
    // the microphone came on after the passage was done (it was still connecting): it stops
    if (_mine && _r.started && _done) _r.stop();
    if (p == null || !_mine || _done) return _redraw();
    // stopped by itself (no recitation heard for a while): a pause, on from where the reader stopped
    if (_r.error is QuietStop && _r.status != Status.mic) _paused = true;
    _takeAll();
  }

  /// The marker moved: how far the reader got, and the sheet turned to it. Once the recitation's news is all in (the
  /// marker moves first, the words heard with it come right after, in the same message).
  void _onMarker() {
    final m = _r.marker.value;
    if (_p == null || !_mine || _r.status != Status.mic || _done || m.current == null || m.before) return;
    scheduleMicrotask(() {
      if (mounted && !_done && _mine) _takeAll();
    });
  }

  /// All the recitation tells now, taken together (the marker and the words come apart: the end reached by the
  /// marker must not finish the passage before the words heard with it are taken): the words heard (said live, and
  /// the phrases placed: those said while the place was looked for are there only), those left out, the marker; the
  /// sheet turned to the reader; done.
  void _takeAll() {
    final p = _p!;
    final missing = [for (final e in _r.verdicts.entries) if (e.value.v == Verdict.missing) e.key];
    final said = heardWords(_r.said, {for (final e in _r.verdicts.entries) e.key: e.value.v != Verdict.missing});
    final m = _r.marker.value;
    final at = _r.status == Status.mic && m.current != null && !m.before ? markerWord(m, Mode.follow) : null;
    final before = p.reach;
    p.take(said, missing, at != null && at >= p.first ? at : null, unsaid: _r.unsaid);
    if (p.reach != before) _follow(at: at);
    if (p.done) _finish();
    _redraw();
  }

  /// The sheet where the reader is (the marker, else the furthest word heard), turned to.
  void _follow({int? at}) {
    final p = _p!;
    final w = at ?? p.reach;
    final i = _sheets.indexWhere((x) => w >= x.$1 && w <= x.$2);
    if (i >= 0 && i != _sheet) _goTo(i);
  }

  /// The microphone: listening, a pause; paused (or started), on from where the reader stopped.
  Future<void> _mic() async {
    final p = _p;
    if (p == null) return;
    if (_r.status == Status.connecting) {
      await _r.stop(); // the microphone opening: nothing begun
      return _redraw();
    }
    if (_r.status == Status.mic) {
      _paused = true;
      await _r.stop();
      return _redraw();
    }
    if (_r.status != Status.idle || _previewing) return;
    if (!await chooseMic(context) || !mounted) return; // Bluetooth earbuds: which microphone
    final index = s.mushafs.reading!;
    final from = _paused || _started ? p.resumeAt : p.first;
    _paused = false;
    _mine = true;
    _started = true;
    // only the passage's words are searched (from the surah's basmala when it starts at ayah 1: a basmala said first
    // is taken for it): the reciter is never taken elsewhere
    final q = index.q;
    final start = q.ayah[p.first] == 1 ? index.startWord(q.sura[p.first], 1) ?? p.first : p.first;
    await _r.start(index.recitedFrom(from), Mode.follow,
        within: (min(start, p.first), p.last),
        fatihaBasmala: index.fatihaBasmala,
        quietS: challengeQuietS,
        at: RecitedAt('challenge', {'game': _game.name, 'level': widget.setup.level.name})); // its shared recording
    _redraw();
  }

  /// A hidden word held: shown (it counts).
  void _peek(int w) {
    if (_p?.peek(w) ?? false) {
      if (s.settings.haptics) buzz(Buzz.light);
      _redraw();
    }
  }

  /// Done (the end reached, nothing left out), or ended by the reader ([early]: what they got to is scored).
  Future<void> _finish({bool early = false}) async {
    final p = _p;
    if (p == null || _done) return;
    _done = true;
    if (_r.started) await _r.stop();
    if (!mounted) return;
    if (s.settings.haptics) buzz(Buzz.heavy);
    final t = AppLocalizations.of(context);
    final index = s.mushafs.reading!;
    final q = index.q;
    // ended early: the score is the whole passage's (what was not reached was not recited), but only the ayahs it got
    // to are weak spots (a passage left half way is not all of it forgotten)
    final upTo = early ? max(p.reach, p.first - 1) : p.last;
    final part = Passage(index, (p.first, max(p.first, upTo)), p.level)
      ..heard.addAll(p.heard)
      ..peeked.addAll(p.peeked)
      ..skipped.addAll(p.skipped)
      ..reach = p.reach;
    final score = p.score;
    final weak = early && upTo < p.first ? <int>[] : part.weakAyahs();
    // ended before its first word: none of its ayahs recited (a weak spot among them not fixed by it)
    final ayahs = early && upTo < p.first
        ? <int>{}
        : {for (var w = part.first; w <= part.last; w++) if (q.ayah[w] != 0) ayahFirst(index, w)};
    final tq = index.text.q; // weak spots kept as the text counts the ayahs
    final fixed = [for (final a in ayahs) if (!weak.contains(a)) (tq.sura[a], tq.ayah[a])];
    final span = widget.setup.spans.firstOrNull;
    final badges = s.challenges.played(_game, score,
        weak: [for (final a in weak) (tq.sura[a], tq.ayah[a])],
        fixed: fixed,
        hardWords: p.level == Level.hard && _game == Game.hidden && !early ? p.toRecite : null,
        juz: span?.kind == SpanKind.juz,
        hizb: span?.kind == SpanKind.hizb);
    if (!mounted) return;
    final again = await showChallengeResult(context,
        game: _game,
        score: score,
        details: [t.chPassageDetails(p.unaided, p.toRecite), if (p.peeked.isNotEmpty) t.chPeeks(p.peeked.length)].join(' · '),
        weak: weak,
        badges: badges);
    if (!mounted) return;
    if (again) {
      context.pushReplacement(widget.setup.address);
    } else {
      context.pop();
    }
  }

  // the screen turns with the reading mode's button (rotation.dart)
  @override
  Widget build(BuildContext context) => TurnsHere(child: Builder(builder: _screen));

  Widget _screen(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final p = _p;
    final look = gameLook(t, _game);
    final reciting = _mine && _r.busy;
    // turned (or the choice of two pages changed): the sheets cut again
    if (_p != null && _laidTwo != null && _laidTwo != _two) WidgetsBinding.instance.addPostFrameCallback((_) => _layout());
    return PopScope(
      canPop: !_full,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _full) _toggleBars(); // back: the bars shown again first
      },
      // its walk, before the first recitation; a flash's while it shows the ayahs (their seconds wait for it)
      child: PageTour(
        id: _game == Game.flash ? 'chFlash' : 'chPassage',
        steps: _tour,
        ready: () => _game == Game.flash
            ? p != null && _previewing && !_full
            : p != null && !_previewing && !_started && !_done && !_full,
        child: Backdrop(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: _full
              ? null
              : AppBar(
                  toolbarHeight: isLandscape(context) ? 48 : null, // on its side: lower, on one line
                  title: isLandscape(context)
                      ? Text(p == null ? look.name : '${look.name} · ${_passageName(context, p)}',
                          style: const TextStyle(fontSize: 17), overflow: TextOverflow.ellipsis)
                      : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(look.name),
                          if (p != null)
                            Text(_passageName(context, p),
                                style: TextStyle(fontSize: 13, color: c.soft, fontWeight: FontWeight.w400),
                                overflow: TextOverflow.ellipsis),
                        ]),
                  actions: [
                    if (!reciting && p != null) ...[
                      IconButton(
                          tooltip: t.pageLook,
                          onPressed: () => showPageLook(context, mushaf: s.mushafs.boxes?.mushaf),
                          icon: const Icon(Icons.palette_outlined)),
                      IconButton(
                        tooltip: t.readingMode,
                        onPressed: () => showReadingMode(context,
                            turning: false,
                            chosen: s.mushafs.chosen,
                            // a browser: full screen, the words alone (a phone: the button turns the screen)
                            onFullscreen: () => _full ? null : _toggleBars(),
                            onMushaf: (kind) => s.settings.mushaf = kind.name).then((_) => _layout()),
                        icon: const Icon(Icons.menu_book_rounded),
                      ),
                    ],
                    const HomeButton(),
                  ],
                ),
          // no bar above: clear of the phone's own
          body: SafeArea(top: _full, bottom: false, child: _body(context, p, reciting)),
        ),
      ),
      ),
    );
  }

  /// The walk: the hidden words, the microphone.
  List<TourStep> _tour(BuildContext context) {
    final t = AppLocalizations.of(context);
    if (_game == Game.flash) return [TourStep('chp.words', t.tourChFlash, t.tourChFlashText)];
    return [
      TourStep('chp.words', t.tourChpWords, t.tourChpWordsText),
      TourStep('chp.mic', t.tourLessonMic, t.tourChpMicText),
    ];
  }

  Widget _body(BuildContext context, Passage? p, bool reciting) {
    final t = AppLocalizations.of(context);
    if (p == null) {
      return s.mushafs.reading == null
          ? const Center(child: LoadingDot(size: 12))
          : Center(child: Padding(padding: const EdgeInsets.all(28), child: Text(t.chNoPassage, textAlign: TextAlign.center)));
    }
    // the bars hidden: how far too (a flash's countdown stays)
    final progress = !_full || _previewing
        ? _Progress(p: p, sheet: _sheet, sheets: _sheets.length, previewing: _previewing, left: _left, total: _previewS)
        : null;
    final words = TourSpot('chp.words', child: TextPageArea(
      text: !readsImages(s),
      child: PageView.builder(
        controller: _pages,
        itemCount: _sheets.length,
        onPageChanged: (i) => setState(() => _sheet = i), // swiped by hand too: the sheet's number with it
        itemBuilder: (context, i) => _Sheet(
          words: _sheets[i],
          p: p,
          done: _done,
          previewing: _previewing,
          marker: reciting || (_mine && _paused), // paused: where the reader stopped, still lit
          onPeek: _previewing || _done ? null : _peek,
          onTapPage: _toggleBars,
          two: _laidTwo ?? false,
        ),
      ),
    ));
    final side = isLandscape(context);
    final dock = TourSpot('chp.mic', child: _Dock(
      r: _r,
      mine: _mine,
      paused: _paused,
      previewing: _previewing,
      started: _started,
      skipped: p.skipped.isNotEmpty,
      gap: p.reach >= p.last && p.gaps().isNotEmpty,
      side: side,
      onMic: _mic,
      onFinish: () => _finish(early: true),
      onShowNow: _endPreview,
    ));
    if (side) {
      // on its side: the words the whole height; how far and the controls beside them
      final c = context.colors;
      return Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(child: words),
        DecoratedBox(
          decoration: BoxDecoration(color: c.card, border: BorderDirectional(start: BorderSide(color: c.line))),
          child: SizedBox(
            width: 210,
            child: SingleChildScrollView(
              padding: EdgeInsets.only(top: 8, bottom: 8 + MediaQuery.paddingOf(context).bottom),
              child: Column(children: [?progress, dock]),
            ),
          ),
        ),
      ]);
    }
    return Column(children: [?progress, Expanded(child: words), dock]);
  }

  String _passageName(BuildContext context, Passage p) {
    final t = AppLocalizations.of(context);
    final q = p.index.q;
    final a = p.first, b = p.last;
    final sa = q.sura[a], sb = q.sura[b];
    final aa = max(1, q.ayah[a]), ab = q.ayah[b];
    if (sa == sb) return aa == ab ? '${context.surahName(sa)} $aa' : t.chAyahsIn(context.surahName(sa), aa, ab);
    return t.chAyahsSpan(context.surahName(sa), aa, context.surahName(sb), ab);
  }
}

/// Over the words: how far, the sheet, the peeks; a flash's countdown.
class _Progress extends StatelessWidget {
  final Passage p;
  final int sheet, sheets, left, total;
  final bool previewing;
  const _Progress(
      {required this.p, required this.sheet, required this.sheets, required this.previewing, required this.left, required this.total});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    if (previewing) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        child: Column(children: [
          Text(t.chMemorizeNow(left), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.primaryText)),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(value: total == 0 ? 0 : left / total, minHeight: 6),
          ),
        ]),
      );
    }
    final done = p.unaided + p.peeked.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
      child: Column(children: [
        Row(children: [
          Expanded(
            child: Text(t.chWordsDone(min(done, p.toRecite), p.toRecite),
                style: TextStyle(fontSize: 12.5, color: c.soft)),
          ),
          if (p.peeked.isNotEmpty) ...[
            Icon(Icons.visibility_rounded, size: 15, color: c.unsureText),
            const SizedBox(width: 3),
            Text('${p.peeked.length}', style: TextStyle(fontSize: 12.5, color: c.unsureText)),
            const SizedBox(width: 10),
          ],
          if (sheets > 1) Text(t.chSheetOf(sheet + 1, sheets), style: TextStyle(fontSize: 12.5, color: c.soft)),
        ]),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(value: p.toRecite == 0 ? 1 : min(done, p.toRecite) / p.toRecite, minHeight: 5),
        ),
      ]),
    );
  }
}

/// One sheet of the passage: its words as they are now (hidden, cues, heard, peeked, left out), the marker on them.
class _Sheet extends StatelessWidget {
  final (int, int) words;
  final Passage p;
  final bool done, previewing, marker;
  final void Function(int w)? onPeek;
  final VoidCallback onTapPage;
  final bool two; // two pages side by side
  const _Sheet(
      {required this.words,
      required this.p,
      required this.done,
      required this.previewing,
      required this.marker,
      this.onPeek,
      required this.onTapPage,
      this.two = false});

  @override
  Widget build(BuildContext context) {
    final r = context.talqin.recitation;
    WordLook look(int w) {
      if (previewing || p.cues.contains(w)) return WordLook.plain;
      if (p.skipped.contains(w)) return WordLook.skipped;
      if (p.peeked.contains(w)) return WordLook.peeked;
      if (p.heard.contains(w)) return WordLook.heard;
      return done ? WordLook.peeked : WordLook.hidden; // the end: what was never heard shown, as an answer
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 6, bottom: 24),
      child: ValueListenableBuilder<Marker>(
        valueListenable: r.marker,
        builder: (context, m, _) {
          final at = marker ? markerWord(m, Mode.follow) : null;
          return ChallengeWords(
            words: words,
            look: look,
            marker: at != null && at >= words.$1 && at <= words.$2 ? at : null,
            guess: m.next != null,
            onPeek: onPeek,
            onTapPage: onTapPage,
            two: two,
          );
        },
      ),
    );
  }
}

/// The microphone (a pause while listening: on from where the reader stopped), Finish, and what to do now.
class _Dock extends StatelessWidget {
  final Recitation r;
  final bool mine, paused, previewing, started;
  final bool skipped, gap; // words left out (shown in red); an ayah or more left out (still hidden)
  final bool side; // on its side: beside the words, one under the other
  final VoidCallback onMic, onFinish, onShowNow;
  const _Dock(
      {required this.r,
      required this.mine,
      required this.paused,
      required this.previewing,
      required this.started,
      required this.skipped,
      required this.gap,
      this.side = false,
      required this.onMic,
      required this.onFinish,
      required this.onShowNow});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final listening = mine && r.status == Status.mic;
    final mic = !mine
        ? MicState.idle
        : switch (r.status) {
            Status.idle => MicState.idle,
            Status.connecting => MicState.connecting,
            Status.mic => MicState.listening,
            Status.finishing => MicState.finishing,
          };
    // what to do now, above the microphone (to begin, or go on after a pause: under it, in its own words)
    final String? hint;
    if (previewing) {
      hint = t.chPreviewHint;
    } else if (mine && r.error is QuietStop && r.status == Status.idle) {
      hint = t.chQuietPaused;
    } else if (skipped) {
      hint = t.chSkippedHint;
    } else if (gap) {
      hint = t.chGapHint;
    } else if (listening) {
      hint = t.chReciteHint;
    } else {
      hint = null;
    }
    final error = mine && r.error != null && r.error is! QuietStop
        ? Note(kind: NoteKind.danger, child: Text(errorText(context, r.error!, Mode.follow)))
        : null;
    final said = hint == null
        ? null
        : Text(hint, textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.35));
    final Widget? action = previewing
        ? TextButton(onPressed: onShowNow, child: Text(t.chReady))
        : started
            ? TextButton.icon(
                onPressed: onFinish, // listening too: the microphone stops first
                icon: const Icon(Icons.flag_rounded, size: 19),
                label: Text(t.chFinish))
            : null;
    // still: no rings round it (the Quran recited, not a game)
    final micButton = MicButton(
      state: mic,
      size: 54,
      halo: 1.12,
      pause: true,
      resume: mine && paused && r.status == Status.idle, // paused: a play sign, on from there
      tooltip: listening ? t.chPause : (mine && paused ? t.resume : t.startReciting),
      onPressed: previewing || (mine && r.status == Status.finishing) ? null : onMic,
      progress: r.modelProgress,
    );
    // idle: what a tap does, under it (begin; paused, go on from there)
    final micShown = previewing || (mine && r.status != Status.idle)
        ? micButton
        : Column(mainAxisSize: MainAxisSize.min, children: [
            micButton,
            Text(mine && paused ? t.resume : t.micRecite,
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: c.primaryText)),
          ]);
    if (side) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (error != null) ...[error, const SizedBox(height: 6)],
          if (said != null) ...[said, const SizedBox(height: 6)],
          micShown,
          if (action != null) ...[const SizedBox(height: 4), action],
        ]),
      );
    }
    // small: the words get the room
    return Container(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
        border: Border(top: BorderSide(color: c.line)),
      ),
      padding: EdgeInsets.fromLTRB(12, 6, 12, 4 + MediaQuery.paddingOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (error != null) ...[error, const SizedBox(height: 6)],
        if (said != null) ...[said, const SizedBox(height: 2)],
        Row(children: [
          Expanded(child: Align(alignment: AlignmentDirectional.centerStart, child: action ?? const SizedBox.shrink())),
          micShown,
          const Expanded(child: SizedBox()),
        ]),
      ]),
    );
  }
}
