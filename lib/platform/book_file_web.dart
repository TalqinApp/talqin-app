import 'package:pdfx/pdfx.dart';

/// None in a browser: a book's own page is opened there.
Future<PdfDocument> openBook(String path) => PdfDocument.openFile(path);
