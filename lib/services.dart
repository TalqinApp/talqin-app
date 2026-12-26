// What every screen shares: the settings, the riwayah's texts, the phone's ear, the recitation, the reader's account
// and plan, what they recited, their daily wird with its reminders, their memorization plans with the reciters'
// audio, the copy of their progress on the server, and the recitations they share for training. Made once at the
// start and handed down the widget tree.
import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'platform/desk.dart';
import 'data/account.dart';
import 'data/activity.dart';
import 'data/api.dart';
import 'data/bookmarks.dart';
import 'data/books.dart';
import 'data/library.dart';
import 'data/here.dart' show followHere;
import 'data/lesson_reminders.dart';
import 'data/mushafs.dart';
import 'data/plans.dart';
import 'data/devices.dart';
import 'data/inbox.dart';
import 'data/reciters.dart';
import 'data/recordings.dart';
import 'data/reminders.dart';
import 'data/settings.dart';
import 'data/stats.dart';
import 'data/surah_names.dart';
import 'data/firestore_sync.dart';
import 'data/sync.dart';
import 'data/challenges.dart';
import 'data/checking.dart';
import 'data/learn.dart';
import 'data/mutashabihat.dart';
import 'data/tafsir.dart';
import 'data/updates.dart';
import 'data/wird.dart';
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
  final Checking checking; // the reader's time for mistake checking today
  final Mushafs mushafs; // the Mushaf being read (the font one, or the page images)
  final Tafsirs tafsirs; // what an ayah means (al-Muyassar in the app, the others from core)
  final mutashabihat = Mutashabihat(); // the ayahs that look alike (read when first asked for)
  final books = Books(); // those read inside the app
  final learn = Learn(); // the adhkar and what the learn part shows (read when first asked for)
  final Challenges challenges; // تحدّيات الحفظ: the reader's range, records, weak spots, badges and streak
  late final LessonReminders lessonReminders = LessonReminders(settings, plans, reminders); // made as the app starts
  final ValueNotifier<Release?> update = ValueNotifier(null); // a newer version announced (told on the dashboard)
  late final Inbox inbox = Inbox(settings); // the notifications inside the app (the bell on the dashboard)

  Services._(this.settings, this.library, this.ear, this.recitation, this.account, this.activity, this.reminders,
      this.plans, this.audio, this.wird, this.sync, this.recordings, this.devices, this.bookmarks, this.checking,
      this.mushafs, this.tafsirs, this.challenges)
      : player = ReciterPlayer.make(audio, settings) {
    // a plan's ayahs, as its Mushaf counts them (a Kufan one's own count)
    plans.countOf = (mushaf) => mushafs.indexOf(MushafKind.named(mushaf) ?? MushafKind.font);
    // the Mashriqi font is gone: who read the text in it reads the Warsh 6236 Mushaf (the same dabt), their plans too;
    // the Shathili Mushaf is not offered: who read it reads the Warsh 6236 one
    for (final l in <Listenable>[plans, library, settings]) {
      l.addListener(_noMashriqi);
      l.addListener(_noShathili);
    }
    _noMashriqi();
    _noShathili();
    // checking mistakes: who recites (their sign-in, this app), and what it used
    recitation.whoAmI = () async {
      final token = await account.token();
      return {
        'app': appVersion,
        'auth': ?token,
      };
    };
    recitation.onChecked = (words, seconds) {
      checking.spent(seconds);
      Timer(const Duration(seconds: 3), checking.refresh); // the server's own count
    };
    checking.addListener(checkAsTimeAllows);
    // the day's minutes ran out during a recitation: checking off (and the server asked again)
    recitation.onLimit = () {
      settings.checkMistakes = false;
      checking.refresh();
    };
    recitation.onSession = (session) {
      activity.add(session); // each recitation, kept for the signed-in reader
      devices.recited(session); // who followed it, counted on this device
    };
    recitation.onRecorded = recordings.keep; // ...and its audio, if they share it (signed in or not)
    // what the server keeps goes first: their shared recordings too (and this install's as a guest), unless they
    // chose to leave them for training (a server gone for a month is not waited for)
    account.beforeDelete = () async =>
        (recordings.keepOnDelete || await recordings.deleteGuestOnServer() || sync.serverGone) &&
        await sync.forgetOnServer(keepRecordings: recordings.keepOnDelete);
    // badges earned by reciting alone (a streak, pages), after each recitation
    activity.addListener(() {
      final index = library.index;
      if (index != null) plans.check(index, activity.stats(index, library.riwayah));
    });
    // the notifications: a badge or a level reached, a newer version
    for (final l in <Listenable>[account, plans, challenges, activity, library, update]) {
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
      checking.forget(uid);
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

  /// What the notifications tell, as the stores change (inbox.dart). Badges and levels once all that counts for them
  /// is read from the phone.
  void _notify() {
    final uid = account.uid ?? Plans.guest; // a guest's badges and levels are told too
    inbox.uid = uid;
    inbox.release(update.value?.version, appVersion, link: update.value?.url);
    final index = library.index;
    if (index != null &&
        plans.loaded &&
        activity.loaded &&
        activity.statsReady) {
      final level = levelOf(points(activity.stats(index, library.riwayah)));
      inbox.achievements(uid, badges, level, settled: uid == Plans.guest || sync.lastDone != null || !sync.enabled);
    }
  }

  /// Can mistakes be checked now: signed in, with some of today's minutes left.
  bool get _canCheck => account.signedIn && !checking.usedUp;

  /// Mistake detection off when today's minutes are used up (not known yet, no internet: as the reader left it). It
  /// never turns on by itself: only the reader does that.
  void checkAsTimeAllows() {
    if (checking.known && !_canCheck) settings.checkMistakes = false;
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
    final checking = Checking(a, () => library.api, enabled: sync, store: dataDir == null ? null : Store.at(sub('plan')!));
    final recordings = Recordings(
        settings: settings,
        account: a,
        server: HttpRecordingsServer(() => library.api, deviceKey: () => settings.deviceKey),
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
        spare: FirestoreSyncServer(),
        dir: sub('sync'),
        enabled: sync);
    final devices = DeviceReport(settings: settings, account: a, ear: ear, api: () => library.api);
    return Services._(settings, library, ear, recitation, a, activity, rem, plans, AyahAudio(dir: sub('audio')), wird,
        copy, recordings, devices, bookmarks, checking,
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
    final library = Library(Api(defaultApi), settings.riwayah);
    return Services(settings, library, ear, Recitation(settings, library, ear),
        account: account, reminders: canRemind ? Reminders() : null);
  }

  /// Loads the texts, then gets the ear ready (again whenever the riwayah's model or the settings change).
  Future<void> start() async {
    // the notifications, while the texts load
    reminders.start().then((_) {
      wird.replan();
      lessonReminders.replan();
    });
    // reminders by the prayers, from the phone's location: the times where the reader is now (planned again if moved)
    if (!kIsWeb) unawaited(followHere(settings));
    // back in the app: copied again, and the shared recitations sent (the listener is kept by Flutter); the screen
    // stays on only on the Quran page and in a lesson (ScreenOn)
    DateTime? away; // since when the app is in the background
    AppLifecycleListener(onPause: () => away = DateTime.now(), onResume: () {
      if (away != null && DateTime.now().difference(away!) > reopenedAfter) _askUpdate(); // opened again
      away = null;
      sync.soon(Duration.zero);
      recordings.soon();
      checking.refresh(); // another day, or more time given meanwhile
    });
    if (!kIsWeb) Connectivity().onConnectivityChanged.listen((_) => recordings.soon()); // back on a network
    devices.start();
    if (settings.sounds) chimeReady(); // the start and stop sound, ready before the first tap
    _askUpdate();
    library.addListener(_prepareEar);
    ear.addListener(_fillMushaf);
    mushafs.addListener(_fillMushaf); // another page-image Mushaf chosen: its pages instead
    await library.open();
    _prepareEar();
  }

  /// Away this long, coming back is opening the app again: a newer version is told again.
  static const reopenedAfter = Duration(hours: 1);

  /// A newer version, told each time the app is opened until it is updated (not in the browser).
  void _askUpdate() => unawaited(findUpdate().then((r) => update.value = r));

  MushafKind? _filled; // the page-image Mushaf whose pages are being downloaded quietly

  /// Once the streaming model is on the phone (downloaded first: following needs it), the chosen page-image Mushaf's
  /// pages too (Dar Al-Maarifah's, when offered, while the King Fahd text is read: it opens at once if they choose
  /// it), quietly (on any network), and with no internet after. Another chosen: its pages instead (one Mushaf's pages
  /// at a time, not both). Not when they let the pages go (the settings).
  void _fillMushaf() {
    if (kIsWeb || !settings.mushafQuietly) return;
    final k = ear.status.kind;
    final modelDone = const [EarKind.starting, EarKind.ready, EarKind.slow, EarKind.error].contains(k) ||
        (k == EarKind.off && library.state == LibraryState.ready && library.modelSources.isEmpty);
    if (!modelDone) return;
    final kind = mushafs.chosen.images ? mushafs.chosen : MushafKind.maarifah;
    if (kind == _filled) return;
    if (_filled != null) mushafs.imagesOf(_filled!).stopQuiet();
    _filled = kind.offered && !kind.pages!.bundled ? kind : null; // the Warsh 6236 one's are inside the app
    if (_filled == null) return;
    final images = mushafs.imagesOf(kind);
    images.fillQuietly(images.mushaf.pages, free: () => !recitation.busy && settings.mushafQuietly);
  }

  bool _moving = false; // plans being moved to the Warsh 6236 Mushaf ([_noMashriqi], [_noShathili])

  /// The text Mushaf was read in the Mashriqi font (the app's first, removed: two of its words were drawn wrong, and
  /// it was a changed copy of the Complex's font): the reader's Mushaf, and every plan learned in it, is the Warsh 6236
  /// one now, its lessons counted again the Kufan way (Plans.setMushaf). Once, as soon as the plans are read (and the
  /// Kufan count, to count them again), before anything is chosen; who chose the Maghribi text keeps it.
  Future<void> _noMashriqi() async {
    if (_moving || settings.mashriqiGone || !plans.loaded) return;
    final mashriqi = settings.quranScript != 'maghribi';
    final old = [if (mashriqi) for (final p in plans.plans) if (p.mushaf == MushafKind.font.name) p];
    if (old.isNotEmpty && library.kufan == null) return; // counted again only once the Kufan count is known
    _moving = true;
    try {
      if (mashriqi && settings.mushaf == MushafKind.font.name) settings.mushaf = MushafKind.warsh6236.name;
      for (final p in old) {
        await plans.setMushaf(p, MushafKind.warsh6236.name);
      }
      settings.mashriqiGone = true;
    } finally {
      _moving = false;
    }
  }

  /// The Shathili Mushaf is not offered in this build (1.6.2 and 1.6.3 had it inside, the reader's first): who read
  /// it, the plans learned in it (one from another phone too) and the review, are the Warsh 6236 one's, which counts
  /// the ayat the same way (nothing counted again). And 'quranhub', the Warsh 6236 one's name in test builds only.
  Future<void> _noShathili() async {
    if (_moving || !plans.loaded) return;
    final gone = {if (!shathiliOn) MushafKind.shathili.name, 'quranhub'}, warsh6236 = MushafKind.warsh6236.name;
    final old = [for (final p in plans.plans) if (gone.contains(p.mushaf)) p];
    if (old.isEmpty && !gone.contains(settings.mushaf) && !gone.contains(settings.reviewMushaf)) return;
    _moving = true;
    try {
      if (gone.contains(settings.mushaf)) settings.mushaf = warsh6236;
      if (gone.contains(settings.reviewMushaf)) settings.reviewMushaf = warsh6236;
      for (final p in old) {
        await plans.setMushaf(p, warsh6236);
      }
    } finally {
      _moving = false;
    }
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
