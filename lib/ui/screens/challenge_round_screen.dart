// A round of questions (challenges.dart): «أوائل الصفحات» (a page's number: recite how it starts), «أكمل الآية» (an
// ayah shown: recite the next), «المتشابهات» (the ayah before one with look-alikes: recite the right one), today's
// challenge (five of them, mixed), each answered by reciting; and «أين هذه الآية؟» (an ayah: tap its surah, juz or
// page), with no microphone. A spoken answer is judged from what the tracker heard ([judge]): right once the needed
// words are heard, wrong when the reader is placed elsewhere (where, told: a look-alike named). A hint shows the first
// word (half the points); "show me" the answer (none; the ayah kept as a weak spot). Silence pauses the microphone,
// never the round. The words are the Mushaf being read's (its page images, or the text); an ayah to place is always
// the text (a page image's frame would tell its surah and page).
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:talqin_tracker/talqin_tracker.dart' show Marker, Verdict;

import '../../data/challenges.dart';
import '../../data/settings.dart' show Mode;
import '../../platform/fullscreen.dart';
import '../../l10n/app_localizations.dart';
import '../../recite/haptics.dart';
import '../../recite/recitation.dart';
import '../../services.dart';
import '../challenge_ui.dart';
import '../errors.dart';
import '../mushaf/image_page.dart' show warmPage;
import '../mushaf/paper.dart' show PaperLook;
import '../mushaf/mushaf_page.dart' show markerWord;
import '../mushaf/strip.dart' show wordsFont;
import '../page_look.dart';
import '../rotation.dart' show TurnsHere, isLandscape;
import '../theme.dart';
import '../tour.dart';
import '../widgets/common.dart';
import '../widgets/lesson_text.dart' show WordLook;
import '../widgets/mic_button.dart';
import '../mic_choice.dart';
import 'challenge_passage_screen.dart' show challengeQuietS;

class RoundScreen extends StatefulWidget {
  final GameSetup setup;
  const RoundScreen({super.key, required this.setup});

  @override
  State<RoundScreen> createState() => _RoundScreenState();
}

class _RoundScreenState extends State<RoundScreen> with WidgetsBindingObserver {
  late final Services s = context.talqin;
  Recitation get _r => s.recitation;
  List<Question>? _qs;
  int _i = 0;
  final List<Answered> _answers = [];
  final List<int> _weak = [], _fixed = []; // the targets' first words
  int _similarRight = 0;
  // the question now
  bool _mine = false, _hint = false, _shown = false;
  Outcome _outcome = Outcome.pending;
  int? _place; // a wrong answer: where the reader was
  int? _pastAt; // gone past the ayah asked without it heard: where (asked to recite it, the microphone afresh)
  Timer? _next;
  bool _full = false; // a tap on the page hid the bars (as on the Quran page): the question, the page, the controls

  Game get _game => widget.setup.game;
  Question? get _q => _qs != null && _i < _qs!.length ? _qs![_i] : null;
  bool get _answered => _outcome != Outcome.pending || _shown;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _r.addListener(_onRecitation);
    s.settings.addListener(_redraw);
    s.mushafs.addListener(_redraw);
    s.account.addListener(_onAccount); // signed out meanwhile: asked to sign in
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _r.removeListener(_onRecitation);
    s.settings.removeListener(_redraw);
    s.account.removeListener(_onAccount);
    s.mushafs.removeListener(_redraw);
    if (_mine && _r.started) _r.stop();
    _next?.cancel();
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

  /// The next question's page made ready while this one is answered: it shows at once when it comes.
  void _warmNext() {
    final qs = _qs, index = s.mushafs.reading, boxes = s.mushafs.boxes;
    if (qs == null || index == null || boxes == null || !readsImages(s)) return;
    for (final i in [_i, _i + 1]) {
      if (i >= qs.length) continue;
      final words = qs[i].shown(index);
      for (final page in {boxes.pages.wordPage[words.$1], boxes.pages.wordPage[words.$2]}) {
        warmPage(context, page, PaperLook.of(s.settings), boxes, index);
      }
    }
  }

