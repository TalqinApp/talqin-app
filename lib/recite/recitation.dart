// One recitation with the Talqin API: the microphone's audio, and what came back. When this phone can run the
// streaming model (ear.dart), the phone itself follows the reciter: the marker, the words just said, finding the
// ayah. Following and finding then need no server at all; reciting from memory sends the audio only for the verdicts,
// which the server gives at each pause. Phones that cannot run the model (or fall behind) go to the server as
// before. The Dart twin of talqin-web's src/useRecitation.ts.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:talqin_tracker/talqin_tracker.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../data/activity.dart';
import '../data/library.dart';
import '../data/settings.dart';
import 'audio.dart';
import 'haptics.dart';
import 'ear.dart';

/// For testing on a phone: `--dart-define=TALQIN_DEBUG=true` writes every message (with the seconds heard) to the
/// log, as `talqin: {...}` lines (`adb logcat -s flutter`).
const debugTrace = bool.fromEnvironment('TALQIN_DEBUG');

enum Status { idle, connecting, mic, finishing }

enum Tracking { device, server }

/// Why a recitation could not go on (shown in the reader's language).
sealed class RecitationError {
  const RecitationError();
}

class ConnectError extends RecitationError {
  const ConnectError();
}

class ServerError extends RecitationError {
  final String message;
  const ServerError(this.message);
}

class MicError extends RecitationError {
  final bool denied;
  const MicError(this.denied);
}

/// No server, and the phone's own model is not ready yet (still downloading, or the download failed).
class EarNotReady extends RecitationError {
  final EarStatus ear;
  const EarNotReady(this.ear);
}

class Recitation extends ChangeNotifier {
  final Settings settings;
  final Library library;
  final Ear ear;
  final Mic mic = Mic();
  final Playback playback = Playback();

  Status status = Status.idle;
  Tracking? tracking; // who follows the reciter in this recitation
  Mode mode = Mode.follow;
  Map<int, WordVerdict> verdicts = {};
  List<Extra> extras = [];
  Set<int> said = {}; // words heard live, before their verdicts
  List<Candidate> candidates = [];
  List<Piece> pieces = [];
  int? found; // the word where the place was recognised
  int? startedAt; // the word the recitation started from (null: found from the recitation)
  RecitationError? error;
  bool loadingModel = false; // starting: waiting while the phone's model loads into memory
  // The marker and the place (talqin_tracker's Marker): changes many times a second while reciting, so the screens
  // listen to it apart. Where it goes comes from talqin_tracker's Steady, as on the web page.
  final ValueNotifier<Marker> marker = ValueNotifier(const Marker(null, null));
  final Steady _steady = Steady();
  Candidate? elsewhere; // a phrase heard in another surah: offered until the reader goes there or stays
  void Function(Session)? onSession; // a recitation ended: what was recited, for the reader's statistics
  // ...and its audio with the phrases heard in it, for the reader's shared recordings (recordings.dart)
  void Function(DateTime began, Session session, Recording audio, List<Piece> pieces, Tracking? tracking)? onRecorded;

  Recording _rec = Recording();
  double _heardS = 0; // seconds of audio from the microphone in this recitation
  WebSocket? _ws;
  StreamSubscription<dynamic>? _wsSub;
  bool _onDevice = false; // the phone follows this recitation (the marker is its, not the server's)
  bool _toServer = false; // the microphone's audio goes to the server
  bool _wordsChanged = false;
  Timer? _notify;
  DateTime? _began; // when the microphone opened
  bool _kept = false; // this recitation went to [onSession] already

  Recitation(this.settings, this.library, this.ear) {
    if (debugTrace) {
      marker.addListener(() => debugPrint('talqin: ${jsonEncode({'t': _heardS, 'marker': marker.value.on})}'));
    }
  }

  bool get busy => status != Status.idle;
  int? get current => marker.value.current;

  void _haptic(Buzz b) {
    if (settings.haptics) buzz(b);
  }

  void _moveTo(int w) => marker.value = Marker(w, marker.value.next);

  /// What the words look like changed (verdicts, words said): the screen is told at most every 50 ms.
  void _changed() {
    _wordsChanged = true;
    _notify ??= Timer(const Duration(milliseconds: 50), () {
      _notify = null;
      if (_wordsChanged) {
        _wordsChanged = false;
        notifyListeners();
      }
    });
  }

