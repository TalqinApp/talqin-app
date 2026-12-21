// The big round button that starts and stops a recitation: green to start, red while it listens (a tap stops it, or
// pauses a lesson), a spinner while it connects or finishes, or waits for the phone's model (a ring filling as it
// downloads the first time). Nothing on it moves while reciting: the screen is drawn
// again only when something changes, so a slow phone keeps its time for the model and the marker. Only while the place
// is looked for (a moment): the voice rings around it, and the searching dots beside it, each drawn apart.
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';

import '../theme.dart';

enum MicState { idle, connecting, listening, finishing }

class MicButton extends StatelessWidget {
  final MicState state;
  final VoidCallback? onPressed;
  final double size;
  final String tooltip;
  final bool pause; // listening, a tap pauses (a lesson: it goes on later from there), not stops
  final bool resume; // paused: a tap goes on from there (a play sign, not the microphone)
  final double halo; // the room it takes, as a share of its size (the dock is laid out around it)
  // connecting: how much of the phone's model is downloaded (0 to 1; null: the spinner turns), drawn apart
  final ValueListenable<double?>? progress;

  const MicButton(
      {super.key,
      required this.state,
      required this.onPressed,
      required this.tooltip,
      this.size = 76,
      this.pause = false,
      this.resume = false,
      this.halo = 1.65,
      this.progress});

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
                            child: state == MicState.connecting && progress != null
                                ? ValueListenableBuilder<double?>(
                                    valueListenable: progress!,
                                    builder: (context, v, _) => CircularProgressIndicator(
                                        value: v, strokeWidth: 3, color: Colors.white, backgroundColor: Colors.white24))
                                : const CircularProgressIndicator(strokeWidth: 3, color: Colors.white)))
                    : Icon(
                        listening
                            ? (pause ? Icons.pause_rounded : Icons.stop_rounded)
                            : (resume ? Icons.play_arrow_rounded : Icons.mic_rounded),
                        color: Colors.white, size: size * 0.46),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// While [on]: two soft rings behind the microphone that grow with the voice (a few times a second, drawn apart from
/// the page: the following is not slowed). The Find page's while listening, the Quran page's while the place is
/// looked for.
class VoiceRings extends StatelessWidget {
  final ValueListenable<double> voice;
  final bool on;
  final double size;
  final Widget child;
  const VoiceRings({super.key, required this.voice, required this.on, required this.size, required this.child});

  @override
  Widget build(BuildContext context) {
    Widget ring(double grow, double alpha) => ValueListenableBuilder<double>(
          valueListenable: voice,
          builder: (context, v, _) => AnimatedScale(
            scale: 1 + grow * v,
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOut,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(shape: BoxShape.circle, color: Palette.red500.withValues(alpha: alpha * v)),
            ),
          ),
        );
    return Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
      if (on) RepaintBoundary(child: Stack(alignment: Alignment.center, children: [ring(0.75, 0.18), ring(0.4, 0.3)])),
      child,
    ]);
  }
}

/// Three small dots rising in turn: at work (the place being looked for). Drawn apart, only while shown; still when
/// the phone asks for less motion.
class SearchingDots extends StatefulWidget {
  final Color color;
  final double size;
  const SearchingDots({super.key, required this.color, this.size = 6});

  @override
  State<SearchingDots> createState() => _SearchingDotsState();
}

class _SearchingDotsState extends State<SearchingDots> with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.disableAnimationsOf(context) ? _t.stop() : _t.repeat();
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.size;
    return RepaintBoundary(
      child: SizedBox(
        width: d * 4.2,
        height: d * 2,
        child: AnimatedBuilder(
          animation: _t,
          builder: (context, _) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            for (var i = 0; i < 3; i++)
              Transform.translate(
                // each dot up and back in its third of the turn, one after the other
                offset: Offset(0, -d * 0.6 * _lift((_t.value - i * 0.18) % 1)),
                child: Container(
                  width: d,
                  height: d,
                  decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
                ),
              ),
          ]),
        ),
      ),
    );
  }

  /// 0 to 1 and back within the first 40% of the turn, then 0.
  static double _lift(double x) => x < 0.4 ? (x < 0.2 ? x / 0.2 : (0.4 - x) / 0.2) : 0;
}