  void _redraw() {
    if (mounted) setState(() {});
  }

  void _onAccount() => _redraw();

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if ((state == AppLifecycleState.paused || state == AppLifecycleState.hidden) && _mine && _r.started) {
      _r.stop(); // a phone cannot listen in the background: a tap goes on when the reader is back
    }
  }

  Future<void> _load() async {
    final index = s.mushafs.reading;
    if (index == null) return _redraw();
    final ranges = MemoRange(widget.setup.spans).words(index);
    final seed = widget.setup.seed ?? Random().nextInt(1 << 30);
    final qs = await questions(index, s.mutashabihat, ranges, _game, widget.setup.count, seed);
    if (!mounted) return;
    setState(() => _qs = qs);
    _warmNext();
  }

  /// What was heard: the answer judged (right: the next question soon; wrong: where the reader was).
  void _onRecitation() {
    final q = _q;
    // the microphone came on after the question was answered (it was still connecting): it stops
    if (_mine && _r.started && _answered) _r.stop();
    if (q == null || !_mine || _answered) return _redraw();
    final index = s.mushafs.reading!;
    final e = _r.elsewhere;
    final at = _r.marker.value.before ? null : markerWord(_r.marker.value, Mode.follow);
    final j = judge(index, q,
        heardOf(_r.said, _placed(_r), at: at, elsewhere: e == null ? null : (e.w0, e.w1)));
    if (j.past && _pastAt == null) {
      // gone past the ayah asked without it heard: told, and asked to recite it (the microphone afresh)
      _pastAt = j.place;
      if (s.settings.haptics) buzz(Buzz.medium);
      if (_r.status == Status.mic) _r.stop();
      return _redraw();
    }
    if (j.outcome == Outcome.pending) return _redraw();
    _outcome = j.outcome;
    _place = j.place;
    final right = j.outcome == Outcome.right;
    _answers.add(right ? (_hint ? Answered.hinted : Answered.right) : Answered.wrong);
    (right && !_hint ? _fixed : _weak).add(q.target.$1);
    if (right && q.game == Game.similar && !_hint) _similarRight++;
    if (s.settings.haptics) buzz(right ? Buzz.heavy : Buzz.medium);
    if (_r.status == Status.mic) _r.stop();
    // right: on to the next in a moment (a tap goes now)
    if (right) _next = Timer(const Duration(milliseconds: 1600), _advance);
    _redraw();
  }

  /// The microphone for this question: looked for near it first, the whole Quran after (a wrong place is told).
  Future<void> _mic() async {
    final q = _q;
    if (q == null) return;
    if (_r.status == Status.connecting) {
      await _r.stop(); // the microphone opening: nothing begun
      return _redraw();
    }
    if (_r.status == Status.mic) {
      await _r.stop();
      return _redraw();
    }
    if (_r.status != Status.idle || _answered) return;
    if (!await chooseMic(context) || !mounted) return; // Bluetooth earbuds: which microphone
    final index = s.mushafs.reading!;
    _mine = true;
    _pastAt = null;
    _r.clear();
    final shown = q.shown(index);
    await _r.start(null, Mode.follow,
        near: (shown.$1, max(shown.$2, q.target.$2)),
        fatihaBasmala: index.fatihaBasmala,
        quietS: challengeQuietS,
        at: RecitedAt('challenge', {'game': _game.name, 'question': q.game.name})); // for its shared recording
    _redraw();
  }

  /// The first word of the answer shown: right after it is half the points.
  void _giveHint() {
    if (_answered) return;
    setState(() => _hint = true);
  }

  /// The answer shown: none of the points, the ayah kept as a weak spot.
  void _showAnswer() {
    final q = _q;
    if (q == null || _answered) return;
    if (_r.started) _r.stop();
    _answers.add(Answered.shown);
    _weak.add(q.target.$1);
    setState(() => _shown = true);
  }

  /// The next question (its microphone on at once: the reader is in the round), or the end.
  Future<void> _advance() async {
    _next?.cancel();
    if (!mounted) return;
    if (_r.started) await _r.stop();
    final qs = _qs!;
    if (_i + 1 >= qs.length) return _finish();
    setState(() {
      _i++;
      _hint = _shown = false;
      _outcome = Outcome.pending;
      _place = null;
      _pastAt = null;
    });
    _warmNext();
    await _mic();
  }

  Future<void> _finish() async {
    final q = s.mushafs.reading!.text.q; // weak spots kept as the text counts the ayahs
    final t = AppLocalizations.of(context);
    final score = roundScore(_answers);
    final badges = s.challenges.played(_game, score,
        answers: _answers,
        weak: [for (final w in _weak) (q.sura[w], q.ayah[w])],
        fixed: [for (final w in _fixed) (q.sura[w], q.ayah[w])],
        similarRight: _similarRight);
    final right = _answers.where((a) => a == Answered.right || a == Answered.hinted).length;
    final again = await showChallengeResult(context,
        game: _game, score: score, details: t.chRoundDetailsVoice(right, _answers.length), weak: _weak, badges: badges);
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
    final qs = _qs;
    final q = _q;
    final look = gameLook(t, _game);
    final reciting = _mine && _r.busy;
    return PopScope(
      canPop: !_full,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _full) _toggleBars(); // back: the bars shown again first
      },
      // its walk, at the first question (before answering it)
      child: PageTour(
        id: 'chRound.${_game.name}', // each challenge its own
        steps: _tour,
        ready: () => q != null && !_answered && !_full,
        child: Backdrop(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: _full
              ? null
              : AppBar(
                  toolbarHeight: isLandscape(context) ? 48 : null, // on its side: lower
                  title: Text(look.name),
                  actions: [
                    if (!reciting)
                      IconButton(
                          tooltip: t.pageLook,
                          onPressed: () => showPageLook(context, mushaf: s.mushafs.boxes?.mushaf),
                          icon: const Icon(Icons.palette_outlined)),
                    const HomeButton(),
                  ],
                ),
          // no bar above: clear of the phone's own
          body: SafeArea(top: _full, bottom: false, child: _body(context, qs, q, reciting)),
        ),
      ),
      ),
    );
  }

  /// The walk: the question, answering it by reciting, a hint.
  List<TourStep> _tour(BuildContext context) {
    final t = AppLocalizations.of(context);
    return [
      TourStep('chr.ask', t.tourChrAsk, switch (_game) {
        Game.pageStarts => t.tourChPageStartsText,
        Game.similar => t.tourChSimilarText,
        _ => t.tourChNextText,
      }),
      TourStep('chr.mic', t.tourLessonMic, t.tourChrMicText),
    ];
  }

  Widget _body(BuildContext context, List<Question>? qs, Question? q, bool reciting) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    if (qs == null) return const Center(child: LoadingDot(size: 12));
    if (qs.isEmpty) {
      return Center(
          child: Padding(
              padding: const EdgeInsets.all(28),
              child: Text(_game == Game.similar ? t.chNoSimilar : t.chNoQuestions, textAlign: TextAlign.center)));
    }
    final side = isLandscape(context);
    final dots = _full ? null : _Dots(answers: _answers, count: qs.length, at: _i);
    final ask = TourSpot('chr.ask', child: Padding(
      padding: EdgeInsets.fromLTRB(16, side ? 2 : 6, 16, 6),
      child: Text(_ask(context, q!),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: side ? 15 : 16.5, fontWeight: FontWeight.w700, color: c.text, height: 1.5)),
    ));
    // each question its own page (never the last one's image while the new one comes)
    final words = KeyedSubtree(
      key: ValueKey(_i),
      child: TextPageArea(
        text: !readsImages(s),
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 16),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight - 16),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                if (q.prompt != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(t.surahName(context.surahName(s.mushafs.reading!.q.sura[q.prompt!.$1])),
                        style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: c.soft)),
                  ),
                _QuestionWords(q: q, hint: _hint, reveal: _answered, marker: reciting, onTapPage: _toggleBars),
              ]),
            ),
          ),
        ),
      ),
    );
    final verdict = _Verdict(q: q, outcome: _outcome, shown: _shown, place: _place, pastAt: _pastAt);
    final dock = TourSpot('chr.mic', child: _RoundDock(
      r: _r,
      mine: _mine,
      answered: _answered,
      hint: _hint,
      last: _i + 1 >= qs.length,
      side: side,
      onMic: _mic,
      onHint: _giveHint,
      onShow: _showAnswer,
      onNext: _advance,
    ));
    if (side) {
      // on its side: the page the whole height; the question, the verdict and the controls beside it
      return Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(child: words),
        DecoratedBox(
          decoration: BoxDecoration(color: c.card, border: BorderDirectional(start: BorderSide(color: c.line))),
          child: SizedBox(
            width: 230,
            child: SingleChildScrollView(
              padding: EdgeInsets.only(top: 8, bottom: 8 + MediaQuery.paddingOf(context).bottom),
              child: Column(children: [?dots, ask, verdict, dock]),
            ),
          ),
        ),
      ]);
    }
    return Column(children: [?dots, ask, Expanded(child: words), verdict, dock]);
  }

  String _ask(BuildContext context, Question q) {
    final t = AppLocalizations.of(context);
    return switch (q.game) {
      Game.pageStarts => t.chAskPage(q.page!),
      Game.similar => t.chAskSimilar,
      _ => t.chAskNext,
    };
  }
}

