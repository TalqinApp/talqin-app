// The reciter's controls: the speed, the ayah before, pause and resume, the ayah after, and stop (listen.dart). On
// the Quran page in a bar with the reciter's name and the ayah (also in full screen); in a lesson's listen step around
// its big play button.
import 'package:flutter/material.dart';

import '../../data/reciters.dart';
import '../../l10n/app_localizations.dart';
import '../../recite/listen.dart';
import '../../services.dart';
import '../theme.dart';

/// [player]'s speed, the ayah before, play or pause ([onPlay]: what the play button does, by default pause and
/// resume), the ayah after, and stop ([onStop], while it plays or is paused). [big]: the play button as a lesson's
/// main button; [dense]: smaller, under the Quran page.
class PlayerControls extends StatelessWidget {
  final ReciterPlayer player;
  final VoidCallback? onPlay, onStop;
  final bool big, dense;
  const PlayerControls(
      {super.key, required this.player, this.onPlay, this.onStop, this.big = false, this.dense = false});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // the ayah after is on the side the text goes to: left in Arabic, right in English
    final iconSize = big ? 30.0 : (dense ? 22.0 : 26.0);
    Widget side(IconData icon, String tip, VoidCallback? onPressed) => IconButton(
          tooltip: tip,
          onPressed: onPressed,
          visualDensity: dense ? VisualDensity.compact : null,
          icon: Transform.flip(flipX: rtl, child: Icon(icon, size: iconSize)),
        );
    final playing = player.playing && !player.paused;
    final size = big ? 64.0 : (dense ? 38.0 : 46.0);
    final play = SizedBox.square(
      dimension: size,
      child: FilledButton(
        style: FilledButton.styleFrom(shape: const CircleBorder(), padding: EdgeInsets.zero),
        onPressed: onPlay ?? (player.paused ? player.resume : player.pause),
        child: player.loading
            ? SizedBox.square(
                dimension: big ? 24 : 20, child: const CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
            : Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                size: big ? 34 : (dense ? 24 : 28), semanticLabel: playing ? t.pause : t.resume),
      ),
    );
    return Row(mainAxisSize: MainAxisSize.min, children: [
      _Speed(player: player),
      const SizedBox(width: 4),
      side(Icons.skip_previous_rounded, t.ayahBefore, player.canPrev ? player.prev : null),
      const SizedBox(width: 4),
      play,
      const SizedBox(width: 4),
      side(Icons.skip_next_rounded, t.ayahAfter, player.canNext ? player.next : null),
      const SizedBox(width: 4),
      // as wide as the speed button: the play button stays in the middle
      SizedBox(
        width: _Speed.width,
        child: onStop != null && player.active
            ? IconButton(
                tooltip: t.stop,
                onPressed: onStop,
                visualDensity: dense ? VisualDensity.compact : null,
                icon: Icon(Icons.stop_rounded, size: iconSize))
            : null,
      ),
    ]);
  }
}

/// The speed, as a button that goes to the next one (1×, 1.25×, 1.5×).
class _Speed extends StatelessWidget {
  static const double width = 58;
  final ReciterPlayer player;
  const _Speed({required this.player});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final v = player.speed;
    final label = '${v == v.roundToDouble() ? v.toInt() : v}×';
    return SizedBox(
      width: width,
      child: Tooltip(
        message: t.playSpeed,
        child: OutlinedButton(
          onPressed: player.nextSpeed,
          style: OutlinedButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size(width, 34),
            visualDensity: VisualDensity.compact,
            foregroundColor: v == 1 ? c.soft : c.primaryText,
            backgroundColor: v == 1 ? null : c.primarySoft,
            side: BorderSide(color: v == 1 ? c.line : c.primary),
          ),
          child: Text(label, textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }
}

/// The Quran page: the reciter reading, which ayah, the controls, and stop.
class PlayerBar extends StatelessWidget {
  final ReciterPlayer player;
  const PlayerBar({super.key, required this.player});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final now = player.now;
    // low: the reciter and the ayah on one line, the controls smaller under it
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 2), // the same on both sides: the play button over the microphone
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.line),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 3))],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 0),
          child: Row(children: [
            Icon(Icons.record_voice_over_rounded, color: c.primary, size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: Text.rich(
                TextSpan(children: [
                  TextSpan(
                      text: reciterOf(player.reciter ?? '').name(Localizations.localeOf(context).languageCode),
                      style: TextStyle(fontWeight: FontWeight.w700, color: c.text)),
                  if (now != null)
                    TextSpan(
                        text: '  ·  ${context.surahName(now.$1)} · ${now.$2 == 0 ? t.basmala : t.ayahN(now.$2)}',
                        style: TextStyle(color: c.soft)),
                ]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12.5),
              ),
            ),
          ]),
        ),
        PlayerControls(player: player, onStop: player.stop, dense: true), // stop as in a lesson, beside the controls
      ]),
    );
  }
}
