// One recitation: the microphone's audio, and what came back. The phone itself follows the reciter with the streaming
// model (ear.dart): the marker, the words just said, finding the ayah. Following and finding need no server at all;
// mistake detection sends the audio to the Talqin API only for the verdicts, which the server gives at each pause.
// While the model loads (or downloads) the reader waits for it; a phone that cannot run it, or falls behind, says so.
// With no recitation heard for a while (silence, talk, noise: quiet.dart) it stops by itself and says so.
import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

import '../data/activity.dart';
import '../data/library.dart';
import '../data/settings.dart';
import '../platform/socket.dart';
import 'audio.dart';
import 'haptics.dart';
import 'ear.dart';
import 'quiet.dart';
import 'sounds.dart';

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
  final bool none; // a computer with no microphone at all
  const MicError(this.denied, {this.none = false});
}

/// The phone's own model cannot follow now (its download failed, or it is too slow here).
class EarNotReady extends RecitationError {
  final EarStatus ear;
  const EarNotReady(this.ear);
}

/// Stopped: the phone fell behind the reciter.
class EarBehind extends RecitationError {
  const EarBehind();
}

/// Stopped by itself: no recitation heard for a while (silence, talk, noise: quiet.dart).
class QuietStop extends RecitationError {
  const QuietStop();
}

/// The server stopped checking this recitation (or never started): it goes on as following. [why]: busy (the line is
/// long), full (no place now), down (the judge went away), limit (the day's minutes are used up, back at
/// [resets]), sign-in.
class CheckOff {
  final String why;
  final DateTime? resets;
  const CheckOff(this.why, [this.resets]);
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
  // words shown said and then taken back (a guess, the phrase placed elsewhere): never said, unless said again; for
  // screens keeping the words heard across pauses
  Set<int> unsaid = {};
  List<Candidate> candidates = [];
  List<Piece> pieces = [];
  int? found; // the word where the place was recognised
  int? startedAt; // the word the recitation started from (null: found from the recitation)
  RecitationError? error;
  bool loadingModel = false; // started: waiting for the phone's model (downloading, or loading into memory)
  // ...how much of it is downloaded (0 to 1), for the button's ring; null: loading, or no size known (it just turns)
  final ValueNotifier<double?> modelProgress = ValueNotifier(null);
  Completer<bool>? _waiting; // ...its end: true once the model is ready (or will not be), false if stopped meanwhile
  // The marker and the place (talqin_tracker's Marker): changes many times a second while reciting, so the screens
  // listen to it apart. Where it goes comes from talqin_tracker's Steady, as on the web page.
  final ValueNotifier<Marker> marker = ValueNotifier(const Marker(null, null));

  /// How loud the microphone is now, 0 (quiet) to 1, every 0.1 s while listening: for a page that shows the voice.
  final ValueNotifier<double> voice = ValueNotifier(0);
  final Steady _steady = Steady();
  Candidate? elsewhere; // a phrase heard in another surah: offered until the reader goes there, stays, or reads on here
  Set<int> _elsewhereSaid = {}; // ...every phrase heard there since it was first offered (all shown on going there)
  int? _offeredAt; // ...where the marker was when it was offered
  // Where the reciter was last heard for sure: the marker at the end of the last phrase placed here (else where the
  // recitation started, or a word tapped), and the words shown said since. Another surah offered after all (its first
  // words may fit here too: قُلْ هُوَ ٱللَّهُ as Al Imran's قُلِ ٱللَّهُمَّ, even said on without a pause), they are
  // taken back and the marker returns there.
  Marker? _sureAt;
  final Set<int> _saidSince = {};
  // Checking mistakes on the production server: who recites (their sign-in, this app, this phone), added to the start
  // message; told what a checking recitation used at its end (the plan's words and hours left).
  Future<Map<String, Object?>> Function()? whoAmI;
  void Function(int words, double seconds)? onChecked;
  void Function()? onLimit; // the plan's words or hours ran out (the server said so)
  bool checkOffHidden = false; // its note closed by the reader (checking stays off for this recitation)
  (int, int)? queue; // waiting for a place at the judge: (place in line, about how many seconds)
  CheckOff? checkOff; // no longer checked: following on, and why
  int judgedWords = 0; // in this recitation: words given a verdict...
  double sentS = 0; // ...and seconds of audio sent to be judged
  bool _checkedTold = false;
  void Function(Session)? onSession; // a recitation ended: what was recited, for the reader's statistics
  // ...and its audio with the phrases heard in it, for the reader's shared recordings (recordings.dart), with where
  // it was recited
  void Function(DateTime began, Session session, Recording audio, List<Piece> pieces, Tracking? tracking,
      RecitedAt where)? onRecorded;

  /// Where this recitation is recited ([RecitedAt]), set as it starts: its shared recording says so.
  RecitedAt where = RecitedAt.quran;