/// Each word of [r]'s phrases placed: recited (true) or left out.
Map<int, bool> _placed(Recitation r) => {for (final e in r.verdicts.entries) e.key: e.value.v != Verdict.missing};

/// The words [r] heard: said live, and its phrases placed (less those left out).
Set<int> _heard(Recitation r) => heardWords(r.said, _placed(r));

/// A dot for each question: green right, amber with a hint, red wrong or shown, the one now ringed.
class _Dots extends StatelessWidget {
  final List<Answered> answers;
  final int count, at;
  const _Dots({required this.answers, required this.count, required this.at});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 4),
      child: Wrap(alignment: WrapAlignment.center, spacing: 6, runSpacing: 6, children: [
        for (var i = 0; i < count; i++)
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < answers.length
                  ? switch (answers[i]) {
                      Answered.right => Palette.emerald500,
                      Answered.hinted => Palette.amber500,
                      _ => Palette.red500,
                    }
                  : c.cardHigh,
              border: i == at ? Border.all(color: c.primary, width: 2) : null,
            ),
          ),
      ]),
    );
  }
}

/// The question's words: the ayah before shown, the answer hidden (its first word with a hint) until heard, in the
/// ayah's box until the marker has its own (where to recite); once answered, all of it.
class _QuestionWords extends StatelessWidget {
  final Question q;
  final bool hint, reveal, marker;
  final VoidCallback onTapPage;
  const _QuestionWords(
      {required this.q, required this.hint, required this.reveal, required this.marker, required this.onTapPage});

