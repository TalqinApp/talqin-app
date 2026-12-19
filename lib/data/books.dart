// The books read inside the app (ui/screens/book_screen.dart), on Talqin's files (storage.dart). A book is downloaded once,
// when the reader asks, and kept on the device (in a browser, for the visit). Only old books free of rights, and those
// their authors gave out with no rights reserved: never one that says its rights are reserved. The PDFs are as
// published; only al-Nujum's scan is made light (tool/make_book.py): an old phone took 8 seconds to draw one of its pages.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import 'storage.dart';

class Book {
  final String id, title, by;
  final String? page; // where it is published: opened when it cannot be read in the app
  final int bytes, pages, firstPage; // the PDF's size (another one is not kept); firstPage: where its text starts
  const Book(this.id, this.title, this.by, this.page, {required this.bytes, required this.pages, this.firstPage = 1});

  String get megabytes => bytes < 1e6 ? '0.6' : '${(bytes / 1e6).round()}';

  /// It can be read in this app (from Talqin's files, or their copy on Hugging Face: storage.dart).
  bool get inApp => booksInApp;
}

@visibleForTesting
bool booksInApp = true;

/// A short course in 13 lessons (2017).
const taii = Book('taii', 'أحكام التجويد برواية ورش عن نافع من طريق الأزرق', 'عصام عبد علي هزاع الطائي', null,
    bytes: 2623866, pages: 24);

/// Every rule explained with tables and examples.
const rawd = Book('rawd', 'الروض الماتع في شرح أصول ورش عن نافع', 'هشام بن محجوب', 'https://archive.org/details/Raodh',
    bytes: 7814389, pages: 379);

/// Al-Nujum al-Tawali' by al-Marghini, the 1904 printing (its author died in 1349 AH): all of Ibn Barri's al-Durar
/// al-Lawami' with its explanation.
const nujum = Book('nujum', 'النجوم الطوالع على الدرر اللوامع في أصل مقرأ الإمام نافع',
    'إبراهيم المارغني (ت 1349هـ)، طبعة 1904م', 'https://archive.org/details/ahmed_0410',
    bytes: 11129760, pages: 256, firstPage: 3);

/// Ibn Barri's poem alone, vowelled.
const durar = Book('durar', 'متن الدرر اللوامع في أصل مقرأ الإمام نافع',
    'علي بن محمد ابن بري (ت 730هـ)، تحقيق سليم بن محمد ربيع الجزائري', 'https://archive.org/details/drr_lwame3',
    bytes: 570741, pages: 52);

const books = [taii, rawd, nujum, durar];

/// The books read in a browser, which has no files: kept for the visit (and in the browser's own cache, the files being
/// served as never changing), by id.
final Map<String, Uint8List> bookBytes = {};

/// A book's download that did not end whole (cut short, refused, stopped).
class BookDownloadFailed implements Exception {
  final String why;
  const BookDownloadFailed(this.why);
  @override
  String toString() => 'book download: $why';
}

class Books {
  final Directory? dir; // null: the app's support folder
  final http.Client Function() client;
  Books({this.dir, this.client = http.Client.new});

  Future<File> _file(Book b) async =>
      File('${(dir ?? Directory('${(await getApplicationSupportDirectory()).path}/books')).path}/${b.id}.pdf');

  /// Where [b] is, if it is on the device: its file's path, or in a browser `memory:<id>` (platform/book_file.dart).
  Future<String?> kept(Book b) async {
    if (kIsWeb) return bookBytes.containsKey(b.id) ? 'memory:${b.id}' : null;
    final f = await _file(b);
    return await f.exists() && await f.length() == b.bytes ? f.path : null;
  }

  /// Downloads [b], saying how much is done (0 to 1), and says where it is (as [kept]). Nothing is kept of one cut
  /// short, or stopped by [stopped].
  Future<String> download(Book b, void Function(double done) progress, {bool Function()? stopped}) async {
    final bytes = await _fetch(b, progress, stopped);
    if (kIsWeb) {
      bookBytes[b.id] = bytes;
      return 'memory:${b.id}';
    }
    final file = await _file(b), part = File('${file.path}.part');
    await part.parent.create(recursive: true);
    try {
      await part.writeAsBytes(bytes, flush: true);
      return (await part.rename(file.path)).path;
    } catch (_) {
      if (await part.exists()) await part.delete();
      rethrow;
    }
  }

  /// [b]'s bytes, from Talqin's files or their copy (each try from the start); throws if they do not come whole.
  Future<Uint8List> _fetch(Book b, void Function(double) progress, bool Function()? stopped) =>
      imageFiles.fetch('books/v1/${b.id}.pdf', (address) async {
        final got = BytesBuilder(copy: false);
        await _from(address, b, got.add, progress, stopped);
        final bytes = got.takeBytes();
        if (!beginsWith(bytes, '%PDF'.codeUnits)) throw const BookDownloadFailed('not a PDF');
        return bytes;
      }, stop: (e) => e is BookDownloadFailed && e.why == 'stopped');

  Future<void> _from(Uri address, Book b, void Function(List<int>) add, void Function(double) progress,
      bool Function()? stopped) async {
    final c = client();
    var got = 0;
    try {
      final r = await c.send(http.Request('GET', address)..headers.addAll(storageHeaders(address))).timeout(const Duration(seconds: 30));
      if (r.statusCode != 200) throw BookDownloadFailed('${r.statusCode}');
      await for (final x in r.stream.timeout(const Duration(seconds: 30))) {
        if (stopped?.call() ?? false) throw const BookDownloadFailed('stopped');
        add(x);
        got += x.length;
        if (got > b.bytes) break;
        progress(got / b.bytes);
      }
      if (got != b.bytes) throw BookDownloadFailed('$got bytes, not ${b.bytes}');
    } finally {
      c.close();
    }
  }
}
