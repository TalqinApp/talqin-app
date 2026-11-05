// The reader's choices, kept on the phone: language, theme, text size, vibration, on-device following, the API's
// address, and where they last stopped.
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The API's address unless the reader changes it in the settings: `--dart-define=TALQIN_API=https://...` when building,
/// else this computer's API (a phone on USB reaches it after `adb reverse tcp:8000 tcp:8000`).
const defaultApi = String.fromEnvironment('TALQIN_API', defaultValue: 'http://localhost:8000');

/// The riwayah to recite (`--dart-define=TALQIN_RIWAYAH=...`).
const defaultRiwayah = String.fromEnvironment('TALQIN_RIWAYAH', defaultValue: 'warsh');

/// What the reader is doing: reciting from memory (mistakes checked), following, or finding an ayah.
enum Mode { memorize, follow, find }

class Settings extends ChangeNotifier {
  final SharedPreferencesWithCache _p;

  Settings._(this._p);

  static Future<Settings> load() async => Settings._(await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions()));

  /// null: the phone's own language (when the app has it, else Arabic).
  Locale? get locale {
    final s = _p.getString('locale');
    return s == null ? null : Locale(s);
  }

  set locale(Locale? l) => _set('locale', l?.languageCode);

  ThemeMode get themeMode => ThemeMode.values.byName(_p.getString('theme') ?? ThemeMode.system.name);
  set themeMode(ThemeMode m) => _set('theme', m.name);

  /// The Mushaf text's size, in logical pixels.
  double get quranSize => _p.getDouble('quranSize') ?? 27;
  set quranSize(double v) => _set('quranSize', v.clamp(minQuranSize, maxQuranSize));
  static const double minQuranSize = 18, maxQuranSize = 44;

  /// The first-run page was done (language, theme, server): the app then opens on its home.
  bool get setupDone => _p.getBool('setupDone') ?? false;
  set setupDone(bool v) => _set('setupDone', v);

  bool get haptics => _p.getBool('haptics') ?? true;
  set haptics(bool v) => _set('haptics', v);

  /// The text hidden (reciting from memory or following): each word shows as it is said. Shown at first.
  bool get hideText => _p.getBool('hideText') ?? false;
  set hideText(bool v) => _set('hideText', v);

  /// May the phone follow the reciter itself (the streaming model, downloaded once)?
  bool get deviceTracking => _p.getBool('deviceTracking') ?? true;
  set deviceTracking(bool v) => _set('deviceTracking', v);

  String get api => _p.getString('api') ?? defaultApi;
  set api(String v) => _set('api', v.trim().replaceAll(RegExp(r'/+$'), ''));

  String get riwayah => _p.getString('riwayah') ?? defaultRiwayah;

  /// How many times faster than real time this phone ran the streaming model of [version] (0: not measured).
  double speedOf(String version) => _p.getDouble('speed:$version') ?? 0;
  void setSpeed(String version, double speed) => _p.setDouble('speed:$version', speed);

  /// Where the reader stopped last: the word after the last one heard, and how they were reciting.
  /// Where the reader was: the word the Quran page opens at next time.
  int? get lastWord => _p.getInt('lastWord');

  /// Kept quietly (no screen needs to redraw for it).
  void setLastWord(int word) => _p.setInt('lastWord', word);

  /// Check mistakes while reciting (needs the server), else only follow. Kept for the next time.
  bool get checkMistakes => _p.getBool('checkMistakes') ?? false;
  set checkMistakes(bool v) => _set('checkMistakes', v);

  void _set(String key, Object? v) {
    if (v == null) {
      _p.remove(key);
    } else if (v is String) {
      _p.setString(key, v);
    } else if (v is bool) {
      _p.setBool(key, v);
    } else if (v is double) {
      _p.setDouble(key, v);
    } else if (v is int) {
      _p.setInt(key, v);
    }
    notifyListeners();
  }
}
