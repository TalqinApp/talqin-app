// The basmala loader: each part of the outline is traced like a pen, all finishing together, while
// the ink soaks in from the middle on; shown at least 2.5 s, then it fades out as it grows a little. Once the drawing
// is still, the app is built behind it, and it fades a few frames after that (the first frames of the app are slow).
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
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
const _inkEnd = 800 + 1400; // ms: the pen done at 2 s, the ink at 2.2 s

class BasmalaLoader extends StatefulWidget {
  /// The app is ready behind it: the loader goes once its pen strokes are done.
  final bool done;
  final VoidCallback onGone;

  /// The pen and the ink are done: the picture no longer moves.
  final VoidCallback? onStill;

  const BasmalaLoader({super.key, required this.done, required this.onGone, this.onStill});

  @override
  State<BasmalaLoader> createState() => _BasmalaLoaderState();
}

class _BasmalaLoaderState extends State<BasmalaLoader> with TickerProviderStateMixin {
  // made in initState: their listeners read them, so they must exist before they first move
  late final AnimationController _draw;
  late final AnimationController _leave;
  var _still = false, _settled = false; // the drawing still; the app behind it drawn a few times since

  @override
  void initState() {
    super.initState();
    _leave = AnimationController(vsync: this, duration: const Duration(milliseconds: 450))
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) widget.onGone();
      });
    _draw = AnimationController(vsync: this, duration: minLoaderTime)
      ..addListener(_maybeStill)
      ..addStatusListener((_) => _maybeLeave());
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

  // still from 2.2 s (the ink's end); the app is then built behind, and given three frames
  void _maybeStill() {
    if (_still || _draw.value * minLoaderTime.inMilliseconds < _inkEnd) return;
    _still = true;
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      widget.onStill?.call();
      for (var i = 0; i < 3; i++) {
        SchedulerBinding.instance.scheduleFrame();
        await SchedulerBinding.instance.endOfFrame;
      }
      _settled = true;
      if (mounted) _maybeLeave();
    });
  }

  void _maybeLeave() {
    if (widget.done && _settled && _draw.isCompleted && !_leave.isAnimating && !_leave.isCompleted) _leave.forward();
  }

  @override
  void dispose() {
    _draw.dispose();
    _leave.dispose();
    _pictures.dispose();
    super.dispose();
  }

  final _pictures = _Pictures();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final ink = Theme.of(context).brightness == Brightness.dark ? Palette.emerald400 : Palette.emerald700;
    final ratio = MediaQuery.devicePixelRatioOf(context);
    // fading out: the page's colour and the picture each made lighter, no layer over the whole screen
    return AnimatedBuilder(
      animation: _leave,
      builder: (context, child) {
        final t = Curves.ease.transform(_leave.value);
        return IgnorePointer(
          ignoring: _leave.value > 0,
          child: ColoredBox(
            color: c.page.withValues(alpha: c.page.a * (1 - t)),
            child: Center(child: Transform.scale(scale: 1 + 0.08 * t, child: child)),
          ),
        );
      },
      child: RepaintBoundary(
        child: CustomPaint(
          size: const Size(176, 171),
          painter: _BasmalaPainter(_draw, _leave, ink, ratio, _pictures),
        ),
      ),
    );
  }
}

/// The ink, and the whole drawing once done, made pictures once: a frame then only shows them, lighter or not (the
/// drawing's shape filled again each frame was most of a slow phone's time).
class _Pictures {
  ui.Image? ink, done;
  Object? key;

  void dispose() {
    ink?.dispose();
    done?.dispose();
    ink = done = null;
  }
}

class _BasmalaPainter extends CustomPainter {
  final Animation<double> t; // 0..1 over the loader's 2.5 s
  final Animation<double> leave; // 0..1 as it fades out
  final Color color;
  final double ratio; // the screen's pixels in a point
  final _Pictures pictures;

  _BasmalaPainter(this.t, this.leave, this.color, this.ratio, this.pictures)
      : super(repaint: Listenable.merge([t, leave]));

  static final _pen = [for (final parts in _Basmala.metrics) parts.fold<double>(0, (n, m) => n + m.length)];

  // the drawing in its box, on [canvas] scaled to [size]
  static void _fit(Canvas canvas, Size size) {
    canvas.scale(size.width / basmalaBox.width, size.height / basmalaBox.height);
    canvas.translate(-basmalaBox.left, -basmalaBox.top);
  }

  // the pen's strokes traced to [draw] (0..1), as one path
  static Path _strokes(double draw) {
    final all = Path();
    for (final (i, parts) in _Basmala.metrics.indexed) {
      // every part is traced over the same time, whatever its length (pathLength="1" on the page)
      var left = _pen[i] * draw;
      for (final m in parts) {
        if (left <= 0) break;
        all.addPath(m.extractPath(0, left < m.length ? left : m.length), Offset.zero);
        left -= m.length;
      }
    }
    return all;
  }

  Paint get _penPaint => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  ui.Image _picture(Size size, void Function(Canvas) draw) {
    final w = (size.width * ratio).ceil(), h = (size.height * ratio).ceil();
    final r = ui.PictureRecorder();
    final canvas = Canvas(r)..scale(w / size.width, h / size.height);
    _fit(canvas, size);
    draw(canvas);
    final p = r.endRecording();
    final image = p.toImageSync(w, h);
    p.dispose();
    return image;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final key = (color, size, ratio);
    if (pictures.key != key) {
      pictures.dispose();
      pictures.key = key;
    }
    final ms = t.value * minLoaderTime.inMilliseconds;
    final draw = _ease.transform((ms / 2000).clamp(0.0, 1.0)); // the pen: 2 s
    final fill = _ease.transform(((ms - 800) / 1400).clamp(0.0, 1.0)); // the ink: 1.4 s from 0.8 s (to _inkEnd)
    final shown = 1 - Curves.ease.transform(leave.value);
    final whole = Offset.zero & size;
    void image(ui.Image i, double alpha) => canvas.drawImageRect(i, Offset.zero & Size(i.width.toDouble(), i.height.toDouble()),
        whole, Paint()..color = Color.fromRGBO(0, 0, 0, alpha)..filterQuality = FilterQuality.medium);
    if (draw >= 1 && fill >= 1) {
      // done: one picture
      image(pictures.done ??= _picture(size, (c) => c
        ..drawPath(_Basmala.ink, Paint()..color = color)
        ..drawPath(_strokes(1), _penPaint)), shown);
    } else {
      if (fill > 0) image(pictures.ink ??= _picture(size, (c) => c.drawPath(_Basmala.ink, Paint()..color = color)), fill);
      canvas.save();
      _fit(canvas, size);
      canvas.drawPath(_strokes(draw), _penPaint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_BasmalaPainter old) => old.color != color || old.ratio != ratio;
}

/// Parses the drawing's paths ahead (the first frame of the loader then has nothing to wait for).
int warmUpDrawings() => _Basmala.metrics.length + _Basmala.ink.getBounds().width.round();
