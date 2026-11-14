// This phone, for the free trial (once per phone too): a hash of Android's own id for this app, which stays when the
// app is reinstalled, made on the phone (the id itself never leaves it). Null elsewhere (the browser, iPhones): the
// install's own id is used then (Settings.deviceId).
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const _channel = MethodChannel('talqin/phone');

Future<String?> phoneId() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
  try {
    return await _channel.invokeMethod<String>('id');
  } on Object {
    return null;
  }
}
