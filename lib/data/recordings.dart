// The reader's recitations, shared by their choice to train Talqin (talqin-api's recordings.py; the dashboard's
// NewRecordings). Asked once after signing in. Then each recitation is kept here as it ends (its audio, in parts of
// at most 10 minutes, with the phrases the tracker heard), sent on Wi-Fi (or any network, if the reader allows), and
// deleted here once the server has it. In the browser, sent right away (no Wi-Fi to wait for). The server cuts the
// phrases at their pauses and times each word.
import 'dart:async';
import 'dart:convert';
import 'dart:io' show Directory, File;
import 'dart:math' as math;

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

import '../recite/audio.dart';
import '../recite/recitation.dart' show Tracking;
import 'account.dart';
import 'activity.dart';
import 'api.dart';
import 'settings.dart';

const maxPartS = 10 * 60.0; // seconds of audio in one part (the server takes up to 12 minutes)
const restS = 30.0; // a longer silence between phrases ends a part (the silence is not sent)
const keptBytes = 300 * 1024 * 1024; // parts waiting to be sent, at most: the oldest go first

/// The server will never take this part (not a recitation it can use): it is not kept here either.
class RecordingRefused implements Exception {
  final String why;
  RecordingRefused(this.why);
  @override
  String toString() => 'refused: $why';
}

abstract class RecordingsServer {
  /// One part: its id, what it is (JSON), and its audio (WAV).
  Future<void> upload(String token, String id, String meta, Uint8List wav);

  /// All of the reader's shared recordings: how many were deleted.
  Future<int> deleteAll(String token);
}

class HttpRecordingsServer implements RecordingsServer {
  final Api Function() api; // the API's address can change in the settings
  HttpRecordingsServer(this.api);

  @override
  Future<void> upload(String token, String id, String meta, Uint8List wav) async {
    final (status, body) = await api().upload(
      'PUT',
      '/v1/me/recordings/$id',
      fields: {'meta': meta},
      fileField: 'audio',
      bytes: wav,
      token: token,
    );
    if (status == 200) return;
    // signed out, too busy, the server's own trouble: later; anything else it will never take
    if (status == 401 || status == 408 || status == 429 || status >= 500) throw ApiError('PUT recording', status);
    throw RecordingRefused('$status $body');
  }

  @override
  Future<int> deleteAll(String token) async {
    final (status, body) = await api().send('DELETE', '/v1/me/recordings', token: token);
    if (status != 200) throw ApiError('DELETE recordings', status);
    return ((body as Map?)?['deleted'] as num?)?.toInt() ?? 0;
  }
}

/// A recitation's phrases (sorted, with their place or a special one) in parts to send: [(start, end, phrases)] in
/// seconds of the recitation, within the audio still kept ([start]..[end]). A part ends at a long rest or after
/// [maxPartS]; around its phrases, 1 s before and 1.5 s after (the server finds the voice), never into the next part.
List<(double, double, List<Piece>)> partsOf(List<Piece> phrases, double start, double end) {
  final groups = <List<Piece>>[];
  for (final p in phrases) {
    if (p.t0 < start) continue; // its audio is no longer kept (only the last 30 minutes are)
    final g = groups.isEmpty ? null : groups.last;
    if (g == null || p.t0 - g.last.t1 > restS || p.t1 + 1.5 - (g.first.t0 - 1.0) > maxPartS) {
      groups.add([p]);
    } else {
      g.add(p);
    }
  }
  return [
    for (var i = 0; i < groups.length; i++)
      (
        math.max(
          math.max(start, groups[i].first.t0 - 1.0),
          i > 0 ? (groups[i - 1].last.t1 + groups[i].first.t0) / 2 : 0,
        ),
        math.min(
          math.min(end, groups[i].last.t1 + 1.5),
          i + 1 < groups.length ? (groups[i].last.t1 + groups[i + 1].first.t0) / 2 : double.infinity,
        ),
        groups[i],
      ),
  ];
}