  void _take(Message msg, {required bool fromServer}) {
    if (debugTrace) {
      debugPrint('talqin: ${jsonEncode({'t': _heardS, 'from': fromServer ? 'server' : 'device', 'msg': msg.toJson()})}');
    }
    switch (msg) {
      case Interim():
        if (fromServer && _onDevice) return;
        final hadPlace = found != null;
        // what was heard (or a guess as the voice comes back): the marker goes there if it holds, and the words said
        // show with it
        final (to, heard) = _steady.take(msg, marker.value);
        marker.value = to;
        var added = false;
        for (final (w0, w1) in heard) {
          for (var w = w0; w <= w1; w++) {
            added = said.add(w) || added;
          }
        }
        if (added) _changed();
        if (msg.found == true && msg.said != null) {
          found = msg.said!.$1;
          candidates = [];
          if (!hadPlace) _haptic(Buzz.heavy);
          _changed();
        }
        if (msg.candidates != null) {
          candidates = msg.candidates!;
          _changed();
        }
      case Piece():
        final judged = _onDevice && fromServer; // reciting from memory: verdicts, the phone has the marker
        pieces = [...pieces, msg];
        if (msg.elsewhere != null) {
          // heard in another surah: nothing moves, the reader is asked (again at each phrase from there)
          if (elsewhere == null) _haptic(Buzz.medium);
          elsewhere = msg.elsewhere;
        }
        final w0 = msg.w0, w1 = msg.w1, words = msg.words;
        if (w0 == null || w1 == null || words == null) {
          _steady.ended();
          if ((msg.candidates?.isNotEmpty ?? false) && !judged) candidates = msg.candidates!;
          _changed();
          return;
        }
        if (!judged) candidates = [];
        final piece = (msg.t0, msg.t1);
        final m = Map.of(verdicts);
        for (final w in msg.skipped ?? const <int>[]) {
          m.putIfAbsent(w, () => WordVerdict(w: w, v: Verdict.missing, kind: Verdict.missing, t0: msg.t0, t1: msg.t0, piece: piece));
        }
        var mistakes = false;
        for (final w in words) {
          m[w.w] = w.withPiece(piece); // a repeat replaces the earlier verdict
          mistakes = mistakes || (w.v != Verdict.ok && mode == Mode.memorize);
        }
        verdicts = m;
        if (msg.extras?.isNotEmpty ?? false) extras = [...extras, ...msg.extras!];
        if (mistakes) _haptic(Buzz.light);
        if (msg.found == true) {
          if (found == null) _haptic(Buzz.heavy);
          found = w0;
        }
        _changed();
        if (!judged) {
          marker.value = _steady.take(msg, marker.value).$1;
          return;
        }
        // The server heard this phrase anyway to judge it. If the phone's marker is somewhere else entirely (no place
        // yet, or a wrong one), it moves to the phrase, and the phone follows on from there; nothing else changes.
        _steady.ended();
        final at = marker.value.current;
        if (at == null || at < w0 - 2 || at > w1 + 20) {
          ear.seek(w1 + 1);
          _moveTo(w1);
          _steady.moved(w1);
        }
      case Done():
        marker.value = _steady.take(msg, marker.value).$1;
        _finished();
      case ErrorMessage(:final message):
        error = ServerError(message);
        _changed();
      case Started():
      case PlaceMessage():
        break;
    }
  }

  Future<WebSocket> _connect() async {
    if (_ws != null && _ws!.readyState == WebSocket.open) return _ws!;
    final WebSocket sock;
    try {
      sock = await WebSocket.connect(library.api.socket('/v1/riwayat/${library.riwayah}/recite').toString())
          .timeout(const Duration(seconds: 8));
    } on Object {
      throw const ConnectError();
    }
    sock.pingInterval = const Duration(seconds: 10);
    _ws = sock;
    _wsSub = sock.listen(
      (data) {
        if (data is! String) return;
        final m = Message.fromJson(jsonDecode(data) as Map<String, dynamic>);
        if (m != null) _take(m, fromServer: true);
      },
      onDone: () {
        if (_ws == sock) _ws = null;
        if (_toServer && busy) {
          // the server went away: the recitation ends here
          _stopMic();
          _onDevice = false;
          ear.end();
          if (status != Status.finishing) error = const ConnectError();
          _finished();
        }
      },
      onError: (_) {},
      cancelOnError: false,
    );
    return sock;
  }