  Recording _rec = Recording();
  double _heardS = 0; // seconds of audio from the microphone in this recitation
  int _deaf = 0; // sheets open where the reader looks at a word: the microphone's sound reaches nothing (theirs alone)
  double _deafUntil = 0; // ...nor for a moment after (seconds of the recitation): what was played may still echo
  final QuietWatch _watch = QuietWatch(); // no recitation heard for a while: it stops by itself
  double _watchedAt = 0;
  Link? _ws;
  StreamSubscription<dynamic>? _wsSub;
  bool _onDevice = false; // the phone follows this recitation (the marker is its, not the server's)
  bool _toServer = false; // the microphone's audio goes to the server
  bool _int16 = false; // ...as 16-bit PCM (a server that reads it: half the traffic), else float32
  (int, int)? _within; // a lesson: its first and last word, the only ones the tracker searches
  bool _fatihaBasmala = false; // the Mushaf read counts the Fatiha's basmala as its first ayah (the Warsh 6236 one)
  int? _fatihaGuess; // ...its page in view, no place given: its basmala, where the tracker starts (said, that ayah)
  (int, int)? near; // the place not given: the pages in view (first and last word), where it is looked for first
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

  final Set<int> _left = {}; // words the tracker said were left out, until it says them (_take)
  int _run = 0; // this recitation's number: a start stopped as it opens, or an older one's timer, sees it changed
  Timer? _giveUp; // the last word waited for after a stop (stop)

  /// The tests: how many times a recitation reached for the server.
  @visibleForTesting
  int debugConnects = 0;

  /// Waiting for the phone's model before listening (the microphone not on yet): stop() ends the wait.
  bool get waiting => _waiting != null;

  /// Listening, or about to (waiting for the phone's model): what stop() ends.
  bool get started => status == Status.mic || waiting;

  /// This recitation's id (when its microphone opened), for what is reported of its words.
  String? get id => _began?.millisecondsSinceEpoch.toString();
  int? get current => marker.value.current;

  /// Listening with no place yet: none given (a word to start from) and none found; the words heard are being looked
  /// for. The screens show it moving (a moment, until found), so the reader knows the app is at work.
  bool get searching => status == Status.mic && found == null && startedAt == null && marker.value.current == null;

  void _haptic(Buzz b) {
    if (settings.haptics) buzz(b);
  }

  void _chime() {
    if (settings.sounds) chime();
  }

  void _moveTo(int w) => marker.value = Marker(w, marker.value.next);

  /// Words [w0]..[w1] are only a basmala, of a surah that does not start on the page the reader is on: a basmala
  /// said in a surah (or before another one, elsewhere) is not a place to go to. On the same page it is: the reader
  /// starts the surah there; so too right after the reader's place (the surah after theirs, on the next page).
  bool _basmalaAway(int w0, int w1) {
    final index = library.index;
    if (index == null || w0 < 0 || w1 >= index.length) return false;
    for (var w = w0; w <= w1; w++) {
      if (index.q.ayah[w] != 0) return false;
    }
    final at = marker.value.current ?? startedAt ?? _fatihaGuess;
    if (at != null && w0 > at && w0 - at <= 3) return false; // the marker a word or two behind, at most
    return at == null || index.pageOf(at.clamp(0, index.length - 1)) != index.pageOf(w0);
  }

  /// A basmala said before the words: at the Fatiha's start, in a Mushaf counting it as its first ayah, its words are
  /// said, and the marker is on its last (unless the words after it were placed with it).
  void _saidFatihaBasmala({required bool placed}) {
    final index = library.index;
    if (!_fatihaBasmala || index == null) return;
    final first = index.firstWord(1, 1), basmala = index.firstWord(1, 0);
    final at = marker.value.current ?? startedAt ?? near?.$1;
    if (first == null || basmala == null || at == null || at > first) return;
    var added = false;
    for (var w = basmala; w < first; w++) {
      added = said.add(w) || added;
    }
    if (!placed && (marker.value.current ?? -1) < first - 1) marker.value = Marker(first - 1, null);
    if (added) _changed();
  }

  /// Placed at word [w0], the recitation started on the Fatiha's basmala as a guess ([_fatihaGuess]): out of the
  /// Fatiha, its basmala lit as it was said was said before another surah: not said.
  void _placed(int w0) {
    _fatihaGuess = null;
    _notTheFatiha(w0);
  }

