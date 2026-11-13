// The big round button that starts and stops a recitation: green to start, red while it listens (a tap stops it, or
// pauses a lesson), a spinner while it connects or finishes. Nothing on it moves while reciting: the screen is drawn
// again only when something changes, so a slow phone keeps its time for the model and the marker.
import 'package:flutter/material.dart';

import '../theme.dart';

enum MicState { idle, connecting, listening, finishing }

class MicButton extends StatelessWidget {
  final MicState state;
  final VoidCallback? onPressed;
  final double size;
  final String tooltip;
  final bool pause; // listening, a tap pauses (a lesson: it goes on later from there), not stops
  final double halo; // the room it takes, as a share of its size (the dock is laid out around it)

  const MicButton(
      {super.key,
      required this.state,
      required this.onPressed,
      required this.tooltip,
      this.size = 76,
      this.pause = false,
      this.halo = 1.65});

  @override
  Widget build(BuildContext context) {
    final listening = state == MicState.listening;
    final waiting = state == MicState.connecting || state == MicState.finishing;
    final colors = listening ? const [Color(0xFFF05252), Palette.red700] : const [Palette.emerald500, Palette.emerald800];
    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: GestureDetector(
          onTap: onPressed,
          child: SizedBox.square(
            dimension: size * halo,
            child: Center(
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: colors),
                  boxShadow: [
                    BoxShadow(
                        color: colors.last.withValues(alpha: 0.35), blurRadius: 22, spreadRadius: 1, offset: const Offset(0, 8)),
                  ],
                ),
                child: waiting
                    ? Center(
                        child: SizedBox.square(
                            dimension: size * 0.36,
                            child: const CircularProgressIndicator(strokeWidth: 3, color: Colors.white)))
                    : Icon(listening ? (pause ? Icons.pause_rounded : Icons.stop_rounded) : Icons.mic_rounded,
                        color: Colors.white, size: size * 0.46),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
