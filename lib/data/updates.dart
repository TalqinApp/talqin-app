// A newer version of the app, as the team announces it from the dashboard (backend.talqin.app, the Django app
// "appupdates": the newest release marked active): told each time the app is opened to readers of an older
// version, with its message, what it brings, and a button to the store or, on a computer, to the download
// (update_sheet.dart); they may put it off, unless a release newer than theirs is marked required (then only updating
// goes on). Each system has its own newest release. Not in
// the browser: the web app is always the newest one. The dashboard away (Talqin's servers stopped): the newest release
// on GitHub, with no message.
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../platform/desk.dart';
import '../ui/links.dart' show playBuild, storePage;
import 'settings.dart' show appVersion;

const updatesUrl =
    String.fromEnvironment('TALQIN_UPDATES', defaultValue: 'https://backend.talqin.app/api/app/latest/');

/// The newest release on GitHub (its version in its tag: v1.5.6).
const releasesUrl = 'https://api.github.com/repos/TalqinApp/talqin-app/releases/latest';

class Release {
  final String version;
  final Map<String, String> message; // by language (ar, en)
  final Map<String, List<String>> changes; // what it brings, by language
  final String url; // this system's store page, or its download
  final bool forced; // a release newer than this app was marked required: no "later"

  const Release(this.version, this.message, this.changes, this.url, {this.forced = false});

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
/// null when there is none, in the browser, or when neither the dashboard nor GitHub can be reached (next time the app
/// opens).
Future<Release?> findUpdate({http.Client? client, String current = appVersion, String? platform}) async {
  platform ??= kIsWeb ? null : (onDesk ? deskName : defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android');
  if (platform == null) return null;
  final c = client ?? http.Client();
  try {
    final http.Response res;
    try {
      res = await c.get(Uri.parse('$updatesUrl?platform=$platform')).timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) throw http.ClientException('${res.statusCode}');
    } on Object catch (e) {
      debugPrint('updates: the dashboard is away ($e), GitHub instead');
      return await _fromGitHub(c, current, platform);
    }
    final j = jsonDecode(utf8.decode(res.bodyBytes));
    if (j is! Map || j['version'] is! String) return null;
    final version = j['version'] as String;
    if (!isNewer(version, current)) return null;
    var url = (j['urls'] as Map?)?[platform];
    if (url is! String || !url.startsWith('https://')) return null;
    // the Google Play build is updated by Google Play alone (its rules): its page there, whatever the dashboard says
    if (platform == 'android' && playBuild) url = storePage;
    // required: the newest release marked so is newer than this app
    final required = j['required'];
    final forced = required is String && isNewer(required, current);
    final message = {for (final e in (j['message'] as Map? ?? const {}).entries) '${e.key}': '${e.value}'};
    final changes = {
      for (final e in (j['changes'] as Map? ?? const {}).entries)
        '${e.key}': [for (final x in e.value as List? ?? const []) '$x'],
    };
    return Release(version, message, changes, url, forced: forced);
  } on Object catch (e) {
    debugPrint('updates: not checked now ($e)');
    return null;
  } finally {
    if (client == null) c.close();
  }
}

/// The newest release on GitHub, newer than [current]: its page (on Android, the Google Play build's store page); none
/// for iOS (no App Store page known).
Future<Release?> _fromGitHub(http.Client c, String current, String platform) async {
  if (platform == 'ios') return null;
  final res = await c
      .get(Uri.parse(releasesUrl), headers: {'Accept': 'application/vnd.github+json'}).timeout(const Duration(seconds: 8));
  if (res.statusCode != 200) return null;
  final j = jsonDecode(utf8.decode(res.bodyBytes));
  if (j is! Map || j['tag_name'] is! String || j['html_url'] is! String) return null;
  final version = (j['tag_name'] as String).replaceFirst(RegExp('^v'), ''), page = j['html_url'] as String;
  if (!isNewer(version, current) || !page.startsWith('https://github.com/')) return null;
  return Release(version, const {}, const {}, platform == 'android' && playBuild ? storePage : page);
}
