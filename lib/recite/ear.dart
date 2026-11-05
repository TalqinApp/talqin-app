// The streaming model on this phone (ear_isolate.dart): getting it ready once (the model is downloaded once from
// Hugging Face, or the server, checked, then kept), whether this phone is fast enough, and following one recitation at
// a time. When it cannot run here, or
// falls behind, the server follows the reciter instead. The Dart twin of talqin-web's src/device/device.ts.
import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

import '../data/api.dart';
import '../data/library.dart';
import '../data/settings.dart';
import 'ear_isolate.dart';

enum EarKind {
  off, // no streaming model on the server, or turned off in the settings
  loading, // downloading the model (the first time), then starting it
  starting, // the model is on the phone: it loads in a few seconds (every time the app opens)
  ready,
  slow, // too slow on this phone: the server follows
  error,
}

@immutable
class EarStatus {
  final EarKind kind;
  final int loaded, total; // loading: bytes of the model downloaded so far
  final double speed; // times faster than real time
  final String why;

  const EarStatus(this.kind, {this.loaded = 0, this.total = 0, this.speed = 0, this.why = ''});

  static const off = EarStatus(EarKind.off);
}

const _minSpeed = 1.5; // times real time: below it the phone could not keep up with a reciter
// seconds the phone may fall behind the microphone before the server takes over (--dart-define=TALQIN_LAG=0.01 tries it)
final _maxLagS = double.tryParse(const String.fromEnvironment('TALQIN_LAG')) ?? 1.5;

class _Session {
  final int id;
  final void Function(List<Message>) onOut;
  final void Function() onDone;
  final void Function() onLag;
  double sentS = 0, heardS = 0;
  _Session(this.id, this.onOut, this.onDone, this.onLag);
}

class Ear extends ChangeNotifier {
  EarStatus status = EarStatus.off;
  SendPort? _port;
  ReceivePort? _inbox;
  _Session? _session;
  int _sessions = 0;
  String? _version; // the model this ear runs, or is getting ready
  ModelSource? _source;
  Library? _lib; // as last prepared, for retry()
  Settings? _settings;

  /// The model this ear runs (or gets ready).
  ModelSource? get source => _source;
  bool get ready => status.kind == EarKind.ready;

  /// For the screen tests: how the ear is, without a model.
  @visibleForTesting
  void debugSet(EarStatus s) => _set(s);

  void _set(EarStatus s) {
    status = s;
    notifyListeners();
  }

