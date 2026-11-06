// What every screen shares: the settings, the riwayah's texts, the phone's ear, the recitation, the reader's account
// and what they recited. Made once at the start and handed down the widget tree.
import 'dart:io';

import 'package:flutter/widgets.dart';

import 'data/account.dart';
import 'data/activity.dart';
import 'data/api.dart';
import 'data/library.dart';
import 'data/settings.dart';
import 'data/surah_names.dart';
import 'recite/ear.dart';
import 'recite/recitation.dart';

class Services {
  final Settings settings;
  final Library library;
  final Ear ear;
  final Recitation recitation;
  final Account account;
  final Activity activity;

  Services._(this.settings, this.library, this.ear, this.recitation, this.account, this.activity) {
    recitation.onSession = activity.add; // each recitation, kept for the signed-in reader
    account.onDeleted = activity.forget;
  }

  /// Without [account], never signed in (the screen tests, which keep the recitations in [activityDir]).
  factory Services(Settings settings, Library library, Ear ear, Recitation recitation,
      {Account? account, Directory? activityDir}) {
    final a = account ?? Account.off();
    return Services._(settings, library, ear, recitation, a, Activity(a, dir: activityDir));
  }

  static Future<Services> create() async {
    final (settings, account) = await (Settings.load(), Account.create()).wait;
    final library = Library(Api(settings.api), settings.riwayah);
    final ear = Ear();
    return Services(settings, library, ear, Recitation(settings, library, ear), account: account);
  }

  /// Loads the texts, then gets the ear ready (again whenever the riwayah's model or the settings change).
  Future<void> start() async {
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
