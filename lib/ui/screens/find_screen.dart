// Find an ayah by reciting it: the likely places come up as you recite, and the microphone stops by itself at a pause
// (a word or two may be all the reader is looking for). Every place written with the words heard is shown, in the
// Quran's order, and the reader opens the one they want. It listens only once the microphone is pressed.
// Or by typing its words (TypedSearch): spelled as people type, slips allowed; the places come up as they type.
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

import '../../app.dart' show quranAddress;
import '../../data/typed_search.dart';
import '../../data/settings.dart';
import '../../l10n/app_localizations.dart';
import '../../recite/recitation.dart';
import '../../services.dart';
import '../theme.dart';
import '../tour.dart';
import '../errors.dart';
import '../widgets/common.dart';
import '../widgets/mic_button.dart';

/// A phrase ended (the reader paused): the microphone stops this long after, unless they go on; longer when what was
/// heard does not fit well yet (letters said one by one, ألف... لام... ميم, a word cut short).
const _stopAfter = Duration(milliseconds: 800), _stopUnsure = Duration(milliseconds: 1600), _sure = 0.8;

/// Places the words heard fit less well than this are not shown (noise), nor those well below the best (heard wrong).
/// Low: a surah's opening letters, long and drawn out, are heard loosely (الف لام ميم fits at about 0.6).
const _minScore = 0.5, _belowBest = 0.1;

/// Below this the best place is not sure (a word or two said quickly is often heard wrong): only the places as good as
/// it are shown, and the reader is told.
const _sureScore = 0.85;

class FindScreen extends StatefulWidget {
  const FindScreen({super.key});

  @override
  State<FindScreen> createState() => _FindScreenState();
}

