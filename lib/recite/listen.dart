// A reciter reading ayahs, one file after another (reciters.dart downloads them, the next while one plays), so many
// times over: the listen step of a memorization plan, and listening on the Quran page. The word being read is told as
// it goes ([word]), from the word times made with the files (the training repo's word_times.py); without them, each
// word gets its share of the ayah's time by its letters. The reader can pause, go to the ayah before or after, and
// choose the speed (kept for the next time).
import 'dart:async';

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
  List<(int, int)> _ayahs = const []; // what is being played
  int _at = 0; // ...the one playing now
  int? _goTo; // the ayah to play next instead of the one after (the reader went back or on)
  Future<void>? _stopping; // ...the file playing stopped for it: the next one plays once that is done
  bool _free = false; // going back or on may leave the list (the Quran page: the surah's ayahs before and after)

  ReciterPlayer(this.audio, [this.settings]);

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
    p.onPlayerComplete.listen((_) => _end());
    p.onDurationChanged.listen((d) => _duration = d);
    p.onPositionChanged.listen(_onPosition); // every frame while playing
    await p.setPlaybackRate(speed); // kept for every file played after
    return _player = p;
  }

  /// [ayahs] (sura, ayah; ayah 0 the basmala) by [reciter], [times] times over; [onRound] after each time. [free]:
  /// the ayah before the first and after the last can be gone to (the Quran page; a lesson stays in its ayahs).
  Future<void> play({
    required QuranIndex index,
    required String riwayah,
    required String reciter,
    required List<(int, int)> ayahs,
    int times = 1,
    bool free = false,
    VoidCallback? onRound,
  }) async {
    final run = ++_run;
    await _player?.stop();
    if (ayahs.isEmpty) return;
    _index = index;
    _ayahs = [...ayahs];
    _at = 0;
    _goTo = null;
    _free = free;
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

    var fetched = (_ayahs.first, fetch(_ayahs.first)); // the next file, downloading while one plays
    var r = 0;
    while (r < times && run == _run) {
      final a = _ayahs[_at];
      final (sura, ayah) = a;
      final f = await (fetched.$1 == a ? fetched.$2 : fetch(a));
      if (run != _run) return;
      if (f == null) {
        error = failed is AudioUnavailable ? failed : AudioUnavailable(failed ?? 'no file');
        return _stopped();
      }
      final more = _at + 1 < _ayahs.length ? _ayahs[_at + 1] : (r + 1 < times ? _ayahs.first : null);
      if (more != null) fetched = (more, fetch(more));
      final starts = await audio.words(riwayah, reciter, sura);
      if (run != _run) return;
      _words = wordsOf(index, sura, ayah);
      _starts = starts?[ayah];
      _duration = null;
      now = (sura, ayah);
      loading = false;
      word.value = _words.firstOrNull;
      notifyListeners();
      _ended = Completer<void>();
      // (audioplayers: a stop still going on when a play starts would undo the play, leaving it silent)
      final stopping = _stopping;
      _stopping = null;
      if (stopping != null) await stopping;
      if (run != _run) return;
      await p.play(f);
      await _ended!.future;
      if (run != _run) return;
      final go = _goTo;
      _goTo = null;
      if (go != null) {
        _at = go;
        continue;
      }
      if (++_at < _ayahs.length) continue;
      _at = 0;
      round = ++r;
      onRound?.call();
      notifyListeners();
    }
    if (run == _run) _stopped();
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
    var starts = _starts;
    if (starts == null || starts.length != words.length) {
      // no word times: each word its share of the ayah's time, by its letters
      final total = (_duration ?? Duration.zero).inMilliseconds / 1000;
      if (total <= 0) return;
      final q = _index!.q;
      final n = [for (final w in words) _letters.allMatches(q.text[w]).length.clamp(1, 99)];
      final all = n.fold(0, (a, b) => a + b);
      var at = 0.0;
      starts = [for (final k in n) (at += k) - k];
      starts = [for (final s in starts) s / all * total * 0.92]; // the end of an ayah is mostly the last word's madd
      _starts = starts;
    }
    final t = d.inMilliseconds / 1000 + 0.05;
    var i = 0;
    while (i + 1 < starts.length && starts[i + 1] <= t) {
      i++;
    }
    if (word.value != words[i]) word.value = words[i];
  }

  void _end() {
    final e = _ended;
    if (e != null && !e.isCompleted) e.complete();
  }

  void _stopped() {
    playing = paused = loading = false;
    now = null;
    _words = const [];
    _ayahs = const [];
    _goTo = null;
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
