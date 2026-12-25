// The mutashabihat: ayahs that look alike, which a hafiz confuses (assets/mutashabihat.json, tool/make_mutashabihat.py,
// from Waqar144/Quran_Mutashabihat_Data, CC0, based on the work of Qari Idrees Al Asim; in Warsh numbering). Each group
// is an ayah (or a run of ayahs) and the ones like it; read once, when first asked for.
import 'dart:convert';

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/services.dart' show rootBundle;

typedef AyahRef = ({int sura, int ayah});

class MutGroup {
  final List<AyahRef> src; // the ayah, or a run of ayahs read together
  final List<List<AyahRef>> muts; // the ones like it, each an ayah or a run
  final int ctx; // more than 0: the next ayah's first words show with each (what tells them apart comes after)
  const MutGroup(this.src, this.muts, this.ctx);
}

class Mutashabihat {
  final Future<String> Function() _read;
  Future<_Data>? _data;

  Mutashabihat({Future<String> Function()? read})
      : _read = read ?? (() => rootBundle.loadString('assets/mutashabihat.json'));

  Future<_Data> get _all => _data ??= _read().then((text) => compute(_Data.parse, text)); // off the screen's thread

  /// The groups [sura]:[ayah] is in (as their first ayahs, or among them), in the Mushaf's order.
  Future<List<MutGroup>> of(int sura, int ayah) async => (await _all).byAyah[(sura, ayah)] ?? const [];

  /// The groups that start in [sura], by their first ayah.
  Future<List<MutGroup>> inSurah(int sura) async => (await _all).bySurah[sura] ?? const [];

  /// How many groups start in each surah (none: not there).
  Future<Map<int, int>> counts() async => {for (final e in (await _all).bySurah.entries) e.key: e.value.length};

  /// Every group, in the Mushaf's order (the challenges pick from those in the reader's range).
  Future<List<MutGroup>> all() async => [for (final g in (await _all).bySurah.values) ...g];

  /// The ayahs in any group (sura * 1000 + ayah), once read ([readAyahs]; to be lit on the pages).
  Set<int>? get ayahs => _ayahs;
  Set<int>? _ayahs;

  /// Reads [ayahs], once.
  Future<Set<int>> readAyahs() async => _ayahs ??= {for (final k in (await _all).byAyah.keys) k.$1 * 1000 + k.$2};
}

class _Data {
  final Map<(int, int), List<MutGroup>> byAyah = {};
  final Map<int, List<MutGroup>> bySurah = {};

  static AyahRef _ref(Object? k) {
    final [s, a] = [for (final x in (k as String).split(':')) int.parse(x)];
    return (sura: s, ayah: a);
  }

  static _Data parse(String text) {
    final out = _Data();
    for (final g in (jsonDecode(text) as Map<String, dynamic>)['groups'] as List) {
      final j = g as Map<String, dynamic>;
      final group = MutGroup(
        [for (final k in j['src'] as List) _ref(k)],
        [
          for (final m in j['muts'] as List) [for (final k in m as List) _ref(k)],
        ],
        (j['ctx'] as num?)?.toInt() ?? 0,
      );
      for (final r in group.src) {
        out.byAyah.putIfAbsent((r.sura, r.ayah), () => []).add(group);
      }
      out.bySurah.putIfAbsent(group.src.first.sura, () => []).add(group);
    }
    return out;
  }
}