  /// Gets the model ready in the background, for the library's riwayah (again when its model changes).
  Future<void> prepare(Library lib, Settings settings) async {
    _lib = lib;
    _settings = settings;
    final sources = lib.modelSources, sounds = lib.sounds, index = lib.index;
    if (!settings.deviceTracking || sources.isEmpty || sounds == null || index == null) {
      await close();
      _set(EarStatus.off);
      return;
    }
    final stream = sources.first;
    if (_version == stream.version && status.kind != EarKind.error) return; // ready, or on its way
    // claimed before anything is awaited: a second call meanwhile returns just above
    final version = _version = stream.version;
    _source = stream;
    await close(keepVersion: true);
    _set(EarStatus(EarKind.loading, total: stream.size));
    try {
      final root = Directory('${(await getApplicationSupportDirectory()).path}/stream');
      final dir = await Directory('${root.path}/$version').create(recursive: true);
      final model = File('${dir.path}/model.int8.onnx'), tokens = File('${dir.path}/tokens.txt');
      final have = await model.exists() && await model.length() == stream.size && await tokens.exists();
      if (have) _set(const EarStatus(EarKind.starting)); // not "preparing": it only loads
      if (!await model.exists() || await model.length() != stream.size) {
        await _fetch(lib, sources, (s) => s.model, model, stream.sha256['model.int8.onnx'], size: stream.size,
            progress: (got, total) {
          if (_version == version) _set(EarStatus(EarKind.loading, loaded: got, total: total > 0 ? total : stream.size));
        });
      }
      if (!await tokens.exists()) await _fetch(lib, sources, (s) => s.tokens, tokens, stream.sha256['tokens.txt']);
      await for (final old in root.list()) {
        if (old is Directory && !old.path.endsWith('/$version')) await old.delete(recursive: true); // older models
      }
      if (_version != version) return;
      if (!have) _set(EarStatus(EarKind.loading, loaded: stream.size, total: stream.size));
      final known = settings.speedOf(version);
      final q = index.q;
      final watch = Stopwatch()..start();
      final inbox = _inbox = ReceivePort();
      final first = Completer<FromEar>();
      inbox.listen((m) => first.isCompleted ? _take(m as FromEar) : first.complete(m as FromEar));
      await Isolate.spawn(
          earMain,
          EarSetup(
            model: model.path,
            tokens: tokens.path,
            sounds: sounds,
            sura: Uint8List.fromList(q.sura),
            ayah: Uint16List.fromList(q.ayah),
            speedTest: known == 0,
            threads: Platform.numberOfProcessors >= 4 ? 2 : 1,
            reply: inbox.sendPort,
          ),
          debugName: 'ear');
      switch (await first.future) {
        case EarReady(:final speed, :final port):
          if (_version != version) return;
          _port = port;
          final s = speed > 0 ? speed : known;
          settings.setSpeed(version, s);
          debugPrint('ear: the streaming model runs ${s.toStringAsFixed(1)}x faster than real time here'
              '${speed > 0 ? ' (measured now)' : ''}, loaded in ${watch.elapsedMilliseconds} ms');
          _set(EarStatus(s >= _minSpeed ? EarKind.ready : EarKind.slow, speed: s));
        case EarFailed(:final why):
          throw ApiError(why);
        default:
          throw ApiError('the ear did not start');
      }
    } on Object catch (e) {
      debugPrint('ear: following on the phone is off ($e)');
      if (_version == version) {
        await close(keepVersion: true);
        _set(EarStatus(EarKind.error, why: '$e'));
      }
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

  /// Waits while the model only loads (it is on the phone), at most [limit]: a recitation started meanwhile is then
  /// followed on the phone, not handed to the server.
  Future<void> loaded({Duration limit = const Duration(seconds: 20)}) async {
    if (status.kind != EarKind.starting) return;
    final done = Completer<void>();
    void check() {
      if (status.kind != EarKind.starting && !done.isCompleted) done.complete();
    }

    addListener(check);
    try {
      await done.future.timeout(limit, onTimeout: () {});
    } finally {
      removeListener(check);
    }
  }

  /// Tries again after a failure (no internet the first time, for example).
  void retry() {
    if (status.kind == EarKind.error && _lib != null) prepare(_lib!, _settings!);
  }

  void _take(FromEar m) {
    final s = _session;
    switch (m) {
      case EarOut(:final session, :final msgs, :final heardS):
        if (s == null || s.id != session) return; // an earlier recitation
        s.heardS = heardS;
        if (msgs.isNotEmpty) s.onOut(msgs);
      case EarDone(:final session):
        if (s != null && s.id == session) s.onDone();
      case EarFailed(:final why):
        debugPrint('ear: failed ($why), the server takes over');
        _set(EarStatus(EarKind.error, why: why));
        _session = null;
        s?.onLag();
      case EarReady():
        break;
    }
  }

  /// Follows a recitation from [word] (null: unknown); what it hears goes to onOut. onLag: it cannot keep up.
  void begin(int? word, TrackOptions opts,
      {required void Function(List<Message>) onOut, required void Function() onDone, required void Function() onLag}) {
    final s = _session = _Session(++_sessions, onOut, onDone, onLag);
    _port?.send(EarStart(s.id, word, opts));
  }

  /// 0.1 s of 16 kHz audio from the microphone.
  void feed(Float32List pcm) {
    final s = _session;
    if (s == null || _port == null) return;
    _port!.send(EarAudio(pcm));
    s.sentS += pcm.length / 16000;
    if (s.sentS > 3 && s.sentS - s.heardS > _maxLagS) {
      debugPrint('ear: ${(s.sentS - s.heardS).toStringAsFixed(1)} s behind, the server takes over');
      _session = null;
      s.onLag();
    }
  }

  void seek(int word) {
    if (_session != null) _port?.send(EarSeek(word));
  }

  /// The recitation ended: the last phrase is placed, then onDone.
  void finish() {
    if (_session != null) _port?.send(const EarStop());
  }

  /// Stops listening to this recitation at once.
  void end() => _session = null;

  /// Deletes the downloaded model (the settings' switch turned off).
  Future<void> forget() async {
    await close();
    final root = Directory('${(await getApplicationSupportDirectory()).path}/stream');
    if (await root.exists()) await root.delete(recursive: true);
    _set(EarStatus.off);
  }

  Future<void> close({bool keepVersion = false}) async {
    _session = null;
    _port?.send(const EarClose());
    _port = null;
    _inbox?.close();
    _inbox = null;

    if (!keepVersion) _version = null;
  }
}
