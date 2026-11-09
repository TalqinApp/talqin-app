// The big round button that starts and stops a recitation. While it listens, soft rings breathe around it with the
// reciter's voice.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

enum MicState { idle, connecting, listening, finishing }

class MicButton extends StatefulWidget {
  final MicState state;
  final ValueNotifier<double> level; // 0..1, how loud the reciter is now
  final VoidCallback? onPressed;
  final double size;
  final String tooltip;
  final bool pause; // listening, a tap pauses (a lesson: it goes on later from there), not stops
  final double halo; // the room the rings take around it, as a share of its size

  const MicButton(
      {super.key,
      required this.state,
      required this.level,
      required this.onPressed,
      required this.tooltip,
      this.size = 76,
      this.pause = false,
      this.halo = 1.65});

  @override
  State<MicButton> createState() => _MicButtonState();
}

class _MicButtonState extends State<MicButton> with TickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));
  late final AnimationController _press =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 120), lowerBound: 0.92, upperBound: 1)
        ..value = 1;
  double _smooth = 0; // the level, smoothed so the rings glide

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(MicButton old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final on = widget.state != MicState.idle;
    if (on && !_breath.isAnimating) _breath.repeat();
    if (!on && _breath.isAnimating) _breath.stop();
  }

  @override
  void dispose() {
    _breath.dispose();
    _press.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final listening = widget.state == MicState.listening;
    final waiting = widget.state == MicState.connecting || widget.state == MicState.finishing;
    final colors = listening
        ? const [Color(0xFFF05252), Palette.red700]
        : const [Palette.emerald500, Palette.emerald800];
    final s = widget.size;
    return Semantics(
      button: true,
      label: widget.tooltip,
      child: Tooltip(
        message: widget.tooltip,
        child: GestureDetector(
          onTapDown: widget.onPressed == null ? null : (_) => _press.reverse(),
          onTapUp: widget.onPressed == null ? null : (_) => _press.forward(),
          onTapCancel: () => _press.forward(),
          onTap: widget.onPressed,
          child: SizedBox.square(
            dimension: s * widget.halo,
            child: AnimatedBuilder(
              animation: Listenable.merge([_breath, widget.level, _press]),
              builder: (context, child) {
                _smooth += (widget.level.value - _smooth) * 0.25;
                return CustomPaint(
                  painter: _Rings(
                    t: _breath.value,
                    level: listening ? _smooth : 0,
                    color: listening ? Palette.red500 : c.primary,
                    on: widget.state != MicState.idle,
                    inner: s / 2,
                  ),
                  child: Center(child: Transform.scale(scale: _press.value, child: child)),
                );
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                width: s,
                height: s,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: colors),
                  boxShadow: [
                    BoxShadow(
                        color: colors.last.withValues(alpha: 0.35), blurRadius: 22, spreadRadius: 1, offset: const Offset(0, 8)),
                  ],
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  transitionBuilder: (child, a) => ScaleTransition(scale: a, child: FadeTransition(opacity: a, child: child)),
                  child: waiting
                      ? SizedBox.square(
                          key: const ValueKey('wait'),
                          dimension: s * 0.36,
                          child: const CircularProgressIndicator(strokeWidth: 3, color: Colors.white))
                      : Icon(listening ? (widget.pause ? Icons.pause_rounded : Icons.stop_rounded) : Icons.mic_rounded,
                          key: ValueKey(listening), color: Colors.white, size: s * 0.46),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Rings extends CustomPainter {
  final double t, level, inner;
  final Color color;
  final bool on;

  _Rings({required this.t, required this.level, required this.color, required this.on, required this.inner});

  @override
  void paint(Canvas canvas, Size size) {
    if (!on) return;
    final center = size.center(Offset.zero);
    final room = size.width / 2 - inner;
    // the voice: a soft disc that grows with the level
    final voice = inner + room * (0.15 + 0.85 * level);
    canvas.drawCircle(center, voice, Paint()..color = color.withValues(alpha: 0.10 + 0.10 * level));
    // two rings breathing outwards
    for (final phase in const [0.0, 0.5]) {
      final p = (t + phase) % 1;
      final r = inner + room * Curves.easeOut.transform(p);
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..color = color.withValues(alpha: 0.28 * (1 - p) * (0.5 + 0.5 * math.max(level, 0.3)))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(_Rings old) => true;
}