class _FindScreenState extends State<FindScreen> {
  late final Recitation r = context.talqin.recitation;
  Timer? _pause; // a phrase ended: the microphone stops when it fires
  int _pieces = 0, _said = 0;
  List<Candidate> _cands = const [];
  (String, (List<(int, int)>, bool))? _shown; // the places last worked out (and whether unsure), and from what
  // The places found at the reader's pause, kept: what the model writes in the quiet after it (a و, a vowel) or as
  // the microphone stops is not what they said, and must not replace them. Only their speaking again does.
  (List<(int, int)>, bool)? _kept;
  bool _spoke = false; // the reader spoke since the places were kept
  bool _cleared = false; // what the last recitation left (on another page) is gone: nothing of it is shown here
  final _typing = TextEditingController();
  Timer? _typed; // a letter typed: the search runs once the reader stops a moment
  List<TypedPlace>? _found; // the places of what is typed (null: nothing typed to look for)

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      r.addListener(_onChange);
      r.clear();
      r.mode = Mode.find;
      _cleared = true;
      if (mounted) setState(() {});
    });
  }

  /// A new search: nothing heard, nothing kept, nothing typed.
  void _start() {
    _typed?.cancel();
    _typing.clear();
    _found = null;
    FocusManager.instance.primaryFocus?.unfocus();
    _pieces = _said = 0;
    _cands = const [];
    _kept = null;
    _spoke = false;
    r.start(null, Mode.find);
  }

  /// The reader types: the microphone stops, and the places of what they typed come up as they go.
  void _type(String text) {
    if (r.status == Status.mic) r.stop();
    _typed?.cancel();
    if (typedLetters(text).length < typedLeast) {
      setState(() => _found = null);
      return;
    }
    _typed = Timer(const Duration(milliseconds: 150), () {
      if (!mounted) return;
      final index = context.talqin.mushafs.reading ?? context.talqin.library.index!;
      setState(() => _found = TypedSearch.of(index.q).find(_typing.text));
    });
  }

  @override
  void dispose() {
    _typed?.cancel();
    _typing.dispose();
    _pause?.cancel();
    r.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    if (!mounted) return;
    final pieces = r.pieces.length, said = r.said.length;
    // a basmala alone (a surah's start) is not a phrase to stop at: the reader goes on with the surah's first ayah
    final phrase = pieces > _pieces && !_basmalaOnly(), more = said > _said || !identical(r.candidates, _cands);
    if (r.status == Status.mic && more && !phrase) _spoke = true; // the reader speaks (again)
    if (phrase && (_kept == null || _spoke)) {
      // a phrase they said ended: its places kept (a bit of noise after it is not a phrase they said)
      _kept = _places();
      _spoke = false;
    }
    if (r.status != Status.mic) {
      _pause?.cancel();
    } else if (phrase) {
      // a pause after a phrase: stop soon, the places found are shown
      _pause?.cancel();
      final best = r.found != null ? 1.0 : _heard().fold(0.0, (double b, c) => max(b, c.$2.score));
      _pause = Timer(best >= _sure ? _stopAfter : _stopUnsure, () {
        if (mounted && r.status == Status.mic) r.stop();
      });
    } else if (said > _said || !identical(r.candidates, _cands)) {
      _pause?.cancel(); // the reader goes on
    }
    _pieces = pieces;
    _said = said;
    _cands = r.candidates;
    setState(() {});
  }

  /// Candidate [c] is only a basmala: not a place (written the same, it would be shown as An-Naml 30).
  bool _basmala(Candidate c) {
    final ayah = context.talqin.library.index!.q.ayah; // the text's: any basmala (the Fatiha's too) is no place
    for (var w = c.w0; w <= c.w1; w++) {
      if (ayah[w] != 0) return false;
    }
    return true;
  }

  /// The places heard (with their order), without a basmala alone.
  List<(int, Candidate)> _heard() => [for (final (i, c) in r.candidates.indexed) if (!_basmala(c)) (i, c)];

  /// All that is heard so far is a basmala.
  bool _basmalaOnly() => r.found == null && r.candidates.isNotEmpty && r.candidates.every(_basmala);

  /// The places to show: where the words heard were found (a clear place, else the likely ones near the best, none
  /// heard poorly; unsure, only those as good as the best), the best first and a surah's opening letters before other
  /// words as good, each with every other place written the same, in the Quran's order. And whether it is unsure.
  (List<(int, int)>, bool) _places() {
    final index = (context.talqin.mushafs.reading ?? context.talqin.library.index!);
    final bases = <(int, int)>[];
    var unsure = false;
    final found = r.found;
    if (found != null) {
      final heard = [for (final w in r.said) if (w >= found) w];
      bases.add((found, heard.isEmpty ? found : heard.reduce(max)));
    } else if (_heard().isNotEmpty) {
      final heard = _heard();
      final best = heard.map((e) => e.$2.score).reduce(max);
      unsure = best < _sureScore;
      final near = unsure ? 0.001 : _belowBest;
      final cands = [
        for (final (i, c) in heard)
          if (c.score >= _minScore && c.score >= best - near) (i, c),
      ]..sort((a, b) {
          final s = b.$2.score.compareTo(a.$2.score);
          if (s != 0) return s;
          final o = (index.opening(b.$2.w0) ? 1 : 0) - (index.opening(a.$2.w0) ? 1 : 0);
          return o != 0 ? o : a.$1 - b.$1;
        });
      bases.addAll([for (final (_, c) in cands) (c.w0, c.w1)]);
      unsure = unsure && bases.isNotEmpty;
    }
    final key = '$unsure ${bases.join()}';
    if (_shown?.$1 == key) return _shown!.$2;
    final taken = <int>{};
    final out = <(int, int)>[];
    for (final (w0, w1) in bases) {
      for (final w in index.sameWords(w0, w1)) {
        final p = (w, w + w1 - w0);
        if (taken.contains(p.$1) || taken.contains(p.$2)) continue; // the same place, found twice
        taken.addAll([for (var x = p.$1; x <= p.$2; x++) x]);
        out.add(p);
      }
    }
    _shown = (key, (out, unsure));
    return (out, unsure);
  }

  /// A place picked: the search ended first (the Quran page starts afresh there), then the page opens there, its ayah
  /// boxed and in view (mistakes checked as the reader left it, if the plan has it).
  Future<void> _open(int w) async {
    if (r.started) await r.stop();
    for (var i = 0; i < 20 && r.busy; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    if (!mounted) return;
    context.talqin.checkAsTimeAllows();
    context.go(quranAddress(word: w, mark: true));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final listening = r.status == Status.mic;
    final mic = switch (r.status) {
      Status.idle => MicState.idle,
      Status.connecting => MicState.connecting,
      Status.mic => MicState.listening,
      Status.finishing => MicState.finishing,
    };
    final e = r.error;
    final found = _found;
    // what is typed; else after a pause, the places kept then (until the reader speaks again); while they speak, as
    // heard so far
    final (places, unsure) = found != null
        ? ([for (final p in found) (p.w0, p.w1)], false)
        : !_cleared
            ? (const <(int, int)>[], false)
            : _kept != null && !_spoke
                ? _kept!
                : _places();
    // stopped with nothing clear: the reader is told so
    final none = found == null && _cleared && r.status == Status.idle && places.isEmpty && r.pieces.isNotEmpty && e == null;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && r.busy) r.stop();
      },
      // its walk: reciting to find, or typing
      child: PageTour(
        id: 'find',
        steps: _tour,
        child: Backdrop(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(title: Text(t.modeFindTitle), actions: const [HomeButton()]),
          body: Column(children: [
            // or typed
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TourSpot('find.type', child: TextField(
                controller: _typing,
                onChanged: _type,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: t.findTypeHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _typing.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: MaterialLocalizations.of(context).clearButtonTooltip,
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _typing.clear();
                            _type('');
                          },
                        ),
                ),
              )),
            ),
            if (e != null && found == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Note(
                  kind: e is QuietStop ? NoteKind.info : NoteKind.danger, // stopped by itself: not a fault
                  icon: e is QuietStop ? Icons.mic_off_rounded : null,
                  onClose: e is QuietStop ? r.dismissError : null,
                  child: Text(errorText(context, e, Mode.find)),
                ),
              ),
            if (found != null && found.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Note(kind: NoteKind.info, icon: Icons.search_off_rounded, child: Text(t.findTypedNone)),
              ),
            if (none)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Note(kind: NoteKind.info, icon: Icons.search_off_rounded, child: Text(t.findNone)),
              ),
            if (unsure && r.status == Status.idle && found == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Note(kind: NoteKind.warn, icon: Icons.hearing_rounded, child: Text(t.findUnsure)),
              ),
            Expanded(
              child: places.isEmpty
                  ? _Prompt(
                      key: ValueKey(listening),
                      listening: listening && found == null,
                      heard: r.said.isNotEmpty || r.candidates.isNotEmpty || r.pieces.isNotEmpty)
                  // the places found: an arrow while more are below
                  : MoreBelow(
                      key: ValueKey(found == null ? 'places' : 'typed'),
                      end: 16,
                      builder: (scroll) => ListView.builder(
                        controller: scroll,
                        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                        itemCount: places.length + 1,
                        itemBuilder: (context, i) => i == 0
                            ? Padding(
                                padding: const EdgeInsets.only(bottom: 10, left: 4, right: 4),
                                child: Text(t.findPlaces(places.length), style: TextStyle(color: c.soft, fontSize: 13.5)),
                              )
                            : Padding(
                                key: ValueKey(places[i - 1].$1),
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _PlaceCard(
                                    w0: places[i - 1].$1, w1: places[i - 1].$2, onTap: () => _open(places[i - 1].$1)),
                              ),
                        ),
                    ),
            ),
            // the microphone: smaller once places are shown (they get the room)
            Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 8, top: 2),
              child: TourSpot('find.mic', child: VoiceRings(
                voice: r.voice,
                on: listening,
                size: places.isEmpty ? 72 : 58,
                child: MicButton(
                  state: mic,
                  size: places.isEmpty ? 72 : 58,
                  tooltip: listening ? t.stop : t.startReciting,
                  onPressed: r.status == Status.idle
                      ? _start
                      : r.status == Status.mic
                          ? r.stop
                          : null,
                ),
              )),
            ),
          ]),
        ),
      ),
      ),
    );
  }

  /// The walk: reciting to find, typing.
  List<TourStep> _tour(BuildContext context) {
    final t = AppLocalizations.of(context);
    return [
      TourStep('find.mic', t.tourFindMic, t.tourFindMicText),
      TourStep('find.type', t.tourFindType, t.tourFindTypeText),
    ];
  }
}

