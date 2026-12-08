// What every screen shares: the settings, the riwayah's texts, the phone's ear, the recitation, the reader's account
// and plan, what they recited, their daily wird with its reminders, their memorization plans with the reciters'
// audio, the copy of their progress on the server, and the recitations they share for training. Made once at the
// start and handed down the widget tree.
import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'data/account.dart';
import 'data/activity.dart';
import 'data/api.dart';
import 'data/bookmarks.dart';
import 'data/library.dart';
import 'data/here.dart' show followHere;
import 'data/lesson_reminders.dart';
import 'data/mushafs.dart';
import 'data/plans.dart';
import 'data/device_place.dart';
import 'data/devices.dart';
import 'data/inbox.dart';
import 'data/reciters.dart';
import 'data/recordings.dart';
import 'data/reminders.dart';
import 'data/settings.dart';
import 'data/stats.dart';
import 'data/subscription.dart';
import 'data/surah_names.dart';
import 'data/sync.dart';
import 'data/challenges.dart';
import 'data/mutashabihat.dart';
import 'data/tafsir.dart';
import 'data/updates.dart';
import 'data/wird.dart';
import 'platform/phone.dart';
import 'platform/store.dart';
import 'recite/ear.dart';
import 'recite/listen.dart';
import 'recite/recitation.dart';
import 'recite/sounds.dart';

class Services {
  final Settings settings;
  final Library library;
  final Ear ear;
  final Recitation recitation;
  final Account account;
  final Activity activity;
  final Reminders reminders;
  final Wird wird;
  final Plans plans;
  final AyahAudio audio;
  final ReciterPlayer player; // the reciters, on the Quran page and in the lessons
  final Sync sync;
  final Recordings recordings;
  final DeviceReport devices; // this device and how it follows, for the statistics
  final Bookmarks bookmarks; // the ayahs and pages the reader marked
  final Subscription subscription; // the reader's plan: what it opens, how much checking is left
  final Mushafs mushafs; // the Mushaf being read (the font one, or the page images)
  final Tafsirs tafsirs; // what an ayah means (al-Muyassar in the app, the others from core)
  final mutashabihat = Mutashabihat(); // the ayahs that look alike (read when first asked for)
  final Challenges challenges; // تحدّيات الحفظ: the reader's range, records, weak spots, badges and streak
  late final LessonReminders lessonReminders = LessonReminders(settings, plans, reminders); // made as the app starts
  // one phone and one browser at a time for each account: this device's place (made as the app starts)
  late final DevicePlace place =
      DevicePlace(account, (method, token) => library.api.send(method, '/v1/me/device', token: token));
  final ValueNotifier<Release?> update = ValueNotifier(null); // a newer version announced (told on the dashboard)
  late final Inbox inbox = Inbox(settings); // the notifications inside the app (the bell on the dashboard)
  String? _phone;
  String _features = '';

  Services._(this.settings, this.library, this.ear, this.recitation, this.account, this.activity, this.reminders,
      this.plans, this.audio, this.wird, this.sync, this.recordings, this.devices, this.bookmarks, this.subscription,
      this.mushafs, this.tafsirs, this.challenges)
      : player = ReciterPlayer.make(audio, settings) {
    // a plan's ayahs, as its Mushaf counts them (the Shathili one's own count: Kufan)
    plans.countOf = (mushaf) => mushafs.indexOf(MushafKind.named(mushaf) ?? MushafKind.font);
    // checking mistakes: who recites (their sign-in, this app, this phone for the trial), and what it used
    recitation.whoAmI = () async {
      // the trial starts with this recitation: what it has left shows a moment later
      if (subscription.trialAvailable) Timer(const Duration(seconds: 4), subscription.refresh);
      final token = await account.token();
      return {
        'app': appVersion,
        'auth': ?token,
        'phone': _phone ??= await phoneId() ?? settings.deviceId,
        'device': settings.deviceId, // the account's place: this device must hold it (device_place.dart)
        'platform': ThisDevice.platform,
      };
    };
    recitation.onChecked = (words, seconds) {
      subscription.spent(words, seconds);
      Timer(const Duration(seconds: 3), subscription.refresh); // the server's own count
    };
    // a plan that opens more (or less): copied again
    subscription.addListener(() {
      final f = (subscription.features.toList()..sort()).join(',');
      if (f != _features) {
        _features = f;
        sync.soon(Duration.zero);
      }
      _checkingFollowsPlan();
    });
    // the plan's words or hours ran out during a recitation: checking off (and the plan asked again)
    recitation.onLimit = () {
      settings.checkByPlan = false;
      settings.checkMistakes = false;
      subscription.refresh();
    };
    recitation.onSession = (session) {
      activity.add(session); // each recitation, kept for the signed-in reader
      devices.recited(session); // who followed it, counted on this device
    };
    recitation.onRecorded = recordings.keep; // ...and its audio, if they share it (signed in or not)
    // what the server keeps goes first: their shared recordings too (and this install's as a guest), unless they
    // chose to leave them for training
    // signing out: this device leaves the account's place, so the next one to sign in is not asked about it
    account.beforeSignOut = () => place.release();
    account.beforeDelete = () async =>
        (recordings.keepOnDelete || await recordings.deleteGuestOnServer()) &&
        await sync.forgetOnServer(keepRecordings: recordings.keepOnDelete);
    // badges earned by reciting alone (a streak, pages), after each recitation
    activity.addListener(() {
      final index = library.index;
      if (index != null) plans.check(index, activity.stats(index, library.riwayah));
    });
    // the notifications: a badge or a level reached, a newer version, the plan ending soon
    for (final l in <Listenable>[account, plans, challenges, activity, library, subscription, update]) {
      l.addListener(_notify);
    }
    sync.onDone = _notify;
    _notify();
    account.onDeleted = (uid) {
      inbox.forget(uid);
      activity.forget(uid);
      wird.forget(uid);
      challenges.forget(uid);
      plans.forget(uid);
      sync.forget(uid);
      recordings.forget(uid);
      bookmarks.forget(uid);
      subscription.forget(uid);
    };
  }