  @override
  Widget build(BuildContext context) {
    final s = context.talqin;
    final index = s.mushafs.reading!;
    final r = s.recitation;
    final heard = _heard(r);
    // a page's start in the text: only its first ayah (the whole page is the page images', as printed)
    final words = q.page != null && !readsImages(s) ? q.target : q.shown(index);
    WordLook look(int w) {
      final inTarget = w >= q.target.$1 && w <= q.target.$2;
      final inPrompt = q.prompt != null && w >= q.prompt!.$1 && w <= q.prompt!.$2;
      if (inPrompt) return WordLook.plain;
      if (heard.contains(w) && (inTarget || q.page != null)) return WordLook.heard;
      if (inTarget && reveal) return WordLook.peeked;
      if (inTarget && hint && w == q.need.first) return WordLook.peeked;
      if (index.q.ayah[w] == 0) return WordLook.plain; // a basmala: not asked
      return WordLook.hidden;
    }

    return ValueListenableBuilder<Marker>(
      valueListenable: r.marker,
      builder: (context, m, _) {
        final at = marker ? markerWord(m, Mode.follow) : null;
        return ChallengeWords(
          words: words,
          look: look,
          marker: at != null && at >= words.$1 && at <= words.$2 ? at : null,
          guess: m.next != null,
          onTapPage: onTapPage,
          boxed: q.target,
        );
      },
    );
  }
}

