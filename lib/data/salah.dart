// Reminders by the prayers (the wird's, the lessons'): at chosen prayers, some minutes before or after their adhan.
// The times are worked out on the phone for each day (adhan_dart: no internet), so they move with the seasons, for the
// reader's place: the phone's location, or a city from the list (assets/places/cities.json, GeoNames: every city of
// 15,000 people or more; tool/make_cities.py). The calculation follows the place's country (its ministry's way where
// there is one), and the reader may choose another. A reminder is an instant (UTC), as the clock reminders are.
import 'dart:convert';
import 'dart:math' as math;

import 'package:adhan_dart/adhan_dart.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/services.dart' show rootBundle;

enum Salah { fajr, dhuhr, asr, maghrib, isha }

/// Where the prayers' times are worked out for: a city from the list, or the phone's location (named after the
/// nearest city of the list).
class PrayerPlace {
  final String ar, en; // its name (the nearest city's, for the phone's location; ar may be empty: none known)
  final String country; // its country's code (DZ)
  final double lat, lng;
  final bool gps; // the phone's location
  const PrayerPlace(
      {required this.ar, required this.en, required this.country, required this.lat, required this.lng, this.gps = false});

  String name(String lang) => lang == 'ar' && ar.isNotEmpty ? ar : en;

  Map<String, dynamic> toJson() =>
      {'ar': ar, 'en': en, 'country': country, 'lat': lat, 'lng': lng, if (gps) 'gps': true};

  static PrayerPlace? fromJson(Object? j) {
    if (j is! Map) return null;
    final lat = j['lat'], lng = j['lng'];
    if (lat is! num || lng is! num) return null;
    return PrayerPlace(
        ar: j['ar'] as String? ?? '',
        en: j['en'] as String? ?? '',
        country: j['country'] as String? ?? '',
        lat: lat.toDouble(),
        lng: lng.toDouble(),
        gps: j['gps'] == true);
  }

  /// Kilometres to another point (the reader moved: their prayers' times are worked out for where they are now).
  double kmTo(double lat2, double lng2) {
    const r = 6371.0;
    double rad(double d) => d * math.pi / 180;
    final dLat = rad(lat2 - lat), dLng = rad(lng2 - lng);
    final a = math.pow(math.sin(dLat / 2), 2) + math.cos(rad(lat)) * math.cos(rad(lat2)) * math.pow(math.sin(dLng / 2), 2);
    return 2 * r * math.asin(math.sqrt(a));
  }
}

/// A reminder by the prayers: at each of [prayers], [offset] minutes from its adhan (before it: negative).
class SalahRemind {
  final Set<Salah> prayers;
  final int offset;
  const SalahRemind(this.prayers, this.offset);

  static const all = SalahRemind({...Salah.values}, 15); // turned to the prayers: after each, by a quarter of an hour

  /// The offsets offered (minutes; before the adhan: negative).
  static const offsets = [-60, -45, -30, -20, -15, -10, -5, 0, 5, 10, 15, 20, 30, 45, 60]; // the same before as after

  SalahRemind copyWith({Set<Salah>? prayers, int? offset}) => SalahRemind(prayers ?? this.prayers, offset ?? this.offset);

  String encode() => jsonEncode({'prayers': [for (final s in Salah.values) if (prayers.contains(s)) s.name], 'offset': offset});

