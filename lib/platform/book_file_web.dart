import 'dart:js_interop';

import 'package:pdfx/pdfx.dart';

import '../data/books.dart';

@JS('talqinPdfjs')
external JSPromise<JSAny?> _loadPdfjs();

/// A book kept for the visit (`memory:<id>`, data/books.dart), drawn by PDF.js: loaded the first time (web/index.html).
Future<PdfDocument> openBook(String source) async {
  await _loadPdfjs().toDart;
  final bytes = bookBytes[source.substring('memory:'.length)];
  if (bytes == null) throw StateError('$source is not kept');
  return PdfDocument.openData(bytes);
}
