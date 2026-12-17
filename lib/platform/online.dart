import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

/// Connected to some network (Wi-Fi, mobile data, a cable...), as far as can be known; not known: yes, what is asked is
/// tried. In a browser, and on Linux (only NetworkManager is asked there: a network it does not run is "none"), always.
Future<bool> maybeOnline() async {
  if (kIsWeb || defaultTargetPlatform == TargetPlatform.linux) return true;
  try {
    return (await Connectivity().checkConnectivity()).any((n) => n != ConnectivityResult.none);
  } on Object {
    return true;
  }
}
