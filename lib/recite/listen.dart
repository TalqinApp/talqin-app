// A reciter reading ayahs, one file after another (reciters.dart downloads them, the next while one plays), so many
// times over: the listen step of a memorization plan, and listening on the Quran page. The word being read is told as
// it goes ([word]), from the word times made with the files (the training repo's word_times.py); without them, each
// word gets its share of the ayah's time by its letters. The reader can pause, go to the ayah before or after, and
// choose the speed (kept for the next time). The ayahs are counted as the Mushaf being read counts them: in the
// Warsh 6236 one's (Kufan) count, an ayah is read from the reciter's files of the text's ayahs its words are in, each from
// its first word's time to the next word's (where it starts or ends inside one).
import 'dart:async';
import 'dart:math' show max, min;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../data/library.dart';
import '../data/reciters.dart';
import '../data/settings.dart';

final _letters = RegExp('[ء-يٱ]');

/// The speeds the reader can choose.
const reciterSpeeds = [1.0, 1.25, 1.5];

class ReciterPlayer extends ChangeNotifier {
  final AyahAudio audio;
  final Settings? settings; // where the speed is kept (none in some tests)
  AudioPlayer? _player;
  int _run = 0; // a new play or a stop ends the one before
  Completer<void>? _ended;
  Duration? _duration; // of the file playing

  bool loading = false, playing = false, paused = false;
  String? reciter;
  (int, int)? now; // the ayah playing: (sura, ayah); ayah 0 is the basmala
  int round = 0; // times played through
  Object? error; // AudioUnavailable: the files could not be had
  final ValueNotifier<int?> word = ValueNotifier(null); // the word being read (its index in the Quran)

  QuranIndex? _index;
  List<int> _words = const []; // the playing ayah's words
  List<double>? _starts; // when each starts (seconds), if known
  List<(int, double)>? _said; // every word said in the file, in order (a repeat too): (word, start), if known
  List<(int, int)> _ayahs = const []; // what is being played
  int _at = 0; // ...the one playing now
  int? _goTo; // the ayah to play next instead of the one after (the reader went back or on)
  Future<void>? _stopping; // ...the file playing stopped for it: the next one plays once that is done
  bool _free = false; // going back or on may leave the list (the Quran page: the surah's ayahs before and after)
  Duration? _until; // the part of the file playing ends here (the ayah ends inside it): stopped then

  ReciterPlayer(this.audio, [this.settings]);

  /// How the app makes its player (the tests set one that only says what it was asked to play).
  static ReciterPlayer Function(AyahAudio audio, Settings? settings) make = ReciterPlayer.new;

  /// Playing, or about to.
  bool get active => playing || loading;

  /// How fast the reciter reads (1, 1.25 or 1.5), as the reader last chose.
  double get speed => settings?.reciterSpeed ?? _speed;
  double _speed = 1;

  Future<void> setSpeed(double v) async {
    _speed = v;
    settings?.reciterSpeed = v;
    notifyListeners();
    await _player?.setPlaybackRate(v);
  }

  /// The next speed of [reciterSpeeds] (after the last, the first).
  Future<void> nextSpeed() {
    final i = reciterSpeeds.indexOf(speed);
    return setSpeed(reciterSpeeds[(i + 1) % reciterSpeeds.length]);
  }

  Future<AudioPlayer> _get() async {
    if (_player != null) return _player!;
    final p = AudioPlayer();
    await p.setAudioContext(AudioContext(
      android: const AudioContextAndroid(audioFocus: AndroidAudioFocus.gain),
      iOS: AudioContextIOS(category: AVAudioSessionCategory.playback),
    ));
    // in a browser a file played to its end lets go of its sound but keeps its address: the same file again (the next
    // ayah of the Warsh 6236 Mushaf's count in it, a long ayah's next part) from a place in it then waited for ever
    if (kIsWeb) await p.setReleaseMode(ReleaseMode.stop);
    p.onPlayerComplete.listen((_) => _end());
    p.onDurationChanged.listen((d) => _duration = d);
    p.onPositionChanged.listen(_onPosition); // every frame while playing
    await p.setPlaybackRate(speed); // kept for every file played after
    return _player = p;
  }

