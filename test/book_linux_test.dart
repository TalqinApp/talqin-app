// The books' pages on Linux (platform/book_file_linux.dart), drawn by PDFium:
//   TALQIN_PDFIUM=<libpdfium.so> TALQIN_PDF=<a pdf> flutter test test/book_linux_test.dart   (else skipped)
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/platform/book_file_linux.dart';

void main() {
  final pdf = Platform.environment['TALQIN_PDF'];
  test('a page drawn: its size, its words dark on white', () async {
    final book = await LinuxBook.open(pdf!);
    expect(book.pagesCount, greaterThan(0));
    final page = await book.getPage((book.pagesCount + 1) ~/ 2);
    final w = (page.width * 2.5).round(), h = (page.height * 2.5).round();
    final clock = Stopwatch()..start();
    final picture = (await page.render(width: page.width * 2.5, height: page.height * 2.5))!;
    printOnFailure('${clock.elapsedMilliseconds} ms');
    final image = (await (await ui.instantiateImageCodec(picture.bytes)).getNextFrame()).image;
    expect((image.width, image.height), (w, h));
    final bytes = (await image.toByteData())!.buffer.asUint8List();
    var dark = 0;
    for (var i = 0; i < bytes.length; i += 4) {
      if (bytes[i] < 100 && bytes[i + 1] < 100) dark++;
    }
    expect(dark / (w * h), inExclusiveRange(0.002, 0.6));
    final out = Platform.environment['TALQIN_SHOTS'];
    if (out != null) {
      File('$out/linux_page.png').writeAsBytesSync((await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
    }
    await expectLater(LinuxBook.open('/nowhere.pdf'), throwsA(isA<FileSystemException>()));
  }, skip: pdf == null || Platform.environment['TALQIN_PDFIUM'] == null);
}
