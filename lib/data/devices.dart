// What this device is and how it follows recitations, for Talqin's statistics (talqin-api's devices.py): its
// platform, model and system, whether its own streaming model follows (fast enough here) or the server does, how fast
// the model runs here, how many recitations each followed, and how long the reader recited here (a guest or not).
// Sent once the ear is settled, and again when that changes, after a recitation, or when the reader signs in (then
// linked to their account). The id is this install's own random one (Settings.deviceId), not one of the phone's.
import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

import '../platform/desk.dart';
import '../recite/ear.dart';
import 'account.dart';
import 'activity.dart';
import 'api.dart';
import 'settings.dart';

typedef DeviceSend = Future<(int, Object?)> Function(String path, Map<String, Object?> body, String? token);

class DeviceReport {
  final Settings settings;
  final Account account;
  final Ear ear;
  final DeviceSend _send;
  final Future<Map<String, String>> Function() _describe;
  String? _sent; // what was sent last (nothing new: nothing sent)
  Timer? _soon;
  bool _on = false;
  Map<String, String>? _device;

  /// [send] and [describe]: the tests' own (else the API, and device_info_plus).
  DeviceReport(
      {required this.settings,
      required this.account,
      required this.ear,
      required Api Function() api,
      DeviceSend? send,
      Future<Map<String, String>> Function()? describe})
      : _send = send ?? ((path, body, token) => api().send('PUT', path, body: body, token: token)),
        _describe = describe ?? _what;

  /// Listens to the ear and the account (the app; not the screen tests).
  void start() {
    _on = true;
    ear.addListener(soon);
    account.addListener(soon);
    soon();
  }

  /// A recitation ended: its time counted, and who followed it, then sent.
  void recited(Session s) {
    settings.countSeconds(s.seconds);
    final by = s.followed;
    if (by != null) settings.countFollowed(by);
    soon();
  }

  /// Sends a little later, once the ear is settled (not while its model loads).
  void soon() {
    if (!_on) return;
    final k = ear.status.kind;
    if (k == EarKind.loading || k == EarKind.starting) return;
    _soon?.cancel();
    _soon = Timer(const Duration(seconds: 5), sendNow);
  }

  Future<void> sendNow() async {
    final e = ear.status;
    final body = <String, Object?>{
      ...(_device ??= await _describe()),
      'app': appVersion,
      'ear': e.kind.name,
      'speed': (e.speed * 10).round() / 10,
      'on_device': settings.followedOnDevice,
      'on_server': settings.followedOnServer,
      'seconds': settings.recitedSeconds,
    };
    final uid = account.uid;
    final key = '$uid ${jsonEncode(body)}';
    if (key == _sent) return;
    try {
      final token = uid == null ? null : await account.token();
      final (status, _) = await _send('/v1/devices/${settings.deviceId}', body, token);
      if (status == 200) _sent = key;
    } on Object catch (e) {
      debugPrint('devices: not sent now ($e)'); // tried again at the next change
    }
  }

  /// The platform, the model (the phone's make and model, or the browser), and the system.
  static Future<Map<String, String>> _what() async {
    final info = DeviceInfoPlugin();
    try {
      if (kIsWeb) {
        final w = await info.webBrowserInfo;
        final ua = w.userAgent ?? '';
        return {'platform': 'web', 'model': w.browserName.name, 'os': ua.length > 300 ? ua.substring(0, 300) : ua};
      }
      if (Platform.isAndroid) {
        final a = await info.androidInfo;
        return {
          'platform': 'android',
          'model': '${a.manufacturer} ${a.model}',
          'os': 'Android ${a.version.release} (SDK ${a.version.sdkInt})',
        };
      }
      if (Platform.isIOS) {
        final i = await info.iosInfo;
        return {'platform': 'ios', 'model': i.modelName, 'os': 'iOS ${i.systemVersion}'};
      }
      if (Platform.isWindows) {
        // never the computer's name or its owner's: both are in what the package gives
        final w = await info.windowsInfo;
        return {'platform': 'windows', 'model': '${w.numberOfCores} cores', 'os': '${w.productName} (${w.buildNumber})'};
      }
      if (Platform.isLinux) {
        final l = await info.linuxInfo;
        return {'platform': 'linux', 'model': '${Platform.numberOfProcessors} cores', 'os': l.prettyName};
      }
    } on Object catch (e) {
      debugPrint('devices: $e');
    }
    return {'platform': kIsWeb ? 'web' : (onDesk ? deskName : Platform.isIOS ? 'ios' : 'android')};
  }
}
