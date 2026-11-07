// Store on the web: the browser's local storage for this site (a few MB in all: enough for these documents).
import 'package:web/web.dart' as web;

import 'store.dart';

Store appStore(String folder) => _LocalStore('talqin/$folder/');

Store dirStore(Object dir) => throw UnsupportedError('no folders on the web');

class _LocalStore implements Store {
  final String prefix;

  _LocalStore(this.prefix);

  web.Storage get _local => web.window.localStorage;

  @override
  Future<String?> read(String name) async => _local.getItem(prefix + name);

  @override
  Future<void> write(String name, String text) async => _local.setItem(prefix + name, text);

  @override
  Future<void> append(String name, String text) async =>
      _local.setItem(prefix + name, (_local.getItem(prefix + name) ?? '') + text);

  @override
  Future<void> remove(String name) async => _local.removeItem(prefix + name);
}
