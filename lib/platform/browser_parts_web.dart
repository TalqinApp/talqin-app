// The shared recordings' parts in the browser's Cache Storage: each part two entries (its audio, then its description:
// written last, so a part is whole once its description is there), in the order kept. They stay when the tab closes
// and go once the server has them. No Cache Storage (an old browser, a private window): kept in memory instead.
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import '../data/recording_parts.dart';

RecordingParts? browserParts() => _CacheParts();

class _CacheParts implements RecordingParts {
  static const _name = 'talqin-recordings';
  static const _root = '/__recordings__/';
  Future<web.Cache>? _opened;
  final _memory = <String, Map<String, (String, Uint8List)>>{}; // no Cache Storage here

  Future<web.Cache?> _cache() async {
    try {
      return await (_opened ??= web.window.caches.open(_name).toDart);
    } on Object {
      return null;
    }
  }

  String _url(String who, String id, String kind) =>
      '${web.window.location.origin}$_root${Uri.encodeComponent(who)}/${Uri.encodeComponent(id)}.$kind';

  @override
  Future<void> put(String who, String id, Uint8List wav, String meta) async {
    final c = await _cache();
    if (c == null) {
      (_memory[who] ??= {})[id] = (meta, wav);
      return;
    }
    await c.put(_url(who, id, 'wav').toJS, web.Response(wav.toJS)).toDart;
    await c.put(_url(who, id, 'json').toJS, web.Response(meta.toJS)).toDart;
  }

  @override
  Future<List<String>> ids(String who) async {
    final c = await _cache();
    if (c == null) return [...?_memory[who]?.keys];
    final prefix = '${web.window.location.origin}$_root${Uri.encodeComponent(who)}/';
    return [
      for (final r in (await c.keys().toDart).toDart)
        if (r.url.startsWith(prefix) && r.url.endsWith('.json'))
          Uri.decodeComponent(r.url.substring(prefix.length, r.url.length - '.json'.length)),
    ];
  }

  @override
  Future<(String, Uint8List)> get(String who, String id) async {
    final c = await _cache();
    if (c == null) return _memory[who]![id]!;
    final meta = await c.match(_url(who, id, 'json').toJS).toDart;
    final wav = await c.match(_url(who, id, 'wav').toJS).toDart;
    if (meta == null || wav == null) throw StateError('recording $id: not whole');
    return ((await meta.text().toDart).toDart, (await wav.arrayBuffer().toDart).toDart.asUint8List());
  }

  @override
  Future<void> drop(String who, String id) async {
    final c = await _cache();
    if (c == null) {
      _memory[who]?.remove(id);
      return;
    }
    await c.delete(_url(who, id, 'json').toJS).toDart;
    await c.delete(_url(who, id, 'wav').toJS).toDart;
  }

  @override
  Future<void> clear(String who) async {
    _memory.remove(who);
    for (final id in await ids(who)) {
      await drop(who, id);
    }
  }

  @override
  Future<void> trim(String who, int bytes) async {
    final c = await _cache();
    final all = await ids(who);
    final sizes = <int>[];
    for (final id in all) {
      if (c == null) {
        sizes.add(_memory[who]![id]!.$2.length);
      } else {
        final wav = await c.match(_url(who, id, 'wav').toJS).toDart;
        sizes.add(wav == null ? 0 : (await wav.blob().toDart).size);
      }
    }
    var total = sizes.fold(0, (a, b) => a + b);
    for (var i = 0; i < all.length && total > bytes; i++) {
      await drop(who, all[i]);
      total -= sizes[i];
    }
  }
}
