// Talqin: follow a Quran recitation word by word, find an ayah by reciting it, and recite from memory with the
// mistakes shown. Talks to the Talqin API (talqin-api); the phone follows the reciter itself when it can.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'app.dart';
import 'services.dart';
import 'ui/screens/licenses_screen.dart' show addAppLicenses;
import 'ui/widgets/basmala_loader.dart';

Future<void> main() async {
  usePathUrlStrategy(); // in a browser: talqin addresses without # (nothing on a phone)
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  addAppLicenses();
  warmUpDrawings();
  final services = await Services.create();
  runApp(TalqinApp(services: services));
  services.start();
}