/// Right, wrong (where the reader was: a look-alike named), or the answer shown.
class _Verdict extends StatelessWidget {
  final Question q;
  final Outcome outcome;
  final bool shown;
  final int? place, pastAt;
  const _Verdict({required this.q, required this.outcome, required this.shown, required this.place, this.pastAt});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.talqin;
    final index = s.mushafs.reading!;
    final qq = index.q;
    String where(int w) => '${t.surahName(context.surahName(qq.sura[w]))} · ${t.ayahN(max(1, qq.ayah[w]))}';
    final (NoteKind, IconData, String)? note = switch (outcome) {
      Outcome.right => (NoteKind.success, Icons.check_circle_rounded, t.chRight),
      Outcome.wrong => (
          NoteKind.danger,
          Icons.cancel_rounded,
          place == null
              ? t.chWrong
              : (q.alike.any((m) => place! >= m.$1 && place! <= m.$2) ? t.chWrongAlike(where(place!)) : t.chWrongAt(where(place!))),
        ),
      Outcome.pending when pastAt != null => (NoteKind.warn, Icons.fast_forward_rounded, t.chWentPast(where(pastAt!))),
      _ => null,
    };
    if (note == null) return const SizedBox.shrink();
    final alike = outcome == Outcome.wrong && place != null && q.alike.any((m) => place! >= m.$1 && place! <= m.$2);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Note(
        kind: note.$1,
        icon: note.$2,
        // a look-alike recited: what tells them apart, on the mutashabihat page
        action: alike
            ? TextButton(
                onPressed: () => context.push('/mutashabihat?sura=${qq.sura[q.target.$1]}&ayah=${qq.ayah[q.target.$1]}'),
                child: Text(t.chCompare),
              )
            : null,
        // right: followed to its end, not judged (a wrong word may pass, mistakes not detected yet): said under it
        child: outcome == Outcome.right
            ? Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text(note.$3),
                Text(t.chNoMistakesYet, style: TextStyle(fontSize: 12, color: context.colors.soft, height: 1.5)),
              ])
            : Text(note.$3),
      ),
    );
  }
}

