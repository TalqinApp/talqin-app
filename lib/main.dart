// Talqin: follow a Quran recitation word by word, find an ayah by reciting it, and recite from memory with the
// mistakes shown. Talks to the Talqin API (talqin-api); the phone follows the reciter itself when it can.
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'app.dart';
import 'services.dart';
import 'ui/widgets/basmala_loader.dart';

Future<void> main() async {
  usePathUrlStrategy(); // in a browser: talqin addresses without # (nothing on a phone)
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  LicenseRegistry.addLicense(_licenses);
  warmUpDrawings();
  final services = await Services.create();
  runApp(TalqinApp(services: services));
  services.start();
}

/// On the licenses page (About), beside the Dart packages' own (Flutter lists those by itself): the fonts, the basmala
/// drawing, and the speech runtimes the browser's model uses (assets/licenses).
Stream<LicenseEntry> _licenses() async* {
  for (final (names, file) in [
    (['Almarai (font)'], 'almarai'),
    (['KFGQPC Uthmanic Script Warsh (Mushaf font)'], 'kfgqpc_warsh'),
    (['Bismillah.svg (drawing)'], 'basmala'),
    (['sherpa-onnx (WebAssembly)'], 'sherpa_onnx'),
    (['ONNX Runtime'], 'onnxruntime'),
  ]) {
    yield LicenseEntryWithLineBreaks(names, await rootBundle.loadString('assets/licenses/$file.txt'));
  }
}
