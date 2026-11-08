import 'package:flutter/services.dart';

void enterFullscreen(void Function() onLeft) => SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

void leaveFullscreen() => SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