  /// [ayahs] (sura, ayah; ayah 0 the basmala) by [reciter], [times] times over; [onRound] after each time. [free]:
  /// the ayah before the first and after the last can be gone to (the Quran page; a lesson stays in its ayahs).
  /// [clip]: only these words of them (a lesson's part cut inside an ayah, at a pause). [start]: from the ayah at this
  /// place in [ayahs] (a round left there: on from it; the round counted at its end). [lead]: the first of [ayahs]
  /// played in the first round only (a lesson's basmala: heard once).
  Future<void> play({
    required QuranIndex index,
    required String riwayah,
    required String reciter,
    required List<(int, int)> ayahs,
    int times = 1,
    bool free = false,
    VoidCallback? onRound,
    (int, int)? clip,
    int start = 0,
    int lead = 0,
  }) async {
    final run = ++_run;
    await _player?.stop();
    if (ayahs.isEmpty) return;
    _index = index;
    _ayahs = [...ayahs];
    _at = start.clamp(0, ayahs.length - 1);
    _goTo = null;
    _free = free;
    final again = lead.clamp(0, ayahs.length - 1); // where each round after the first starts
    this.reciter = reciter;
    error = null;
    loading = playing = true;
    paused = false;
    round = 0;
    notifyListeners();
    final p = await _get();
    Object? failed;
    // on a phone, each ayah's file is downloaded once and kept; a browser fetches it (with the key Cloudflare asks of
    // Talqin's files: an address alone is refused) and plays it from memory (the browser caches the file)
    Future<Source?> fetch((int, int) a) async {
      try {
        if (kIsWeb) return BytesSource(await audio.webBytes(riwayah, reciter, a.$1, a.$2), mimeType: 'audio/mpeg');
        return DeviceFileSource((await audio.file(riwayah, reciter, a.$1, a.$2)).path);
      } on Object catch (e) {
        failed = e;
        return null;
      }
    }

    var fetched = ((0, 0), Future<Source?>.value()); // the next file, downloading while one plays
    Future<Source?> file((int, int) a) => fetched.$1 == a ? fetched.$2 : fetch(a);
    var r = 0;
    while (r < times && run == _run) {
      final a = _ayahs[_at];
      final pieces = clipped(index, piecesOf(index, a.$1, a.$2), clip);
      for (final (k, piece) in pieces.indexed) {
        final (sura, ayah, from, to) = piece;
        final f = await file((sura, ayah));
        if (run != _run) return;
        if (f == null) {
          error = failed is AudioUnavailable ? failed : AudioUnavailable(failed ?? 'no file');
          return _stopped();
        }
        final after = _at + 1 < _ayahs.length ? _ayahs[_at + 1] : (r + 1 < times ? _ayahs[again] : null);
        final next = k + 1 < pieces.length
            ? pieces[k + 1]
            : after == null
                ? null
                : clipped(index, piecesOf(index, after.$1, after.$2), clip).firstOrNull;
        if (next != null && (next.$1, next.$2) != (sura, ayah)) fetched = ((next.$1, next.$2), fetch((next.$1, next.$2)));
        final (starts, said) =
            await (audio.words(riwayah, reciter, sura), audio.sayings(riwayah, reciter, sura)).wait;
        if (run != _run) return;
        _words = wordsOf(index.text, sura, ayah);
        _starts = starts?[ayah];
        // the whole file played: the marker goes back with the reciter when they say words again
        _said = from == 0 && to == _words.length - 1 ? saidOf(index.text, sura, said?[ayah]) : null;
        _duration = null;
        _until = null;
        now = a;
        loading = false;
        word.value = _words.isEmpty ? null : _words[from];
        notifyListeners();
        // a part of the file: from its first word's time (a little before: its first sound), to the next word's
        Duration? at;
        if (from > 0 || to < _words.length - 1) {
          var times = _starts;
          if (times == null || times.length != _words.length) {
            await p.setSource(f); // no word times: each word its share of the file's time, by its letters
            _duration = await p.getDuration();
            if (run != _run) return;
            times = _starts = _shares();
          }
          Duration secs(double t) => Duration(milliseconds: (t * 1000).round());
          if (times != null) {
            if (from > 0) at = secs(max(0, times[from] - 0.1));
            if (to + 1 < times.length) _until = secs(times[to + 1]);
          }
        }
        _ended = Completer<void>();
        // (audioplayers: a stop still going on when a play starts would undo the play, leaving it silent)
        final stopping = _stopping;
        _stopping = null;
        if (stopping != null) await stopping;
        if (run != _run) return;
        try {
          // (Linux: a new file starts at 1x; only a seek gives it the speed chosen)
          final linux = !kIsWeb && defaultTargetPlatform == TargetPlatform.linux;
          await p.play(f, position: at ?? (linux && speed != 1 ? Duration.zero : null));
        } on Object catch (e) {
          if (run != _run) return;
          error = AudioUnavailable(e); // said, not silence that never ends
          return _stopped();
        }
        await _ended!.future;
        if (run != _run) return;
        if (_goTo != null) break;
      }
      final go = _goTo;
      _goTo = null;
      if (go != null) {
        _at = go;
        continue;
      }
      if (++_at < _ayahs.length) continue;
      _at = again;
      round = ++r;
      onRound?.call();
      notifyListeners();
    }
    if (run == _run) _stopped();
  }

