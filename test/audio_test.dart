// The audio sent to the server: 16-bit PCM (half of float32's bytes) only to a server that says it reads it, and the
// same samples as the microphone gave, so the server hears exactly what it heard as float32.
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/recite/audio.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

void main() {
  test('16-bit frames give back the microphone samples, half the bytes', () {
    const mic = [0, 1, -1, 12345, -23456, 32767, -32768];
    final f = Float32List.fromList([for (final v in mic) v / 32768]); // as the microphone's samples come in
    final bytes = pcm16(f);
    expect(bytes.length, f.lengthInBytes ~/ 2);
    final back = ByteData.sublistView(bytes);
    expect([for (var i = 0; i < mic.length; i++) back.getInt16(i * 2, Endian.little)], mic);
    // the server's int16 / 32768: the very same float32 samples
    expect(Float32List.fromList([for (var i = 0; i < mic.length; i++) back.getInt16(i * 2, Endian.little) / 32768]), f);
    // a louder sample from elsewhere (a test file) is clipped, not wrapped around
    expect(ByteData.sublistView(pcm16(Float32List.fromList([1.5, -1.5]))).getInt16(0, Endian.little), 32767);
  });

  test('int16 only for a server that lists it; the start message says so', () {
    Map<String, dynamic> info([List<String>? audio]) => {
          'id': 'warsh',
          'name': 'ورش',
          'short': 'ورش',
          'model': {'name': '', 'device': '', 'int8': false},
          'mistakes': false,
          'stream': null,
          'audio': ?audio,
        };
    expect(RiwayahInfo.fromJson(info()).int16, isFalse); // an older server
    final now = RiwayahInfo.fromJson(info(['float32', 'int16']));
    expect(now.int16, isTrue);
    expect(RiwayahInfo.fromJson(now.toJson()).int16, isTrue); // kept on the phone as it came
    expect(ClientMessage.start(word: 5, check: false, int16: true)['audio'], 'int16');
    expect(ClientMessage.start(word: 5, check: false).containsKey('audio'), isFalse);
  });
}
