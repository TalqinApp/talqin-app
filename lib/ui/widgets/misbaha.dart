// Prayer beads (a misbaha), drawn: the dashboard's adhkar. Material has no such icon.
import 'dart:math' as math;

import 'package:flutter/material.dart';

class Misbaha extends StatelessWidget {
  final double size;
  final Color color;
  const Misbaha({super.key, required this.size, required this.color});

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _Beads(color));
}

class _Beads extends CustomPainter {
  final Color color;
  _Beads(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final fill = Paint()..color = color;
    final thread = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.3;
    // the loop: round beads, open at the bottom where its two ends meet in the long one
    const centre = Offset(12, 9), r = 7.3, beads = 11;
    for (var k = 1; k <= beads; k++) {
      final a = math.pi / 2 + k * 2 * math.pi / (beads + 1);
      canvas.drawCircle(centre + Offset(math.cos(a), math.sin(a)) * r, 1.75, fill);
    }
    canvas.drawRRect(RRect.fromLTRBR(10.8, 14.6, 13.2, 19, const Radius.circular(1.2)), fill);
    // the tassel
    for (final x in [10.0, 12.0, 14.0]) {
      canvas.drawLine(const Offset(12, 19.2), Offset(x, 23), thread);
    }
  }

  @override
  bool shouldRepaint(_Beads old) => old.color != color;
}
