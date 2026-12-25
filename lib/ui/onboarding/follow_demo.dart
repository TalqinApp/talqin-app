// The first-run step that shows following, for real: the reader recites Al-Ahzab 56 (إن الله وملائكته يصلون على
// النبي) and the marker goes with them, as on the Quran page (its box on the word, a light box behind the ayah; the
// same recitation, kept to this ayah, the isti'adha or a basmala before it allowed). Nothing of it is kept: it is let
// go when the step is left.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:talqin_tracker/talqin_tracker.dart' show Marker;

import '../../data/settings.dart';
import '../../l10n/app_localizations.dart';
import '../../recite/recitation.dart';
import '../../services.dart';
import '../errors.dart';
import '../mushaf/mushaf_page.dart' show markerWord;
import '../quran_lines.dart';
import '../theme.dart';
import '../widgets/mic_button.dart';
import '../../data/mushafs.dart' show MushafKind;
import '../mushaf/strip.dart';

class FollowDemo extends StatefulWidget {
  final ValueChanged<bool> onHeard; // some words were heard: the step may go on
  const FollowDemo({super.key, required this.onHeard});

  @override
  State<FollowDemo> createState() => FollowDemoState();
}

class FollowDemoState extends State<FollowDemo> {
  late final Services s = context.talqin;
  late final Recitation r = s.recitation;
  late final int start = s.library.index!.firstWord(33, 56)!;
  late final int from = start; // what is shown
  late final int to = s.library.index!.firstWord(33, 57)! - 1;
  int? _reach; // the furthest word heard
  bool _done = false;

  @override
  void initState() {
    super.initState();
    r.marker.addListener(_moved);
  }

  void _moved() {
    final at = r.marker.value.last;
    if (at == null || at < start || at > to || (_reach != null && at <= _reach!)) return;
    setState(() => _reach = at);
    widget.onHeard(true);
    if (at >= to && !_done) {
      _done = true; // the whole ayah: stopped a moment after its last word
      Timer(const Duration(milliseconds: 900), () {
        if (mounted && r.busy) r.stop();
      });
    }
  }

  /// Stops the recitation (on leaving the step); what it heard is let go.
  Future<void> leave() async {
    if (r.busy) await r.stop();
    r.clear();
  }

  Future<void> _toggle() async {
    if (r.busy) return r.stop();
    r.clear();
    setState(() {
      _reach = null;
      _done = false;
    });
    await r.start(start, Mode.follow, within: (start, to), at: RecitedAt.demo); // the first-run demo
  }

  @override
  void dispose() {
    r.marker.removeListener(_moved);
    if (r.busy) unawaited(r.stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return ListenableBuilder(
      listenable: r,
      builder: (context, _) {
        final state = switch (r.status) {
          Status.idle => MicState.idle,
          Status.connecting => MicState.connecting,
          Status.mic => MicState.listening,
          Status.finishing => MicState.finishing,
        };
        final String? line = r.error != null
            ? errorText(context, r.error!, Mode.follow)
            : _done
                ? t.demoFollowDone
                : r.loadingModel || r.status == Status.connecting
                    ? t.demoFollowReady
                    : null;
        return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(t.demoFollowPrompt, textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: c.soft)),
          const SizedBox(height: 14),
          ValueListenableBuilder<Marker>(
            valueListenable: r.marker,
            builder: (context, m, _) {
              final at = r.busy && !(m.before && m.next == null) ? markerWord(m, Mode.follow) : null;
              // the Mushaf the reader chose: the Warsh 6236 one's lines, or the text Mushaf's
              if (s.mushafs.chosen != MushafKind.font) {
                final light = TalqinColors.light;
                return ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: QuranStrip(
                      from: from, to: to, tints: at == null ? const {} : {at: m.next != null ? light.markerSoft : light.marker}),
                );
              }
              return QuranLines(
                  index: s.library.index!, from: from, to: to, size: 25, marker: at, guess: m.next != null);
            },
          ),
          const SizedBox(height: 16),
          Center(
            child: MicButton(
              state: state,
              size: 72,
              tooltip: r.busy ? t.stop : t.startReciting,
              onPressed: state == MicState.idle || state == MicState.listening ? _toggle : null,
              progress: r.modelProgress,
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: line == null
                // nothing else to say: to recite clearly, so it is heard well
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.record_voice_over_rounded, size: 17, color: c.soft),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(t.demoFollowClear,
                              textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: c.soft, height: 1.5)),
                        ),
                      ]),
                    ),
                  )
                : Center(
                    child: Text(line,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: r.error != null ? c.warnText : c.primaryText,
                            height: 1.5)),
                  ),
          ),
        ]);
      },
    );
  }
}