class Recordings extends ChangeNotifier {
  final Settings settings;
  final Account account;
  final RecordingsServer server;
  final Directory? dir; // tests: here, instead of the app's folder
  final Future<bool> Function() onWifi;
  late final _Parts _parts = kIsWeb ? _MemoryParts() : _FileParts(dir);
  int waiting = 0; // the signed-in reader's parts kept here, not sent yet
  bool sending = false;
  bool keepOnDelete = true; // deleting the account: its shared recordings stay (linked to no one), unless false
  Timer? _soon;
  String? _seen;

  Recordings({
    required this.settings,
    required this.account,
    required this.server,
    this.dir,
    Future<bool> Function()? onWifi,
  }) : onWifi = onWifi ?? (kIsWeb ? _always : _wifi) {
    account.addListener(_onAccount);
    _onAccount();
  }

  static Future<bool> _always() async => true; // a browser cannot tell Wi-Fi from mobile data

  static Future<bool> _wifi() async {
    final r = await Connectivity().checkConnectivity();
    return r.contains(ConnectivityResult.wifi) || r.contains(ConnectivityResult.ethernet);
  }

  void _onAccount() {
    if (account.uid == _seen) return;
    _seen = account.uid;
    _count();
    if (_seen != null) soon(); // signed in: what waited for them goes
  }

  /// Whether the signed-in reader shares their recitations: null when not signed in, or not asked yet.
  bool? get sharing {
    final uid = account.uid;
    return uid == null ? null : settings.shareOf(uid);
  }

  /// Sharing on or off; off deletes the parts not sent yet (what was sent stays until the reader deletes it).
  Future<void> setSharing(bool on) async {
    final uid = account.uid;
    if (uid == null) return;
    settings.setShareOf(uid, on);
    if (!on) await _clear(uid);
    notifyListeners();
    if (on) soon();
  }

  /// Something of theirs reached the server (so there is something there to delete).
  bool get sharedAny {
    final uid = account.uid;
    return uid != null && settings.sharedAny(uid);
  }

  /// What the reader chose to say about themselves (sex: M, F; age: under_18, 18_25, 26_35, 36_50, over_50;
  /// tajweed: knows, unknown), sent with each recording.
  Map<String, String> get details {
    final uid = account.uid;
    final json = uid == null ? null : settings.readerOf(uid);
    if (json == null) return {};
    try {
      return (jsonDecode(json) as Map).cast<String, String>();
    } on Object {
      return {};
    }
  }

  void setDetail(String key, String? value) {
    final uid = account.uid;
    if (uid == null) return;
    final d = {...details};
    value == null ? d.remove(key) : d[key] = value;
    settings.setReaderOf(uid, d.isEmpty ? null : jsonEncode(d));
    notifyListeners();
  }

  /// A recitation ended: kept here to send, if the reader shares (Recitation.onRecorded).
  Future<void> keep(DateTime began, Session session, Recording audio, List<Piece> pieces, Tracking? tracking) async {
    final uid = account.uid;
    if (uid == null || settings.shareOf(uid) != true) return;
    final phrases = [
      for (final p in pieces)
        if ((p.w0 != null && p.w1 != null) || p.special != null) p,
    ]..sort((a, b) => a.t0.compareTo(b.t0));
    final parts = partsOf(phrases, audio.start, audio.end);
    if (parts.isEmpty) return;
    double r(double t) => (t * 1000).round() / 1000;
    try {
      for (final (k, (a, b, ps)) in parts.indexed) {
        final pcm = audio.slice(a, b);
        if (pcm.length < sr) continue;
        final id = '${session.id}-$k';
        final meta = {
          'riwayah': session.riwayah,
          'mode': session.mode,
          'app': appVersion,
          'tracking': tracking?.name,
          'at': began.add(Duration(milliseconds: (a * 1000).round())).toUtc().toIso8601String(),
          'reader': details,
          'pieces': [
            for (final p in ps)
              {
                't0': r(p.t0 - a),
                't1': r(p.t1 - a),
                if (p.w0 != null) 'w0': p.w0,
                if (p.w1 != null) 'w1': p.w1,
                if (p.special != null) 'special': p.special,
                'heard': p.heard,
                if (p.words != null) 'verdicts': [for (final v in p.words!) v.toJson()],
              },
          ],
        };
        await _parts.put(uid, id, wav(pcm), jsonEncode(meta));
      }
      await _parts.trim(uid);
    } on Object catch (e) {
      debugPrint('recordings: not kept: $e');
    }
    await _count();
    soon();
  }