  /// The files ayah [ayah] of [sura] in [index]'s count is read from, in order: each the text's ayah (sura, ayah) and
  /// the words of it read (from, to: their places in it); one whole file when [index] counts as the text does.
  static List<(int, int, int, int)> piecesOf(QuranIndex index, int sura, int ayah) {
    final text = index.text;
    if (!index.counted) return [(sura, ayah, 0, wordsOf(text, sura, ayah).length - 1)];
    final out = <(int, int, int, int)>[];
    final q = text.q;
    for (final w in wordsOf(index, sura, ayah)) {
      final a = (q.sura[w], q.ayah[w]);
      final first = text.firstWord(a.$1, a.$2) ?? w;
      if (out.isNotEmpty && (out.last.$1, out.last.$2) == a) {
        out.last = (a.$1, a.$2, out.last.$3, w - first);
      } else {
        out.add((a.$1, a.$2, w - first, w - first));
      }
    }
    return out;
  }

  /// [pieces] (piecesOf) with only the words [clip] (first and last word) has of them (null: all of them).
  static List<(int, int, int, int)> clipped(QuranIndex index, List<(int, int, int, int)> pieces, (int, int)? clip) {
    if (clip == null) return pieces;
    final text = index.text;
    return [
      for (final (sura, ayah, from, to) in pieces)
        if (text.firstWord(sura, ayah) case final w0?)
          if (max(from, clip.$1 - w0) <= min(to, clip.$2 - w0))
            (sura, ayah, max(from, clip.$1 - w0), min(to, clip.$2 - w0)),
    ];
  }

  /// Where in the ayahs played it is (their place in the list given): a round left there goes on from it.
  int get at => _at;

  /// [said] (an ayah's file's words said: (ayah, word from 1, start)) as (the word's place in [index], start); the
  /// ones not in [sura]'s text left out. Null when [said] is.
  static List<(int, double)>? saidOf(QuranIndex index, int sura, List<(int, int, double)>? said) {
    if (said == null) return null;
    final q = index.q;
    return [
      for (final (ayah, word, start) in said)
        if (index.firstWord(sura, ayah) case final first?)
          if (first + word - 1 case final w when w < index.length && q.sura[w] == sura && q.ayah[w] == ayah) (w, start),
    ];
  }

  /// The words of an ayah (ayah 0: the surah's basmala), in order.
  static List<int> wordsOf(QuranIndex index, int sura, int ayah) {
    final first = index.firstWord(sura, ayah);
    if (first == null) return const [];
    final q = index.q;
    return [for (var w = first; w < index.length && q.sura[w] == sura && q.ayah[w] == ayah; w++) w];
  }

  /// The surah's ayah before [a] (the basmala before ayah 1, if the surah has one), or null.
  (int, int)? _before((int, int) a) {
    final index = _index;
    if (index == null) return null;
    final (sura, ayah) = a;
    if (ayah > 1) return (sura, ayah - 1);
    if (ayah == 1 && index.firstWord(sura, 0) != null) return (sura, 0);
    return null;
  }

  /// The surah's ayah after [a], or null.
  (int, int)? _after((int, int) a) {
    final index = _index;
    if (index == null) return null;
    final (sura, ayah) = a;
    return ayah < index.ayahCount(sura) ? (sura, ayah + 1) : null;
  }

