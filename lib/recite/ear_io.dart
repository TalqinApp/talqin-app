// The streaming model on a phone (ear.dart; ear_web.dart in the browser), in an isolate (ear_isolate.dart): getting it
// ready once (the model is downloaded once from R2, or the server, checked, then kept; loaded as soon as the app
// opens), whether this phone is fast enough, and following one recitation at a time. When it cannot run here, or falls behind, the server follows
// the reciter instead.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

import '../data/api.dart';
import '../data/library.dart';
import '../data/settings.dart';
import 'ear.dart';
import 'ear_isolate.dart';

class _Session {
  final int id;
  final void Function(List<Message>) onOut;
  final void Function() onDone;
  final void Function() onLag;
  double sentS = 0, heardS = 0;
  double soughtS = -1; // the audio sent when the app last sent the reciter on: what was heard up to it, not taken
  _Session(this.id, this.onOut, this.onDone, this.onLag);
}

/// The ear isolate as started: its model's version, its port once the model is loaded, and what prepare waits for.
class _Spawn {
  final String version;
  final ReceivePort inbox = ReceivePort();
  final Completer<SendPort> loaded = Completer(); // the model loaded (or failed)
  Completer<double>? texts; // ...then the texts taken: its speed (0: not measured)
  final Stopwatch since = Stopwatch()..start();
  SendPort? port;
  bool closed = false;
  _Spawn(this.version) {
    loaded.future.ignore(); // a failure is seen by prepare, if it comes after
  }
}

class Ear extends ChangeNotifier {
  EarStatus status = EarStatus.off;
  _Spawn? _spawn;
  _Session? _session;
  int _sessions = 0;
  String? _version; // the model this ear runs, or is getting ready
  ModelSource? _source;
  Library? _lib; // as last prepared, for retry()
  Settings? _settings;

  SendPort? get _port => _spawn?.port;

  /// The model this ear runs (or gets ready).
  ModelSource? get source => _source;
  bool get ready => status.kind == EarKind.ready;

  /// The model is on its way (downloading the first time, or loading as the app opens): a recitation started now waits
  /// for it. Not when it failed on this phone before (it would likely fail again: the server follows meanwhile).
  bool get coming => (status.kind == EarKind.loading || status.kind == EarKind.starting) && !_broke;
  bool _broke = false; // the model failed to start, or to hear, since the app opened

  /// For the screen tests: how the ear is, without a model.
  @visibleForTesting
  void debugSet(EarStatus s, {bool broke = false}) {
    _broke = broke; // [broke]: as if it failed on this phone before
    _set(s);
  }

  void _set(EarStatus s) {
    if (s.kind == EarKind.ready && earWaitS > 0 && !_waited) {
      _waited = true; // trying (TALQIN_EAR_WAIT): ready a while later
      Future<void>.delayed(Duration(seconds: earWaitS), () => _set(s));
      return;
    }
    status = s;
    notifyListeners();
  }

  bool _waited = false;

  /// Where the model [version]'s files are kept, and the folder of all the versions.
  static Future<(File, File, Directory)> _files(String version) async {
    final root = Directory('${(await getApplicationSupportDirectory()).path}/stream');
    return (File('${root.path}/$version/model.int8.onnx'), File('${root.path}/$version/tokens.txt'), root);
  }

  static Future<bool> _have(File model, File tokens, int size) async =>
      await model.exists() && await model.length() == size && await tokens.exists();

  /// As the app opens, before the texts are read: the model that comes with the app for [riwayah] starts loading at
  /// once if it is on the phone (the slow part; prepare then only gives it the texts).
  Future<void> warm(String riwayah) async {
    try {
      final j = jsonDecode(await rootBundle.loadString('assets/riwayat/$riwayah/model.json')) as Map<String, dynamic>;
      final stream = ModelSource.fromJson(j);
      final (model, tokens, _) = await _files(stream.version);
      if (!await _have(model, tokens, stream.size) || _version != null || _spawn != null) return; // prepare first
      _set(const EarStatus(EarKind.starting));
      _start(stream.version, model, tokens);
    } on Object catch (e) {
      debugPrint('ear: $e');
    }
  }

