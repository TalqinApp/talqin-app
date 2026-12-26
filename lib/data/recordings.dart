// The reader's recitations, shared by their choice to train Talqin (talqin-api's recordings.py; the dashboard's
// NewRecordings): with their account, or as a guest (then linked to this install's random id, not to a person).
// Nothing is kept or sent until they answer yes to the question over the dashboard, which says what is sent and why
// (share_sheet.dart: Google Play's User Data policy asks for that, and a tap to agree); on or off in the settings;
// what they say about themselves and whether their recordings may be published in an open dataset are theirs to
// choose there. A guest's yes carries over when they
// sign in. Each recitation is kept here as it ends (its audio, in parts of at most 10 minutes, with the phrases the
// tracker heard, and where it was recited: the Quran page, a lesson, a challenge, finding an ayah...), sent on any
// network (Wi-Fi or mobile data), and deleted here once the server has it. With no internet they wait, across
// restarts (files on a phone, the browser's own storage on the web: a closed tab loses none), and go once it is back.
// The server cuts the phrases at their pauses and times each word. A server away for [awayAfter] (none sent though the
// device was online: stopped for good, perhaps) keeps at most [awayBytes] waiting, the newest: the device is not filled
// for nothing, and one sent again (the server back) lifts that.
import 'dart:async';
import 'dart:convert';
import 'dart:io' show Directory, File;
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

import '../platform/browser_parts.dart';
import '../platform/online.dart';
import '../recite/audio.dart';
import '../recite/recitation.dart' show RecitedAt, Tracking;
import 'account.dart';
import 'activity.dart';
import 'api.dart';
import 'recording_parts.dart';
import 'settings.dart';
import 'sync.dart' show ReaderChoices;

const maxPartS = 10 * 60.0; // seconds of audio in one part (the server takes up to 12 minutes)
const restS = 30.0; // a longer silence between phrases ends a part (the silence is not sent)
const keptBytes = 300 * 1024 * 1024; // parts waiting to be sent on a phone, at most: the oldest go first
const keptBytesWeb = 100 * 1024 * 1024; // ...in a browser (less room there: some give a site little)
const awayAfter = Duration(days: 14); // none sent this long, though online: the server away
const awayBytes = 20 * 1024 * 1024; // ...then kept waiting, at most
const guest = 'guest'; // whose choices and parts, when not signed in (an account's are under its uid)

/// The server will never take this part (not a recitation it can use): it is not kept here either.
class RecordingRefused implements Exception {
  final String why;
  RecordingRefused(this.why);
  @override
  String toString() => 'refused: $why';
}

abstract class RecordingsServer {
  /// One part: its id, what it is (JSON), and its audio (WAV); a signed-in reader's with their [token], a guest's
  /// (no token) with this install's [device] id.
  Future<void> upload(String? token, String device, String id, String meta, Uint8List wav);

  /// All of the reader's shared recordings: how many were deleted.
  Future<int> deleteAll(String token);

  /// All that this install shared as a guest: how many were deleted.
  Future<int> deleteGuest(String device);

  /// Whether all that the reader shared (with [token]), or this install as a guest, may be published.
  Future<void> setPublish(String? token, String device, bool publish);
}

class HttpRecordingsServer implements RecordingsServer {
  final Api Function() api; // the API's address can change in the settings
  // this install's own key, apart from its id (which the statistics see too): what it shared as a guest is changed
  // or deleted only with it (core keeps the first one it is sent)
  final String Function()? deviceKey;
  HttpRecordingsServer(this.api, {this.deviceKey});

  Map<String, String> get _guest => {if (deviceKey != null) 'X-Talqin-Device-Key': deviceKey!()};

