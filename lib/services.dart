// What every screen shares: the settings, the riwayah's texts, the phone's ear, the recitation, the reader's account,
// what they recited, their daily wird with its reminders, their memorization plans with the reciters' audio, the
// copy of their progress on the server, and the recitations they share for training. Made once at the start and
// handed down the widget tree.
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'data/account.dart';
import 'data/activity.dart';
import 'data/api.dart';
import 'data/bookmarks.dart';
import 'data/library.dart';
import 'data/plans.dart';
import 'data/devices.dart';
import 'data/reciters.dart';
import 'data/recordings.dart';
import 'data/reminders.dart';
import 'data/settings.dart';
import 'data/surah_names.dart';
import 'data/sync.dart';
import 'data/updates.dart';
import 'data/wird.dart';
import 'recite/ear.dart';
import 'recite/listen.dart';
import 'recite/recitation.dart';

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
  final ValueNotifier<Release?> update = ValueNotifier(null); // a newer version announced (told on the dashboard)

  Services._(this.settings, this.library, this.ear, this.recitation, this.account, this.activity, this.reminders,
      this.plans, this.audio, this.wird, this.sync, this.recordings, this.devices, this.bookmarks)
      : player = ReciterPlayer(audio, settings) {
    recitation.onSession = (session) {
      activity.add(session); // each recitation, kept for the signed-in reader
      devices.recited(session); // who followed it, counted on this device
    };
    recitation.onRecorded = recordings.keep; // ...and its audio, if they share it (signed in or not)
    // what the server keeps goes first: their shared recordings too (and this install's as a guest), unless they
    // chose to leave them for training
    account.beforeDelete = () async =>
        (recordings.keepOnDelete || await recordings.deleteGuestOnServer()) &&
        await sync.forgetOnServer(keepRecordings: recordings.keepOnDelete);
    // badges earned by reciting alone (a streak, pages), after each recitation
    activity.addListener(() {
      final index = library.index;
      if (index != null) plans.check(index, activity.stats(index, library.riwayah));
    });
    account.onDeleted = (uid) {
      activity.forget(uid);
      wird.forget(uid);
      plans.forget(uid);
      sync.forget(uid);
      recordings.forget(uid);
      bookmarks.forget(uid);
    };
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
    final bookmarks = Bookmarks(a, dir: sub('bookmarks'));
    final copy = Sync(
        account: a,
        activity: activity,
        plans: plans,
        wird: wird,
        bookmarks: bookmarks,
        server: HttpSyncServer(() => library.api),
        dir: sub('sync'),
        enabled: sync);
    final recordings = Recordings(
        settings: settings, account: a, server: HttpRecordingsServer(() => library.api), dir: sub('recordings'));
    final devices = DeviceReport(settings: settings, account: a, ear: ear, api: () => library.api);
    return Services._(settings, library, ear, recitation, a, activity, rem, plans, AyahAudio(dir: sub('audio')), wird,
        copy, recordings, devices, bookmarks);
  }

  static Future<Services> create() async {
    final (settings, account) = await (Settings.load(), Account.create()).wait;
    final library = Library(Api(settings.api), settings.riwayah);
    final ear = Ear();
    return Services(settings, library, ear, Recitation(settings, library, ear),
        account: account, reminders: kIsWeb ? null : Reminders()); // a browser cannot remind at a set time
  }

  /// Loads the texts, then gets the ear ready (again whenever the riwayah's model or the settings change).
  Future<void> start() async {
    settings.firstOpened; // kept the first time (the in-app reminders wait some days from it)
    reminders.start().then((_) => wird.replan()); // the notifications, while the texts load
    // back in the app: copied again, and the shared recitations sent (the listener is kept by Flutter)
    AppLifecycleListener(onResume: () {
      sync.soon(Duration.zero);
      recordings.soon();
    });
    if (!kIsWeb) Connectivity().onConnectivityChanged.listen((_) => recordings.soon()); // on Wi-Fi again
    devices.start();
    findUpdate().then((r) => update.value = r); // each time the app opens (not in the browser)
    _api = settings.api;
    library.addListener(_prepareEar);
    settings.addListener(_onSettings);
    await library.open();
    _prepareEar();
  }

  void _prepareEar() {
    if (library.state == LibraryState.ready) ear.prepare(library, settings);
  }

  String _api = '';

  void _onSettings() {
    if (settings.api != _api) {
      _api = settings.api;
      library.useApi(Api(_api));
      library.state == LibraryState.ready ? library.refresh() : library.open();
    }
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
