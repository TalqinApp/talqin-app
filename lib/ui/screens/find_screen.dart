// The search: the surahs, to open one; typed, a surah's name, a page's number or an ayah's words (TypedSearch: spelled
// as people type, slips allowed), all coming up as they type. Or an ayah found by reciting it: the likely places come up
// as you recite, and the microphone stops by itself at a pause (a word or two may be all the reader is looking for).
// Every place written with the words heard is shown, in the Quran's order, and the reader opens the one they want. It
// listens only once the microphone is pressed: the recitation is the Quran page's until then (it may be under this one).
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

import '../../app.dart' show quranAddress;
import '../../data/typed_search.dart';
import '../../data/settings.dart';
import '../../data/surah_names.dart';
import '../../l10n/app_localizations.dart';
import '../../recite/recitation.dart';
import '../../services.dart';
import '../theme.dart';
import '../tour.dart';
import '../errors.dart';
import '../widgets/common.dart';
import '../widgets/mic_button.dart';
import '../mushaf/strip.dart';
import '../mushaf/mushaf_page.dart' show juzHizb;
import '../mic_choice.dart';

/// Arabic as people type it: no harakat, any alif the same, ta marbuta as ha, alif maqsura as ya.
String _plain(String s) => s
    .replaceAll(RegExp('[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640]'), '') // harakat, Quranic marks, tatweel
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll('ة', 'ه')
    .replaceAll('ى', 'ي')
    .replaceAll(RegExp(r"[\s'\-]"), '')
    .toLowerCase();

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
  final bool pick; // an ayah picked given back (context.pop) to the page that opened this one, not opened: no surahs
  final Mode? mode; // from a dashboard card: check mistakes or only follow; null: checking as the reader left it
  const FindScreen({super.key, this.pick = false, this.mode});

  @override
  State<FindScreen> createState() => _FindScreenState();
}

/// Nothing typed nor heard: the surahs listed, or the hizbs, or the juz (each opened at its start).
enum _Parts { surah, hizb, juz }

class _FindScreenState extends State<FindScreen> {
  late final Recitation r = context.talqin.recitation;
  _Parts _parts = _Parts.surah;
  Timer? _pause; // a phrase ended: the microphone stops when it fires
  int _pieces = 0, _said = 0;
  List<Candidate> _cands = const [];
  (String, (List<(int, int)>, bool))? _shown; // the places last worked out (and whether unsure), and from what
  // The places found at the reader's pause, kept: what the model writes in the quiet after it (a و, a vowel) or as
  // the microphone stops is not what they said, and must not replace them. Only their speaking again does.
  (List<(int, int)>, bool)? _kept;
  bool _spoke = false; // the reader spoke since the places were kept
  bool _cleared = false; // what the last recitation left (on another page) is gone: nothing of it is shown here
  // The recitation as the page under this one had it, before the microphone here was pressed: given back if the reader
  // leaves without opening a place
  (Mode, Marker)? _before;
  bool _opening = false; // a place opened: the Quran page there starts afresh

