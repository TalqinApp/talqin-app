// A reciter reading ayahs, one file after another (reciters.dart downloads them, the next while one plays), so many
// times over: the listen step of a memorization plan, and listening on the Quran page. The word being read is told as
// it goes ([word]), from the word times made with the files (the training repo's word_times.py); without them, each
// word gets its share of the ayah's time by its letters.
import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../data/library.dart';
import '../data/reciters.dart';

final _letters = RegExp('[ء-يٱ]');

class ReciterPlayer extends ChangeNotifier {
  final AyahAudio audio;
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

  ReciterPlayer(this.audio);

  /// Playing, or about to.
  bool get active => playing || loading;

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
    return _player = p;
  }

  /// [ayahs] (sura, ayah; ayah 0 the basmala) by [reciter], [times] times over; [onRound] after each time.
  Future<void> play({
    required QuranIndex index,
    required String riwayah,
    required String reciter,
    required List<(int, int)> ayahs,
    int times = 1,
    VoidCallback? onRound,
  }) async {
    final run = ++_run;
    await _player?.stop();
    if (ayahs.isEmpty) return;
    _index = index;
    this.reciter = reciter;
    error = null;
    loading = playing = true;
    paused = false;
    round = 0;
    notifyListeners();
    final p = await _get();
    Object? failed;
    // on a phone, each ayah's file is downloaded once and kept; a browser plays it from its address (and caches it)
    Future<Source?> fetch((int, int) a) async {
      if (kIsWeb) return UrlSource(audio.address(riwayah, reciter, a.$1, a.$2).toString());
      try {
        return DeviceFileSource((await audio.file(riwayah, reciter, a.$1, a.$2)).path);
      } on Object catch (e) {
        failed = e;
        return null;
      }
    }

    var next = fetch(ayahs.first);
    for (var r = 0; r < times && run == _run; r++) {
      for (var i = 0; i < ayahs.length; i++) {
        final (sura, ayah) = ayahs[i];
        final f = await next;
        if (run != _run) return;
        if (f == null) {
          error = failed is AudioUnavailable ? failed : AudioUnavailable(failed ?? 'no file');
          return _stopped();
        }
        // the next one downloads while this one plays
        final more = i + 1 < ayahs.length ? ayahs[i + 1] : (r + 1 < times ? ayahs.first : null);
        if (more != null) next = fetch(more);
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
        await p.play(f);
        await _ended!.future;
        if (run != _run) return;
      }
      round = r + 1;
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
