// Reminders by the prayers (salah.dart): the times worked out on the phone, each day's own, for any place; the cities
// to choose from; and the wird's and lessons' reminders planned by them.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/data/salah.dart';
import 'package:talqin/data/settings.dart';
import 'package:talqin/data/wird.dart' show remindTimes;

void main() {
  const algiers = PrayerPlace(ar: 'الجزائر', en: 'Algiers', country: 'DZ', lat: 36.7538, lng: 3.0588);
  String hm(DateTime t, int utcOffset) {
    final l = t.toUtc().add(Duration(hours: utcOffset));
    return '${l.hour.toString().padLeft(2, '0')}:${l.minute.toString().padLeft(2, '0')}';
  }

  test('Algiers, 7 December 2026, the Algerian way: as Aladhan works them out (its method 19), within a minute', () {
    final t = salahTimes(algiers, DateTime(2026, 12, 7), methodFor('DZ'));
    final aladhan = ['06:15', '12:39', '15:13', '17:31', '18:58'];
    for (final s in Salah.values) {
      final want = DateTime.utc(2026, 12, 7, int.parse(aladhan[s.index].substring(0, 2)) - 1, int.parse(aladhan[s.index].substring(3)));
      expect(t[s]!.difference(want).inMinutes.abs() <= 1, isTrue, reason: '$s: ${hm(t[s]!, 1)}');
    }
  });

  test('each day its own times: the summer\'s Fajr hours earlier, Isha later', () {
    final june = salahTimes(algiers, DateTime(2026, 6, 21), 'algerian'), dec = salahTimes(algiers, DateTime(2026, 12, 21), 'algerian');
    expect(dec[Salah.fajr]!.difference(DateTime.utc(2026, 12, 21)) - june[Salah.fajr]!.difference(DateTime.utc(2026, 6, 21)),
        greaterThan(const Duration(hours: 2)));
    expect(hm(june[Salah.isha]!, 1).compareTo('21:00') > 0, isTrue);
  });

  test('anywhere: each country\'s own way, the Hanafi Asr later, and far north in summer still five times in order', () {
    expect((methodFor('DZ'), methodFor('MA'), methodFor('SA'), methodFor('TR'), methodFor('GB'), methodFor('US')),
        ('algerian', 'morocco', 'ummAlQura', 'turkiye', 'muslimWorldLeague', 'northAmerica'));
    const karachi = PrayerPlace(ar: '', en: 'Karachi', country: 'PK', lat: 24.86, lng: 67.01);
    final day = DateTime(2026, 3, 1);
    expect(salahTimes(karachi, day, 'karachi', hanafi: true)[Salah.asr]!.isAfter(salahTimes(karachi, day, 'karachi')[Salah.asr]!), isTrue);
    const oslo = PrayerPlace(ar: 'أوسلو', en: 'Oslo', country: 'NO', lat: 59.91, lng: 10.75);
    final t = salahTimes(oslo, DateTime(2026, 6, 21), methodFor('NO'));
    final order = [for (final s in Salah.values) t[s]!];
    for (var i = 1; i < order.length; i++) {
      expect(order[i].isAfter(order[i - 1]), isTrue, reason: '${Salah.values[i]}');
    }
    expect(t[Salah.isha]!.difference(t[Salah.fajr]!), lessThan(const Duration(hours: 24)));
  });

  test('the reminders: 15 minutes after each chosen adhan, from now on, as many days as the phone keeps', () {
    final now = DateTime(2026, 12, 7, 13); // after Dhuhr: today's Asr, Maghrib, Isha still to come
    final all = salahReminderTimes(now, algiers, 'algerian', SalahRemind.all, todayDone: false);
    expect(all.length, 20 * 5 - 2, reason: '20 days of the five, but today\'s Fajr and Dhuhr gone');
    expect(all.length <= 100, isTrue);
    final today = salahTimes(algiers, now, 'algerian');
    expect(all.first, today[Salah.asr]!.add(const Duration(minutes: 15)));
    expect(all, orderedEquals([...all]..sort()));
    final fajr = salahReminderTimes(now, algiers, 'algerian', const SalahRemind({Salah.fajr}, -10), todayDone: false);
    expect(fajr.length, 29, reason: 'one prayer: 30 days, today\'s gone');
    final tomorrow = salahTimes(algiers, DateTime(2026, 12, 8), 'algerian');
    expect(fajr.first, tomorrow[Salah.fajr]!.subtract(const Duration(minutes: 10)));
    final done = salahReminderTimes(now, algiers, 'algerian', SalahRemind.all, todayDone: true);
    expect(done.first, tomorrow[Salah.fajr]!.add(const Duration(minutes: 15)), reason: 'today done: none today');
    expect(salahReminderTimes(now, algiers, 'algerian', const SalahRemind({}, 15), todayDone: false), isEmpty);
  });

  test('a choice kept as text and read back', () {
    const r = SalahRemind({Salah.fajr, Salah.isha}, -20);
    expect(SalahRemind.decode(r.encode()), r);
    expect(SalahRemind.decode('nonsense'), isNull);
  });

  group('the cities', () {
    late Cities cities;
    setUpAll(() => cities = Cities.parse(File('assets/places/cities.json').readAsStringSync()));

    test('found by their Arabic name or as written in Latin letters (accents and hamzas aside), in every country', () {
      expect(cities.all.length, greaterThan(30000));
      expect(cities.search('البليدة').first.en, 'Blida');
      expect(cities.search('blida').first.ar, 'البليدة');
      expect(cities.search('setif').first.en, 'Sétif');
      expect(cities.search('سطيف').first.en, 'Sétif');
      expect(cities.search('Paris').first.country, 'FR');
      expect(cities.search('istanbul').first.country, 'TR');
      expect(cities.search('jakarta').first.country, 'ID');
      expect(cities.search('مكة').first.country, 'SA');
      expect(cities.search('London').first.country, 'GB');
      // a country's name: its cities, the largest first
      expect(cities.search('فرنسا').take(5).every((c) => c.country == 'FR'), isTrue);
      expect(cities.search('zzzzqqq'), isEmpty);
      expect((cities.country('DZ', 'ar'), cities.country('DZ', 'en')), ('الجزائر', 'Algeria'));
    });

    test('the phone\'s location named after the nearest town', () {
      expect(cities.nearest(36.47, 2.83).en, 'Blida');
      expect(cities.nearest(48.857, 2.352).en, 'Paris');
      expect(cities.nearest(21.42, 39.83).country, 'SA');
    });
  });

  group('the wird\'s and lessons\' reminders', () {
    late Settings settings;
    setUp(() async {
      SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
      settings = await Settings.load();
    });

    test('by the prayers once chosen (and a place known), else at their time', () {
      final now = DateTime(2026, 12, 7, 13);
      expect(remindTimes(settings, 'wird', now, 20 * 60, todayDone: false).first, DateTime(2026, 12, 7, 20));
      settings.setRemindSalah('wird', const SalahRemind({Salah.maghrib}, 0));
      expect(remindTimes(settings, 'wird', now, 20 * 60, todayDone: false).first, DateTime(2026, 12, 7, 20),
          reason: 'no place yet: at its time');
      settings.prayerPlace = algiers;
      expect(settings.prayerMethod, 'algerian', reason: 'its country\'s way');
      final t = remindTimes(settings, 'wird', now, 20 * 60, todayDone: false);
      expect(t.first, salahTimes(algiers, now, 'algerian')[Salah.maghrib]);
      expect(remindTimes(settings, 'lessons', now, 18 * 60, todayDone: false).first, DateTime(2026, 12, 7, 18),
          reason: 'each reminder its own way');
      settings.prayerMethod = 'muslimWorldLeague';
      expect(settings.prayerMethod, 'muslimWorldLeague');
      expect(settings.prayerPlace!.en, 'Algiers');
    });
  });
}
