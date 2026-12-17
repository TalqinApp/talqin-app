// The books read inside the app (ui/screens/book_screen.dart): only those free of rights. A book is downloaded once from
// where it is published, when first opened, and kept on the device.
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class Book {
  final String id, title, by, address, page; // address: the PDF; page: where it is published
  final int bytes, firstPage; // the PDF's size (another one is not kept); where its text starts
  const Book(this.id, this.title, this.by, this.address, this.page, this.bytes, this.firstPage);

  int get megabytes => (bytes / 1e6).round();
}

/// Al-Nujum al-Tawali' by al-Marghini, the 1904 printing (its author died in 1349 AH): all of Ibn Barri's al-Durar
/// al-Lawami' with its explanation.
const nujum = Book(
    'nujum',
    'النجوم الطوالع على الدرر اللوامع في أصل مقرأ الإمام نافع',
    'إبراهيم المارغني (ت 1349هـ)، طبعة 1904م',
    'https://archive.org/download/ahmed_0410/0410%20-%20%D8%A7%D9%84%D9%86%D8%AC%D9%88%D9%85%20%D8%A7%D9%84%D8%B7%D9%88%D8%A7%D9%84%D8%B9%20%D8%B9%D9%84%D9%89%20%D8%A7%D9%84%D8%AF%D8%B1%D8%B1%20%D8%A7%D9%84%D9%84%D9%88%D8%A7%D9%85%D8%B9%20%D9%81%D9%8A%20%D8%A3%D8%B5%D9%84%20%D9%85%D9%82%D8%B1%D8%A7%20%D8%A7%D9%84%D8%A5%D9%85%D8%A7%D9%85%20%D9%86%D8%A7%D9%81%D8%B9.pdf',
    'https://archive.org/details/ahmed_0410',
    27675267,
    3);

const books = [nujum];

class Books {
  final Directory? dir; // null: the app's support folder
  final http.Client Function() client;
  Books({this.dir, this.client = http.Client.new});

  Future<File> _file(Book b) async =>
      File('${(dir ?? Directory('${(await getApplicationSupportDirectory()).path}/books')).path}/${b.id}.pdf');

  /// [b]'s file, if it is on the device.
  Future<File?> kept(Book b) async {
    final f = await _file(b);
    return await f.exists() && await f.length() == b.bytes ? f : null;
  }

  /// Downloads [b], saying how much is done (0 to 1). Nothing is kept of one cut short, or stopped by [stopped].
  Future<File> download(Book b, void Function(double done) progress, {bool Function()? stopped}) async {
    final file = await _file(b), part = File('${file.path}.part');
    await part.parent.create(recursive: true);
    final c = client();
    final out = part.openWrite();
    var got = 0;
    try {
      final r = await c.send(http.Request('GET', Uri.parse(b.address))).timeout(const Duration(seconds: 30));
      if (r.statusCode != 200) throw HttpException('${r.statusCode}');
      await for (final x in r.stream.timeout(const Duration(seconds: 30))) {
        if (stopped?.call() ?? false) throw const HttpException('stopped');
        out.add(x);
        got += x.length;
        if (got > b.bytes) break;
        progress(got / b.bytes);
      }
      await out.close();
      if (got != b.bytes) throw HttpException('$got bytes, not ${b.bytes}');
      return await part.rename(file.path);
    } catch (_) {
      await out.close().catchError((_) {});
      if (await part.exists()) await part.delete();
      rethrow;
    } finally {
      c.close();
    }
  }
}
