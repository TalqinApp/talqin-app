// A book's pages on Linux, by PDFium (libpdfium.so beside the app's own libraries, put there by tool/linux/build.sh), as
// pdfx's own documents: the page that shows them is the same on every system. PDFium does one thing at a time: one
// isolate after the other, each with the file opened for it alone, so the screen never waits.
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:ffi/ffi.dart';
import 'package:pdfx/pdfx.dart';

/// Where it is: in the app's lib folder (or, in the tests, the file named by TALQIN_PDFIUM).
String get _library =>
    Platform.environment['TALQIN_PDFIUM'] ?? '${File(Platform.resolvedExecutable).parent.path}/lib/libpdfium.so';

class _Pdfium {
  final DynamicLibrary _l;
  _Pdfium(String path) : _l = DynamicLibrary.open(path) {
    _l.lookupFunction<Void Function(), void Function()>('FPDF_InitLibrary')(); // once for all: nothing the next times
  }

  late final load = _l.lookupFunction<Pointer<Void> Function(Pointer<Utf8>, Pointer<Utf8>),
      Pointer<Void> Function(Pointer<Utf8>, Pointer<Utf8>)>('FPDF_LoadDocument');
  late final close = _l.lookupFunction<Void Function(Pointer<Void>), void Function(Pointer<Void>)>('FPDF_CloseDocument');
  late final count = _l.lookupFunction<Int32 Function(Pointer<Void>), int Function(Pointer<Void>)>('FPDF_GetPageCount');
  late final page = _l.lookupFunction<Pointer<Void> Function(Pointer<Void>, Int32),
      Pointer<Void> Function(Pointer<Void>, int)>('FPDF_LoadPage');
  late final closePage = _l.lookupFunction<Void Function(Pointer<Void>), void Function(Pointer<Void>)>('FPDF_ClosePage');
  late final width =
      _l.lookupFunction<Float Function(Pointer<Void>), double Function(Pointer<Void>)>('FPDF_GetPageWidthF');
  late final height =
      _l.lookupFunction<Float Function(Pointer<Void>), double Function(Pointer<Void>)>('FPDF_GetPageHeightF');
  late final bitmap = _l.lookupFunction<Pointer<Void> Function(Int32, Int32, Int32, Pointer<Void>, Int32),
      Pointer<Void> Function(int, int, int, Pointer<Void>, int)>('FPDFBitmap_CreateEx');
  late final fill = _l.lookupFunction<Int32 Function(Pointer<Void>, Int32, Int32, Int32, Int32, UnsignedLong),
      int Function(Pointer<Void>, int, int, int, int, int)>('FPDFBitmap_FillRect');
  late final render = _l.lookupFunction<
      Void Function(Pointer<Void>, Pointer<Void>, Int32, Int32, Int32, Int32, Int32, Int32),
      void Function(Pointer<Void>, Pointer<Void>, int, int, int, int, int, int)>('FPDF_RenderPageBitmap');
  late final destroy = _l.lookupFunction<Void Function(Pointer<Void>), void Function(Pointer<Void>)>('FPDFBitmap_Destroy');

  /// [act] on the file at [path], opened for it.
  T on<T>(String path, T Function(Pointer<Void> doc) act) {
    final name = path.toNativeUtf8();
    final doc = load(name, nullptr);
    malloc.free(name);
    if (doc == nullptr) throw FileSystemException('not a book PDFium can read', path);
    try {
      return act(doc);
    } finally {
      close(doc);
    }
  }

  /// [act] on the [n]th page (from 1).
  T onPage<T>(String path, int n, T Function(Pointer<Void> page) act) => on(path, (doc) {
        final p = page(doc, n - 1);
        if (p == nullptr) throw FileSystemException('page $n cannot be read', path);
        try {
          return act(p);
        } finally {
          closePage(p);
        }
      });
}

int _pages(String library, String path) {
  final l = _Pdfium(library);
  return l.on(path, l.count);
}