  /// Words heard at [w0], out of the Fatiha, and nothing of it heard after its basmala (in a Mushaf counting it as its
  /// first ayah): its basmala lit (guessed there, or placed there by the tracker, the same words) was another surah's,
  /// said before it: not said, and its phrase a basmala placed nowhere, as the tracker has one.
  void _notTheFatiha(int w0) {
    final index = library.index;
    if (!_fatihaBasmala || index == null) return;
    final b = index.firstWord(1, 0), first = index.firstWord(1, 1);
    if (b == null || first == null || w0 < 0 || w0 >= index.length || index.q.sura[w0] == 1) return;
    bool basmala(int? w0, int? w1) => w0 != null && w1 != null && w0 >= b && w1 < first;
    final lit = {for (var w = b; w < first; w++) if (said.contains(w)) w};
    if (lit.isEmpty && !pieces.any((p) => basmala(p.w0, p.w1))) return;
    // the Fatiha recited: its own (two words of it at least: one may be heard a moment, then taken back)
    if (said.where((w) => w >= first && index.q.sura[w] == 1).take(2).length == 2) return;
    said.removeAll(lit);
    unsaid.addAll(lit);
    _saidSince.removeAll(lit);
    // a phrase of it ended already (a pause after the basmala): a basmala said, placed nowhere, as the tracker has it
    for (final p in pieces) {
      if (basmala(p.w0, p.w1)) {
        p
          ..w0 = null
          ..w1 = null
          ..special = 'basmala';
      }
    }
    if (verdicts.keys.any((w) => w >= b && w < first)) verdicts = {...verdicts}..removeWhere((w, _) => w >= b && w < first);
  }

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
    if (fromServer && !_toServer) return; // let go (checking stopped)
    _watch.take(msg, _heardS);
    if (debugTrace) {
      debugPrint('talqin: ${jsonEncode({'t': _heardS, 'from': fromServer ? 'server' : 'device', 'msg': msg.toJson()})}');
    }
    switch (msg) {
      case Interim():
        if (fromServer && _onDevice) return;
        final heardAt = msg.said ?? (msg.word != null ? (msg.word!, msg.word!) : null);
        if (heardAt != null && _basmalaAway(heardAt.$1, heardAt.$2)) return; // a basmala said where the reader is
        final hadPlace = found != null;
        _sureAt ??= marker.value;
        // what was heard (or a guess as the voice comes back): the marker goes there if it holds, and the words said
        // show with it; another surah offered, only words heard for sure here move it (guesses would carry it on)
        final (to, heard) =
            elsewhere != null && msg.said == null ? (marker.value, const <(int, int)>[]) : _steady.take(msg, marker.value);
        marker.value = to;
        // words of the phrase left out: not said, nor when an earlier update's words held back (a jump confirmed by
        // this one) come with this one's (each update's own: left out until one says them)
        final skip = msg.skipped ?? const <int>[];
        final range = msg.said;
        if (range != null) {
          _left.removeWhere((w) => w >= range.$1 && w <= range.$2 && !skip.contains(w));
        }
        _left.addAll(skip);
        var added = false;
        for (final (w0, w1) in heard) {
          for (var w = w0; w <= w1; w++) {
            if (!_left.contains(w) && said.add(w)) {
              added = true;
              _saidSince.add(w);
            }
          }
        }
        if (added) _changed();
        final there = msg.elsewhere;
        if (there != null) _offer(there); // heard in another surah while still speaking
        if (msg.said != null) {
          _readOnHere();
          _notTheFatiha(msg.said!.$1);
        }
        if (msg.found == true && msg.said != null) {
          _placed(msg.said!.$1);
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
        // checking stopped (checkOff): what is recited from then on is only shown as said, with no verdicts
        final judged = _onDevice && fromServer; // mistake detection: verdicts, the phone has the marker
        pieces = [...pieces, msg];
        if (msg.special == 'basmala') _saidFatihaBasmala(placed: msg.w0 != null);
        if (msg.w0 != null && msg.special == null) _notTheFatiha(msg.w0!);
        final there = msg.elsewhere;
        if (there != null) {
          _offer(there);
        } else if (msg.w0 != null && elsewhere != null) {
          // a phrase placed here after all: the reader reads on in their surah, the offer goes
          elsewhere = null;
          _elsewhereSaid = {};
        }
        final w0 = msg.w0, w1 = msg.w1, words = msg.words;
        if (w0 == null || w1 == null || words == null) {
          _steady.ended();
          if ((msg.candidates?.isNotEmpty ?? false) && !judged) candidates = msg.candidates!;
          _changed();
          return;
        }
        if (_basmalaAway(w0, w1)) {
          // a basmala said where the reader is (in a surah, or before one on another page): not a place; the marker
          // stays, and the ayah said next places it
          _steady.ended();
          _changed();
          return;
        }
        if (!judged) candidates = [];
        if (msg.elsewhere == null) {
          _sureAt = Marker(w1, null); // placed here: heard for sure up to its end
          // shown said as this phrase began, which is placed after them (its first word taken for the next one,
          // وجعلنا for وخلقناكم, as the reader left an ayah out): never said (the server's verdicts come late: not them)
          final guessed = [if (!judged) for (final w in _saidSince) if (w < w0) w];
          said.removeAll(guessed);
          unsaid.addAll(guessed);
          _saidSince.removeWhere((w) => w <= w1);
        }
        if (checkOff != null) {
          for (var w = w0; w <= w1; w++) {
            if (!(msg.skipped?.contains(w) ?? false)) said.add(w);
          }
          _changed();
          if (!judged) marker.value = _steady.take(msg, marker.value).$1;
          return;
        }
        if (fromServer && mode == Mode.memorize) judgedWords += words.length;
        final piece = (msg.t0, msg.t1);
        final m = Map.of(verdicts);
        for (final w in msg.skipped ?? const <int>[]) {
          m.putIfAbsent(w, () => WordVerdict(w: w, v: Verdict.missing, kind: Verdict.missing, t0: msg.t0, t1: msg.t0, piece: piece));
          said.remove(w); // shown as said while the phrase went on: it was left out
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
          _placed(w0);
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
        if (fromServer && _toServer && (message == 'mistakes-unavailable' || message == 'device-only')) {
          _toFollowing('down', null); // checking refused: following goes on, nothing more sent or waited for
          return;
        }
        error = ServerError(message);
        _changed();
      case Started():
        if (fromServer && queue != null) {
          queue = null; // a place at the judge: checked from now on
          notifyListeners();
        }
      case PlaceMessage():
        break;
    }
  }

  Future<Link> _connect() async {
    if (_ws != null && _ws!.open) return _ws!;
    debugConnects++;
    final Link sock;
    try {
      sock = await Link.connect(library.api.socket('/v1/riwayat/${library.riwayah}/recite'))
          .timeout(const Duration(seconds: 8));
    } on Object {
      throw const ConnectError();
    }
    _ws = sock;
    _wsSub = sock.listen(
      (data) {
        if (data is! String) return;
        final j = jsonDecode(data) as Map<String, dynamic>;
        if (_fromLine(j)) return;
        final m = Message.fromJson(j);
        if (m != null) _take(m, fromServer: true);
      },
      onDone: () {
        if (_ws == sock) _ws = null;
        _serverGone();
      },
    );
    return sock;
  }

  /// The connection to the server is gone (the network, or the server restarting).
  void _serverGone() {
    if (!_toServer || !busy) return;
    if (_onDevice && status == Status.mic && mode == Mode.memorize) {
      // the phone follows the reciter itself: only the checking is lost, the recitation goes on as following
      _toFollowing('down', null);
      return;
    }
    // stopping, the last verdicts not come: it ends here
    _stopMic();
    _onDevice = false;
    ear.end();
    if (status != Status.finishing) error = const ConnectError();
    _finished();
  }

  /// The production server's own messages for a checking recitation: its waiting line, and why it stopped checking.
  bool _fromLine(Map<String, dynamic> j) {
    switch (j['type']) {
      case 'queue':
        if (_toServer && mode == Mode.memorize) {
          queue = ((j['position'] as num?)?.toInt() ?? 1, (j['wait_s'] as num?)?.toInt() ?? 0);
          notifyListeners();
        }
        return true;
      case 'following':
        if (_toServer) _toFollowing(j['why'] as String? ?? 'busy', j['resets'] as String?);
        return true;
    }
    return false;
  }

  /// Checking stopped (or never started): the recitation goes on as following, on the phone, and the screen says
  /// why.
  void _toFollowing(String why, String? resets) {
    queue = null;
    final wasChecking = _toServer;
    checkOff = CheckOff(why, resets == null ? null : DateTime.tryParse(resets)?.toLocal());
    checkOffHidden = false;
    if (why == 'limit') onLimit?.call();
    if (status == Status.finishing) {
      _finished(); // stopped while waiting in line: nothing more comes
      return;
    }
    if (status == Status.mic || (status == Status.connecting && wasChecking)) {
      // nothing more sent to be checked, nor waited for: the phone follows on alone, its times from the recitation's
      // start still (it counts from 0 again)
      final w = marker.value.current;
      _toServer = false;
      _ws?.close();
      ear.end();
      _beginEar(w != null ? w + 1 : null, false, from: _heardS);
    }
    notifyListeners();
  }

  /// [p] with its times (and its words') [s] seconds later.
  static Piece _later(Piece p, double s) {
    Map<String, dynamic> on(Map<String, dynamic> m) =>
        {...m, if (m['t0'] is num) 't0': (m['t0'] as num) + s, if (m['t1'] is num) 't1': (m['t1'] as num) + s};
    final j = p.toJson();
    return Piece.fromJson({
      ...on(j),
      for (final k in ['words', 'extras'])
        if (j[k] is List) k: [for (final x in j[k] as List) on(x as Map<String, dynamic>)],
    });
  }

  void _send(Map<String, dynamic> msg) {
    final s = _ws;
    if (s != null && s.open) s.add(jsonEncode(msg));
  }

  /// The phone fell behind (its model too slow at this moment), or the model failed: the recitation stops, what was
  /// recited kept (and judged, when checking), and the reader is told.
  void _earGone() {
    if (!_onDevice) return;
    _onDevice = false;
    ear.end();
    if (status == Status.mic) {
      error = ear.status.kind == EarKind.error ? EarNotReady(ear.status) : const EarBehind();
      stop();
    } else if (status == Status.finishing && !_toServer) {
      _finished();
    }
  }

  /// The phone follows from [word]: what it hears comes to [_take]; when it falls behind, the recitation stops.
  /// [from]: the seconds of this recitation heard before (the phone's times count from its own start).
  void _beginEar(int? word, bool check, {double from = 0}) => ear.begin(
        word,
        // memorize: the server judges each phrase (and is told where the phone heard the reciter);
        // following: the phone also places the phrases and jumps to the next word after a pause
        check ? TrackOptions.memorize : TrackOptions.alone,
        within: _within,
        near: near,
        onOut: (msgs) {
          for (final msg in msgs) {
            if (msg is PlaceMessage) {
              _watch.take(msg, _heardS);
              _send(msg.toJson()); // where the phone heard the reciter
            } else {
              _take(msg is Piece && from > 0 ? _later(msg, from) : msg, fromServer: false);
            }
          }
        },
        onDone: () {
          if (!check) _take(const Done(), fromServer: false);
        },
        onLag: _earGone,
      );

  /// A new recitation from [word] (null: found from the recitation, first on the pages [near]: the page in view and
  /// those around it); [within]: a lesson's first and last word, the only ones the reciter is looked for in (the
  /// recitation is never taken elsewhere); [quietS]: seconds with none of the Quran heard before it stops by itself
  /// (the challenges: longer, the reader thinks).
  /// [fatihaBasmala]: the Mushaf read counts the Fatiha's basmala as an ayah (the Warsh 6236 one): said at the surah's
  /// start, its words are said (the tracker takes a basmala before the words as no place: only says it was said).
  /// [fatihaInView]: ...and its page is the one in view: with no place given (following), the tracker starts on that
  /// basmala, so that it is followed as it is said; another surah recited first (or after it) is gone to at once.
  Future<void> start(int? word, Mode m,
      {(int, int)? within,
      (int, int)? near,
      double quietS = QuietWatch.windowS,
      RecitedAt? at,
      bool fatihaBasmala = false,
      bool fatihaInView = false}) async {
    _watch.window = quietS;
    if (busy) return;
    final check = m == Mode.memorize;
    if (!ear.ready) ear.retry(); // the model's download failed before (no internet), or it ran slowly: tried again now
    // the phone's model on its way (downloading the first time, or loading into memory as the app opens): the reader
    // waits for it (the button turns), then the phone follows from the start
    final wait = ear.coming;
    if (ear.ready) _chime(); // at the tap, before the microphone opens (its first moment muted)
    debugStartedAt = word;
    error = null;
    mode = m;
    _fatihaBasmala = fatihaBasmala;
    _fatihaGuess =
        word == null && fatihaBasmala && fatihaInView && m == Mode.follow ? library.index?.firstWord(1, 0) : null;
    where = at ?? (m == Mode.find ? RecitedAt.find : RecitedAt.quran);
    _within = within;
    this.near = word == null ? near : null;
    // what the last recitation heard goes now, before anyone is told this one starts: a screen reading it while this
    // one connects would take it as this one's (a lesson's last pass, seen as recited from memory)
    verdicts = {};
    extras = [];
    said = {};
    unsaid = {};
    _left.clear();
    _sureAt = null;
    _saidSince.clear();
    candidates = [];
    found = null;
    elsewhere = null;
    _elsewhereSaid = {};
    status = Status.connecting;
    final run = ++_run;
    _giveUp?.cancel();
    bool stopped() => run != _run; // stopped meanwhile (stop): what opened is closed, nothing begun
    loadingModel = wait;
    notifyListeners();
    if (wait) {
      // stopped meanwhile (even as the model got ready): nothing begun
      if (!await _waitEar() || status != Status.connecting) return;
      if (ear.ready) _chime(); // now, as the microphone opens
    }
    if (!ear.ready) {
      // too slow here, or it failed: nothing follows the reciter but the phone itself
      error = EarNotReady(ear.status);
      _abort();
      notifyListeners();
      return;
    }
    try {
      // following or finding on the phone needs no server at all; mistake detection sends it the audio to judge
      final sock = check ? await _connect() : null;
      if (stopped()) return;
      await playback.stop();
      if (stopped()) return;
      _rec = Recording();
      pieces = [];
      startedAt = word;
      marker.value = Marker(word != null ? word - 1 : null, null, before: true);
      _steady.reset();
      _onDevice = true;
      _toServer = sock != null;
      tracking = Tracking.device;
      queue = null;
      checkOff = null;
      checkOffHidden = false;
      judgedWords = 0;
      sentS = 0;
      _checkedTold = false;
      _beginEar(word ?? _fatihaGuess, check);
      _int16 = library.info?.int16 ?? false; // older servers read float32 only
      final hello = ClientMessage.start(
          word: word ?? _fatihaGuess, check: check, device: true, int16: _int16, range: _within, near: this.near);
      if (check) hello.addAll(await whoAmI?.call() ?? const {}); // who checks: the production server asks
      if (stopped()) return; // (stop ended what had begun; a newer recitation may be on now: left alone)
      _send(hello);
      _heardS = 0;
      // the start sound (played as the reader tapped) is not taken as recited; else nothing muted (a sheet open now
      // stays muted: _deaf is the sheets' own)
      _deafUntil = settings.sounds ? 0.45 : 0; // the sound lasts half a second from the tap
      _watch.reset();
      _watchedAt = 0;
      // the microphone opened once the one before is closed (a start stopped as it opened closes its own first)
      await _onMic(() async {
        if (stopped()) return;
        await mic.start((block) {
          if (stopped()) return; // a recitation stopped as its microphone opened: nothing of it heard
          _block(block);
        });
        if (stopped()) await mic.stop(); // stopped as it opened: closed again, before the next one opens
      });
      if (stopped()) return; // (stop ended what had begun; a newer recitation may be on now: left alone)
      status = Status.mic;
      _began = DateTime.now();
      _kept = false;
      _haptic(Buzz.medium);
    } on MicDenied {
      if (stopped()) return;
      error = const MicError(true);
      _abort();
    } on NoMic {
      if (stopped()) return;
      error = const MicError(false, none: true);
      _abort();
    } on RecitationError catch (e) {
      if (stopped()) return;
      error = e;
      _abort();
    } on Object catch (e) {
      debugPrint('recitation: $e');
      if (stopped()) return;
      error = const MicError(false);
      _abort();
    }
    notifyListeners();
  }

  /// Waits while the phone's model is on its way: true once it is ready (or will not be: too slow here, or it failed),
  /// false if the reader stopped meanwhile.
  Future<bool> _waitEar() async {
    final w = _waiting = Completer<bool>();
    void onEar() {
      final e = ear.status;
      modelProgress.value = e.kind == EarKind.loading && e.total > 0 && e.loaded > 0 ? e.loaded / e.total : null;
      if (!ear.coming && !w.isCompleted) w.complete(true);
    }

    ear.addListener(onEar);
    onEar();
    try {
      return await w.future;
    } finally {
      ear.removeListener(onEar);
      if (_waiting == w) _waiting = null;
      if (_waiting == null) {
        // (not a new recitation's wait, begun just after a stop)
        loadingModel = false;
        modelProgress.value = null;
      }
    }
  }

  /// A block from the microphone, as it is taken: silence in its place while the reader looks at a word (their own
  /// voice played, the word said to themselves) and half a second after, so nothing of it is taken as recited and
  /// the recording keeps its time; and whether it was muted.
  (Float32List, bool) _hear(Float32List block) {
    final deaf = _deaf > 0 || _heardS < _deafUntil;
    _heardS += block.length / sr;
    return (deaf ? Float32List(block.length) : block, deaf);
  }

  /// The tests: a block taken as the microphone's would be.
  @visibleForTesting
  Float32List debugHear(Float32List block) => _hear(block).$1;

  /// The reader looks at a word while reciting (its sheet: their voice may play, they may say the word): until the
  /// returned function is called, the microphone's sound reaches nothing (silence in its place), and the recitation
  /// does not stop for quiet; then it hears again half a second later (the sound played may still echo), the quiet
  /// counted afresh from there.
  VoidCallback deafen() {
    _deaf++;
    var done = false;
    return () {
      if (done) return;
      done = true;
      if (_deaf > 0) _deaf--;
      if (_deaf == 0) {
        _deafUntil = _heardS + 0.5;
        _watch.reset(_deafUntil);
        _watchedAt = _deafUntil;
      }
    };
  }

  void _abort() {
    _onDevice = false;
    _toServer = false;
    ear.end();
    status = Status.idle;
    tracking = null;
  }

  void _stopMic() {
    _onMic(mic.stop);
    voice.value = 0; // (the screen stays on: the whole app keeps it on, services.dart)
  }

  Future<void> _micTurn = Future.value(); // the microphone's last opening or closing
  int _micSteps = 0; // ...of them not done yet

  /// [f] (opening or closing the microphone) once the one before it is done (at once when none is): never two at once.
  Future<T> _onMic<T>(Future<T> Function() f) {
    final done = _micSteps == 0 ? f() : _micTurn.then((_) => f());
    _micSteps++;
    _micTurn = done.then((_) {}, onError: (Object _) {}).whenComplete(() => _micSteps--);
    return done;
  }

  /// A block from the microphone, in the recitation going on.
  void _block(Float32List block) {
    final (pcm, deaf) = _hear(block);
    voice.value = _loudness(pcm);
    if (!deaf && _heardS - _watchedAt >= 0.5) {
      _watchedAt = _heardS;
      if (status == Status.mic && _watch.quiet(_heardS)) scheduleMicrotask(_quietStop);
    }
    _rec.add(pcm);
    if (_onDevice) ear.feed(pcm);
    final s = _ws;
    if (_toServer && s != null && s.open) {
      s.add(_int16 ? pcm16(pcm) : pcm.buffer.asUint8List(pcm.offsetInBytes, pcm.lengthInBytes));
      if (mode == Mode.memorize && checkOff == null) sentS += pcm.length / sr;
    }
  }

  /// A block's loudness, 0 to 1: -55 dB (a quiet room) to -20 dB (a voice near the phone), in steps of 0.05.
  static double _loudness(Float32List pcm) {
    var sum = 0.0;
    for (final v in pcm) {
      sum += v * v;
    }
    final db = 10 * math.log(sum / math.max(1, pcm.length) + 1e-12) / math.ln10;
    return (((db + 55) / 35).clamp(0.0, 1.0) * 20).round() / 20;
  }

  /// No recitation heard for a while: stopped, and the reader told why (the screens show the error).
  void _quietStop() {
    if (status != Status.mic) return;
    error = const QuietStop();
    stop();
  }

  /// The recitation ended (the last phrase is placed or judged).
  void _finished() {
    _giveUp?.cancel();
    status = Status.idle;
    queue = null;
    if (mode == Mode.memorize && !_checkedTold && (judgedWords > 0 || sentS > 0)) {
      _checkedTold = true;
      onChecked?.call(judgedWords, sentS);
    }
    // where the reader goes on from: the ayah of the next word to say (stopped inside an ayah: from its start again);
    // a search's is not, until they open what it found (the Quran page keeps it then)
    final index = library.index, w = marker.value.current;
    if (mode != Mode.find && index != null && w != null && w + 1 < index.length) {
      settings.setLastWord(index.ayahStart(w + 1));
    }
    _keep();
    notifyListeners();
  }

  /// What this recitation was, for the reader's statistics: the words heard (live, and in the placed phrases) and
  /// the reciting time (finding an ayah is not reciting: not counted there); and its audio, for their shared
  /// recordings (finding an ayah too), with where it was recited.
  void _keep() {
    final began = _began;
    if (_kept || began == null) return;
    _kept = true;
    final index = library.index;
    if (index != null) {
      // as it ended: a basmala placed in the Fatiha before another surah was that surah's (_notTheFatiha)
      for (final p in pieces) {
        final w0 = p.w0;
        if (w0 != null && p.special == null && w0 < index.length && index.q.sura[w0] != 1) {
          _notTheFatiha(w0);
          break;
        }
      }
    }
    final placed = [for (final p in pieces) if (p.w0 != null && p.w1 != null) p]..sort((a, b) => a.t0.compareTo(b.t0));
    final words = {
      ...said,
      for (final p in placed)
        for (var w = p.w0!; w <= p.w1!; w++)
          if (!(p.skipped?.contains(w) ?? false)) w, // a word left out is not recited
    };
    if (words.isEmpty) return;
    final session =
        Session.of(began, mode.name, library.riwayah, recitingSeconds(placed), words, followed: tracking?.name);
    if (mode != Mode.find) onSession?.call(session);
    onRecorded?.call(began, session, _rec, pieces, tracking, where);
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
    final w = _waiting;
    if (w != null) {
      // still waiting for the phone's model: nothing begun, nothing to end (no sound, nothing kept)
      _waiting = null;
      if (!w.isCompleted) w.complete(false); // (else ready this very moment: start sees it stopped)
      status = Status.idle;
      loadingModel = false;
      modelProgress.value = null;
      notifyListeners();
      return;
    }
    if (status == Status.connecting) {
      // stopped as the microphone opens (or the server answers): nothing begun; start closes what opens after
      _run++;
      _abort();
      loadingModel = false;
      notifyListeners();
      return;
    }
    if (status != Status.mic) return;
    _stopMic();
    _haptic(Buzz.medium);
    _chime();
    if (_toServer && (_ws?.open ?? false)) {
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
    // the last word never comes (the server went quiet): give up after a while (not while waiting in line: the server
    // judges what was recited once there is a place, or says it will not)
    final run = _run;
    void giveUp() {
      if (run != _run || status != Status.finishing) return; // done meanwhile, or another recitation now
      if (queue != null) {
        _giveUp = Timer(const Duration(seconds: 12), giveUp);
      } else {
        _finished();
      }
    }
    _giveUp?.cancel();
    _giveUp = Timer(const Duration(seconds: 12), giveUp);
  }

  /// The reciter is at word w now (picked from the candidates, or a word tapped).
  void seek(int w) {
    _fatihaGuess = null; // the place given
    _send(ClientMessage.seek(w));
    if (_onDevice) ear.seek(w);
    marker.value = Marker(w - 1, null, before: true);
    _steady.reset();
    _sureAt = null; // heard from here on
    _saidSince.clear();
    candidates = [];
    elsewhere = null;
    _elsewhereSaid = {};
    _haptic(Buzz.tick);
    notifyListeners();
  }

  /// Heard in another surah: nothing moves, the reader is asked (again at each phrase from there).
  void _offer(Candidate there) {
    // the words shown here since the last phrase placed were the other surah's: taken back, the marker back there
    final at = _sureAt;
    if (_saidSince.isNotEmpty) {
      said.removeAll(_saidSince);
      unsaid.addAll(_saidSince);
      _saidSince.clear();
      if (at != null) marker.value = at;
    }
    final index = library.index, first = index?.firstWord(1, 1);
    if (_fatihaGuess != null && index != null && first != null && there.sura != 1 &&
        !said.any((w) => w >= first && index.q.sura[w] == 1)) {
      // the Fatiha's page in view and no place given, nothing of it heard but its basmala: said before this surah,
      // where the reader goes at once (as when nothing places them)
      _placed(there.w0);
      found = there.w0;
      candidates = [];
      elsewhere = there;
      _elsewhereSaid = {};
      goElsewhere();
      return;
    }
    if (elsewhere == null) {
      _haptic(Buzz.medium);
      _offeredAt = marker.value.current;
    }
    if (elsewhere?.sura != there.sura) _elsewhereSaid = {};
    _elsewhereSaid = {..._elsewhereSaid, for (var w = there.w0; w <= there.w1; w++) w};
    elsewhere = there;
    _changed();
  }

  /// The words just said are here, the marker a few words on since another surah was offered: the reader reads on in
  /// their surah, the offer goes.
  void _readOnHere() {
    final at = _offeredAt, now = marker.value.current;
    if (elsewhere == null || at == null || now == null || now < at + 3) return;
    elsewhere = null;
    _elsewhereSaid = {};
    _changed();
  }

  /// To the other surah the reciter was heard in: the marker after the phrase heard there, its words said (and those
  /// of the phrases heard there before, which found it: shown too when the text is hidden).
  void goElsewhere() {
    final e = elsewhere;
    if (e == null) return;
    said = {...said, ..._elsewhereSaid, for (var w = e.w0; w <= e.w1; w++) w};
    _elsewhereSaid = {};
    seek(e.w1 + 1);
  }

  /// Not to the other surah: the marker stays (the next phrase heard there is offered again).
  void stayHere() {
    elsewhere = null;
    _elsewhereSaid = {};
    notifyListeners();
  }

  /// Seconds t0..t1 of the recording, to play back.
  Int16List clip(double t0, double t1) => _rec.slice(t0, t1);

  /// For the tests: as started with no place, the Fatiha's page in view, in a Mushaf counting its basmala as an ayah.
  @visibleForTesting
  void debugFatihaInView() {
    _fatihaBasmala = true;
    _fatihaGuess = library.index?.firstWord(1, 0);
  }

  /// For the screen tests: a message as if it came from the server (or the phone's ear).
  @visibleForTesting
  void debugTake(Message m, {bool fromServer = true}) => _take(m, fromServer: fromServer);

  /// For the tests: the word the last recitation was asked to start from (where its marker goes once it connects).
  @visibleForTesting
  int? debugStartedAt;

  /// For the tests: one of the production server's own messages (queue, following), as if it came.
  @visibleForTesting
  void debugLine(Map<String, dynamic> j) => _fromLine(j);

  /// For the tests: the recitation's audio goes to the server (its messages are taken).
  @visibleForTesting
  set debugToServer(bool on) => _toServer = on;

  /// The server's connection lost, with the phone following itself or not.
  @visibleForTesting
  void debugServerGone({required bool onDevice}) {
    _onDevice = onDevice;
    _serverGone();
  }

  /// For the screen tests: the recitation's state, as if reciting.
  @visibleForTesting
  void debugState(Status s, [Tracking? who]) {
    if (s == Status.mic) _began ??= DateTime(2026, 11, 14, 10); // a recitation's id
    status = s;
    tracking = who;
    notifyListeners();
  }

  /// Why checking stopped was read: its note goes (checking stays off for this recitation).
  void hideCheckOff() {
    checkOffHidden = true;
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
    unsaid = {};
    _left.clear();
    _sureAt = null;
    _saidSince.clear();
    candidates = [];
    pieces = [];
    found = null;
    error = null;
    elsewhere = null;
    _elsewhereSaid = {};
    _fatihaGuess = null;
    queue = null;
    checkOff = null;
    judgedWords = 0;
    sentS = 0;
    marker.value = const Marker(null, null);
    _steady.reset();
    notifyListeners();
  }

  @override
  void dispose() {
    _giveUp?.cancel();
    _wsSub?.cancel();
    _ws?.close();
    mic.dispose();
    _notify?.cancel();
    super.dispose();
  }
}

/// Where a recitation was recited, for its shared recording (recordings.dart: the meta's `screen` and `context`): the
/// Quran page, a lesson or a review (its step), a memorization challenge (its game and level), finding an ayah, the
/// first-run demo.
class RecitedAt {
  final String screen; // quran, lesson, review, challenge, find, demo
  final Map<String, Object?> context; // a little more: {step}, {game, level}
  const RecitedAt(this.screen, [this.context = const {}]);

  static const quran = RecitedAt('quran'), find = RecitedAt('find'), demo = RecitedAt('demo');
}
