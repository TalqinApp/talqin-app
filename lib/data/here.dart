// Where the phone is, for the prayers' times (salah.dart): asked once when the reader chooses "my location" (a town is
// enough: the coarse location), and looked at again quietly as the app opens, so the times follow a reader who travels.
// Never sent anywhere.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import 'salah.dart';
import 'settings.dart';

/// Why the location could not be had: the phone's location is off, the reader said no (for good: only the phone's
/// settings can allow it now), or it was not found in time.
enum HereError { off, denied, deniedForever, failed }

/// The phone's place now, asking the reader to allow it if needed.
Future<({double lat, double lng})> here() async {
  if (!await Geolocator.isLocationServiceEnabled()) throw HereError.off;
  var p = await Geolocator.checkPermission();
  if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
  if (p == LocationPermission.deniedForever) throw HereError.deniedForever;
  if (p == LocationPermission.denied || p == LocationPermission.unableToDetermine) throw HereError.denied;
  final at = await _fix();
  if (at == null) throw HereError.failed;
  return at;
}

/// A fix: a new one (a town's accuracy, within 20 seconds), else the last the phone knows.
Future<({double lat, double lng})?> _fix() async {
  try {
    final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 20)));
    return (lat: p.latitude, lng: p.longitude);
  } on Object catch (e) {
    debugPrint('here: $e');
  }
  try {
    final p = await Geolocator.getLastKnownPosition();
    return p == null ? null : (lat: p.latitude, lng: p.longitude);
  } on Object {
    return null;
  }
}

/// As the app opens: the place taken from the phone's location, and reminders by the prayers on, the reader moved
/// [km] or more since (allowed already, the location on: nothing is asked): the place is where they are now.
Future<void> followHere(Settings settings, {double km = 15}) async {
  final place = settings.prayerPlace;
  if (kIsWeb || place == null || !place.gps) return;
  if (settings.remindSalah('wird') == null && settings.remindSalah('lessons') == null) return;
  try {
    if (!await Geolocator.isLocationServiceEnabled()) return;
    final p = await Geolocator.checkPermission();
    if (p != LocationPermission.always && p != LocationPermission.whileInUse) return;
    final at = await _fix();
    if (at == null || place.kmTo(at.lat, at.lng) < km) return;
    settings.prayerPlace = placeAt(await Cities.load(), at.lat, at.lng);
  } on Object catch (e) {
    debugPrint('here: $e');
  }
}

/// The phone's location as a place: named after the nearest town of the list.
PrayerPlace placeAt(Cities cities, double lat, double lng) {
  final near = cities.nearest(lat, lng);
  return PrayerPlace(ar: near.ar, en: near.en, country: near.country, lat: lat, lng: lng, gps: true);
}