(double, double) _size(String library, String path, int n) {
  final l = _Pdfium(library);
  return l.onPage(path, n, (p) => (l.width(p), l.height(p)));
}

/// The page drawn [w] by [h], as a plain picture file (BMP: nothing to pack and unpack).
Uint8List _draw(String library, String path, int n, int w, int h) {
  final l = _Pdfium(library);
  const head = 54, bgrx = 3;
  final size = w * h * 4;
  final pixels = malloc<Uint8>(size);
  try {
    l.onPage(path, n, (p) {
      final b = l.bitmap(w, h, bgrx, pixels.cast(), w * 4);
      l.fill(b, 0, 0, w, h, 0xFFFFFFFF);
      l.render(b, p, 0, 0, w, h, 0, 0x01); // with the notes drawn on it
      l.destroy(b);
    });
    final out = Uint8List(head + size);
    ByteData.sublistView(out)
      ..setUint16(0, 0x424D) // "BM"
      ..setUint32(2, head + size, Endian.little)
      ..setUint32(10, head, Endian.little)
      ..setUint32(14, 40, Endian.little)
      ..setInt32(18, w, Endian.little)
      ..setInt32(22, -h, Endian.little) // from the top down
      ..setUint16(26, 1, Endian.little)
      ..setUint16(28, 32, Endian.little)
      ..setUint32(34, size, Endian.little);
    out.setRange(head, head + size, pixels.asTypedList(size));
    return out;
  } finally {
    malloc.free(pixels);
  }
}

Future<void> _last = Future.value();

/// One thing after the other.
Future<T> _next<T>(T Function() act) {
  final mine = _last.then((_) => Isolate.run(act));
  _last = mine.then((_) {}, onError: (_) {});
  return mine;
}

class LinuxBook extends PdfDocument {
  LinuxBook._(String path, int pages) : super(sourceName: path, id: path, pagesCount: pages);

  static Future<LinuxBook> open(String path) async {
    final library = _library;
    return LinuxBook._(path, await _next(() => _pages(library, path)));
  }

  @override
  Future<PdfPage> getPage(int pageNumber, {bool autoCloseAndroid = false}) async {
    final library = _library, path = sourceName;
    final (w, h) = await _next(() => _size(library, path, pageNumber));
    return _LinuxPage(this, pageNumber, w, h);
  }

  @override
  Future<void> close() async => isClosed = true;

  @override
  bool operator ==(Object other) => other is LinuxBook && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class _LinuxPage extends PdfPage {
  _LinuxPage(PdfDocument document, int n, double width, double height)
      : super(document: document, id: '$n', pageNumber: n, width: width, height: height, autoCloseAndroid: false);

  @override
  Future<PdfPageImage?> render(
      {required double width,
      required double height,
      PdfPageImageFormat format = PdfPageImageFormat.jpeg,
      String? backgroundColor,
      Rect? cropRect,
      int quality = 100,
      bool forPrint = false,
      bool removeTempFile = true}) async {
    final library = _library, path = document.sourceName, n = pageNumber, w = width.round(), h = height.round();
    return _LinuxPicture(n, w, h, await _next(() => _draw(library, path, n, w, h)));
  }

  @override
  Future<PdfPageTexture> createTexture() => throw UnsupportedError('not on Linux');

  @override
  Future<void> close() async => isClosed = true;

  @override
  bool operator ==(Object other) => other is _LinuxPage && other.document == document && other.pageNumber == pageNumber;

  @override
  int get hashCode => Object.hash(document, pageNumber);
}

class _LinuxPicture extends PdfPageImage {
  const _LinuxPicture(int n, int width, int height, Uint8List bytes)
      : super(
            id: '$n',
            pageNumber: n,
            width: width,
            height: height,
            bytes: bytes,
            format: PdfPageImageFormat.png,
            quality: 100);

  @override
  bool operator ==(Object other) => identical(this, other);

  @override
  int get hashCode => identityHashCode(this);
}
