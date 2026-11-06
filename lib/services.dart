// What every screen shares: the settings, the riwayah's texts, the phone's ear, the recitation, the reader's account,
// what they recited, and their daily wird with its reminders. Made once at the start and handed down the widget tree.
import 'dart:io';

import 'package:flutter/widgets.dart';

import 'data/account.dart';
import 'data/activity.dart';
import 'data/api.dart';
import 'data/library.dart';
import 'data/reminders.dart';
import 'data/settings.dart';
import 'data/surah_names.dart';
import 'data/wird.dart';
import 'recite/ear.dart';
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

  Services._(this.settings, this.library, this.ear, this.recitation, this.account, this.activity, this.reminders)
      : wird = Wird(settings, account, activity, library, reminders) {
    recitation.onSession = activity.add; // each recitation, kept for the signed-in reader
    account.onDeleted = (uid) {
      activity.forget(uid);
      wird.forget(uid);
    };
  }

  /// Without [account], never signed in (the screen tests, which keep the recitations in [activityDir]); without
  /// [reminders], none are shown.
  factory Services(Settings settings, Library library, Ear ear, Recitation recitation,
      {Account? account, Directory? activityDir, Reminders? reminders}) {
    final a = account ?? Account.off();
    return Services._(
        settings, library, ear, recitation, a, Activity(a, dir: activityDir), reminders ?? Reminders.off());
  }

  static Future<Services> create() async {
    final (settings, account) = await (Settings.load(), Account.create()).wait;
    final library = Library(Api(settings.api), settings.riwayah);
    final ear = Ear();
    return Services(settings, library, ear, Recitation(settings, library, ear),
        account: account, reminders: Reminders());
  }

  /// Loads the texts, then gets the ear ready (again whenever the riwayah's model or the settings change).
  Future<void> start() async {
    reminders.start().then((_) => wird.replan()); // the notifications, while the texts load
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
