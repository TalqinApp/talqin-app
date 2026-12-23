// The Mushaf's ornaments: an ayah's end (the Warsh Mushaf's own sign, a medallion under a small dome, from the
// Mushaf font, with the number in Latin digits drawn inside) and the frame of a surah's title (pointed at both ends
// like an onion dome, the name between the Mushaf's ornate brackets).
import 'package:flutter/material.dart';

import '../theme.dart';

// The Mushaf font's ayah sign without a number, measured once (at a large size): the medallion's inside is this share
// of the font size across, and its centre is this far (in font sizes) from the top-left of the sign laid out alone.
const _sign = '۝';
const _inside = 0.635;
const _centre = Offset(0.3775, 0.8775);

final Map<String, TextPainter> _laidOut = {}; // laid out once: pages are redrawn often while reciting

TextPainter _cached(String key, TextSpan Function() span, TextDirection direction) {
  final hit = _laidOut[key];
  if (hit != null) return hit;
  if (_laidOut.length > 400) {
    for (final tp in _laidOut.values) {
      tp.dispose();
    }
    _laidOut.clear();
  }
  return _laidOut[key] = TextPainter(text: span(), textDirection: direction)..layout();
}

/// An ayah's end: the Mushaf's ayah sign drawn at font size [signSize] in [color], its medallion centred on [c]
/// (filled with [fill], if any), and the number [n] inside it.
void paintAyahMark(Canvas canvas, Offset c, double signSize, int n, Color color, {Color? fill}) {
  final inside = signSize * _inside;
  if (fill != null) canvas.drawCircle(c, inside / 2, Paint()..color = fill);
  final size = signSize.toStringAsFixed(1), argb = color.toARGB32();
  final sign = _cached('sign|$mushafFont|$size|$argb',
      () => TextSpan(text: _sign, style: TextStyle(fontFamily: mushafFont, fontSize: signSize, color: color)), TextDirection.rtl);
  sign.paint(canvas, c - _centre * signSize);
  final digits = '$n'.length;
  final number = _cached(
      'n|$n|$size|$argb',
      () => TextSpan(
            text: '$n',
            style: TextStyle(
              fontFamily: uiFont,
              fontSize: inside * (digits == 1 ? 0.58 : (digits == 2 ? 0.52 : 0.44)),
              fontWeight: FontWeight.w700,
              color: color,
              height: 1,
            ),
          ),
      TextDirection.ltr);
  number.paint(canvas, c - Offset(number.width / 2, number.height / 2));
}

/// How tall the ayah sign is, from the top of its dome to its beads, as a share of its font size.
const ayahSignHeight = 1.045;

/// A surah's title in its frame.
class SurahTitle extends StatelessWidget {
  final String title;
  const SurahTitle(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bracket = TextStyle(fontFamily: mushafFont, fontSize: 24, color: c.ayahMark, height: 1);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: CustomPaint(
        painter: _TitleFrame(fill: c.surahBg, line: c.primary),
        child: SizedBox(
          height: 54,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 60),
            child: Center(
              child: Row(mainAxisSize: MainAxisSize.min, textDirection: TextDirection.ltr, children: [
                Text('﴾', style: bracket),
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontFamily: uiFont, fontSize: 17, fontWeight: FontWeight.w700, color: c.surahText, height: 1.4)),
                  ),
                ),
                Text('﴿', style: bracket),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _TitleFrame extends CustomPainter {
  final Color fill, line;
  const _TitleFrame({required this.fill, required this.line});

  /// The frame's outline in [b]: straight along the top and bottom, each end an ogee coming to a point.
  static Path _outline(Rect b) {
    final k = b.height * 0.9; // how long each pointed end is
    final l = b.left, r = b.right, t = b.top, bt = b.bottom, my = b.center.dy;
    return Path()
      ..moveTo(l + k, t)
      ..lineTo(r - k, t)
      ..cubicTo(r - k * 0.25, t, r - k * 0.6, my, r, my)
      ..cubicTo(r - k * 0.6, my, r - k * 0.25, bt, r - k, bt)
      ..lineTo(l + k, bt)
      ..cubicTo(l + k * 0.25, bt, l + k * 0.6, my, l, my)
      ..cubicTo(l + k * 0.6, my, l + k * 0.25, t, l + k, t)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final outer = _outline(box.deflate(0.75));
    canvas.drawPath(outer, Paint()..color = fill);
    canvas.drawPath(
        outer,
        Paint()
          ..color = line.withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3);
    canvas.drawPath(
        _outline(box.deflate(5)),
        Paint()
          ..color = line.withValues(alpha: 0.28)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8);
  }

  @override
  bool shouldRepaint(_TitleFrame old) => old.fill != fill || old.line != line;
}