  @override
  Future<void> upload(String? token, String device, String id, String meta, Uint8List wav) async {
    final (status, body) = await api().upload(
      'PUT',
      token != null ? '/v1/me/recordings/$id' : '/v1/devices/$device/recordings/$id',
      fields: {'meta': meta},
      fileField: 'audio',
      bytes: wav,
      token: token,
      headers: token == null ? _guest : const {},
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

  @override
  Future<void> setPublish(String? token, String device, bool publish) async {
    final (status, _) = await api().send('PUT', token != null ? '/v1/me/publish' : '/v1/devices/$device/publish',
        body: {'publish': publish}, token: token, headers: token == null ? _guest : const {});
    if (status != 200) throw ApiError('PUT publish', status);
  }

  @override
  Future<int> deleteGuest(String device) async {
    final (status, body) = await api().send('DELETE', '/v1/devices/$device/recordings', headers: _guest);
    if (status != 200) throw ApiError('DELETE guest recordings', status);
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

class Recordings extends ChangeNotifier implements ReaderChoices {
  final Settings settings;
  final Account account;
  final RecordingsServer server;
  final Directory? dir; // tests: here, instead of the app's folder
  // the signed-in reader's choices are kept with their account too (sync.dart's "reader" document): read once after
  // signing in, and until then not asked (another install of theirs may have the answers); false: never waited for
  final bool fromAccount;
  String? _readFor; // the account whose kept choices were read (or found to be none)
  final _choices = ValueNotifier<int>(0); // a choice made here: to be copied
  late final RecordingParts _parts = (kIsWeb ? browserParts() : null) ?? _FileParts(dir);
  final Future<bool> Function() _sendable; // connected now (the tests: their own)
  final int maxBytes; // the most audio kept waiting (whoever's): the oldest parts go first
  final int awayMax; // ...while the server is away ([serverAway])
  int waiting = 0; // parts kept here, not sent yet: the guest's, and the signed-in reader's
  bool sending = false;
  bool keepOnDelete = true; // deleting the account: its shared recordings stay (linked to no one), unless false
  Timer? _soon;
  String? _seen;
  bool _started = false;
  Future<void>? _publishing; // telling the server the publishing choices
  bool _publishAgain = false; // ...one changed meanwhile: told too, once that is done

  Recordings({
    required this.settings,
    required this.account,
    required this.server,
    this.dir,
    this.fromAccount = true,
    Future<bool> Function()? online,
    int? maxBytes,
    this.awayMax = awayBytes,
  })  : _sendable = online ?? _onlineNow,
        maxBytes = maxBytes ?? (kIsWeb ? keptBytesWeb : keptBytes) {
    account.addListener(_onAccount);
    _onAccount();
  }

  /// Connected to a network (Wi-Fi, mobile data, a cable...): recordings go; with none, they wait for it.
  /// Not known (a browser): tried, and kept if it fails.
  static Future<bool> _onlineNow() => maybeOnline();

  /// The server has taken none for [awayAfter], though the device was online.
  bool get serverAway {
    final since = settings.shareFailingSince;
    return since != null && DateTime.now().millisecondsSinceEpoch - since > awayAfter.inMilliseconds;
  }

  /// The most audio kept waiting now.
  int get _cap => serverAway ? math.min(maxBytes, awayMax) : maxBytes;

  /// Whose choices and parts: the signed-in reader's, else the guest's.
  String get _who => account.uid ?? guest;

  void _onAccount() {
    final uid = account.uid;
    if (_started && uid == _seen) return;
    _started = true;
    _seen = uid;
    // signed in: a guest's yes stays a yes (with what they said about themselves, and about publishing); a "not now"
    // is asked again
    if (uid != null && settings.shareOf(uid) == null && _on(guest)) {
      settings
        ..setShareOf(uid, true)
        ..setShareAskedOf(uid, true);
      if (settings.readerOf(uid) == null) settings.setReaderOf(uid, settings.readerOf(guest));
      if (settings.publishOf(uid) == null) settings.setPublishOf(uid, settings.publishOf(guest));
      _touch(uid, 1); // the oldest there is: what the account kept from before (another install) comes first
    }
    _count().then((_) {
      if (waiting > 0) soon(); // what waited goes (a reader's, once they are signed in)
    });
  }

  /// Whether the reader (or, signed out, the guest) shares their recitations: null until asked.
  bool? get sharing => settings.shareOf(_who);

  /// [who] shares, by their own yes to the question (a yes an older version set by itself does not count).
  bool _on(String who) => settings.shareOf(who) == true && settings.shareAskedOf(who);

  /// The reader (or the guest) shares now: kept and sent.
  bool get on => _on(_who);

  /// After a "no thanks", how long until the question comes back (the first reminder, then the last one); after the
  /// last, never again. Asked at most once each time the app opens (share_sheet.dart).
  static const remindAfter = [Duration(days: 1), Duration(days: 3)];

  /// The question is to be asked now: never answered (here, or with the account once its choices were read), or a
  /// "no thanks" long enough ago ([remindAfter]). Never once sharing was turned off, or after "don't ask me again".
  bool get asks {
    if (!choicesKnown) return false;
    final who = _who;
    final share = settings.shareOf(who);
    if (share == null) return true;
    if (share) return !settings.shareAskedOf(who); // an older version's yes, never asked
    if (settings.shareOffOf(who)) return false;
    final n = math.max(settings.shareNoOf(who), 1); // an older version's "not now": one no
    if (n > remindAfter.length) return false;
    return DateTime.now().millisecondsSinceEpoch - settings.shareNoAtOf(who) >= remindAfter[n - 1].inMilliseconds;
  }

  /// The question asked now is a reminder (they said no thanks before); [lastReminder]: none after it.
  bool get reminding => settings.shareOf(_who) == false;
  bool get lastReminder => math.max(settings.shareNoOf(_who), 1) >= remindAfter.length;

  /// "No thanks" (or "not now") to the question: nothing shared, reminded later ([remindAfter]).
  Future<void> notNow() async {
    final who = _who;
    settings.setShareNoOf(who, settings.shareNoOf(who) + 1, DateTime.now().millisecondsSinceEpoch);
    await setSharing(false, notNow: true);
  }

  /// Sharing on or off; off deletes the parts not sent yet (what was sent stays until the reader deletes it). A
  /// signed-in reader's off drops the guest's parts waiting here too. Off by the reader is kept as theirs ([notNow]:
  /// an older install's "not now" to the question that was asked then).
  Future<void> setSharing(bool on, {bool notNow = false}) async {
    final who = _who;
    settings
      ..setShareOf(who, on)
      ..setShareAskedOf(who, true); // their own answer
    settings.setShareOffOf(who, !on && !notNow);
    _touch(who);
    if (!on) {
      await _clear(who);
      if (who != guest) await _clear(guest);
    }
    notifyListeners();
    if (on) soon();
  }

  /// Whether what they share may be published in an open dataset (anonymously): not until they say yes.
  bool get publishing => settings.publishOf(_who) == true;

  /// Publishing on or off, for all they shared too (the server told now, or at the next send). A signed-in reader's
  /// off is off for what this install shared as a guest too.
  Future<void> setPublishing(bool on) async {
    final who = _who;
    settings.setPublishOf(who, on);
    if (!on && who != guest && settings.publishOf(guest) == true) settings.setPublishOf(guest, false);
    _touch(who);
    notifyListeners();
    await _syncPublish();
  }

  /// The publishing choices the server does not have yet, told to it (for all that each one shared).
  Future<void> _syncPublish() {
    final going = _publishing;
    if (going != null) {
      _publishAgain = true; // changed while the last one was on its way: the newest is told right after
      return going;
    }
    return _publishing = () async {
      try {
        do {
          _publishAgain = false;
          await _tellPublish();
        } while (_publishAgain);
      } finally {
        _publishing = null;
      }
    }();
  }

  /// Each choice the server does not have yet, told to it (for all that each one shared).
  Future<void> _tellPublish() async {
    final uid = account.uid;
    for (final who in [guest, ?uid]) {
      // not chosen here, or the account's choice not read yet (a new install): nothing to tell (never a no)
      final want = settings.publishOf(who);
      if (want == null || settings.publishSentOf(who) == want) continue;
      // a guest's install with nothing sent: nothing there yet (each recording sent says it). A signed-in reader's
      // choice is always told: what they shared may have come from another install (a new one knows nothing of it)
      if (who == guest && !settings.sharedAny(who)) {
        settings.setPublishSentOf(who, want);
        continue;
      }
      final token = who == guest ? null : await account.token();
      if (who != guest && token == null) continue;
      try {
        await server.setPublish(token, settings.deviceId, want);
        settings.setPublishSentOf(who, want);
      } on Object catch (e) {
        // the answer lost (it may have been taken there all the same): what the server has is not known now, so the
        // next send tells the choice whatever it is
        settings.setPublishSentOf(who, null);
        debugPrint('recordings: publishing not told now: $e');
      }
    }
  }

  /// Something reached the server from here (so there is something there to delete): as a guest, or from the account.
  bool get sharedAny {
    final uid = account.uid;
    return settings.sharedAny(guest) || (uid != null && settings.sharedAny(uid));
  }

  /// What the reader chose to say about themselves (sex: M, F; age: under_18, 18_25, 26_35, 36_50, over_50;
  /// tajweed: knows, unknown; country: its ISO code), sent with each recording. Nothing until they choose.
  Map<String, String> get details => _said()..removeWhere((_, v) => v.isEmpty);

  Map<String, String> _said([String? who]) {
    final json = settings.readerOf(who ?? _who);
    if (json == null) return {};
    try {
      return (jsonDecode(json) as Map).cast<String, String>();
    } on Object {
      return {};
    }
  }

  /// One of them said, or (null) not said.
  void setDetail(String key, String? value) {
    final d = _said();
    value == null ? d.remove(key) : d[key] = value;
    settings.setReaderOf(_who, d.isEmpty ? null : jsonEncode(d));
    _touch(_who);
    notifyListeners();
  }

  /// A choice made here by a signed-in reader: when (or [at]), and to be copied to their account.
  void _touch(String who, [int? at]) {
    if (who == guest) return;
    settings.setReaderAtOf(who, at ?? DateTime.now().millisecondsSinceEpoch);
    _choices.value++;
  }

  /// Whether the signed-in reader's choices kept with the account were read (a guest's, or with none to wait for: yes).
  bool get choicesKnown => !fromAccount || account.uid == null || _readFor == account.uid;

  /// Until those choices were read, or [most] went by (no internet: asked anyway).
  Future<void> untilKnown(Duration most) {
    if (choicesKnown) return Future.value();
    final done = Completer<void>();
    void check() {
      if (choicesKnown && !done.isCompleted) done.complete();
    }
    addListener(check);
    return done.future.timeout(most, onTimeout: () {}).whenComplete(() => removeListener(check));
  }

  @override
  Listenable get changed => _choices;

  @override
  Map<String, dynamic> toDoc() {
    final uid = account.uid;
    if (uid == null) return {'updated': 0};
    return {
      'share': settings.shareOf(uid),
      'asked': settings.shareAskedOf(uid), // answered after being told what is sent (a yes counts only then)
      'no': settings.shareNoOf(uid), // its "no thanks" answers, the last one when: reminded later
      'noAt': settings.shareNoAtOf(uid),
      'off': settings.shareOffOf(uid),
      'publish': settings.publishOf(uid),
      'details': _said(uid),
      'updated': settings.readerAtOf(uid),
    };
  }

  /// The account's kept choices, newer than this phone's: taken here (sharing off: what waits here goes).
  @override
  Future<void> applyDoc(Map<String, dynamic> d) async {
    final uid = account.uid;
    if (uid == null) return;
    final share = d['share'] is bool ? d['share'] as bool : null;
    final said = <String, String>{
      if (d['details'] is Map)
        for (final MapEntry(:key, :value) in (d['details'] as Map).entries)
          if (value is String && value.isNotEmpty) '$key': value,
    };
    settings
      ..setShareOf(uid, share)
      ..setShareAskedOf(uid, d['asked'] == true)
      ..setShareNoOf(uid, d['no'] is int ? d['no'] as int : 0, d['noAt'] is int ? d['noAt'] as int : 0)
      ..setShareOffOf(uid, d['off'] == true)
      ..setPublishOf(uid, d['publish'] is bool ? d['publish'] as bool : null)
      ..setReaderOf(uid, said.isEmpty ? null : jsonEncode(said))
      ..setReaderAtOf(uid, d['updated'] is int ? d['updated'] as int : 0);
    if (share != true || d['asked'] != true) await _clear(uid);
    _readFor = uid;
    notifyListeners();
  }

  @override
  void accountRead(String uid) {
    if (_readFor == uid) return;
    _readFor = uid;
    notifyListeners();
  }

  /// A recitation ended: kept here to send, if the reader (or the guest) shares (Recitation.onRecorded), with where it
  /// was recited ([where]).
  Future<void> keep(DateTime began, Session session, Recording audio, List<Piece> pieces, Tracking? tracking,
      [RecitedAt where = RecitedAt.quran]) async {
    final who = _who;
    // a test build hearing a file (TALQIN_FAKE_MIC): not the reader's voice, never shared as theirs
    if (!_on(who) || fakeMic.isNotEmpty) return;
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
          'screen': where.screen, // the Quran page, a lesson, a review, a challenge, finding an ayah, the demo
          if (where.context.isNotEmpty) 'context': where.context, // a lesson's step, a challenge's game and level
          'app': appVersion,
          'tracking': tracking?.name,
          'at': began.add(Duration(milliseconds: (a * 1000).round())).toUtc().toIso8601String(),
          'device': settings.deviceId,
          'publish': publishing, // as it is when sent (send)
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
        await _parts.put(who, id, wav(pcm), jsonEncode(meta));
      }
      await _parts.trim(who, _cap);
    } on Object catch (e) {
      debugPrint('recordings: not kept: $e');
    }
    await _count();
    soon();
  }

  /// Sends what waits, a little later (after a recitation, back in the app, back on a network, signed in).
  void soon([Duration wait = const Duration(seconds: 3)]) {
    _soon?.cancel();
    _soon = Timer(wait, send);
  }

  /// Sends the parts waiting, oldest first, on any network (with none, or the server away, they wait and go later): the
  /// guest's and the signed-in reader's, each with its own yes; the guest's, while a reader is signed in, with theirs
  /// too.
  Future<void> send() async {
    await _syncPublish();
    final uid = account.uid;
    bool go(String who) =>
        account.uid == uid &&
        _on(who) &&
        (who != guest || uid == null || _on(uid));
    final whose = [guest, ?uid].where(go).toList();
    if (sending || whose.isEmpty) return;
    if (!await _sendable()) return; // no network: kept until there is one
    sending = true;
    notifyListeners();
    try {
      for (final who in whose) {
        for (final id in await _parts.ids(who)) {
          if (!go(who)) break;
          final token = who == guest ? null : await account.token();
          if (who != guest && token == null) {
            settings.shareFailingSince ??= DateTime.now().millisecondsSinceEpoch; // no sign-in to be had (Firebase away?)
            break;
          }
          final String meta;
          final Uint8List audio;
          try {
            (meta, audio) = await _parts.get(who, id);
            jsonDecode(meta) as Map<String, dynamic>;
          } on Object catch (e) {
            // a part that cannot be read (half written, its audio gone): dropped, or it would hold up the others
            debugPrint('recordings: $id unreadable, dropped: $e');
            await _parts.drop(who, id);
            continue;
          }
          try {
            final m = jsonDecode(meta) as Map<String, dynamic>;
            final publish = m['publish'] = settings.publishOf(who) == true; // the choice now, not when it was kept
            await server.upload(token, settings.deviceId, id, jsonEncode(m), audio);
            settings.shareFailingSince = null; // the server is there
            settings.setSharedAny(who, true);
            if (publish != (settings.publishOf(who) == true)) settings.setPublishSentOf(who, null); // changed meanwhile
          } on RecordingRefused catch (e) {
            debugPrint('recordings: $id $e');
          }
          await _parts.drop(who, id);
          waiting = math.max(0, waiting - 1);
          notifyListeners();
        }
      }
    } on Object catch (e) {
      debugPrint('recordings: not sent now: $e'); // no network, the server away: later
      settings.shareFailingSince ??= DateTime.now().millisecondsSinceEpoch;
      if (serverAway) {
        // away a long while: only the newest wait
        for (final who in whose) {
          await _parts.trim(who, _cap).catchError((Object e) => debugPrint('recordings: $e'));
        }
      }
    } finally {
      sending = false;
      await _count();
      await _syncPublish();
    }
  }

  /// What was shared from here deleted: on the server (and from there in the dashboard), and what waits here. This
  /// install's as a guest, and the signed-in reader's.
  Future<int> deleteShared() async {
    final uid = account.uid;
    final token = uid == null ? null : await account.token();
    if (uid != null && token == null) throw ApiError('signed out');
    await _clear(guest);
    var n = await server.deleteGuest(settings.deviceId);
    settings.setSharedAny(guest, false);
    if (uid != null) {
      await _clear(uid);
      n += await server.deleteAll(token!);
      settings.setSharedAny(uid, false);
    }
    notifyListeners();
    return n;
  }

  /// Deleting the account with what it shared: this install's recordings as a guest go too. False when the server
  /// could not be reached.
  Future<bool> deleteGuestOnServer() async {
    if (!settings.sharedAny(guest)) return true;
    try {
      await server.deleteGuest(settings.deviceId);
      settings.setSharedAny(guest, false);
      return true;
    } on Object catch (e) {
      debugPrint('recordings: $e');
      return false;
    }
  }

  /// The account [uid] was deleted: its parts not sent go, and its choices. If what it shared went too (not
  /// [keepOnDelete]), the guest no longer shares either; and a guest never asked is not asked right after (they can
  /// turn it on in the account page).
  Future<void> forget(String uid) async {
    settings
      ..setShareOf(uid, null)
      ..setShareAskedOf(uid, false)
      ..setShareNoOf(uid, 0, 0)
      ..setReaderOf(uid, null)
      ..setPublishOf(uid, null)
      ..setPublishSentOf(uid, null)
      ..setReaderAtOf(uid, null)
      ..setSharedAny(uid, false);
    if (!keepOnDelete || settings.shareOf(guest) == null) settings.setShareOf(guest, false);
    if (!keepOnDelete) settings.setPublishOf(guest, null);
    if (!keepOnDelete) await _clear(guest);
    await _clear(uid);
  }

  Future<void> _clear(String who) async {
    try {
      await _parts.clear(who);
    } on Object catch (e) {
      debugPrint('recordings: $e');
    }
    await _count();
  }

  Future<void> _count() async {
    final uid = account.uid;
    var n = 0;
    try {
      n = (await _parts.ids(guest)).length + (uid == null ? 0 : (await _parts.ids(uid)).length);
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

/// The parts as files on a phone (they wait for a network, even across restarts).
class _FileParts implements RecordingParts {
  final Directory? dir;

  _FileParts(this.dir);

  Future<Directory> _folder(String who) async {
    final base = dir ?? Directory('${(await getApplicationSupportDirectory()).path}/recordings');
    return Directory('${base.path}/$who');
  }

  @override
  Future<void> put(String who, String id, Uint8List wav, String meta) async {
    final folder = await _folder(who);
    await folder.create(recursive: true);
    final file = File('${folder.path}/$id.wav'), part = File('${folder.path}/$id.wav.part');
    await part.writeAsBytes(wav, flush: true);
    await part.rename(file.path);
    await File('${folder.path}/$id.json').writeAsString(meta, flush: true); // last: the part is whole
  }

  @override
  Future<List<String>> ids(String who) async {
    final folder = await _folder(who);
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
  Future<(String, Uint8List)> get(String who, String id) async {
    final folder = await _folder(who);
    return (
      await File('${folder.path}/$id.json').readAsString(),
      await File('${folder.path}/$id.wav').readAsBytes(),
    );
  }

  @override
  Future<void> drop(String who, String id) async {
    final folder = await _folder(who);
    for (final f in [File('${folder.path}/$id.json'), File('${folder.path}/$id.wav')]) {
      if (await f.exists()) await f.delete();
    }
  }

  @override
  Future<void> clear(String who) async {
    final folder = await _folder(who);
    if (await folder.exists()) await folder.delete(recursive: true);
  }

  @override
  Future<void> trim(String who, int bytes) async {
    final folder = await _folder(who);
    final all = await ids(who);
    final sizes = [for (final id in all) await File('${folder.path}/$id.wav').length().catchError((_) => 0)];
    var total = sizes.fold(0, (a, b) => a + b);
    for (var i = 0; i < all.length && total > bytes; i++) {
      await drop(who, all[i]);
      total -= sizes[i];
    }
  }
}