  /// The recitation is this page's: its microphone pressed (or a search's already).
  bool get _ours => _cleared || r.mode == Mode.find;
  final _typing = TextEditingController();
  Timer? _typed; // a letter typed: the search runs once the reader stops a moment
  List<TypedPlace>? _found; // the places of what is typed (null: nothing typed to look for)

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => r.addListener(_onChange));
  }

  /// A new search: nothing heard, nothing kept, nothing typed.
  Future<void> _start() async {
    if (!await chooseMic(context) || !mounted) return; // Bluetooth earbuds: which microphone
    if (!_cleared) {
      if (r.mode != Mode.find) _before = (r.mode, r.marker.value);
      r.clear();
      r.mode = Mode.find;
      _cleared = true;
    }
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
    setState(() {}); // the surahs and the page at once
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
    final before = _before;
    if (before != null && !_opening) _giveBack(r, before);
    super.dispose();
  }

  /// Left without opening a place: the page under this one gets its recitation back as it was (once this one's stopped).
  static Future<void> _giveBack(Recitation r, (Mode, Marker) before) async {
    for (var i = 0; i < 30 && r.busy; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    if (r.busy || r.mode != Mode.find) return; // another page took it
    r.clear();
    r.mode = before.$1;
    r.marker.value = before.$2;
  }

  /// No longer typing nor looking at what was heard: the surahs again.
  void _reset() {
    _typing.clear();
    _type('');
    if (r.status == Status.idle && _ours) {
      r.clear();
      _pieces = _said = 0;
      _cands = const [];
      _kept = null;
      _shown = null;
    }
    setState(() {});
  }

  void _onChange() {
    if (!mounted) return;
    final pieces = r.pieces.length, said = r.said.length;
    // a basmala alone (a surah's start) is not a phrase to stop at: the reader goes on with the surah's first ayah
    // other places heard (the same ones sent again in a new list are not more speech: the pause still counts)
    final newPlaces = !identical(r.candidates, _cands) && !_samePlaces(r.candidates, _cands);
    final phrase = pieces > _pieces && !_basmalaOnly(), more = said > _said || newPlaces;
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
    } else if (more) {
      _pause?.cancel(); // the reader goes on
    }
    _pieces = pieces;
    _said = said;
    _cands = r.candidates;
    setState(() {});
  }

  static bool _samePlaces(List<Candidate> a, List<Candidate> b) =>
      a.length == b.length && [for (var i = 0; i < a.length; i++) a[i].w0 == b[i].w0 && a[i].w1 == b[i].w1].every((x) => x);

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
  /// [mark]: an ayah found (boxed); else a surah from its first ayah, or a page.
  Future<void> _open(int w, {bool mark = true}) async {
    if (r.started) await r.stop();
    for (var i = 0; i < 20 && r.busy; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    if (!mounted) return;
    if (widget.pick) return context.pop(w);
    final mode = widget.mode;
    if (mode != null) {
      context.talqin.settings.checkMistakes = mode == Mode.memorize; // the card chosen
    } else {
      context.talqin.checkAsTimeAllows();
    }
    _opening = true;
    context.go(quranAddress(word: w, mark: mark));
  }

  /// What is typed, as a page's number and as surahs' names or numbers (none when an ayah is picked); a juz's and a
  /// hizb's: [_juzHizb].
  (int?, List<int>) _surahs(String typed) {
    final index = context.talqin.library.index!;
    if (widget.pick) return (null, const []);
    final q = _plain(typed.replaceAllMapped(RegExp('[٠-٩]'), (m) => '${m[0]!.codeUnitAt(0) - 0x660}'));
    final n = int.tryParse(q);
    final page = n != null && n >= 1 && n <= index.pageCount ? n : null; // a number: that page too
    return (
      page,
      [
        for (var s = 1; s <= index.surahCount; s++)
          if (q.isEmpty ||
              '$s' == q ||
              _plain(index.surahName(s)).contains(q) ||
              _plain(surahNameIn('en', s) ?? '').contains(q))
            s
      ]
    );
  }

  /// What is typed as a juz's and a hizb's number: a number alone, both; «جزء 5», «حزب 12» (juz, hizb), that one.
  (int?, int?) _juzHizb(String typed) {
    if (widget.pick) return (null, null);
    final q = _plain(typed.replaceAllMapped(RegExp('[٠-٩]'), (m) => '${m[0]!.codeUnitAt(0) - 0x660}'));
    final m = RegExp(r'^(ال)?(جزء|حزب|juz|hizb)?(\d+)$').firstMatch(q);
    if (m == null) return (null, null);
    final n = int.parse(m[3]!), named = m[2];
    return (
      named != 'حزب' && named != 'hizb' && n >= 1 && n <= 30 ? n : null,
      named != 'جزء' && named != 'juz' && n >= 1 && n <= 60 ? n : null,
    );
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
    final typed = _typing.text.trim();
    final found = typed.isEmpty ? null : _found ?? const <TypedPlace>[];
    final index = context.talqin.library.index!;
    final (page, surahs) = _surahs(typed);
    final (juz, hizb) = _juzHizb(typed);
    final juzAt = juz == null ? -1 : index.juzEnds.$1[juz - 1], hizbAt = hizb == null ? -1 : index.hizbFirsts[hizb - 1];
    // after a pause, the places kept then (until the reader speaks again); while they speak, as heard so far
    final (heard, unsure) = typed.isNotEmpty || !_ours
        ? (const <(int, int)>[], false)
        : _kept != null && !_spoke
            ? _kept!
            : _places();
    final busy = _ours && r.status != Status.idle; // (the page under this one does not recite while it is shown)
    // stopped with nothing clear: the reader is told so
    final none = typed.isEmpty && _ours && !busy && heard.isEmpty && r.pieces.isNotEmpty && e == null;
    final typedNone = typed.isNotEmpty && page == null && juzAt < 0 && hizbAt < 0 && surahs.isEmpty && found != null && found.isEmpty &&
        typedLetters(typed).length >= typedLeast;
    Widget placeCard(int w0, int w1) => Padding(
          key: ValueKey(w0),
          padding: const EdgeInsets.only(bottom: 10),
          child: _PlaceCard(w0: w0, w1: w1, onTap: () => _open(w0)),
        );
    Widget surahRow(int sura) => _SurahRow(
          sura: sura,
          onTap: () => _open(index.startWord(sura, 1) ?? index.firstWord(sura, 1)!, mark: false), // from its first ayah
        );
    Widget placesHead(int n) => Padding(
          padding: const EdgeInsets.only(top: 6, bottom: 10, left: 4, right: 4),
          child: Text(t.findPlaces(n), style: TextStyle(color: c.soft, fontSize: 13.5)),
        );
    // typed: the page, the surahs, then the ayahs; heard: the places; reciting, nothing heard yet: what to do; else the
    // surahs (an ayah to pick: what to do)
    final List<Widget Function()>? items = typed.isNotEmpty
        ? [
            if (page != null)
              () => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: _PageRow(page: page, onTap: () => _open(index.pageFirst[page - 1], mark: false)),
                  ),
            if (juzAt >= 0) () => _PartRow(n: juz!, title: t.juzN(juz), word: juzAt, onTap: () => _open(juzAt, mark: false)),
            if (hizbAt >= 0)
              () => _PartRow(n: hizb!, title: t.hizbN(hizb), word: hizbAt, onTap: () => _open(hizbAt, mark: false)),
            for (final sura in surahs) () => surahRow(sura),
            if (found != null && found.isNotEmpty) () => placesHead(found.length),
            for (final p in found ?? const <TypedPlace>[]) () => placeCard(p.w0, p.w1),
          ]
        : heard.isNotEmpty
            ? [() => placesHead(heard.length), for (final (w0, w1) in heard) () => placeCard(w0, w1)]
            : busy || widget.pick
                ? null
                : switch (_parts) {
                    _Parts.surah => [for (final sura in surahs) () => surahRow(sura)],
                    _Parts.hizb => [
                        for (final (i, w) in index.hizbFirsts.indexed)
                          () => _PartRow(n: i + 1, title: t.hizbN(i + 1), word: w, onTap: () => _open(w, mark: false)),
                      ],
                    _Parts.juz => [
                        for (final (i, w) in index.juzEnds.$1.indexed)
                          if (w >= 0)
                            () => _PartRow(n: i + 1, title: t.juzN(i + 1), word: w, onTap: () => _open(w, mark: false)),
                      ],
                  };
    final prompt = items == null;
    final lists = !prompt && typed.isEmpty && heard.isEmpty; // the surahs, hizbs or juz: their tabs over them
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && r.busy) r.stop();
      },
      // its walk: reciting to find, or typing
      child: PageTour(
        id: 'search',
        steps: _tour,
        child: Backdrop(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: widget.mode != null
                ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(t.startTitle),
                    Text(widget.mode == Mode.memorize ? t.modeMemorizeTitle : t.modeFollowTitle,
                        style: TextStyle(fontSize: 12.5, color: c.soft, fontWeight: FontWeight.w400)),
                  ])
                : Text(widget.pick ? t.modeFindTitle : t.searchTitle),
            actions: const [HomeButton()],
          ),
          body: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TourSpot('search.type', child: TextField(
                controller: _typing,
                onChanged: _type,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: widget.pick ? t.findTypeHint : t.searchAllHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  // what is typed, or what was heard: gone (the surahs again)
                  suffixIcon: typed.isEmpty && (heard.isEmpty || busy)
                      ? null
                      : IconButton(
                          tooltip: MaterialLocalizations.of(context).clearButtonTooltip,
                          icon: const Icon(Icons.close_rounded),
                          onPressed: typed.isNotEmpty
                              ? () {
                                  _typing.clear();
                                  _type('');
                                }
                              : _reset,
                        ),
                ),
              )),
            ),
            if (lists)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<_Parts>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(value: _Parts.surah, label: Text(t.findSurahs)),
                      ButtonSegment(value: _Parts.hizb, label: Text(t.findHizbs)),
                      ButtonSegment(value: _Parts.juz, label: Text(t.findJuzs)),
                    ],
                    selected: {_parts},
                    onSelectionChanged: (v) => setState(() => _parts = v.first),
                  ),
                ),
              ),
            if (e != null && typed.isEmpty && _ours)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Note(
                  kind: e is QuietStop ? NoteKind.info : NoteKind.danger, // stopped by itself: not a fault
                  icon: e is QuietStop ? Icons.mic_off_rounded : null,
                  onClose: e is QuietStop ? r.dismissError : null,
                  child: Text(errorText(context, e, Mode.find)),
                ),
              ),
            if (typedNone)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Note(kind: NoteKind.info, icon: Icons.search_off_rounded, child: Text(t.findTypedNone)),
              ),
            if (none)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Note(kind: NoteKind.info, icon: Icons.search_off_rounded, child: Text(t.findNone)),
              ),
            if (unsure && !busy && typed.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Note(kind: NoteKind.warn, icon: Icons.hearing_rounded, child: Text(t.findUnsure)),
              ),
            Expanded(
              child: prompt
                  ? _Prompt(
                      key: ValueKey(r.status == Status.mic),
                      listening: r.status == Status.mic,
                      heard: r.said.isNotEmpty || r.candidates.isNotEmpty || r.pieces.isNotEmpty)
                  : typed.isEmpty && heard.isEmpty
                  // the surahs: plainly scrolled (rows all the same)
                  ? ListView.builder(
                      key: ValueKey(_parts), // each list from its top
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      itemCount: items.length,
                      itemBuilder: (context, i) => items[i](),
                    )
                  // an arrow while more are below
                  : MoreBelow(
                      key: ValueKey(typed.isNotEmpty ? 'typed' : 'places'),
                      end: 16,
                      builder: (scroll) => ListView.builder(
                        controller: scroll,
                        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: EdgeInsets.fromLTRB(typed.isEmpty ? 16 : 12, 4, typed.isEmpty ? 16 : 12, 16),
                        itemCount: items.length,
                        itemBuilder: (context, i) => items[i](),
                      ),
                    ),
            ),
            // the microphone: smaller once places are shown (they get the room)
            Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 8, top: 2),
              child: TourSpot('search.mic', child: VoiceRings(
                voice: r.voice,
                on: listening,
                size: prompt ? 72 : 58,
                child: MicButton(
                  state: mic,
                  size: prompt ? 72 : 58,
                  tooltip: listening ? t.stop : t.startReciting,
                  onPressed: r.status == Status.idle
                      ? _start
                      : r.status == Status.mic || r.status == Status.connecting // stops as it opens too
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
      TourStep('search.type', t.tourSearchType, t.tourSearchTypeText),
      TourStep('search.mic', t.tourFindMic, t.tourFindMicText),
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

/// A place: its surah and ayah, and its ayah (or ayahs) as the Warsh 6236 Mushaf prints them, the words heard on a green
/// band (a long ayah scrolled inside its box, opened at them).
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
    while (inAyah(from - 1, ayah)) {
      from--;
    }
    while (inAyah(to + 1, ayahEnd)) {
      to++;
    }
    final where = ayahEnd != ayah ? t.ayahRange(ayah, ayahEnd) : t.ayahN(ayah);
    return SoftCard(
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('${t.surahName(context.surahName(sura))} · $where',
            style: TextStyle(fontWeight: FontWeight.w700, color: c.primaryText)),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: QuranStrip(
            from: from,
            to: to,
            tints: {for (var w = w0; w <= w1; w++) w: stripGreen},
            lines: 4,
            focus: w0,
          ),
        ),
      ]),
    );
  }
}