  /// Every badge the reader has (the challenges' as `ch:id`), with when it was earned (ms; a lesson's: its day).
  Map<String, int> get badges => {
        for (final e in plans.badges.entries) e.key: _localDay(dateOf(e.value)),
        for (final e in challenges.badges.entries) 'ch:${e.key}': e.value,
      };

  static int _localDay(DateTime d) => DateTime(d.year, d.month, d.day).millisecondsSinceEpoch;

  /// The reader's points, for their level: the lessons', the reviews', the challenges', and one for each ayah recited
  /// whole ([stats]).
  int points(Stats? stats) => plans.points(stats) + challenges.points;

  /// What the notifications tell, as the stores change (inbox.dart). Badges and levels once the reader's plan has
  /// the achievements, and once all that counts for them is read from the phone.
  void _notify() {
    final uid = account.uid;
    inbox.uid = uid;
    inbox.release(update.value?.version, appVersion, link: update.value?.url);
    if (uid == null || !subscription.known) return;
    final index = library.index;
    if (subscription.has(Feature.statistics) &&
        index != null &&
        plans.loaded &&
        activity.loaded &&
        activity.statsReady) {
      final level = levelOf(points(activity.stats(index, library.riwayah)));
      inbox.achievements(uid, badges, level, settled: sync.lastDone != null || !sync.enabled);
    }
    final ends = subscription.ends;
    if (subscription.plan != 'free' && ends != null) {
      final left = ends.difference(DateTime.now());
      if (!left.isNegative && left < const Duration(days: 3)) inbox.planEnds(uid, subscription.onLaunch ? 'launch' : subscription.plan, dayOf(ends));
    }
  }

  /// A place opened from a search (by name or number, or found by reciting): as the reader left checking, off when
  /// the plan has no checking left (the plan not known yet, no internet: as the reader left it).
  void checkAsPlanAllows() {
    if (subscription.known && !(subscription.checks && !subscription.usedUp)) settings.checkMistakes = false;
  }

  /// The reader's own choice: checking on or off, and kept so (see [Settings.checkOffByReader]).
  void chooseChecking(bool on) {
    settings.checkMistakes = on;
    settings.checkOffByReader = !on;
  }

  /// Mistake checking follows the plan: on when it has checking with something left (as when it is bought, or comes
  /// back after the limit) unless the reader turned it off, off when not; only at each change, so the reader's own
  /// choice in between stays.
  void _checkingFollowsPlan() {
    if (!subscription.known) return;
    final can = subscription.checks && !subscription.usedUp;
    if (settings.checkByPlan == can) return;
    settings.checkByPlan = can;
    settings.checkMistakes = can && !settings.checkOffByReader;
  }

  /// Without [account], never signed in (the screen tests, which keep what the reader does in [dataDir]); without
  /// [reminders], none are shown; [sync] false: nothing copied to the server (the screen tests).
  factory Services(Settings settings, Library library, Ear ear, Recitation recitation,
      {Account? account, Directory? dataDir, Reminders? reminders, bool sync = true}) {
    final a = account ?? Account.off();
    Directory? sub(String name) => dataDir == null ? null : Directory('${dataDir.path}/$name');
    final activity = Activity(a, dir: sub('activity'));
    final rem = reminders ?? Reminders.off();
    final plans = Plans(a, dir: sub('plans'));
    final wird = Wird(settings, a, activity, library, rem);
    final challenges = Challenges(settings, a);
    final bookmarks = Bookmarks(a, dir: sub('bookmarks'));
    final subscription = Subscription(a, () => library.api, enabled: sync, store: dataDir == null ? null : Store.at(sub('plan')!));
    final recordings = Recordings(
        settings: settings,
        account: a,
        server: HttpRecordingsServer(() => library.api),
        dir: sub('recordings'),
        fromAccount: sync);
    final copy = Sync(
        account: a,
        activity: activity,
        plans: plans,
        wird: wird,
        bookmarks: bookmarks,
        reader: recordings, // whether they share their recitations, and what they said about themselves
        challenges: challenges,
        server: HttpSyncServer(() => library.api),
        dir: sub('sync'),
        enabled: sync,
        allowed: (feature) => !subscription.known || subscription.has(feature));
    final devices = DeviceReport(settings: settings, account: a, ear: ear, api: () => library.api);
    return Services._(settings, library, ear, recitation, a, activity, rem, plans, AyahAudio(dir: sub('audio')), wird,
        copy, recordings, devices, bookmarks, subscription,
        Mushafs(settings, library, images: MushafImages(dir: sub('mushaf'))),
        Tafsirs(api: () => library.api, dir: sub('tafsir')),
        challenges);
  }

