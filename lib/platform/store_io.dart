// Store on a phone: files in the app's support folder (or a folder the tests give).
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'store.dart';

Store appStore(String folder) =>
    _FileStore(() async => Directory('${(await getApplicationSupportDirectory()).path}/$folder'));

Store dirStore(Object dir) => _FileStore(() async => dir as Directory);

class _FileStore implements Store {
  final Future<Directory> Function() _where;
  Directory? _dir;

  _FileStore(this._where);

  Future<File> _file(String name) async => File('${(_dir ??= await _where()).path}/$name');

  @override
  Future<String?> read(String name) async {
    final f = await _file(name);
    return await f.exists() ? f.readAsString() : null;
  }

  @override
  Future<void> write(String name, String text) async {
    final f = await _file(name);
    await f.parent.create(recursive: true);
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsString(text, flush: true);
    await tmp.rename(f.path); // whole or not at all
  }

  @override
  Future<void> append(String name, String text) async {
    final f = await _file(name);
    await f.parent.create(recursive: true);
    await f.writeAsString(text, mode: FileMode.append, flush: true);
  }

  @override
  Future<void> remove(String name) async {
    final f = await _file(name);
    if (await f.exists()) await f.delete();
  }
}