/// A page by its number: the surahs on it and its juz and hizb.
class _PageRow extends StatelessWidget {
  final int page;
  final VoidCallback onTap;
  const _PageRow({required this.page, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final index = context.talqin.library.index!;
    final first = index.pageFirst[page - 1], last = index.pageLast[page - 1];
    final suras = {for (var w = first; w <= last; w++) index.q.sura[w]};
    return SoftCard(
      onTap: onTap,
      borderColor: c.primary.withValues(alpha: 0.35),
      child: Row(children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(14)),
          child: Icon(Icons.auto_stories_rounded, color: c.primary, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.goToPage(page), style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: c.text)),
            const SizedBox(height: 2),
            Text('${suras.map(context.surahName).join(' · ')} · ${juzHizb(t, index, first)}',
                maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: c.soft)),
          ]),
        ),
        Icon(Icons.chevron_right_rounded, color: c.faint),
      ]),
    );
  }
}

/// A hizb or a juz: its number, and where it starts (its surah, ayah and page in the Mushaf being read).
class _PartRow extends StatelessWidget {
  final int n, word;
  final String title;
  final VoidCallback onTap;
  const _PartRow({required this.n, required this.title, required this.word, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    final index = s.library.index!;
    final q = (s.mushafs.reading ?? index).q; // its ayah as the Mushaf being read counts it
    final ayah = max(1, q.ayah[word]); // a basmala: its surah's first ayah
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        child: Row(children: [
          NumberBadge(n, size: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: c.text, height: 1.35)),
              Text('${context.surahName(q.sura[word])} · ${t.ayahN(ayah)} · ${t.pageN(index.pageOf(word))}',
                  style: TextStyle(fontSize: 12.5, color: c.soft)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _SurahRow extends StatelessWidget {
  final int sura;
  final VoidCallback onTap;
  const _SurahRow({required this.sura, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final index = context.talqin.library.index!;
    final arabic = index.surahName(sura);
    final name = context.surahName(sura);
    final page = index.pageOf(index.firstWord(sura, 1)!); // the Mushaf being read's page
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        child: Row(children: [
          NumberBadge(sura, size: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: c.text, height: 1.35)),
              // its ayat as the Mushaf being read counts them (the Warsh 6236 Mushaf's Kufan count)
              Text('${t.ayahCount((context.talqin.mushafs.reading ?? index).ayahCount(sura))} · ${t.pageN(page)}',
                  style: TextStyle(fontSize: 12.5, color: c.soft)),
            ]),
          ),
          if (name != arabic)
            Text(arabic, textDirection: TextDirection.rtl, style: TextStyle(fontSize: 15, color: c.primaryText, fontWeight: FontWeight.w700)),
        ]),
      ),
    );
  }
}