  static Future<Services> create() async {
    final ear = Ear();
    // the phone's model starts loading as soon as the settings say which riwayah (a few seconds, the slow part), while
    // the rest of the app starts
    final (settings, account) = await (
      Settings.load().then((s) {
        unawaited(ear.warm(s.riwayah));
        return s;
      }),
      Account.create()
    ).wait;
    // every signed-in request names this device and its kind (one phone and one browser at a time for each account)
    ThisDevice.id = settings.deviceId;
    ThisDevice.platform = kIsWeb ? 'web' : (defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android');
    final library = Library(Api(defaultApi), settings.riwayah);
    return Services(settings, library, ear, Recitation(settings, library, ear),
        account: account, reminders: kIsWeb ? null : Reminders()); // a browser cannot remind at a set time
  }

  /// Loads the texts, then gets the ear ready (again whenever the riwayah's model or the settings change).
  Future<void> start() async {
    unawaited(place.check()); // made now: it follows the account from here on
    sync.follow(place); // the reader goes on here (another phone held the account): copied at once
    // the notifications, while the texts load
    reminders.start().then((_) {
      wird.replan();
      lessonReminders.replan();
    });
    // reminders by the prayers, from the phone's location: the times where the reader is now (planned again if moved)
    if (!kIsWeb) unawaited(followHere(settings));
    // back in the app: copied again, and the shared recitations sent (the listener is kept by Flutter); the screen
    // stays on only on the Quran page and in a lesson (ScreenOn)
    AppLifecycleListener(onResume: () {
      sync.soon(Duration.zero);
      recordings.soon();
      subscription.refresh(); // a plan bought on the website meanwhile
    });
    if (!kIsWeb) Connectivity().onConnectivityChanged.listen((_) => recordings.soon()); // back on a network
    devices.start();
    if (settings.sounds) chimeReady(); // the start and stop sound, ready before the first tap
    findUpdate().then((r) => update.value = r); // each time the app opens (not in the browser)
    library.addListener(_prepareEar);
    ear.addListener(_fillMushaf);
    mushafs.addListener(_fillMushaf); // another page-image Mushaf chosen: its pages instead
    await library.open();
    _prepareEar();
  }

  MushafKind? _filled; // the page-image Mushaf whose pages are being downloaded quietly

  /// Once the streaming model is on the phone (downloaded first: following needs it), the chosen page-image Mushaf's
  /// pages too (Dar Al-Maarifah's while the King Fahd text is read: it opens at once if they choose it), quietly (on
  /// any network), and with no internet after. Another chosen: its pages instead (one Mushaf's pages at a time, not
  /// both). Not when they let the pages go (the settings), nor in a build without them.
  void _fillMushaf() {
    if (!maarifahOn || kIsWeb || !settings.mushafQuietly) return;
    final k = ear.status.kind;
    final modelDone = const [EarKind.starting, EarKind.ready, EarKind.slow, EarKind.error].contains(k) ||
        (k == EarKind.off && library.state == LibraryState.ready && library.modelSources.isEmpty);
    if (!modelDone) return;
    final kind = mushafs.chosen.images ? mushafs.chosen : MushafKind.maarifah;
    if (kind == _filled) return;
    if (_filled != null) mushafs.imagesOf(_filled!).stopQuiet();
    _filled = kind;
    final images = mushafs.imagesOf(kind);
    images.fillQuietly(images.mushaf.pages, free: () => !recitation.busy && settings.mushafQuietly);
  }

  void _prepareEar() {
    if (library.state == LibraryState.ready) ear.prepare(library, settings);
  }
}

class TalqinScope extends InheritedWidget {
  final Services services;
  const TalqinScope({super.key, required this.services, required super.child});

  static Services of(BuildContext context) => context.getInheritedWidgetOfExactType<TalqinScope>()!.services;

  @override
  bool updateShouldNotify(TalqinScope old) => old.services != services;
}

extension Talqin on BuildContext {
  Services get talqin => TalqinScope.of(this);

  /// A surah's name in the app's language (the Arabic one from the riwayah's text otherwise).
  String surahName(int sura) {
    final lang = Localizations.localeOf(this).languageCode;
    return surahNameIn(lang, sura) ?? talqin.library.index!.surahName(sura);
  }
}