  void _send(Map<String, dynamic> msg) {
    final s = _ws;
    if (s != null && s.readyState == WebSocket.open) s.add(jsonEncode(msg));
  }

  /// The phone fell behind (or failed): the server follows the reciter for the rest of this recitation.
  Future<void> _handOver(bool check) async {
    if (!_onDevice) return;
    _onDevice = false;
    ear.end();
    tracking = Tracking.server;
    notifyListeners();
    try {
      await _connect();
      if (check) {
        _send(ClientMessage.serverTracks());
      } else {
        final w = marker.value.current;
        _send(ClientMessage.start(word: w != null ? w + 1 : null, check: false));
      }
      _toServer = true;
    } on RecitationError catch (e) {
      error = e;
      notifyListeners();
    }
  }

  /// A new recitation from [word] (null: found from the recitation).
  Future<void> start(int? word, Mode m) async {
    if (busy) return;
    error = null;
    mode = m;
    final check = m == Mode.memorize;
    status = Status.connecting;
    notifyListeners();
    // the model is on the phone and loads now: a few seconds, then the phone follows (the screen says so)
    if (ear.status.kind == EarKind.starting) {
      loadingModel = true;
      notifyListeners();
      await ear.loaded();
      loadingModel = false;
    }
    final local = ear.ready;
    if (!local) ear.retry(); // the model's download failed before (no internet): try again
    try {
      // following or finding on the phone needs no server at all; reciting from memory sends it the audio to judge
      final sock = local && !check ? null : await _connect();
      await playback.stop();
      _rec = Recording();
      verdicts = {};
      extras = [];
      said = {};
      candidates = [];
      pieces = [];
      found = null;
      elsewhere = null;
      startedAt = word;
      marker.value = Marker(word != null ? word - 1 : null, null, before: true);
      _steady.reset();
      _onDevice = local;
      _toServer = sock != null;
      tracking = local ? Tracking.device : Tracking.server;
      if (local) {
        ear.begin(
          word,
          // memorize: the server judges each phrase (and is told where the phone heard the reciter);
          // following: the phone also places the phrases and jumps to the next word after a pause
          check ? TrackOptions.memorize : TrackOptions.alone,
          onOut: (msgs) {
            for (final msg in msgs) {
              if (msg is PlaceMessage) {
                _send(msg.toJson()); // where the phone heard the reciter
              } else {
                _take(msg, fromServer: false);
              }
            }
          },
          onDone: () {
            if (!check) _take(const Done(), fromServer: false);
          },
          onLag: () => _handOver(check),
        );
      }
      _send(ClientMessage.start(word: word, check: check, device: local));
      _heardS = 0;
      await mic.start((pcm) {
        _heardS += pcm.length / sr;
        _rec.add(pcm);
        if (_onDevice) ear.feed(pcm);
        final s = _ws;
        if (_toServer && s != null && s.readyState == WebSocket.open) {
          s.add(pcm.buffer.asUint8List(pcm.offsetInBytes, pcm.lengthInBytes));
        }
      });
      status = Status.mic;
      _began = DateTime.now();
      _kept = false;
      WakelockPlus.enable();
      _haptic(Buzz.medium);
    } on MicDenied {
      error = const MicError(true);
      _abort();
    } on RecitationError catch (e) {
      // following without a server needs the phone's model: say how it is going rather than "no server"
      error = e is ConnectError && !check && !local && ear.status.kind != EarKind.off ? EarNotReady(ear.status) : e;
      _abort();
    } on Object catch (e) {
      debugPrint('recitation: $e');
      error = const MicError(false);
      _abort();
    }
    notifyListeners();
  }

  void _abort() {
    _onDevice = false;
    _toServer = false;
    ear.end();
    status = Status.idle;
    tracking = null;
  }

  void _stopMic() {
    mic.stop();
    WakelockPlus.disable();
  }

