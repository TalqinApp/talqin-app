// The basmala loader, as on talqin-web: each part of the outline is traced like a pen, all finishing together, while
// the ink soaks in from the middle on; shown at least 2.5 s, then it fades out as it grows a little.
import 'package:flutter/material.dart';
import 'package:path_drawing/path_drawing.dart';

import '../drawings.dart';
import '../theme.dart';

/// The drawing, parsed once.
class _Basmala {
  static final ink = parseSvgPathData(basmalaInk);
  static final strokes = [for (final d in basmalaStrokes) parseSvgPathData(d)];
  static final metrics = [for (final p in strokes) p.computeMetrics().toList()];
}

const _ease = Cubic(0.45, 0, 0.55, 1); // cubic-bezier(.45, 0, .55, 1), as the page's CSS
const minLoaderTime = Duration(milliseconds: 2500);

class BasmalaLoader extends StatefulWidget {
  /// The app is ready behind it: the loader goes once its pen strokes are done.
  final bool done;
  final VoidCallback onGone;

  const BasmalaLoader({super.key, required this.done, required this.onGone});

  @override
  State<BasmalaLoader> createState() => _BasmalaLoaderState();
}

class _BasmalaLoaderState extends State<BasmalaLoader> with TickerProviderStateMixin {
  // made in initState: their listeners read them, so they must exist before they first move
  late final AnimationController _draw;
  late final AnimationController _leave;

  @override
  void initState() {
    super.initState();
    _leave = AnimationController(vsync: this, duration: const Duration(milliseconds: 450))
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) widget.onGone();
      });
    _draw = AnimationController(vsync: this, duration: minLoaderTime)..addStatusListener((_) => _maybeLeave());
    _draw.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations && !_draw.isCompleted) _draw.value = 1; // less motion asked for
  }

  @override
  void didUpdateWidget(BasmalaLoader old) {
    super.didUpdateWidget(old);
    _maybeLeave();
  }

  void _maybeLeave() {
    if (widget.done && _draw.isCompleted && !_leave.isAnimating && !_leave.isCompleted) _leave.forward();
  }

  @override
  void dispose() {
    _draw.dispose();
    _leave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final ink = Theme.of(context).brightness == Brightness.dark ? Palette.emerald400 : Palette.emerald700;
    return AnimatedBuilder(
      animation: _leave,
      builder: (context, child) {
        final t = Curves.ease.transform(_leave.value);
        return IgnorePointer(
          ignoring: _leave.value > 0,
          child: Opacity(
            opacity: 1 - t,
            child: ColoredBox(
              color: c.page,
              child: Center(child: Transform.scale(scale: 1 + 0.08 * t, child: child)),
            ),
          ),
        );
      },
      child: RepaintBoundary(
        child: CustomPaint(
          size: const Size(176, 171),
          painter: _BasmalaPainter(_draw, ink),
        ),
      ),
    );
  }
}

class _BasmalaPainter extends CustomPainter {
  final Animation<double> t; // 0..1 over the loader's 2.5 s
  final Color color;

  _BasmalaPainter(this.t, this.color) : super(repaint: t);

  @override
  void paint(Canvas canvas, Size size) {
    final ms = t.value * minLoaderTime.inMilliseconds;
    final draw = _ease.transform((ms / 2000).clamp(0.0, 1.0)); // the pen: 2 s
    final fill = _ease.transform(((ms - 800) / 1400).clamp(0.0, 1.0)); // the ink: 1.4 s from 0.8 s
    final s = size.width / basmalaBox.width;
    canvas.save();
    canvas.scale(s, size.height / basmalaBox.height);
    canvas.translate(-basmalaBox.left, -basmalaBox.top);
    if (fill > 0) {
      canvas.drawPath(_Basmala.ink, Paint()..color = color.withValues(alpha: fill));
    }
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final parts in _Basmala.metrics) {
      // every part is traced over the same time, whatever its length (pathLength="1" on the page)
      final total = parts.fold<double>(0, (n, m) => n + m.length);
      var left = total * draw;
      for (final m in parts) {
        if (left <= 0) break;
        canvas.drawPath(m.extractPath(0, left < m.length ? left : m.length), pen);
        left -= m.length;
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BasmalaPainter old) => old.color != color;
}

/// The basmala, drawn whole (for a heading).
class BasmalaInk extends StatelessWidget {
  final double width;
  final Color? color;
  const BasmalaInk({super.key, this.width = 120, this.color});

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size(width, width * basmalaBox.height / basmalaBox.width),
        painter: _InkPainter(color ?? context.colors.primary),
      );
}

class _InkPainter extends CustomPainter {
  final Color color;
  _InkPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / basmalaBox.width, size.height / basmalaBox.height);
    canvas.translate(-basmalaBox.left, -basmalaBox.top);
    canvas.drawPath(_Basmala.ink, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_InkPainter old) => old.color != color;
}

/// Parses the drawing's paths ahead (the first frame of the loader then has nothing to wait for).
int warmUpDrawings() => _Basmala.metrics.length + _Basmala.ink.getBounds().width.round();
