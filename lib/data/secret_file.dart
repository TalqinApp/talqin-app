// A small file only this user of the computer can read: sealed by Windows for them (DPAPI: CryptProtectData), elsewhere
// with the file's own rights (600).
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

final class _Blob extends Struct {
  @Uint32()
  external int size;
  external Pointer<Uint8> data;
}

typedef _ProtectC = Int32 Function(
    Pointer<_Blob>, Pointer<Void>, Pointer<_Blob>, Pointer<Void>, Pointer<Void>, Uint32, Pointer<_Blob>);
typedef _Protect = int Function(
    Pointer<_Blob>, Pointer<Void>, Pointer<_Blob>, Pointer<Void>, Pointer<Void>, int, Pointer<_Blob>);

class SecretFile {
  final File file;
  SecretFile(this.file);

  Future<String?> read() async {
    if (!await file.exists()) return null;
    final b = await file.readAsBytes();
    return utf8.decode(Platform.isWindows ? _windows('CryptUnprotectData', b) : b);
  }

  Future<void> write(String text) async {
    await file.parent.create(recursive: true);
    final b = utf8.encode(text);
    final tmp = File('${file.path}.tmp');
    if (Platform.isWindows) {
      await tmp.writeAsBytes(_windows('CryptProtectData', b), flush: true);
    } else {
      await tmp.writeAsBytes(const []); // closed to others before anything is in it
      await Process.run('chmod', ['600', tmp.path]);
      await tmp.writeAsBytes(b, flush: true);
    }
    await tmp.rename(file.path);
  }

  Future<void> remove() async {
    if (await file.exists()) await file.delete();
  }

  static List<int> _windows(String what, List<int> bytes) {
    final f = DynamicLibrary.open('crypt32.dll').lookupFunction<_ProtectC, _Protect>(what);
    final free = DynamicLibrary.open('kernel32.dll')
        .lookupFunction<Pointer<Void> Function(Pointer<Void>), Pointer<Void> Function(Pointer<Void>)>('LocalFree');
    return using((a) {
      final from = a<_Blob>(), to = a<_Blob>();
      from.ref
        ..size = bytes.length
        ..data = a<Uint8>(bytes.length);
      from.ref.data.asTypedList(bytes.length).setAll(0, bytes);
      const noWindow = 1; // CRYPTPROTECT_UI_FORBIDDEN
      if (f(from, nullptr, nullptr, nullptr, nullptr, noWindow, to) == 0) throw const FileSystemException('not sealed for this user');
      final out = List.of(to.ref.data.asTypedList(to.ref.size));
      free(to.ref.data.cast());
      return out;
    });
  }
}