  /// The recitation ended (the last phrase is placed or judged).
  void _finished() {
    status = Status.idle;
    final w = marker.value.current;
    if (w != null && w + 1 < (library.index?.length ?? 0)) settings.setLastWord(w + 1);
    _keep();
    notifyListeners();
  }

  /// What this recitation was, for the reader's statistics: the words heard (live, and in the placed phrases) and
  /// the reciting time. Finding an ayah is not reciting.
  void _keep() {
    final began = _began;
    if (_kept || began == null || mode == Mode.find) return;
    _kept = true;
    final placed = [for (final p in pieces) if (p.w0 != null && p.w1 != null) p]..sort((a, b) => a.t0.compareTo(b.t0));
    final words = {...said, for (final p in placed) for (var w = p.w0!; w <= p.w1!; w++) w};
    if (words.isEmpty) return;
    final session = Session.of(began, mode.name, library.riwayah, recitingSeconds(placed), words);
    onSession?.call(session);
    onRecorded?.call(began, session, _rec, pieces, tracking);
  }

  /// Seconds of reciting: the placed phrases, and the pauses between them up to 10 s (a longer one is a rest).
  static double recitingSeconds(List<Piece> placed) {
    var s = 0.0;
    for (var i = 0; i < placed.length; i++) {
      s += placed[i].t1 - placed[i].t0;
      if (i > 0) {
        final pause = placed[i].t0 - placed[i - 1].t1;
        if (pause > 0 && pause <= 10) s += pause;
      }
    }
    return s;
  }

  Future<void> stop() async {
    if (status != Status.mic) return;
    _stopMic();
    _haptic(Buzz.medium);
    if (_toServer && _ws?.readyState == WebSocket.open) {
      if (_onDevice) ear.end(); // the server sends the last verdicts and "done"
      _onDevice = false;
      _send(ClientMessage.stop());
      status = Status.finishing;
    } else if (_onDevice) {
      ear.finish(); // the phone places the last phrase, then "done"
      status = Status.finishing;
    } else {
      _finished();
      return;
    }
    notifyListeners();
    // the last word never comes (the server went quiet): give up after a while
    Timer(const Duration(seconds: 12), () {
      if (status == Status.finishing) _finished();
    });
  }

  /// The reciter is at word w now (picked from the candidates, or a word tapped).
  void seek(int w) {
    _send(ClientMessage.seek(w));
    if (_onDevice) ear.seek(w);
    marker.value = Marker(w - 1, null, before: true);
    _steady.reset();
    candidates = [];
    elsewhere = null;
    _haptic(Buzz.tick);
    notifyListeners();
  }

  /// To the other surah the reciter was heard in: the marker after the phrase heard there, its words said.
  void goElsewhere() {
    final e = elsewhere;
    if (e == null) return;
    said = {...said, for (var w = e.w0; w <= e.w1; w++) w};
    seek(e.w1 + 1);
  }

  /// Not to the other surah: the marker stays (the next phrase heard there is offered again).
  void stayHere() {
    elsewhere = null;
    notifyListeners();
  }

  /// Seconds t0..t1 of the recording, to play back.
  Int16List clip(double t0, double t1) => _rec.slice(t0, t1);

  /// For the screen tests: a message as if it came from the server (or the phone's ear).
  @visibleForTesting
  void debugTake(Message m, {bool fromServer = true}) => _take(m, fromServer: fromServer);

  /// For the screen tests: the recitation's state, as if reciting.
  @visibleForTesting
  void debugState(Status s, [Tracking? who]) {
    status = s;
    tracking = who;
    notifyListeners();
  }

  /// The error was read (the reader chose what to do about it).
  void dismissError() {
    error = null;
    notifyListeners();
  }

  /// Clears what the last recitation left on the screen.
  void clear() {
    if (busy) return;
    verdicts = {};
    extras = [];
    said = {};
    candidates = [];
    pieces = [];
    found = null;
    error = null;
    elsewhere = null;
    marker.value = const Marker(null, null);
    _steady.reset();
    notifyListeners();
  }

  @override
  void dispose() {
    _wsSub?.cancel();
    _ws?.close();
    mic.dispose();
    _notify?.cancel();
    super.dispose();
  }
}
