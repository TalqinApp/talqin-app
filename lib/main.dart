// Talqin: follow a Quran recitation word by word, find an ayah by reciting it, and recite from memory with the
// mistakes shown. Talks to the Talqin API (talqin-api); the phone follows the reciter itself when it can.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'services.dart';
import 'ui/widgets/basmala_loader.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  warmUpDrawings();
  final services = await Services.create();
  runApp(TalqinApp(services: services));
  services.start();
}