/// The microphone; a hint and the answer before; Next after.
class _RoundDock extends StatelessWidget {
  final Recitation r;
  final bool mine, answered, hint, last;
  final bool side; // on its side: beside the page, one under the other
  final VoidCallback onMic, onHint, onShow, onNext;
  const _RoundDock(
      {required this.r,
      required this.mine,
      required this.answered,
      required this.hint,
      required this.last,
      this.side = false,
      required this.onMic,
      required this.onHint,
      required this.onShow,
      required this.onNext});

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
    final String text;
    if (answered) {
      text = '';
    } else if (mine && r.error is QuietStop && r.status == Status.idle) {
      text = t.chQuietPausedRound;
    } else if (listening) {
      text = r.said.isNotEmpty && r.searching ? t.statusSearching : t.chListeningRound; // found: just listening
    } else {
      text = t.chTapToAnswer;
    }
    final error = mine && r.error != null && r.error is! QuietStop
        ? Note(kind: NoteKind.danger, child: Text(errorText(context, r.error!, Mode.follow)))
        : null;
    final said = text.isEmpty
        ? null
        : Text(text, textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.35));
    final next = NextButton(last: last, onPressed: onNext, height: 46);
    // still: no rings round it (the Quran recited, not a game)
    final micButton = MicButton(
      state: mic,
      size: 54,
      halo: 1.12,
      tooltip: listening ? t.stop : t.startReciting,
      onPressed: mine && r.status == Status.finishing ? null : onMic,
      progress: r.modelProgress,
    );
    // compact: each on one line beside the microphone
    final small = TextButton.styleFrom(
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        textStyle: const TextStyle(fontFamily: uiFont, fontSize: 13.5, fontWeight: FontWeight.w700));
    final hintButton = TextButton.icon(
      style: small,
      onPressed: hint ? null : onHint,
      icon: const Icon(Icons.lightbulb_outline_rounded, size: 19),
      label: Text(t.chHint),
    );
    final showButton = TextButton.icon(
      style: small,
      onPressed: onShow,
      icon: const Icon(Icons.visibility_rounded, size: 19),
      label: Text(t.chShowMe),
    );
    if (side) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (error != null) ...[error, const SizedBox(height: 6)],
          if (said != null) ...[said, const SizedBox(height: 6)],
          if (answered) next else ...[micButton, hintButton, showButton],
        ]),
      );
    }
    // small: the page gets the room
    return Container(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
        border: Border(top: BorderSide(color: c.line)),
      ),
      padding: EdgeInsets.fromLTRB(12, 6, 12, (answered ? 8 : 4) + MediaQuery.paddingOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (error != null) ...[error, const SizedBox(height: 6)],
        if (said != null) ...[said, SizedBox(height: answered ? 6 : 2)],
        if (answered)
          next
        else
          Row(children: [Expanded(child: hintButton), micButton, Expanded(child: showButton)]),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------------
// «أين هذه الآية؟»

class WhereScreen extends StatefulWidget {
  final GameSetup setup;
  const WhereScreen({super.key, required this.setup});

  @override
  State<WhereScreen> createState() => _WhereScreenState();
}

class _WhereScreenState extends State<WhereScreen> {
  late final Services s = context.talqin;
  List<WhereQuestion>? _qs;
  int _i = 0;
  int? _picked;
  final List<Answered> _answers = [];
  final List<int> _weak = [], _fixed = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final index = s.mushafs.reading;
      if (index == null) return setState(() {});
      final ranges = MemoRange(widget.setup.spans).words(index);
      final seed = widget.setup.seed ?? Random().nextInt(1 << 30);
      setState(() => _qs = whereQuestions(index, ranges, widget.setup.level, widget.setup.count, seed,
          hizb: widget.setup.hizb));
    });
  }

  void _pick(int choice) {
    final q = _qs![_i];
    if (_picked != null) return;
    final right = choice == q.answer;
    _answers.add(right ? Answered.right : Answered.wrong);
    (right ? _fixed : _weak).add(q.ayah.$1);
    if (s.settings.haptics) buzz(right ? Buzz.heavy : Buzz.medium);
    setState(() => _picked = choice);
  }

  Future<void> _next() async {
    if (_i + 1 < _qs!.length) {
      setState(() {
        _i++;
        _picked = null;
      });
      return;
    }
    final q = s.mushafs.reading!.text.q; // weak spots kept as the text counts the ayahs
    final t = AppLocalizations.of(context);
    final score = roundScore(_answers);
    final badges = s.challenges.played(Game.whereIs, score,
        answers: _answers,
        weak: [for (final w in _weak) (q.sura[w], q.ayah[w])],
        fixed: [for (final w in _fixed) (q.sura[w], q.ayah[w])]);
    final right = _answers.where((a) => a == Answered.right).length;
    final again = await showChallengeResult(context,
        game: Game.whereIs, score: score, details: t.chRoundDetails(right, _answers.length), weak: _weak, badges: badges);
    if (!mounted) return;
    again ? context.pushReplacement(widget.setup.address) : context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final qs = _qs;
    final look = gameLook(t, Game.whereIs);
    String label(WhereQuestion q, int v) => switch (q.level) {
          Level.easy => t.surahName(context.surahName(v)),
          Level.medium => widget.setup.hizb ? t.hizbN(v) : t.juzN(v),
          Level.hard => t.pageN(v),
        };
    return PageTour(
      id: 'chWhere',
      steps: (context) => [
        TourStep('chq.words', t.tourChWhere, t.tourChWhereText),
        TourStep('chq.choices', t.tourChPick, t.tourChPickText),
      ],
      ready: () => qs != null && qs.isNotEmpty && _picked == null,
      child: Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(look.name), actions: const [HomeButton()]),
        body: qs == null
                ? const Center(child: LoadingDot(size: 12))
                : qs.isEmpty
                    ? Center(child: Padding(padding: const EdgeInsets.all(28), child: Text(t.chNoQuestions, textAlign: TextAlign.center)))
                    : Builder(builder: (context) {
                        final q = qs[_i];
                        return Column(children: [
                          _Dots(answers: _answers, count: qs.length, at: _i),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                            child: Text(switch (q.level) { Level.easy => t.chWhichSurah, Level.medium => widget.setup.hizb ? t.chWhichHizb : t.chWhichJuz, Level.hard => t.chWhichPage },
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700, color: c.text)),
                          ),
                          Expanded(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 12), // on the page, no card
                                // the text always: a page image's frame would tell its surah and page
                                child: TourSpot('chq.words',
                                    child: ChallengeWords(words: q.ayah, text: true, titles: false, look: (_) => WordLook.plain)),
                              ),
                            ),
                          ),
                          TourSpot('chq.choices', child: ChoiceDock(
                            count: q.choices.length,
                            answer: q.choices.indexOf(q.answer),
                            picked: _picked == null ? null : q.choices.indexOf(_picked!),
                            label: (i) => Text(label(q, q.choices[i]), style: TextStyle(fontSize: 15, color: c.text)),
                            onPick: (i) => _pick(q.choices[i]),
                            last: _i + 1 >= qs.length,
                            onNext: _next,
                          )),
                        ]);
                      }),
      ),
      ),
    );
  }
}

