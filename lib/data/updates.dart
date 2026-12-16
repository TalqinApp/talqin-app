// A newer version of the app, as the team announces it from the dashboard (backend.talqin.app, the Django app
// "appupdates": the newest release marked active): told each time the app is opened to readers of an older
// version, with its message, what it brings, and a button to the store or, on a computer, to the download
// (update_sheet.dart); they may put it off. Each system has its own newest release. Not in
// the browser: the web app is always the newest one.
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../platform/desk.dart';
import 'settings.dart' show appVersion;

const updatesUrl =
    String.fromEnvironment('TALQIN_UPDATES', defaultValue: 'https://backend.talqin.app/api/app/latest/');

class Release {
  final String version;
  final Map<String, String> message; // by language (ar, en)
  final Map<String, List<String>> changes; // what it brings, by language
  final String url; // this system's store page, or its download

  const Release(this.version, this.message, this.changes, this.url);

  /// In [lang], else in the other language.
  String messageIn(String lang) {
    final m = message[lang] ?? '';
    return m.isNotEmpty ? m : message[lang == 'ar' ? 'en' : 'ar'] ?? '';
  }

  List<String> changesIn(String lang) {
    final c = changes[lang] ?? const [];
    return c.isNotEmpty ? c : changes[lang == 'ar' ? 'en' : 'ar'] ?? const [];
  }
}

/// Whether version [a] is newer than [b], number by number (1.10.0 after 1.9.2; 1.2 the same as 1.2.0).
bool isNewer(String a, String b) {
  List<int> parts(String v) => [for (final n in v.split('.')) int.tryParse(n.trim()) ?? 0];
  final x = parts(a), y = parts(b);
  for (var i = 0; i < x.length || i < y.length; i++) {
    final p = i < x.length ? x[i] : 0, q = i < y.length ? y[i] : 0;
    if (p != q) return p > q;
  }
  return false;
}

/// The release to tell of: newer than this app ([current]), with an address for this [platform] (android, ios, windows, linux);
/// null when there is none, in the browser, or when the server cannot be reached (next time the app opens).
Future<Release?> findUpdate({http.Client? client, String current = appVersion, String? platform}) async {
  platform ??= kIsWeb ? null : (onDesk ? deskName : defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android');
  if (platform == null) return null;
  final c = client ?? http.Client();
  try {
    final res = await c.get(Uri.parse('$updatesUrl?platform=$platform')).timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) return null;
    final j = jsonDecode(utf8.decode(res.bodyBytes));
    if (j is! Map || j['version'] is! String) return null;
    final version = j['version'] as String;
    if (!isNewer(version, current)) return null;
    final url = (j['urls'] as Map?)?[platform];
    if (url is! String || !url.startsWith('https://')) return null;
    final message = {for (final e in (j['message'] as Map? ?? const {}).entries) '${e.key}': '${e.value}'};
    final changes = {
      for (final e in (j['changes'] as Map? ?? const {}).entries)
        '${e.key}': [for (final x in e.value as List? ?? const []) '$x'],
    };
    return Release(version, message, changes, url);
  } on Object catch (e) {
    debugPrint('updates: not checked now ($e)');
    return null;
  } finally {
    if (client == null) c.close();
  }
}