  static SalahRemind? decode(String? s) {
    if (s == null) return null;
    try {
      final j = jsonDecode(s) as Map<String, dynamic>;
      final names = {for (final s in Salah.values) s.name: s};
      return SalahRemind({for (final n in j['prayers'] as List) ?names[n]}, (j['offset'] as num).toInt());
    } on Object {
      return null;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is SalahRemind && other.offset == offset && other.prayers.length == prayers.length &&
      other.prayers.containsAll(prayers);

  @override
  int get hashCode => Object.hash(offset, Object.hashAllUnordered(prayers));
}

/// The ways of working the times out offered (their names: methodName in the screens), and each country's own.
const prayerMethods = [
  'algerian', 'morocco', 'tunisia', 'egyptian', 'ummAlQura', 'gulfRegion', 'kuwait', 'qatar', 'dubai', 'jordan',
  'turkiye', 'karachi', 'singapore', 'indonesian', 'tehran', 'russia', 'france', 'portugal', 'northAmerica',
  'muslimWorldLeague',
];

String methodFor(String country) => switch (country) {
      'DZ' => 'algerian',
      'MA' => 'morocco',
      'TN' => 'tunisia',
      'EG' || 'LY' || 'SD' || 'SY' || 'LB' || 'IQ' || 'PS' || 'SS' => 'egyptian',
      'SA' || 'YE' => 'ummAlQura',
      'BH' || 'OM' => 'gulfRegion',
      'KW' => 'kuwait',
      'QA' => 'qatar',
      'AE' => 'dubai',
      'JO' => 'jordan',
      'TR' => 'turkiye',
      'PK' || 'IN' || 'BD' || 'AF' => 'karachi',
      'SG' || 'MY' || 'BN' => 'singapore',
      'ID' => 'indonesian',
      'IR' => 'tehran',
      'RU' => 'russia',
      'FR' => 'france',
      'PT' => 'portugal',
      'US' || 'CA' => 'northAmerica',
      _ => 'muslimWorldLeague',
    };

/// Asr when a thing's shadow is twice its length (the Hanafi way), in the countries that pray so.
bool hanafiFor(String country) =>
    const {'PK', 'IN', 'BD', 'AF', 'TJ', 'UZ', 'TM', 'KZ', 'KG'}.contains(country);

CalculationParameters _params(String method, bool hanafi, Coordinates at) {
  final p = switch (method) {
    'algerian' => CalculationMethodParameters.algerian(),
    'morocco' => CalculationMethodParameters.morocco(),
    'tunisia' => CalculationMethodParameters.tunisia(),
    'egyptian' => CalculationMethodParameters.egyptian(),
    'ummAlQura' => CalculationMethodParameters.ummAlQura(),
    'gulfRegion' => CalculationMethodParameters.gulfRegion(),
    'kuwait' => CalculationMethodParameters.kuwait(),
    'qatar' => CalculationMethodParameters.qatar(),
    'dubai' => CalculationMethodParameters.dubai(),
    'jordan' => CalculationMethodParameters.jordan(),
    'turkiye' => CalculationMethodParameters.turkiye(),
    'karachi' => CalculationMethodParameters.karachi(),
    'singapore' => CalculationMethodParameters.singapore(),
    'indonesian' => CalculationMethodParameters.indonesian(),
    'tehran' => CalculationMethodParameters.tehran(),
    'russia' => CalculationMethodParameters.russia(),
    'france' => CalculationMethodParameters.france(),
    'portugal' => CalculationMethodParameters.portugal(),
    'northAmerica' => CalculationMethodParameters.northAmerica(),
    _ => CalculationMethodParameters.muslimWorldLeague(),
  };
  p.madhab = hanafi ? Madhab.hanafi : Madhab.shafi;
  // far north or south: Fajr and Isha within the night, and days with no sunset or sunrise taken from the nearest day
  // with both
  p.highLatitudeRule = HighLatitudeRule.recommended(at);
  p.polarCircleResolution = PolarCircleResolution.aqrabYaum;
  return p;
}

/// The five prayers' adhan on [day] (its date, on the place's calendar) at [place]: instants.
Map<Salah, DateTime> salahTimes(PrayerPlace place, DateTime day, String method, {bool hanafi = false}) {
  final at = Coordinates(place.lat, place.lng);
  final t = PrayerTimes(
      date: DateTime.utc(day.year, day.month, day.day), coordinates: at, calculationParameters: _params(method, hanafi, at));
  return {Salah.fajr: t.fajr, Salah.dhuhr: t.dhuhr, Salah.asr: t.asr, Salah.maghrib: t.maghrib, Salah.isha: t.isha};
}

/// When to remind by the prayers: [r]'s on each of the next days (the phone's days), from now on; none today when
/// [todayDone] (today's goal met, or nothing to do). As many days as the phone keeps for a kind ([most]: one prayer, 30
/// days; all five, 20), so they go on long without the app opened.
List<DateTime> salahReminderTimes(DateTime now, PrayerPlace place, String method, SalahRemind r,
    {required bool todayDone, bool hanafi = false, int most = 100}) {
  if (r.prayers.isEmpty) return const [];
  final days = math.min(30, most ~/ r.prayers.length);
  final out = <DateTime>[];
  for (var i = todayDone ? 1 : 0; i < days; i++) {
    final times = salahTimes(place, DateTime(now.year, now.month, now.day + i), method, hanafi: hanafi);
    for (final s in Salah.values) {
      if (!r.prayers.contains(s)) continue;
      final t = times[s]!.add(Duration(minutes: r.offset));
      if (t.isAfter(now)) out.add(t);
    }
  }
  out.sort();
  return out;
}

/// The cities to choose a place from, read once when first needed.
class Cities {
  final Map<String, (String, String)> countries; // code -> (Arabic name, English name)
  final List<PrayerPlace> all; // largest first
  Cities._(this.countries, this.all);

  static Future<Cities>? _cities;
  static Future<Cities> load() => _cities ??= () async {
        // read away from the screen's work (1.4 MB): the sheet does not stop while it opens
        return compute(parse, await rootBundle.loadString('assets/places/cities.json'));
      }();

  static Cities parse(String s) {
    final j = jsonDecode(s) as Map<String, dynamic>;
    return Cities._({
      for (final e in (j['countries'] as Map<String, dynamic>).entries)
        e.key: ((e.value as List)[0] as String, (e.value as List)[1] as String),
    }, [
      for (final c in j['cities'] as List)
        PrayerPlace(
            ar: c[0] as String,
            en: c[1] as String,
            country: c[2] as String,
            lat: (c[3] as num).toDouble(),
            lng: (c[4] as num).toDouble()),
    ]);
  }

  String country(String code, String lang) {
    final c = countries[code];
    if (c == null) return code;
    return lang == 'ar' && c.$1.isNotEmpty ? c.$1 : c.$2;
  }

  /// The cities whose name (Arabic, or as written in Latin letters, accents aside), or whose country's, starts with
  /// [query] (or has a word that does): the largest first, at most [most].
  List<PrayerPlace> search(String query, {int most = 50}) {
    final q = fold(query.trim());
    if (q.isEmpty) return all.take(most).toList();
    final countryHit = {
      for (final e in countries.entries)
        if (_hit(fold(e.value.$1), q) || _hit(fold(e.value.$2), q)) e.key,
    };
    final first = <PrayerPlace>[], then = <PrayerPlace>[];
    for (final c in all) {
      if (_hit(fold(c.ar), q) || _hit(fold(c.en), q)) {
        first.add(c);
      } else if (countryHit.contains(c.country)) {
        then.add(c);
      }
      if (first.length >= most) break;
    }
    return [...first, ...then].take(most).toList();
  }

  static bool _hit(String name, String q) => name.startsWith(q) || name.contains(' $q') || name.contains('-$q');

  /// The town a point is in, to name the phone's location: the largest within [km] (a city rather than its district),
  /// else the nearest.
  PrayerPlace nearest(double lat, double lng, {double km = 10}) {
    var best = all.first;
    var d = double.infinity;
    final cosLat = math.cos(lat * math.pi / 180);
    final within = math.pow(km / 111.2, 2); // degrees squared
    for (final c in all) {
      final dy = c.lat - lat, dx = (c.lng - lng) * cosLat;
      final e = dx * dx + dy * dy;
      if (e <= within) return c; // the largest first: the first this near is the largest
      if (e < d) {
        d = e;
        best = c;
      }
    }
    return best;
  }

  /// For matching: lower case, Latin accents and Arabic hamza forms and ta marbuta made plain, tashkeel taken away.
  static String fold(String s) {
    final b = StringBuffer();
    for (final r in s.toLowerCase().runes) {
      final ch = String.fromCharCode(r);
      if (r >= 0x064B && r <= 0x065F || r == 0x0670) continue; // tashkeel
      b.write(_plain[ch] ?? ch);
    }
    return b.toString();
  }

  static const _plain = {
    'أ': 'ا', 'إ': 'ا', 'آ': 'ا', 'ٱ': 'ا', 'ة': 'ه', 'ى': 'ي', 'ؤ': 'و', 'ئ': 'ي',
    'á': 'a', 'à': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', 'å': 'a', 'ā': 'a', 'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', 'ē': 'e',
    'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i', 'ī': 'i', 'ó': 'o', 'ò': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o', 'ō': 'o',
    'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', 'ū': 'u', 'ç': 'c', 'ñ': 'n', 'ş': 's', 'ğ': 'g', 'ı': 'i', 'ʿ': '', 'ʼ': '',
    '\'': '', '’': '',
  };
}