  /// There is an ayah to go back to, or on to.
  bool get canPrev => active && (_at > 0 || (_free && _ayahs.isNotEmpty && _before(_ayahs[_at]) != null));
  bool get canNext {
    if (!active || _ayahs.isEmpty) return false;
    var i = _at + 1; // past this ayah's repeats
    while (i < _ayahs.length && _ayahs[i] == _ayahs[_at]) {
      i++;
    }
    return i < _ayahs.length || (_free && _after(_ayahs[_at]) != null);
  }

  /// The first of the repeats of the ayah at [i] (a lesson can say each ayah a few times running).
  int _runStart(int i) {
    while (i > 0 && _ayahs[i - 1] == _ayahs[i]) {
      i--;
    }
    return i;
  }

  /// The ayah before, from its first repeat (a lesson: the first one again from its start, at the first).
  void prev() {
    if (!active || _ayahs.isEmpty) return;
    final start = _runStart(_at);
    if (start > 0) return _skipTo(_runStart(start - 1));
    final b = _free ? _before(_ayahs[_at]) : null;
    if (b != null) {
      _ayahs = [b, ..._ayahs];
      _at++;
      return _skipTo(0);
    }
    _skipTo(start); // again from its start (its first repeat)
  }

  /// The ayah after (past the repeats of this one).
  void next() {
    if (!canNext) return;
    var i = _at + 1;
    while (i < _ayahs.length && _ayahs[i] == _ayahs[_at]) {
      i++;
    }
    if (i >= _ayahs.length) {
      final after = _free ? _after(_ayahs[_at]) : null;
      if (after == null) return; // the lesson's last ayah: its repeats only
      _ayahs = [..._ayahs, after];
    }
    _skipTo(i);
  }

  void _skipTo(int i) {
    _goTo = i;
    paused = false; // going back or on plays
    final e = _ended;
    if (e != null && !e.isCompleted) {
      _stopping = _player?.stop();
      e.complete();
    }
    notifyListeners();
  }

  void _onPosition(Duration d) {
    final words = _words;
    if (words.isEmpty || !playing) return;
    final until = _until;
    if (until != null && d >= until) {
      // the ayah ends inside this file: on to the next
      _until = null;
      _stopping = _player?.stop();
      _end();
      return;
    }
    var starts = _starts;
    if (starts == null || starts.length != words.length) {
      starts = _starts = _shares();
      if (starts == null) return;
    }
    final t = d.inMilliseconds / 1000 + 0.05;
    final said = _said;
    if (said != null && said.isNotEmpty) {
      // the last word said by now (before the first one: the ayah's first word, as when it began)
      var k = -1;
      while (k + 1 < said.length && said[k + 1].$2 <= t) {
        k++;
      }
      final w = k < 0 ? words.first : said[k].$1;
      if (word.value != w) word.value = w;
      return;
    }
    var i = 0;
    while (i + 1 < starts.length && starts[i + 1] <= t) {
      i++;
    }
    if (word.value != words[i]) word.value = words[i];
  }

  /// No word times: when each word starts (seconds), by its share of the file's time by its letters (null: its length
  /// not known yet).
  List<double>? _shares() {
    final total = (_duration ?? Duration.zero).inMilliseconds / 1000;
    if (total <= 0) return null;
    final q = _index!.q;
    final n = [for (final w in _words) _letters.allMatches(q.text[w]).length.clamp(1, 99)];
    final all = n.fold(0, (a, b) => a + b);
    var at = 0.0;
    final starts = [for (final k in n) (at += k) - k];
    return [for (final s in starts) s / all * total * 0.92]; // the end of an ayah is mostly the last word's madd
  }

  void _end() {
    final e = _ended;
    if (e != null && !e.isCompleted) e.complete();
  }

  void _stopped() {
    playing = paused = loading = false;
    now = null;
    _words = const [];
    _said = null;
    _ayahs = const [];
    _goTo = null;
    _until = null;
    word.value = null;
    notifyListeners();
  }

  Future<void> pause() async {
    if (!playing || paused) return;
    await _player?.pause();
    paused = true;
    notifyListeners();
  }

  Future<void> resume() async {
    if (!paused) return;
    await _player?.resume();
    paused = false;
    notifyListeners();
  }

  Future<void> stop() async {
    _run++;
    _end();
    _ended = null;
    await _player?.stop();
    _stopped();
  }

  @override
  void dispose() {
    _run++;
    _player?.dispose();
    word.dispose();
    super.dispose();
  }
}
