// A book's file opened for its pages (ui/screens/book_screen.dart): by the system's own reader (pdfx), or on Linux, which
// pdfx does not know, by PDFium (book_file_linux.dart).
export 'book_file_io.dart' if (dart.library.js_interop) 'book_file_web.dart';
