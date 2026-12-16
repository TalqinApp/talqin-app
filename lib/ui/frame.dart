// Each screen's width in a big window (a computer's, a browser's, a tablet's): most at a reading width, in the middle,
// with the app's background and a faint lattice of stars around it; the Mushaf's pages two side by side as wide as they
// need, and a lesson with its steps beside the page; full screen, the pages fill it and scroll down. A phone, upright or on its side, gives every screen its whole width.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../platform/desk_window.dart';
import '../services.dart';
import 'theme.dart';

const maxAppWidth = 720.0; // a screen's reading width, at most

/// What a screen does with a big window: a column at the reading width, the Mushaf's pages, or a lesson.
enum Room { column, pages, lesson }

/// A big window: wide enough for two pages, and not a phone on its side (short).
bool isBigWindow(Size window) => window.width >= 1000 && window.height >= 500 && window.width > window.height;

/// The page images, two side by side as an open Mushaf (as the reader chose).
bool twoPages(Services s) => s.settings.landscapeTwo && s.mushafs.current.images && s.mushafs.boxes != null;

/// One page alone, full screen: larger than it is whole, scrolled down.
double fullPageWidth(Size window) =>
    math.max(maxAppWidth, math.min(window.width * 0.62, window.height * 1.2)).clamp(0, window.width).toDouble();

class Frame extends StatelessWidget {
  final Room room;
  final Widget child;
  const Frame({super.key, this.room = Room.column, required this.child});

  /// The screen is in a big window (its own width may be less).
  static bool isBig(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_Big>()?.big ?? false;

  /// ...and it fills the screen: the pages as wide as there is room, scrolled down.
  static bool isFull(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_Big>()?.full ?? false;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final window = media.size, big = isBigWindow(window);
    double width() {
      if (window.width <= maxAppWidth || window.height < 500) return window.width; // a phone, on its side too
      if (!big || room == Room.column) return maxAppWidth;
      final s = context.talqin;
      return switch (room) {
        Room.column => maxAppWidth,
        // turned as a book's, whole: the window's room; scrolled, or a lesson: no wider than is easy to read
        Room.pages when twoPages(s) && s.settings.swipePages => window.width,
        _ when twoPages(s) => windowFull.value ? window.width : math.min(window.width, 1600),
        Room.pages => windowFull.value ? fullPageWidth(window) : maxAppWidth,
        Room.lesson => math.min(window.width, (windowFull.value ? fullPageWidth(window) : maxAppWidth) + 340),
      };
    }

    // the settings: one page or two, the Mushaf read; full screen or not
    return ListenableBuilder(
      listenable: Listenable.merge([context.talqin.settings, context.talqin.mushafs, windowFull]),
      builder: (context, _) {
        final w = width();
        final screen = _Big(
          big: big,
          full: big && windowFull.value,
          child: MediaQuery(data: media.copyWith(size: Size(w, window.height)), child: child),
        );
        // always the same widgets around it: the screen stays as it is while the window is made bigger or smaller
        return _Around(width: w, alone: w >= window.width, child: screen);
      },
    );
  }
}

class _Big extends InheritedWidget {
  final bool big, full;
  const _Big({required this.big, required this.full, required super.child});

  @override
  bool updateShouldNotify(_Big old) => old.big != big || old.full != full;
}

/// A wide screen around the app: the app's own background out to the window's edges, a faint lattice of
/// eight-pointed stars that fades in away from the app, and the app in the middle as a page with a soft edge.
class _Around extends StatelessWidget {
  final double width;
  final bool alone; // the screen takes the whole window: nothing around it
  final Widget child;
  const _Around({required this.width, required this.alone, required this.child});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    Widget glow(Alignment at, Color color) => Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(center: at, radius: 1.3, colors: [color, color.withValues(alpha: 0)]),
            ),
          ),
        );
    return DecoratedBox(
      decoration: BoxDecoration(color: c.page),
      child: Stack(children: [
        if (!alone) ...[
          glow(const Alignment(-1.2, -1.1), c.glow1),
          glow(const Alignment(1.2, 1.1), c.glow2),
          Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: _Stars(c.primary, width)))),
        ],
        Center(
          key: const ValueKey('screen'),
          child: DecoratedBox(
            decoration: alone ? const BoxDecoration() : BoxDecoration(
              border: Border.symmetric(vertical: BorderSide(color: c.line)),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: dark ? 0.4 : 0.07), blurRadius: 48)],
            ),
            child: SizedBox(width: width, child: child),
          ),
        ),
      ]),
    );
  }
}

/// Eight-pointed stars (two squares, one turned by 45°) in staggered rows, none under the app ([gap] wide in the
/// middle), fainter near it.
class _Stars extends CustomPainter {
  final Color color;
  final double gap;
  _Stars(this.color, this.gap);

  static const _cell = 76.0, _r = 21.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    final edge = (size.width - gap) / 2; // the room on each side
    var row = 0;
    for (var y = _cell / 2; y < size.height + _cell; y += _cell * 0.87, row++) {
      for (var x = (row.isOdd ? _cell : _cell / 2); x < size.width + _cell; x += _cell) {
        final away = math.min(x, size.width - x); // from the window's edge
        if (away > edge - _cell * 0.55) continue; // under the app, or touching it
        final fade = 1 - (away / edge).clamp(0.0, 1.0); // strongest at the window's edges
        paint.color = color.withValues(alpha: 0.04 + 0.12 * fade);
        canvas.drawPath(_star(Offset(x, y)), paint);
      }
    }
  }

  static Path _star(Offset o) {
    final path = Path();
    const inner = _r * 0.7654; // where the two squares cross: r·cos 45° / cos 22.5°
    for (var k = 0; k < 16; k++) {
      final a = k * math.pi / 8 - math.pi / 2;
      final r = k.isEven ? _r : inner;
      final p = o + Offset(math.cos(a) * r, math.sin(a) * r);
      k == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  @override
  bool shouldRepaint(_Stars old) => old.color != color || old.gap != gap;
}