  /// Sends what waits, a little later (after a recitation, back in the app, on Wi-Fi again, signed in).
  void soon([Duration wait = const Duration(seconds: 3)]) {
    _soon?.cancel();
    _soon = Timer(wait, send);
  }

  /// Sends the parts waiting, oldest first, if the reader shares and (unless they allow mobile data) on Wi-Fi.
  Future<void> send() async {
    final uid = account.uid;
    if (sending || uid == null || settings.shareOf(uid) != true) return;
    sending = true;
    notifyListeners();
    try {
      if (settings.wifiOnly && !await onWifi()) return;
      for (final id in await _parts.ids(uid)) {
        if (account.uid != uid || settings.shareOf(uid) != true) break;
        final token = await account.token();
        if (token == null) break;
        try {
          final (meta, audio) = await _parts.get(uid, id);
          await server.upload(token, id, meta, audio);
          settings.setSharedAny(uid, true);
        } on RecordingRefused catch (e) {
          debugPrint('recordings: $id $e');
        }
        await _parts.drop(uid, id);
        waiting = math.max(0, waiting - 1);
        notifyListeners();
      }
    } on Object catch (e) {
      debugPrint('recordings: not sent now: $e'); // no network, the server away: later
    } finally {
      sending = false;
      await _count();
    }
  }

  /// The reader's shared recordings deleted: on the server (and from there in the dashboard), and those waiting here.
  Future<int> deleteShared() async {
    final uid = account.uid, token = await account.token();
    if (uid == null || token == null) throw ApiError('signed out');
    await _clear(uid);
    final n = await server.deleteAll(token);
    settings.setSharedAny(uid, false);
    notifyListeners();
    return n;
  }

  /// The account [uid] was deleted: its parts not sent go, and its choices.
  Future<void> forget(String uid) async {
    await _clear(uid);
    settings
      ..setShareOf(uid, null)
      ..setReaderOf(uid, null)
      ..setSharedAny(uid, false);
  }

  Future<void> _clear(String uid) async {
    try {
      await _parts.clear(uid);
    } on Object catch (e) {
      debugPrint('recordings: $e');
    }
    await _count();
  }

  Future<void> _count() async {
    final uid = account.uid;
    var n = 0;
    try {
      n = uid == null ? 0 : (await _parts.ids(uid)).length;
    } on Object {
      // no folder yet
    }
    if (n != waiting) {
      waiting = n;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _soon?.cancel();
    account.removeListener(_onAccount);
    super.dispose();
  }
}

/// Where the parts wait to be sent: files on a phone (they wait for Wi-Fi, even across restarts), memory in the
/// browser (sent right away; one not sent before the page closes is lost).
abstract class _Parts {
  Future<void> put(String uid, String id, Uint8List wav, String meta);

  /// The parts ready to send, oldest first.
  Future<List<String>> ids(String uid);

  /// A part's description (JSON) and audio (WAV).
  Future<(String, Uint8List)> get(String uid, String id);

  Future<void> drop(String uid, String id);

  Future<void> clear(String uid);

  /// At most [keptBytes] waiting: the oldest go.
  Future<void> trim(String uid);
}

class _FileParts implements _Parts {
  final Directory? dir;

  _FileParts(this.dir);

