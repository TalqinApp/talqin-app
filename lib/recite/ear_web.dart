// The streaming model in the browser (ear.dart; ear_io.dart on a phone): web_ear/worker.ts in a Web Worker, built into
// web/ear/worker.js (sherpa-onnx in WebAssembly, and @talqin/tracker, the TypeScript copy of the phone's tracker). It
// keeps the model in the browser after the first download. The same Ear as on a phone, for recitation.dart.
import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:talqin_tracker/talqin_tracker.dart';
import 'package:web/web.dart' as web;

import '../data/library.dart';
import '../data/settings.dart';
import '../data/storage.dart';
import 'ear.dart';

class _Session {
  final int id;
  final void Function(List<Message>) onOut;
  final void Function() onDone;
  final void Function() onLag;
  double sentS = 0, heardS = 0;
  double soughtS = -1; // the audio sent when the app last sent the reciter on: what was heard up to it, not taken
  _Session(this.id, this.onOut, this.onDone, this.onLag);
}

class Ear extends ChangeNotifier {
  EarStatus status = EarStatus.off;
  web.Worker? _worker;
  _Session? _session;
  int _sessions = 0;
  String? _version; // the model this ear runs, or is getting ready
  ModelSource? _source;
  Library? _lib; // as last prepared, for retry()
  Settings? _settings;

  /// The model this ear runs (or gets ready).
  ModelSource? get source => _source;
  bool get ready => status.kind == EarKind.ready;

  /// The model is on its way (downloading the first time, or loading as the page opens): a recitation started now
  /// waits for it. Not when it failed in this browser before (it would likely fail again: the server follows meanwhile).
  bool get coming => (status.kind == EarKind.loading || status.kind == EarKind.starting) && !_broke;
  bool _broke = false; // the model failed to start, or to hear, since the page opened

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

  /// As the page opens: nothing yet in the browser (the worker starts with the texts, in prepare).
  Future<void> warm(String riwayah) async {}

  /// Gets the model ready in the worker, for the library's riwayah (again when its model changes).
  Future<void> prepare(Library lib, Settings settings) async {
    _lib = lib;
    _settings = settings;
    final sources = lib.modelSources, sounds = lib.sounds, index = lib.index;
    if (sources.isEmpty || sounds == null || index == null) {
      await close();
      _set(EarStatus.off);
      return;
    }
    final stream = sources.first;
    if (_version == stream.version && status.kind != EarKind.error) return; // ready, or on its way
    final version = _version = stream.version;
    _source = stream;
    _set(EarStatus(EarKind.loading, total: stream.size)); // at once: a recitation started now waits for it
    await close(keepVersion: true);
    try {
      // absolute addresses: the worker resolves its own relative ones against its script, not the page
      final base = Uri.parse(web.document.baseURI);
      final worker = _worker = web.Worker(base.resolve('ear/worker.js').toString().toJS);
      worker.onmessage = ((web.MessageEvent e) => _take(version, e.data)).toJS;
      worker.onerror = ((web.Event _) => _failed(version, 'the ear could not start')).toJS;
      final q = index.q;
      worker.postMessage({
        'type': 'init',
        'base': base.resolve('ear/sherpa-onnx/').toString(),
        'model': [for (final s in sources) lib.api.uri(s.model).toString()],
        'tokens': [for (final s in sources) lib.api.uri(s.tokens).toString()],
        // the key Cloudflare asks of Talqin's files (none for the server's copy)
        'headers': {
          for (final s in sources)
            for (final u in [lib.api.uri(s.model), lib.api.uri(s.tokens)]) u.toString(): storageHeaders(u),
        },
        'sha': stream.sha256['model.int8.onnx'],
        'sounds': sounds,
        'version': version,
        'sura': Uint8List.fromList(q.sura),
        'ayah': Uint16List.fromList(q.ayah),
        'check': settings.speedOf(version) == 0,
      }.jsify());
    } on Object catch (e) {
      _failed(version, '$e');
    }
  }

  void _take(String version, JSAny? data) {
    if (_version != version) return; // an earlier model's worker
    final m = (data.dartify() as Map).cast<String, Object?>();
    final s = _session;
    switch (m['type']) {
      case 'progress':
        final total = (m['total'] as num).toInt();
        _set(EarStatus(EarKind.loading, loaded: (m['loaded'] as num).toInt(), total: total > 0 ? total : status.total));
      case 'starting':
        _set(const EarStatus(EarKind.starting));
      case 'ready':
        final measured = (m['speed'] as num).toDouble();
        final speed = measured > 0 ? measured : _settings!.speedOf(version);
        _settings!.setSpeed(version, speed);
        _broke = false;
        debugPrint('ear: the streaming model runs ${speed.toStringAsFixed(1)}x faster than real time in this browser');
        _set(EarStatus(speed >= minEarSpeed ? EarKind.ready : EarKind.slow, speed: speed));
      case 'error':
        _failed(version, m['message'] as String? ?? 'the ear failed');
      case 'out':
        if (s == null || s.id != (m['session'] as num).toInt()) return; // an earlier recitation
        s.heardS = (m['t'] as num).toDouble();
        // heard from audio given before the reciter was sent on (in flight as the app sent them): said before it
        if (s.heardS <= s.soughtS) return;
        final msgs = [
          for (final j in jsonDecode(m['json'] as String) as List) ?Message.fromJson(j as Map<String, dynamic>),
        ];
        if (msgs.isNotEmpty) s.onOut(msgs);
      case 'done':
        if (s != null && s.id == (m['session'] as num).toInt()) s.onDone();
    }
  }

  void _failed(String version, String why) {
    if (_version != version) return;
    debugPrint('ear: following in the browser is off ($why)');
    // in the browser and it did not start, or stopped hearing (not the download)
    if (status.kind != EarKind.loading) _broke = true;
    final s = _session;
    _session = null;
    _worker?.terminate();
    _worker = null;
    _set(EarStatus(EarKind.error, why: why));
    s?.onLag(); // during a recitation: the server takes over
  }

  /// Tries again after a failure (no internet the first time, for example).
  void retry() {
    if (status.kind == EarKind.error && _lib != null) prepare(_lib!, _settings!);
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
    _worker?.postMessage({
      'type': 'start',
      'session': s.id,
      'word': word,
      'opts': {'find': opts.find, 'jumps': opts.jumps, 'pieces': opts.pieces, 'places': opts.places},
      if (within != null) 'within': [within.$1, within.$2], // a lesson: only its words are searched
      if (near != null) 'near': [near.$1, near.$2], // the pages in view: looked for there first
    }.jsify());
  }

  /// 0.1 s of 16 kHz audio from the microphone.
  void feed(Float32List pcm) {
    final s = _session, w = _worker;
    if (s == null || w == null) return;
    w.postMessage({'type': 'audio', 'pcm': pcm}.jsify());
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
    _worker?.postMessage({'type': 'seek', 'word': word}.jsify());
  }

  /// The recitation ended: the last phrase is placed, then onDone.
  void finish() {
    if (_session != null) _worker?.postMessage({'type': 'stop'}.jsify());
  }

  /// Stops listening to this recitation at once.
  void end() => _session = null;

  Future<void> close({bool keepVersion = false}) async {
    _session = null;
    _worker?.terminate();
    _worker = null;
    if (!keepVersion) _version = null;
  }
}
