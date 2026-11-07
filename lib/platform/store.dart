// Small text documents the app keeps for the reader (their recitations, plans, the copies' state): files in the app's
// folder on a phone, the browser's local storage on the web (store_io.dart, store_web.dart).
import 'store_io.dart' if (dart.library.js_interop) 'store_web.dart' as impl;

abstract class Store {
  /// The app's own documents in [folder].
  factory Store.app(String folder) => impl.appStore(folder);

  /// The documents in a folder of the tests (a dart:io Directory; phones only).
  factory Store.at(Object dir) => impl.dirStore(dir);

  /// The document [name], or null when there is none.
  Future<String?> read(String name);

  /// [name] written whole (never left half written).
  Future<void> write(String name, String text);

  /// [text] added at the end of [name].
  Future<void> append(String name, String text);

  Future<void> remove(String name);
}

/// A document name from an account id (only letters, digits, _ and -).
String safeName(String id) => id.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
