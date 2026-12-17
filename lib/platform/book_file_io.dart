import 'dart:io';

import 'package:pdfx/pdfx.dart';

import 'book_file_linux.dart';

Future<PdfDocument> openBook(String path) => Platform.isLinux ? LinuxBook.open(path) : PdfDocument.openFile(path);