/// Before a place is shown: what to do; listening, a search moving (it is at work), and once words are heard, that the
/// ayah is being looked for.
class _Prompt extends StatelessWidget {
  final bool listening, heard;
  const _Prompt({super.key, required this.listening, this.heard = false});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 86,
            height: 86,
            decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(28)),
            child: listening
                ? _Scanning(color: c.primary)
                : Icon(Icons.manage_search_rounded, size: 42, color: c.primary),
          ),
          const SizedBox(height: 22),
          Text(listening ? (heard ? t.findSearching : t.findListening) : t.findPrompt,
              textAlign: TextAlign.center, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.text, height: 1.6)),
          const SizedBox(height: 8),
          Text(t.modeFindHelp, textAlign: TextAlign.center, style: TextStyle(fontSize: 13.5, color: c.soft, height: 1.7)),
        ]),
      ),
    );
  }
}

/// A magnifier going round over lines, as through the pages: at work while listening (drawn apart; still when the
/// phone asks for less motion). Gone once a place is shown.
class _Scanning extends StatefulWidget {
  final Color color;
  const _Scanning({required this.color});

  @override
  State<_Scanning> createState() => _ScanningState();
}

class _ScanningState extends State<_Scanning> with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.disableAnimationsOf(context) ? _t.stop() : _t.repeat();
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.color;
    Widget line(double w) => Container(
        width: w, height: 4, margin: const EdgeInsets.symmetric(vertical: 3.5), decoration: BoxDecoration(
            color: c.withValues(alpha: 0.28), borderRadius: BorderRadius.circular(2)));
    return RepaintBoundary(
      child: Stack(alignment: Alignment.center, children: [
        Column(mainAxisSize: MainAxisSize.min, children: [line(44), line(36), line(44), line(28)]),
        AnimatedBuilder(
          animation: _t,
          builder: (context, child) {
            final a = _t.value * 2 * pi;
            return Transform.translate(offset: Offset(10 * cos(a), 7 * sin(a)), child: child);
          },
          child: Icon(Icons.search_rounded, size: 34, color: c),
        ),
      ]),
    );
  }
}

