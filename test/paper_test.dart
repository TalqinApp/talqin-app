// The page images' look (paper.dart): the words' ink black at the weight it was printed (coloured letters, grey ones,
// a black letter's soft edge as it was), the ornament a soft grey, the basmala's line taken as words, and the text
// alone inside the frame.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/data/library.dart';
import 'package:talqin/data/mushafs.dart';
import 'package:talqin/ui/mushaf/paper.dart';
import 'package:talqin_tracker/talqin_tracker.dart' show QuranData;

void main() {
  // its files wait for the publisher's permission (assets/mushafs/maarifah/README.md)
  if (!File(imageMushafs[maarifah]!.boxes).existsSync()) {
    test('the Dar Al-Maarifah Mushaf', () {}, skip: 'its files are not here');
    return;
  }
  final index = QuranIndex(QuranData.fromJson(
      jsonDecode(File('assets/riwayat/warsh/quran.json').readAsStringSync()) as Map<String, dynamic>));
  final boxes = WordBoxes.parse(ByteData.sublistView(File(imageMushafs[maarifah]!.boxes).readAsBytesSync()), index)!;
  final q = index.q;

  group('black ink', () {
    // 30 by 9 white pixels; the words in the first 24 columns, ornament after
    const w = 30, h = 9;
    late Uint8List out;
    setUpAll(() {
      final px = Uint8List(w * h * 4)..fillRange(0, w * h * 4, 255);
      void paint(int x0, int x1, List<int> rgb) {
        for (var y = 2; y < 7; y++) {
          for (var x = x0; x < x1; x++) {
            px.setRange((y * w + x) * 4, (y * w + x) * 4 + 3, rgb);
          }
        }
      }

      paint(1, 4, [0, 0, 0]); // a black letter...
      paint(4, 5, [128, 128, 128]); // ...its soft edge
      paint(8, 11, [200, 30, 30]); // a red letter
      paint(15, 19, [165, 165, 165]); // a grey letter, away from black ink
      paint(25, 28, [0, 128, 60]); // a green ornament
      out = plainPixels(px, w, h, [Int32List.fromList([0, 0, 24, h])]);
    });
    int at(int x, int y) => out[(y * w + x) * 4];

    test('grey, the three channels the same, and the paper still white', () {
      for (var i = 0; i < w * h; i++) {
        expect(out[i * 4 + 1], out[i * 4]);
        expect(out[i * 4 + 2], out[i * 4]);
        expect(out[i * 4 + 3], 255);
      }
      expect(at(0, 0), 255);
      expect(at(12, 4), 255);
    });

    test('a coloured letter as dark as its darkest channel; a grey one made black; a black edge left soft', () {
      expect(at(2, 4), 0);
      expect(at(9, 4), 30);
      expect(at(16, 4), lessThan(40));
      expect(at(4, 4), 128);
    });

    test('ornament: a soft grey, not black', () {
      expect(at(26, 4), inInclusiveRange(150, 200));
    });
  });

  group('where the words are', () {
    List<Int32List> lines(int page) => [
          for (final r in pageText(boxes, index, page))
            if (r[0] == imageMushafs[maarifah]!.textArea.left && r[2] == imageMushafs[maarifah]!.textArea.right) r
        ];

    test('the basmala\'s line above a surah\'s first ayah, between its banner and that ayah', () {
      final kahf = lines(293);
      expect(kahf, hasLength(1));
      final first = boxes.tap(index.firstWord(18, 1)!);
      expect(kahf.single[3], lessThanOrEqualTo(first.top));
      expect(kahf.single[1], inInclusiveRange(1255, 1290)); // the banner ends at about 1255 (the page image)
      expect(lines(1), hasLength(1)); // Al-Fatiha's, unnumbered
      expect(lines(187), isEmpty); // At-Tawbah: none
      expect(lines(295), isEmpty); // no surah starts
    });

    test('every word inside the text area (pages 3 to 604), the frame\'s line outside it', () {
      for (var p = 3; p <= 604; p++) {
        for (final r in pageText(boxes, index, p)) {
          expect(Rect.fromLTRB(r[0].toDouble(), r[1].toDouble(), r[2].toDouble(), r[3].toDouble()),
              predicate<Rect>((x) => imageMushafs[maarifah]!.textArea.intersect(x) == x), reason: 'page $p');
        }
      }
      for (var w = 0; w < index.length; w++) {
        if (!boxes.has(w) || boxes.pages.wordPage[w] < 3 || q.ayah[w] == 0) continue;
        // their ink inside, but for the line beside the text that some boxes take in (36 and 1222: the line is at
        // 33 and 1225)
        final ink = boxes.ink(w);
        expect(ink.left >= 33 && ink.right <= 1226 && ink.top >= 57 && ink.bottom <= 1834, isTrue, reason: 'word $w');
      }
    });

    test('the text alone: pages 1 and 2 inside their ornament, the others close round their words', () {
      final m = imageMushafs[maarifah]!;
      expect(pageShown(boxes, 1, frame: false), m.opening);
      for (var p = 3; p <= 604; p++) {
        final r = pageShown(boxes, p, frame: false);
        expect(m.textArea.intersect(r), r, reason: 'page $p');
        for (final w in boxes.pageWords[p - 1]) {
          final i = boxes.ink(w).intersect(m.textArea);
          expect(r.left <= i.left && r.right >= i.right, isTrue, reason: 'word $w');
        }
      }
      expect(pageShown(boxes, 3, frame: true).height, boxes.height);
    });
  });

  // the GPU's black ink (shaders/plain_ink.frag) as plainPixels's, on a real page (the one inside the app)
  test('the GPU draws the same black ink as plainPixels', () async {
    final program = await PlainPageImage.program();
    expect(program, isNotNull, reason: 'the shader is in the app');
    final codec = await instantiateImageCodec(File(maarifahSample).readAsBytesSync());
    final image = (await codec.getNextFrame()).image;
    final w = image.width, h = image.height;
    final rgba = (await image.toByteData(format: ImageByteFormat.rawRgba))!.buffer.asUint8List();
    final text = pageText(boxes, index, imageMushafs[maarifah]!.inside);
    final cpu = plainPixels(rgba, w, h, text);
    final gpu = (await (await plainOnGpu(program!, image, text)).toByteData(format: ImageByteFormat.rawRgba))!
        .buffer
        .asUint8List();
    expect(gpu.length, cpu.length);
    var worst = 0, off = 0;
    for (var i = 0; i < cpu.length; i += 4) {
      final d = (gpu[i] - cpu[i]).abs();
      if (d > worst) worst = d;
      if (d > 0) off++;
    }
    // ignore: avoid_print
    print('GPU and CPU: ${off * 100 / (w * h)}% of the pixels differ, by $worst at most');
    expect(worst, lessThanOrEqualTo(1), reason: 'a rounding at most');
  });
}