/// Next (the result after the last question): its arrow pointing the way the reader reads, after the word.
class NextButton extends StatelessWidget {
  final bool last;
  final VoidCallback onPressed;
  final double height;
  const NextButton({super.key, required this.last, required this.onPressed, this.height = 52});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return SizedBox(
      height: height,
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: onPressed,
        iconAlignment: IconAlignment.end,
        // arrow_forward turns with the language: ← in Arabic, → in English
        icon: Icon(last ? Icons.flag_rounded : Icons.arrow_forward_rounded),
        label: Text(last ? t.chSeeResult : t.next),
      ),
    );
  }
}

/// The choices of a question answered by a tap, at the bottom; once one is picked, the right one green (and the one
/// picked red, if not it), then Next.
class ChoiceDock extends StatelessWidget {
  final int count, answer;
  final int? picked;
  final Widget Function(int i) label;
  final void Function(int i) onPick;
  final bool last;
  final VoidCallback onNext;
  const ChoiceDock(
      {super.key,
      required this.count,
      required this.answer,
      required this.picked,
      required this.label,
      required this.onPick,
      required this.last,
      required this.onNext});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: c.line)),
      ),
      padding: EdgeInsets.fromLTRB(16, 14, 16, 12 + MediaQuery.paddingOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < count; i++) ...[
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: picked == null ? () => onPick(i) : null,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  backgroundColor: picked == null
                      ? null
                      : i == answer
                          ? c.primarySoft
                          : i == picked
                              ? c.missingBg
                              : null,
                  side: BorderSide(
                      color: picked != null && i == answer
                          ? c.primary
                          : picked == i
                              ? Palette.red500
                              : c.line),
                ),
                child: Row(children: [
                  Expanded(child: label(i)),
                  if (picked != null && i == answer) Icon(Icons.check_circle_rounded, color: c.primary),
                  if (picked == i && i != answer) const Icon(Icons.cancel_rounded, color: Palette.red500),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (picked != null) NextButton(last: last, onPressed: onNext),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------------
// «أكمل الآية»

class FinishScreen extends StatefulWidget {
  final GameSetup setup;
  const FinishScreen({super.key, required this.setup});

  @override
  State<FinishScreen> createState() => _FinishScreenState();
}

class _FinishScreenState extends State<FinishScreen> {
  late final Services s = context.talqin;
  List<FinishQuestion>? _qs;
  int _i = 0;
  int? _picked;
  final List<Answered> _answers = [];
  final List<int> _weak = [], _fixed = [];

  static const _before = 40; // the words shown before the ending, at most (a long ayah: its end)

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final index = s.mushafs.reading;
      if (index == null) return setState(() {});
      final ranges = MemoRange(widget.setup.spans).words(index);
      final seed = widget.setup.seed ?? Random().nextInt(1 << 30);
      setState(() => _qs = finishQuestions(index, ranges, widget.setup.level, widget.setup.count, seed));
    });
  }

  void _pick(int i) {
    final q = _qs![_i];
    if (_picked != null) return;
    final right = i == q.answer;
    _answers.add(right ? Answered.right : Answered.wrong);
    (right ? _fixed : _weak).add(q.ayah.$1);
    if (s.settings.haptics) buzz(right ? Buzz.heavy : Buzz.medium);
    setState(() => _picked = i);
  }

  Future<void> _next() async {
    if (_i + 1 < _qs!.length) {
      setState(() {
        _i++;
        _picked = null;
      });
      return;
    }
    final q = s.mushafs.reading!.text.q; // weak spots kept as the text counts the ayahs
    final t = AppLocalizations.of(context);
    final score = roundScore(_answers);
    final badges = s.challenges.played(Game.finishAyah, score,
        answers: _answers,
        weak: [for (final w in _weak) (q.sura[w], q.ayah[w])],
        fixed: [for (final w in _fixed) (q.sura[w], q.ayah[w])]);
    final right = _answers.where((a) => a == Answered.right).length;
    final again = await showChallengeResult(context,
        game: Game.finishAyah, score: score, details: t.chRoundDetails(right, _answers.length), weak: _weak, badges: badges);
    if (!mounted) return;
    again ? context.pushReplacement(widget.setup.address) : context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final qs = _qs;
    final look = gameLook(t, Game.finishAyah);
    return PageTour(
      id: 'chFinish',
      steps: (context) => [
        TourStep('chq.words', t.tourChFinish, t.tourChFinishText),
        TourStep('chq.choices', t.tourChPick, t.tourChFinishPickText),
      ],
      ready: () => qs != null && qs.isNotEmpty && _picked == null,
      child: Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(look.name), actions: const [HomeButton()]),
        body: qs == null
                ? const Center(child: LoadingDot(size: 12))
                : qs.isEmpty
                    ? Center(child: Padding(padding: const EdgeInsets.all(28), child: Text(t.chNoQuestions, textAlign: TextAlign.center)))
                    : Builder(builder: (context) {
                        final q = qs[_i];
                        final quran = s.mushafs.reading!.q;
                        final e0 = q.ending.$1;
                        String words((int, int) r) => [for (var w = r.$1; w <= r.$2; w++) quran.text[w]].join(' ');
                        return Column(children: [
                          _Dots(answers: _answers, count: qs.length, at: _i),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                            child: Text(t.chHowItEnds,
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700, color: c.text)),
                          ),
                          Expanded(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 12), // on the page, no card
                                // the text always (a page image would show the ending); its end a blank until picked
                                child: TourSpot('chq.words', child: ChallengeWords(
                                    words: (max(q.ayah.$1, e0 - _before), q.ayah.$2),
                                    text: true,
                                    titles: false,
                                    look: (w) => w >= e0 && _picked == null ? WordLook.blank : WordLook.plain)),
                              ),
                            ),
                          ),
                          TourSpot('chq.choices', child: ChoiceDock(
                            count: q.choices.length,
                            answer: q.answer,
                            picked: _picked,
                            label: (i) => Text(words(q.choices[i]),
                                textDirection: TextDirection.rtl,
                                textAlign: TextAlign.center,
                                // in a font, never cut from a page: where its words sit on their line would tell the
                                // blank's
                                style: TextStyle(
                                    fontFamily: wordsFont(context, words(q.choices[i])),
                                    fontSize: 21,
                                    height: 1.7,
                                    color: c.quranText)),
                            onPick: _pick,
                            last: _i + 1 >= qs.length,
                            onNext: _next,
                          )),
                        ]);
                      }),
      ),
      ),
    );
  }
}
