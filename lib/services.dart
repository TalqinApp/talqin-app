// What every screen shares: the settings, the riwayah's texts, the phone's ear and the recitation. Made once at the
// start and handed down the widget tree.
import 'package:flutter/widgets.dart';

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

  Services(this.settings, this.library, this.ear, this.recitation);

  static Future<Services> create() async {
    final settings = await Settings.load();
    final library = Library(Api(settings.api), settings.riwayah);
    final ear = Ear();
    return Services(settings, library, ear, Recitation(settings, library, ear));
  }

  /// Loads the texts, then gets the ear ready (again whenever the riwayah's model or the settings change).
  Future<void> start() async {
    _api = settings.api;
    _device = settings.deviceTracking;
    library.addListener(_prepareEar);
    settings.addListener(_onSettings);
    await library.open();
    _prepareEar();
  }

  void _prepareEar() {
    if (library.state == LibraryState.ready) ear.prepare(library, settings);
  }

  String _api = '';
  bool _device = true;

  void _onSettings() {
    if (settings.api != _api) {
      _api = settings.api;
      library.useApi(Api(_api));
      library.state == LibraryState.ready ? library.refresh() : library.open();
    }
    if (settings.deviceTracking != _device) {
      _device = settings.deviceTracking;
      _device ? _prepareEar() : ear.forget();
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
