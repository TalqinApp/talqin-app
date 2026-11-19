// The first-run step that shows following, for real: the reader recites Al-Ikhlas and its words light up as they are
// said (the same recitation as on the Quran page, kept to this surah). Nothing of it is kept: it is let go when the
// step is left.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:talqin_tracker/talqin_tracker.dart' show Marker;

import '../../data/settings.dart';
import '../../l10n/app_localizations.dart';
import '../../recite/recitation.dart';
import '../../services.dart';
import '../errors.dart';
import '../mushaf/words_block.dart';
import '../quran_lines.dart';
import '../theme.dart';
import '../widgets/mic_button.dart';

class FollowDemo extends StatefulWidget {
  final ValueChanged<bool> onHeard; // some words were heard: the step may go on
  const FollowDemo({super.key, required this.onHeard});

  @override
  State<FollowDemo> createState() => FollowDemoState();
}

class FollowDemoState extends State<FollowDemo> {
  late final Services s = context.talqin;
  late final Recitation r = s.recitation;
  late final int from = s.library.index!.startWord(112, 1)!; // its basmala
  late final int to = s.library.index!.startWord(113, 1)! - 1;
  int? _reach; // the furthest word heard
  bool _done = false;

  @override
  void initState() {
    super.initState();
    r.marker.addListener(_moved);
  }

  void _moved() {
    final at = r.marker.value.last;
    if (at == null || at < from || at > to || (_reach != null && at <= _reach!)) return;
    setState(() => _reach = at);
    widget.onHeard(true);
    if (at >= to && !_done) {
      _done = true; // the whole surah: stopped a moment after its last word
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
    await r.start(from, Mode.follow, within: (from, to));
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
            builder: (context, m, _) => QuranLines(
              index: s.library.index!,
              from: from,
              to: to,
              size: 25,
              look: (w, text) {
                final heard = _reach != null && w <= _reach!;
                if (r.busy && w == m.on) return Run(text, TextStyle(color: c.quranText), word: w, fill: c.marker);
                return Run(text, TextStyle(color: heard ? c.primary : c.quranText), word: w);
              },
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: MicButton(
              state: state,
              size: 72,
              tooltip: r.busy ? t.stop : t.startReciting,
              onPressed: state == MicState.idle || state == MicState.listening ? _toggle : null,
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: line == null
                ? null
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
