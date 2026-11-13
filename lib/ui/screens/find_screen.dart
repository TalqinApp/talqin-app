// Find an ayah by reciting it: the likely places come up as you recite, and once the place is clear the text follows
// you from there (the same recitation goes on, on the follow screen). From the search's microphone it listens at once.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:talqin_tracker/talqin_tracker.dart';

import '../../app.dart' show quranAddress;
import '../../data/settings.dart';
import '../../l10n/app_localizations.dart';
import '../../recite/recitation.dart';
import '../../services.dart';
import '../theme.dart';
import '../errors.dart';
import '../widgets/common.dart';
import '../widgets/fade_in.dart';
import '../widgets/mic_button.dart';

class FindScreen extends StatefulWidget {
  final bool listen; // from the search's microphone: listening at once
  const FindScreen({super.key, this.listen = false});

  @override
  State<FindScreen> createState() => _FindScreenState();
}

class _FindScreenState extends State<FindScreen> {
  late final Recitation r = context.talqin.recitation;
  bool _left = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      r.clear();
      r.mode = Mode.find;
      r.addListener(_onChange);
      if (widget.listen && r.status == Status.idle) r.start(null, Mode.find);
    });
  }

  @override
  void dispose() {
    r.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    if (!mounted || _left) return;
    // found: follow on from there
    if (r.found != null && r.busy) return _follow();
    setState(() {});
  }

  /// Found: the Quran page follows on, in the same recitation (only following: mistakes off).
  void _follow() {
    _left = true;
    r.mode = Mode.follow;
    context.talqin.settings.checkMistakes = false;
    context.go(quranAddress(live: true));
  }

  void _pick(Candidate c) {
    if (r.busy) {
      r.seek(c.w1 + 1);
      _follow();
    } else {
      _left = true;
      context.talqin.settings.checkMistakes = false;
      context.go(quranAddress(word: c.w0));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final listening = r.status == Status.mic;
    final mic = switch (r.status) {
      Status.idle => MicState.idle,
      Status.connecting => MicState.connecting,
      Status.mic => MicState.listening,
      Status.finishing => MicState.finishing,
    };
    final e = r.error;
    final loading = r.loadingModel;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && r.busy) r.stop();
      },
      child: Backdrop(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(title: Text(t.modeFindTitle)),
          body: Column(children: [
            if (loading)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Note(kind: NoteKind.info, icon: Icons.memory_rounded, child: Text(t.loadingModelHint)),
              ),
            if (e != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Note(
                  kind: e is QuietStop ? NoteKind.info : NoteKind.danger, // stopped by itself: not a fault
                  icon: e is QuietStop ? Icons.mic_off_rounded : null,
                  onClose: e is QuietStop ? r.dismissError : null,
                  child: Text(errorText(context, e, Mode.find)),
                ),
              ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: r.candidates.isEmpty
                    ? _Prompt(key: ValueKey(listening), listening: listening)
                    : ListView(
                        key: const ValueKey('cands'),
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10, left: 4, right: 4),
                            child: Text(t.findCandidates, style: TextStyle(color: c.soft, fontSize: 13.5)),
                          ),
                          for (final (i, cand) in r.candidates.indexed)
                            FadeIn(
                              key: ValueKey('${cand.w0}-${cand.w1}'),
                              delay: Duration(milliseconds: 40 * i),
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _CandidateCard(cand: cand, onTap: () => _pick(cand)),
                              ),
                            ),
                        ],
                      ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 12, top: 4),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                MicButton(
                  state: mic,
                  level: r.mic.level,
                  size: 84,
                  tooltip: listening ? t.stop : t.startReciting,
                  onPressed: r.status == Status.idle
                      ? () => r.start(null, Mode.find)
                      : r.status == Status.mic
                          ? r.stop
                          : null,
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Prompt extends StatelessWidget {
  final bool listening;
  const _Prompt({super.key, required this.listening});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 86,
            height: 86,
            decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(28)),
            child: Icon(listening ? Icons.graphic_eq_rounded : Icons.manage_search_rounded, size: 42, color: c.primary),
          ),
          const SizedBox(height: 22),
          Text(listening ? t.findListening : t.findPrompt,
              textAlign: TextAlign.center, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.text, height: 1.6)),
          const SizedBox(height: 8),
          Text(t.modeFindHelp, textAlign: TextAlign.center, style: TextStyle(fontSize: 13.5, color: c.soft, height: 1.7)),
        ]),
      ),
    );
  }
}

class _CandidateCard extends StatelessWidget {
  final Candidate cand;
  final VoidCallback onTap;
  const _CandidateCard({required this.cand, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final q = context.talqin.library.index!.q;
    final end = cand.w1 < cand.w0 + 14 ? cand.w1 : cand.w0 + 14;
    final text = [for (var w = cand.w0; w <= end; w++) q.text[w]].join(' ');
    final where = cand.ayah == 0
        ? t.basmala
        : cand.ayahEnd != cand.ayah
            ? t.ayahRange(cand.ayah, cand.ayahEnd)
            : t.ayahN(cand.ayah);
    return SoftCard(
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
            child: Text('${t.surahName(context.surahName(cand.sura))} · $where',
                style: TextStyle(fontWeight: FontWeight.w700, color: c.primaryText)),
          ),
          Pill(
            background: c.cardHigh,
            foreground: c.soft,
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            child: Text('${(cand.score * 100).round()}%'),
          ),
        ]),
        const SizedBox(height: 4),
        Text(text,
            textDirection: TextDirection.rtl,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontFamily: quranFont, fontSize: 22, height: 2, color: c.quranText)),
      ]),
    );
  }
}
