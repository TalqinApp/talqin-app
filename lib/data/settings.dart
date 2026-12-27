// The reader's choices, kept on the phone: language, theme, text size, vibration, on-device following, where they last
// stopped, and each account's daily wird.
import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../platform/desk.dart';
import 'reciters.dart';
import 'salah.dart';

const appVersion = '1.6.4'; // as pubspec.yaml

/// The API's address: the production server, or `--dart-define=TALQIN_API=http://localhost:8000` when building (a
/// phone on USB reaches this computer's API after `adb reverse tcp:8000 tcp:8000`). The reader cannot change it.
const defaultApi = String.fromEnvironment('TALQIN_API', defaultValue: 'https://core.talqin.app');

/// The riwayah to recite (`--dart-define=TALQIN_RIWAYAH=...`).
const defaultRiwayah = String.fromEnvironment('TALQIN_RIWAYAH', defaultValue: 'warsh');

/// What the reader is doing: mistake detection (mistakes checked), following, or finding an ayah.
enum Mode { memorize, follow, find }

class Settings extends ChangeNotifier {
  final SharedPreferencesWithCache _p;

  Settings._(this._p);

  static Future<Settings> load() async => Settings._(await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions()));

  /// The app's language: Arabic unless the reader chose another (not the phone's own language).
  Locale get locale => Locale(_p.getString('locale') ?? 'ar');

  set locale(Locale l) => _set('locale', l.languageCode);

  ThemeMode get themeMode => ThemeMode.values.byName(_p.getString('theme') ?? ThemeMode.system.name);
  set themeMode(ThemeMode m) => _set('theme', m.name);

  /// The Mushaf text's size, in logical pixels.
  double get quranSize => _p.getDouble('quranSize') ?? 27;
  set quranSize(double v) => _set('quranSize', v.clamp(minQuranSize, maxQuranSize));
  static const double minQuranSize = 18, maxQuranSize = 44;

  /// The Mushaf the reader chose (mushafs.dart's MushafKind; null: never chose, the default one; a
  /// new reader's is set in the first-run steps).
  String? get mushaf => _p.getString('mushaf');
  set mushaf(String v) => _set('mushaf', v);

  /// The mutashabihat lit on the pages (the Quran page, lessons, reviews): a light tint behind each.
  bool get pageAlike => _p.getBool('pageAlike') ?? false;
  set pageAlike(bool v) => _set('pageAlike', v);

  /// The Mushaf the review is recited in (the Review page asks; null: not chosen yet).
  String? get reviewMushaf => _p.getString('reviewMushaf');
  set reviewMushaf(String? v) => _set('reviewMushaf', v);

  /// The font Mushaf's dabt: 'maghribi' (the Complex's own font, chosen with the font Mushaf), else 'mashriqi' (the
  /// Complex's font changed to the Mashriqi dabt, the app's first: removed; who read in it is moved to the Warsh 6236
  /// Mushaf, services.dart).
  String get quranScript => _p.getString('quranScript') == 'maghribi' ? 'maghribi' : 'mashriqi';
  set quranScript(String v) => _set('quranScript', v);

  /// Who read the text in the Mashriqi font was moved to the Warsh 6236 Mushaf, once (services.dart).
  bool get mashriqiGone => _p.getBool('mashriqiGone') ?? false;
  set mashriqiGone(bool v) => _set('mashriqiGone', v);

  /// The pages turned by a swipe to the side, one at a time as a book's (else one list, scrolled down).
  bool get swipePages => _p.getBool('swipePages') ?? true;
  set swipePages(bool v) => _set('swipePages', v);

  /// The phone on its side, or a big window: the page images two side by side (an open Mushaf; a computer's way unless
  /// the reader chose), else one.
  bool get landscapeTwo => _p.getBool('landscapeTwo') ?? onDesk;
  set landscapeTwo(bool v) => _set('landscapeTwo', v);

  /// The page images: the tajweed colours (else every word in black), the frame and the colours' key (else the text
  /// alone), and how much warmer (yellower) the paper is (0 to 1).
  bool get pageColors => _p.getBool('pageColors') ?? true;
  set pageColors(bool v) => _set('pageColors', v);
  bool get pageFrame => _p.getBool('pageFrame') ?? true;
  set pageFrame(bool v) => _set('pageFrame', v);
  double get pageWarmth => _p.getDouble('pageWarmth') ?? 0;
  set pageWarmth(double v) => _set('pageWarmth', v.clamp(0.0, 1.0));

  /// The King Fahd text's page on the Quran page: as the app ('app'), 'light', 'dark' or 'warm' (a sepia paper,
  /// [textWarmth] of it: 0.2 to 1).
  String get textLook => _p.getString('textLook') ?? 'app';
  set textLook(String v) => _set('textLook', v);
  double get textWarmth => _p.getDouble('textWarmth') ?? 0.6;
  set textWarmth(double v) => _set('textWarmth', v.clamp(0.2, 1.0));

  /// The pages of a Mushaf drawn as its ink alone (the King Fahd Complex's): as the app ('app'), 'light', 'dark' or
  /// 'warm' (a warmer paper, [inkWarmth] of it: 0.2 to 1).
  String get inkLook => _p.getString('inkLook') ?? 'app';
  set inkLook(String v) => _set('inkLook', v);
  double get inkWarmth => _p.getDouble('inkWarmth') ?? 0.6;
  set inkWarmth(double v) => _set('inkWarmth', v.clamp(0.2, 1.0));

  /// The page-image Mushaf's pages downloaded quietly once the streaming model is there, whatever Mushaf
  /// is read; off once the reader lets the pages go (the settings), on again when they download them all.
  bool get mushafQuietly => _p.getBool('mushafQuietly') ?? true;
  set mushafQuietly(bool v) => _set('mushafQuietly', v);

  /// The first-run steps were done (welcome_screen.dart): the app then opens on its home.
  bool get setupDone => _p.getBool('setupDone') ?? false;
  set setupDone(bool v) => _set('setupDone', v);

  /// The Quran page was the page shown when the app was last left: it opens there again (the dashboard otherwise).
  /// Not told to anyone (nothing to redraw).
  bool get reopenQuran => _p.getBool('reopenQuran') ?? false;
  set reopenQuran(bool v) => _p.setBool('reopenQuran', v);

  /// The reader went on without an account (else the app asks for one when it opens).
  bool get guestOk => _p.getBool('guestOk') ?? false;
  set guestOk(bool v) => _set('guestOk', v);

  /// The King Fahd text's size was offered (its slider seen when it was chosen, or its sheet opened once on the page).
  bool get textSizeShown => _p.getBool('textSizeShown') ?? false;
  void setTextSizeShown() {
    _p.setBool('textSizeShown', true); // quietly: nothing to redraw
  }

  /// The Quran page scrolled by hand once: the note that it goes on down is no longer shown.
  bool get scrolledDown => _p.getBool('scrolledDown') ?? false;
  void setScrolledDown() {
    _p.setBool('scrolledDown', true); // quietly: the page redraws itself
  }

  /// The short walks through each page, the first time it opens (ui/tour.dart): those already seen (or skipped).
  bool tourSeen(String id) => _p.getBool('tour:$id') ?? false;
  void setTourSeen(String id) => _p.setBool('tour:$id', true); // quietly: nothing to redraw
  void resetTours() {
    for (final k in _p.keys.where((k) => k.startsWith('tour:'))) {
      _p.remove(k);
    }
    notifyListeners(); // the pages open now: their walks again
  }

  /// What they memorize, saved in the review or the challenges: saved in the other too (true), never (false), or asked
  /// (null: until they tick "don't ask again").
  bool? get memoSync => _p.getBool('memoSync');
  set memoSync(bool? v) => v == null ? _p.remove('memoSync') : _p.setBool('memoSync', v);

  /// A challenge's sheet as the reader last started it (null: never): their choices again, not asked each time.
  Map<String, Object?>? challengeSetup(String game) {
    try {
      return (jsonDecode(_p.getString('chSetup:$game') ?? 'null') as Map?)?.cast<String, Object?>();
    } catch (_) {
      return null;
    }
  }

  void setChallengeSetup(String game, Map<String, Object?> v) => _p.setString('chSetup:$game', jsonEncode(v));

  /// With Bluetooth earbuds or a headset connected: the microphone that hears the reader, theirs (true) or the device's
  /// (false), for good; null: asked at the microphone (mic_choice.dart), the answer kept until the app closes.
  bool? get headsetMic => _p.getBool('headsetMic');
  set headsetMic(bool? v) {
    headsetMicNow = null;
    _set('headsetMic', v);
  }

  /// ...the answer given since the app opened (never saved).
  bool? headsetMicNow;

  bool get haptics => _p.getBool('haptics') ?? true;
  set haptics(bool v) => _set('haptics', v);

  /// A soft sound when a recitation starts and stops (recite/sounds.dart).
  bool get sounds => _p.getBool('sounds') ?? true;
  set sounds(bool v) => _set('sounds', v);

  /// The text hidden (mistake detection or following): each word shows as it is said. Shown at first.
  bool get hideText => _p.getBool('hideText') ?? false;
  set hideText(bool v) => _set('hideText', v);

  /// The lessons' reminder: minute of the day (on the phone's clock), or null for none (lesson_reminders.dart).
  int? get lessonRemindAt => _p.getInt('lessonRemindAt');
  set lessonRemindAt(int? v) => _set('lessonRemindAt', v); // null: off (removed, and told as any change)

  /// A reminder's way ('wird', 'lessons'): by the prayers (salah.dart), or null: at its time of the day. Kept on this
  /// phone (as its place is): another phone reminds at the time.
  SalahRemind? remindSalah(String kind) => SalahRemind.decode(_p.getString('remindSalah.$kind'));
  void setRemindSalah(String kind, SalahRemind? r) => _set('remindSalah.$kind', r?.encode());

  /// Where the prayers' times are worked out for (null: not chosen yet).
  PrayerPlace? get prayerPlace {
    final s = _p.getString('prayerPlace');
    try {
      return s == null ? null : PrayerPlace.fromJson(jsonDecode(s));
    } on Object {
      return null;
    }
  }

  set prayerPlace(PrayerPlace? p) => _set('prayerPlace', p == null ? null : jsonEncode(p.toJson()));

  /// How they are worked out (salah.dart's prayerMethods), and Asr the Hanafi way: as the place's country does, unless
  /// the reader chose.
  String get prayerMethod => _p.getString('prayerMethod') ?? methodFor(prayerPlace?.country ?? '');
  set prayerMethod(String? v) => _set('prayerMethod', v);
  bool get prayerHanafi => _p.getBool('prayerHanafi') ?? hanafiFor(prayerPlace?.country ?? '');
  set prayerHanafi(bool? v) => _set('prayerHanafi', v);

  /// A box around the ayah being recited (or to recite from) on the Quran page; off: only the word lit.
  bool get ayahBoxes => _p.getBool('ayahBoxes') ?? true;
  set ayahBoxes(bool v) => _set('ayahBoxes', v);

  String get riwayah => _p.getString('riwayah') ?? defaultRiwayah;

  /// How many times faster than real time this phone ran the streaming model of [version] (0: not measured).
  double speedOf(String version) => _p.getDouble('speed:$version') ?? 0;
  void setSpeed(String version, double speed) => _p.setDouble('speed:$version', speed);

  /// Where the reader was: the word the Quran page opens at next time (the dashboard's "continue").
  int? get lastWord => _p.getInt('lastWord');

  /// Told apart (only the dashboard's "continue" redraws for it, not the whole app as for the other settings).
  late final ValueNotifier<int?> lastWordChanged = ValueNotifier(lastWord);

  void setLastWord(int word) {
    _p.setInt('lastWord', word);
    scheduleMicrotask(() => lastWordChanged.value = word); // after the frame (a page saves it as it closes)
  }

  /// The warning that mistakes are found by AI: not shown again (ai_note.dart). A new key with
  /// its full text: shown once more to those who had hidden the short one.
  bool get aiNoteHidden => _p.getBool('aiNoticeHidden') ?? false;
  set aiNoteHidden(bool v) => _set('aiNoticeHidden', v);

  /// Check mistakes while reciting (needs a server with the judging model), else only follow. Off each time the app
  /// opens: on once the reader turns it on, until the app is closed (not kept).
  bool get checkMistakes => _checkMistakes;
  bool _checkMistakes = false;
  set checkMistakes(bool v) {
    if (v == _checkMistakes) return;
    _checkMistakes = v;
    notifyListeners();
  }

  /// The words already reported (a recitation's word `recitation:word`, a saved mistake `m:id`): once each.
  Set<String> get reported => {...?_p.getStringList('reported')};
  void addReported(String key) {
    final all = [...?_p.getStringList('reported'), key];
    _p.setStringList('reported', all.length > 500 ? all.sublist(all.length - 500) : all);
    notifyListeners();
  }

  /// Asked before a new recitation clears the last one's result (unless the reader said not to ask again).
  bool get askBeforeNew => _p.getBool('askBeforeNew') ?? true;
  set askBeforeNew(bool v) => _set('askBeforeNew', v);

  /// The reader's rule for their plans' review days, as last chosen (a new plan starts with it): the days of the week
  /// ("5,6": DateTime.weekday) and the most on each ("1 hizb": its count and unit, plans.dart's ReviewCap).
  String get reviewDays => _p.getString('reviewDays') ?? '';
  set reviewDays(String v) => _set('reviewDays', v);
  String get reviewMost => _p.getString('reviewMost') ?? '';
  set reviewMost(String v) => _set('reviewMost', v);

  /// The reciter to listen to on the Quran page (reciters.dart).
  String get reciter => _p.getString('reciter') ?? reciters.first.id;
  set reciter(String v) => _set('reciter', v);

  /// The tafsir shown (tafsir.dart): al-Muyassar, in the app, until another is chosen. Kept for the next time; not told
  /// to anyone (only the tafsir sheet shows it: the whole app redrawn for it was a pause).
  String get tafsir => _p.getString('tafsir') ?? 'muyassar';
  set tafsir(String v) => _p.setString('tafsir', v);

  /// The home page's part open (0: today, 1: memorizing and reviewing, 2: learning), as it was left.
  int get homeTab => (_p.getInt('homeTab') ?? 1).clamp(0, 2);
  set homeTab(int v) => _p.setInt('homeTab', v);

  /// The page a book was left at (ui/screens/book_screen.dart).
  int? bookPage(String id) => _p.getInt('book:$id');
  void setBookPage(String id, int page) => _p.setInt('book:$id', page);

  /// How fast the reciters read (1, 1.25 or 1.5; listen.dart tells its own listeners, not the whole app).
  double get reciterSpeed => _p.getDouble('reciterSpeed') ?? 1;
  set reciterSpeed(double v) => _p.setDouble('reciterSpeed', v);

  /// A reader's choice to share their recitations for training (recordings.dart), by their uid ('guest' when not
  /// signed in): null until asked.
  bool? shareOf(String uid) => _p.getBool('share:$uid');
  void setShareOf(String uid, bool? v) {
    v == null ? _p.remove('share:$uid') : _p.setBool('share:$uid', v);
    notifyListeners();
  }

  /// They answered, themselves, after being told what is sent and why (share_sheet.dart, or the switch on the sharing
  /// page): only then does a yes count. Versions before 1.4 turned sharing on by themselves, without asking.
  bool shareAskedOf(String uid) => _p.getBool('shareAsked:$uid') ?? false;
  void setShareAskedOf(String uid, bool v) {
    v ? _p.setBool('shareAsked:$uid', true) : _p.remove('shareAsked:$uid');
    notifyListeners();
  }

  /// Their "no thanks" answers to that question so far, and when the last one was (ms; 0: never): reminded later.
  int shareNoOf(String uid) => _p.getInt('shareNo:$uid') ?? 0;
  int shareNoAtOf(String uid) => _p.getInt('shareNoAt:$uid') ?? 0;
  void setShareNoOf(String uid, int n, int at) {
    n == 0 ? _p.remove('shareNo:$uid') : _p.setInt('shareNo:$uid', n);
    at == 0 ? _p.remove('shareNoAt:$uid') : _p.setInt('shareNoAt:$uid', at);
  }

  /// Their choice to have their shared recitations published in an open dataset (recordings.dart), by their uid
  /// ('guest' when not signed in): null until asked (not published); and the choice the server last took.
  bool? publishOf(String uid) => _p.getBool('publish:$uid');
  void setPublishOf(String uid, bool? v) {
    v == null ? _p.remove('publish:$uid') : _p.setBool('publish:$uid', v);
    notifyListeners();
  }

  bool? publishSentOf(String uid) => _p.getBool('publishSent:$uid');
  void setPublishSentOf(String uid, bool? v) => v == null ? _p.remove('publishSent:$uid') : _p.setBool('publishSent:$uid', v);


  /// What the reader chose to say about themselves for their shared recitations (sex, age, tajweed), as JSON.
  String? readerOf(String uid) => _p.getString('reader:$uid');
  void setReaderOf(String uid, String? json) {
    json == null ? _p.remove('reader:$uid') : _p.setString('reader:$uid', json);
    notifyListeners();
  }

  /// When those choices (share, publish, about them) last changed on this phone (ms; 0: never), so the newer of this
  /// phone's and the account's copy is kept (sync.dart's "reader" document).
  int readerAtOf(String uid) => _p.getInt('readerAt:$uid') ?? 0;
  void setReaderAtOf(String uid, int? ms) => ms == null ? _p.remove('readerAt:$uid') : _p.setInt('readerAt:$uid', ms);

  /// This install's own random id, made the first time (devices.dart): not one of the phone's ids.
  String get deviceId => _random('deviceId');

  /// This install's own key for what it shared as a guest (sent only with those requests, never in the statistics).
  String get deviceKey => _random('deviceKey');

  String _random(String name) {
    final have = _p.getString(name);
    if (have != null) return have;
    final r = Random.secure();
    final id = [for (var i = 0; i < 16; i++) r.nextInt(256).toRadixString(16).padLeft(2, '0')].join();
    _p.setString(name, id);
    return id;
  }

  /// Recitations followed on this device, and by the server, since the app was installed (devices.dart). Quietly.
  int get followedOnDevice => _p.getInt('followedOnDevice') ?? 0;
  int get followedOnServer => _p.getInt('followedOnServer') ?? 0;
  void countFollowed(String by) => by == 'device'
      ? _p.setInt('followedOnDevice', followedOnDevice + 1)
      : _p.setInt('followedOnServer', followedOnServer + 1);

  /// Seconds recited on this device since the app was installed (devices.dart). Quietly.
  int get recitedSeconds => _p.getInt('recitedSeconds') ?? 0;
  void countSeconds(double s) => _p.setInt('recitedSeconds', recitedSeconds + s.round());

  /// The reader turned sharing off themselves (not a "not now" to the question): never asked again.
  bool shareOffOf(String uid) => _p.getBool('shareOff:$uid') ?? false;
  void setShareOffOf(String uid, bool v) => v ? _p.setBool('shareOff:$uid', true) : _p.remove('shareOff:$uid');

  /// Some of their recitations reached the server (so there is something there to delete).
  bool sharedAny(String uid) => _p.getBool('shared:$uid') ?? false;

  /// Since when (ms since 1970) the shared recordings could not be sent though the device was online; null: sent the
  /// last time (recordings.dart: the server away).
  int? get shareFailingSince => _p.getInt('shareFailingSince');
  set shareFailingSince(int? v) => v == null ? _p.remove('shareFailingSince') : _p.setInt('shareFailingSince', v);
  void setSharedAny(String uid, bool v) => v ? _p.setBool('shared:$uid', true) : _p.remove('shared:$uid');

  /// A signed-in reader's daily wird (wird.dart's JSON), kept per account. Kept quietly.
  String? wirdOf(String uid) => _p.getString('wird:$uid');
  void setWirdOf(String uid, String? json) => json == null ? _p.remove('wird:$uid') : _p.setString('wird:$uid', json);

  /// A signed-in reader's challenges (challenges.dart's JSON: their range, records, weak spots, badges, streak).
  String? challengesOf(String uid) => _p.getString('challenges:$uid');
  void setChallengesOf(String uid, String? json) =>
      json == null ? _p.remove('challenges:$uid') : _p.setString('challenges:$uid', json);

  /// The notifications inside the app (inbox.dart's JSON), for this phone and every account on it.
  String? get inbox => _p.getString('inbox');
  set inbox(String? json) => _set('inbox', json);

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