  Future<Directory> _folder(String uid) async {
    final base = dir ?? Directory('${(await getApplicationSupportDirectory()).path}/recordings');
    return Directory('${base.path}/$uid');
  }

  @override
  Future<void> put(String uid, String id, Uint8List wav, String meta) async {
    final folder = await _folder(uid);
    await folder.create(recursive: true);
    final file = File('${folder.path}/$id.wav'), part = File('${folder.path}/$id.wav.part');
    await part.writeAsBytes(wav, flush: true);
    await part.rename(file.path);
    await File('${folder.path}/$id.json').writeAsString(meta, flush: true); // last: the part is whole
  }

  @override
  Future<List<String>> ids(String uid) async {
    final folder = await _folder(uid);
    if (!await folder.exists()) return [];
    final metas = [
      for (final f in await folder.list().toList())
        if (f is File && f.path.endsWith('.json'))
          (f.uri.pathSegments.last.replaceAll('.json', ''), await f.lastModified()),
    ]..sort((a, b) => a.$2 != b.$2 ? a.$2.compareTo(b.$2) : _byPart(a.$1, b.$1)); // a recitation's parts in order
    return [for (final (id, _) in metas) id];
  }

  /// Two ids written at the same moment: the same recitation's parts by number (`recitation-part`), else by name.
  static int _byPart(String a, String b) {
    final ia = a.lastIndexOf('-'), ib = b.lastIndexOf('-');
    if (ia < 0 || ib < 0 || a.substring(0, ia) != b.substring(0, ib)) return a.compareTo(b);
    return (int.tryParse(a.substring(ia + 1)) ?? 0).compareTo(int.tryParse(b.substring(ib + 1)) ?? 0);
  }

  @override
  Future<(String, Uint8List)> get(String uid, String id) async {
    final folder = await _folder(uid);
    return (
      await File('${folder.path}/$id.json').readAsString(),
      await File('${folder.path}/$id.wav').readAsBytes(),
    );
  }

  @override
  Future<void> drop(String uid, String id) async {
    final folder = await _folder(uid);
    for (final f in [File('${folder.path}/$id.json'), File('${folder.path}/$id.wav')]) {
      if (await f.exists()) await f.delete();
    }
  }

  @override
  Future<void> clear(String uid) async {
    final folder = await _folder(uid);
    if (await folder.exists()) await folder.delete(recursive: true);
  }

  @override
  Future<void> trim(String uid) async {
    final folder = await _folder(uid);
    final all = await ids(uid);
    final sizes = [for (final id in all) await File('${folder.path}/$id.wav').length().catchError((_) => 0)];
    var total = sizes.fold(0, (a, b) => a + b);
    for (var i = 0; i < all.length && total > keptBytes; i++) {
      await drop(uid, all[i]);
      total -= sizes[i];
    }
  }
}

class _MemoryParts implements _Parts {
  final _waiting = <String, Map<String, (String, Uint8List)>>{}; // uid -> id -> part, in the order kept

  @override
  Future<void> put(String uid, String id, Uint8List wav, String meta) async =>
      (_waiting[uid] ??= {})[id] = (meta, wav);

  @override
  Future<List<String>> ids(String uid) async => [...?_waiting[uid]?.keys];

  @override
  Future<(String, Uint8List)> get(String uid, String id) async => _waiting[uid]![id]!;

  @override
  Future<void> drop(String uid, String id) async => _waiting[uid]?.remove(id);

  @override
  Future<void> clear(String uid) async => _waiting.remove(uid);

  @override
  Future<void> trim(String uid) async {
    final parts = _waiting[uid];
    if (parts == null) return;
    var total = parts.values.fold(0, (a, p) => a + p.$2.length);
    for (final id in [...parts.keys]) {
      if (total <= keptBytes ~/ 3) break; // a browser tab has less room than a phone's storage
      total -= parts.remove(id)!.$2.length;
    }
  }
}