  /// The ear isolate, on the model [version]'s files: it loads the model, then waits for the texts.
  _Spawn _start(String version, File model, File tokens) {
    final sp = _spawn = _Spawn(version);
    sp.inbox.listen((m) => _take(sp, m as FromEar));
    final setup = EarSetup(
        model: model.path,
        tokens: tokens.path,
        threads: Platform.numberOfProcessors >= 4 ? 2 : 1,
        reply: sp.inbox.sendPort);
    Isolate.spawn(earMain, setup, debugName: 'ear').then((_) {}, onError: (Object e) {
      if (!sp.loaded.isCompleted) sp.loaded.completeError(e);
    });
    return sp;
  }

  /// Gets the model ready in the background, for the library's riwayah (again when its model changes).
  Future<void> prepare(Library lib, Settings settings) async {
    _lib = lib;
    _settings = settings;
    final sources = lib.modelSources, sounds = lib.sounds, index = lib.index;
    // always when it can: the phone follows the reciter itself whenever it is fast enough (else the server does)
    if (sources.isEmpty || sounds == null || index == null) {
      await close();
      _set(EarStatus.off);
      return;
    }
    final stream = sources.first;
    if (_version == stream.version && status.kind != EarKind.error) return; // ready, or on its way
    // claimed before anything is awaited: a second call meanwhile returns just above
    final version = _version = stream.version;
    _source = stream;
    // loading since the app opened (warm): only the texts to give it
    final warmed = _spawn?.version == version && status.kind == EarKind.starting ? _spawn : null;
    // at once: a recitation started now waits for it
    _set(warmed != null ? const EarStatus(EarKind.starting) : EarStatus(EarKind.loading, total: stream.size));
    if (warmed == null) await close(keepVersion: true);
    var started = warmed != null;
    try {
      final (model, tokens, root) = await _files(version);
      var sp = warmed;
      if (sp == null) {
        await model.parent.create(recursive: true);
        final have = await _have(model, tokens, stream.size);
        if (have) _set(const EarStatus(EarKind.starting)); // not "preparing": it only loads
        if (!await model.exists() || await model.length() != stream.size) {
          await _fetch(lib, sources, (s) => s.model, model, stream.sha256['model.int8.onnx'], size: stream.size,
              progress: (got, total) {
            if (_version == version) _set(EarStatus(EarKind.loading, loaded: got, total: total > 0 ? total : stream.size));
          });
        }
        if (!await tokens.exists()) await _fetch(lib, sources, (s) => s.tokens, tokens, stream.sha256['tokens.txt']);
        if (_version != version) return;
        if (!have) _set(EarStatus(EarKind.loading, loaded: stream.size, total: stream.size));
        started = true;
        sp = _start(version, model, tokens);
      }
      final port = await sp.loaded.future;
      if (_version != version || sp.closed) return;
      final known = settings.speedOf(version);
      final q = index.q;
      final texts = sp.texts = Completer();
      port.send(EarTexts(
          sounds: sounds, sura: Uint8List.fromList(q.sura), ayah: Uint16List.fromList(q.ayah), speedTest: known == 0));
      final speed = await texts.future;
      if (_version != version || sp.closed) return;
      final s = speed > 0 ? speed : known;
      settings.setSpeed(version, s);
      _broke = false;
      debugPrint('ear: the streaming model runs ${s.toStringAsFixed(1)}x faster than real time here'
          '${speed > 0 ? ' (measured now)' : ''}, ready ${sp.since.elapsedMilliseconds} ms after it began loading'
          '${warmed != null ? ' (as the app opened)' : ''}');
      _set(EarStatus(s >= minEarSpeed ? EarKind.ready : EarKind.slow, speed: s));
      unawaited(_forget(root, version));
    } on Object catch (e) {
      debugPrint('ear: following on the phone is off ($e)');
      if (_version == version) {
        if (started) _broke = true; // on the phone, and it did not start (not the download)
        await close(keepVersion: true);
        _set(EarStatus(EarKind.error, why: '$e'));
      }
    }
  }

  /// The older models' files, once this one is ready (a failure here changes nothing).
  static Future<void> _forget(Directory root, String version) async {
    try {
      await for (final old in root.list()) {
        if (old is Directory && !old.path.endsWith('/$version')) await old.delete(recursive: true);
      }
    } on Object catch (e) {
      debugPrint('ear: older models not deleted ($e)');
    }
  }