/// A place: its surah and ayah, and its words among those around them in the ayah, the words heard in green.
class _PlaceCard extends StatelessWidget {
  final int w0, w1;
  final VoidCallback onTap;
  const _PlaceCard({required this.w0, required this.w1, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final q = (context.talqin.mushafs.reading ?? context.talqin.library.index!).q;
    final sura = q.sura[w0], ayah = q.ayah[w0], ayahEnd = q.ayah[w1];
    bool inAyah(int w, int a) => w >= 0 && w < q.length && q.sura[w] == sura && q.ayah[w] == a;
    var from = w0, to = w1;
    while (from > w0 - 4 && inAyah(from - 1, ayah)) {
      from--;
    }
    while (to < w1 + 10 && inAyah(to + 1, ayahEnd)) {
      to++;
    }
    final where = ayahEnd != ayah ? t.ayahRange(ayah, ayahEnd) : t.ayahN(ayah);
    return SoftCard(
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('${t.surahName(context.surahName(sura))} · $where',
            style: TextStyle(fontWeight: FontWeight.w700, color: c.primaryText)),
        const SizedBox(height: 4),
        Text.rich(
          TextSpan(children: [
            if (inAyah(from - 1, ayah)) const TextSpan(text: '… '),
            for (var w = from; w <= to; w++)
              TextSpan(
                  text: w < to ? '${q.text[w]} ' : q.text[w],
                  style: w >= w0 && w <= w1 ? TextStyle(color: c.primary) : null),
            if (inAyah(to + 1, ayahEnd)) const TextSpan(text: ' …'),
          ]),
          textDirection: TextDirection.rtl,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontFamily: quranFont, fontSize: 25, height: 2, color: c.quranText),
        ),
      ]),
    );
  }
}