  /// One of the model's files, from the first source that gives it whole and right (its size, its SHA-256).
  Future<void> _fetch(Library lib, List<ModelSource> sources, String Function(ModelSource) url, File dest, String? sha,
      {int? size, void Function(int got, int total)? progress}) async {
    Object? last;
    for (final src in sources) {
      try {
        await lib.api.download(url(src), dest, progress: progress);
        if (size != null && await dest.length() != size) throw ApiError('${url(src)}: ${await dest.length()} bytes, not $size');
        if (sha != null) {
          final path = dest.path;
          final got = await Isolate.run(() async => (await crypto.sha256.bind(File(path).openRead()).first).toString());
          if (got != sha) throw ApiError('${url(src)}: not the expected file (SHA-256 $got)');
        }
        return;
      } on Object catch (e) {
        debugPrint('ear: $e');
        last = e;
        if (await dest.exists()) await dest.delete();
      }
    }
    throw last ?? ApiError('no source for ${dest.path}');
  }

  /// Tries again after a failure (no internet the first time, for example).
  void retry() {
    if (status.kind == EarKind.error && _lib != null) prepare(_lib!, _settings!);
  }

  void _take(_Spawn sp, FromEar m) {
    if (sp.closed) {
      // closed while its model loaded: it is let go now
      if (m is EarLoaded) m.port.send(const EarClose());
      sp.inbox.close();
      return;
    }
    final s = _session;
    switch (m) {
      case EarLoaded(:final port):
        sp.port = port;
        sp.loaded.complete(port);
      case EarOut(:final session, :final msgs, :final heardS):
        if (s == null || s.id != session) return; // an earlier recitation
        s.heardS = heardS;
        // heard from audio given before the reciter was sent on (in flight as the app sent them): said before it
        if (heardS <= s.soughtS) return;
        if (msgs.isNotEmpty) s.onOut(msgs);
      case EarDone(:final session):
        if (s != null && s.id == session) s.onDone();
      case EarFailed(:final why) when !sp.loaded.isCompleted:
        sp.loaded.completeError(ApiError(why)); // the model did not load
      case EarFailed(:final why) when sp.texts != null && !sp.texts!.isCompleted:
        sp.texts!.completeError(ApiError(why)); // ...or did not take the texts
      case EarFailed(:final why):
        debugPrint('ear: failed ($why), the server takes over');
        _broke = true;
        _set(EarStatus(EarKind.error, why: why));
        _session = null;
        s?.onLag();
      case EarReady(:final speed):
        if (!(sp.texts?.isCompleted ?? true)) sp.texts!.complete(speed);
    }
  }

  /// Follows a recitation from [word] (null: unknown, looked for first on the pages [near]); what it hears goes to
  /// onOut. onLag: it cannot keep up.
  void begin(int? word, TrackOptions opts,
      {(int, int)? within,
      (int, int)? near,
      required void Function(List<Message>) onOut,
      required void Function() onDone,
      required void Function() onLag}) {
    final s = _session = _Session(++_sessions, onOut, onDone, onLag);
    _port?.send(EarStart(s.id, word, opts, within, near));
  }

  /// 0.1 s of 16 kHz audio from the microphone.
  void feed(Float32List pcm) {
    final s = _session;
    if (s == null || _port == null) return;
    _port!.send(EarAudio(pcm));
    s.sentS += pcm.length / 16000;
    if (s.sentS > 3 && s.sentS - s.heardS > maxEarLagS) {
      debugPrint('ear: ${(s.sentS - s.heardS).toStringAsFixed(1)} s behind, the server takes over');
      _session = null;
      s.onLag();
    }
  }

  void seek(int word) {
    final s = _session;
    if (s == null) return;
    s.soughtS = s.sentS;
    _port?.send(EarSeek(word));
  }

  /// The recitation ended: the last phrase is placed, then onDone.
  void finish() {
    if (_session != null) _port?.send(const EarStop());
  }

  /// Stops listening to this recitation at once.
  void end() => _session = null;

  Future<void> close({bool keepVersion = false}) async {
    _session = null;
    final sp = _spawn;
    _spawn = null;
    if (sp != null) {
      sp.closed = true;
      if (sp.port != null) {
        sp.port!.send(const EarClose());
        sp.inbox.close();
      } // else: let go once its model is loaded (_take)
      if (!sp.loaded.isCompleted) sp.loaded.completeError(ApiError('closed'));
      if (!(sp.texts?.isCompleted ?? true)) sp.texts!.completeError(ApiError('closed'));
    }
    if (!keepVersion) _version = null;
  }
}
