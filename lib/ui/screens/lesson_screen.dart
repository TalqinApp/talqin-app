// A lesson of a memorization plan, or a review. Listen to the reciter (so many times); repeat with the text showing
// (each pass the tracker hears to the last word counts, and following starts again from the first); then recite from
// memory with the text hidden: the words show as they are heard, and a word tapped shows at the cost of a star. A
// review is the last step alone. Done: the stars and the points, and the next review planned.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/plans.dart';
import '../../data/reciters.dart';
import '../../data/settings.dart';
import '../../l10n/app_localizations.dart';
import '../../recite/haptics.dart';
import '../../recite/listen.dart';
import '../../recite/recitation.dart';
import '../../services.dart';
import '../badges.dart';
import '../errors.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/lesson_text.dart';
import '../widgets/mic_button.dart';

enum _Step { listen, repeat, recite }

/// A lesson's name: An-Naba, ayahs 1–5.
String lessonTitle(BuildContext context, Lesson l) {
  final t = AppLocalizations.of(context);
  final name = context.surahName(l.sura);
  return l.from == l.to ? t.lessonAyah(name, l.from) : t.lessonAyahs(name, l.from, l.to);
}

class LessonScreen extends StatefulWidget {
  final String planId;
  final int? review; // the lesson to review (else the plan's next lesson)
  const LessonScreen({super.key, required this.planId, this.review});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> with WidgetsBindingObserver {
  late final Services s = context.talqin;
  late final Plan? _plan = s.plans.byId(widget.planId);
  late final Lesson? _lesson = _plan == null
      ? null
      : (widget.review != null && widget.review! < _plan.lessons.length ? _plan.lessons[widget.review!] : _plan.current);
  late final (int, int) _words = lessonWords(s.library.index!, _lesson!);
  bool _passCounted = false; // repeating: this pass reached the end (until following starts again from the top)
  int _reach = -1; // reciting from memory: the furthest word heard
  final Set<int> _peeked = {};
  bool _done = false;
  bool _mine = false; // this page started the recitation (another page may have one going as this one closes)

  Recitation get _r => s.recitation;
  ReciterPlayer get _player => s.player;
  int get _first => _words.$1;
  int get _last => _words.$2;

  _Step get _step {
    final p = _plan!;
    if (widget.review != null) return _Step.recite;
    if (p.listened < p.listens) return _Step.listen;
    if (p.repeated < p.repeats) return _Step.repeat;
    return _Step.recite;
  }

  int get _stars => max(0, 3 - _peeked.length);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (_lesson == null) return;
    _r.marker.addListener(_onMarker);
    _r.addListener(_onRecitation);
    _player.addListener(_redraw);
    _player.word.addListener(_redraw); // the word the reciter reads
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _r.marker.removeListener(_onMarker);
    _r.removeListener(_onRecitation);
    if (_mine && _r.status == Status.mic) _r.stop();
    _player.removeListener(_redraw);
    _player.word.removeListener(_redraw);
    if (_player.active) _player.stop();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      if (_mine && _r.status == Status.mic) _r.stop();
      _player.pause();
    }
  }

  void _redraw() {
    if (mounted) setState(() {});
  }

  void _onRecitation() => _redraw();

  /// Where the reciter is: a pass counted (repeating), words shown (reciting from memory), the lesson done.
  void _onMarker() {
    final m = _r.marker.value;
    if (!_mine || _r.status != Status.mic || _done || m.current == null || m.before) {
      if (m.before) _passCounted = false; // following starts again from the top
      return;
    }
    final at = m.current!;
    switch (_step) {
      case _Step.repeat:
        if (at >= _last && !_passCounted && at <= _last + 3) {
          _passCounted = true;
          _repeated();
        }
      case _Step.recite:
        if (at >= _first && at > _reach) {
          setState(() => _reach = min(at, _last));
          if (_reach >= _last) _finish();
        }
      case _Step.listen:
        break;
    }
  }

  /// One more pass with the text (heard to the end, or counted by hand).
  Future<void> _repeated() async {
    final p = _plan!;
    if (s.settings.haptics) buzz(Buzz.medium);
    await s.plans.repeated(p);
    if (!mounted) return;
    if (p.repeated >= p.repeats) {
      if (_r.status == Status.mic) await _r.stop(); // next: from memory, a recitation of its own
    } else if (_r.status == Status.mic) {
      _r.seek(_first); // again from the first word
    }
    _redraw();
  }

  Future<void> _mic() async {
    if (_r.status == Status.mic) return _r.stop();
    if (_r.status != Status.idle) return;
    await _player.stop();
    _passCounted = false;
    if (_step == _Step.recite) {
      _reach = _first - 1;
    }
    _mine = true;
    await _r.start(_first, Mode.follow);
    _redraw();
  }

  Future<void> _listen() async {
    final p = _plan!, l = _lesson!;
    if (_player.playing) return _player.paused ? _player.resume() : _player.pause();
    if (_r.status == Status.mic) await _r.stop();
    final index = s.library.index!;
    await _player.play(
      index: index,
      riwayah: s.library.riwayah,
      reciter: p.reciter,
      ayahs: [
        if (l.from == 1 && index.firstWord(l.sura, 0) != null) (l.sura, 0),
        for (var a = l.from; a <= l.to; a++) (l.sura, a),
      ],
      times: max(1, p.listens - p.listened),
      onRound: () => s.plans.listened(p).then((_) => _redraw()),
    );
  }

  Future<void> _skip() async {
    await _player.stop();
    if (_r.status == Status.mic) await _r.stop();
    await s.plans.skipSteps(_plan!);
    _redraw();
  }

  Future<void> _finish() async {
    if (_done) return;
    _done = true;
    if (_r.status == Status.mic) _r.stop();
    if (s.settings.haptics) buzz(Buzz.heavy);
    final t = AppLocalizations.of(context);
    final title = lessonTitle(context, _lesson!);
    final index = s.library.index!;
    final stats = s.activity.stats(index, s.library.riwayah);
    final before = s.plans.points(stats);
    final badges = widget.review != null
        ? await s.plans.reviewed(_plan!, _lesson, _stars, index: index, stats: stats)
        : await s.plans.learned(_plan!, _lesson, _stars, index: index, stats: stats);
    if (!mounted) return;
    await celebrate(context,
        title: widget.review != null ? t.reviewDone(title) : t.lessonDone(title),
        stars: _stars,
        points: s.plans.points(stats) - before,
        badges: badges,
        note: t.lessonNoMistakes); // it only follows, for now
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final p = _plan, l = _lesson;
    if (p == null || l == null) {
      return Backdrop(child: Scaffold(backgroundColor: Colors.transparent, appBar: AppBar()));
    }
    final index = s.library.index!;
    final step = _step;
    final marker = _r.marker.value;
    final heardTo =
        _mine && _r.status == Status.mic && marker.current != null && !marker.before ? marker.current! : _first - 1;
    WordLook look(int w) => switch (step) {
          _Step.listen => WordLook.plain,
          _Step.repeat => w <= heardTo ? WordLook.heard : WordLook.plain,
          _Step.recite => _peeked.contains(w) ? WordLook.peeked : (w <= _reach ? WordLook.heard : WordLook.hidden),
        };
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.review != null ? t.reviewTitle : t.planLesson(l.index + 1)),
            Text(lessonTitle(context, l), style: TextStyle(fontSize: 13, color: c.soft, fontWeight: FontWeight.w400)),
          ]),
        ),
        body: Column(children: [
          if (widget.review == null) _Steps(step: step, plan: p),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              children: [
                SoftCard(
                  padding: const EdgeInsets.fromLTRB(12, 18, 12, 18),
                  child: LessonText(
                    index: index,
                    lesson: l,
                    look: look,
                    reading: step == _Step.listen && _player.now?.$1 == l.sura ? _player.word.value : null,
                    onTap: step == _Step.recite
                        ? (w) {
                            setState(() => _peeked.add(w));
                            if (s.settings.haptics) buzz(Buzz.light);
                          }
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                    switch (step) {
                      _Step.listen => t.listenHint(reciterOf(p.reciter).name(Localizations.localeOf(context).languageCode)),
                      _Step.repeat => t.repeatHint,
                      _Step.recite => t.reciteHint,
                    },
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: c.soft, height: 1.6)),
                if (step == _Step.recite) ...[
                  // reciting from memory (a lesson or a review): only followed, mistakes are not found yet
                  const SizedBox(height: 12),
                  Note(kind: NoteKind.info, child: Text(t.lessonNoMistakes)),
                ],
                if (step == _Step.listen && _player.error != null) ...[
                  const SizedBox(height: 12),
                  Note(kind: NoteKind.warn, child: Text(t.audioUnavailable)),
                ],
                if (_r.error != null && step != _Step.listen) ...[
                  const SizedBox(height: 12),
                  Note(kind: NoteKind.danger, child: Text(errorText(context, _r.error!, Mode.follow))),
                ],
              ],
            ),
          ),
          _Dock(
            step: step,
            plan: p,
            review: widget.review != null,
            player: _player,
            recitation: _r,
            stars: _stars,
            onListen: _listen,
            onMic: _mic,
            onCount: _repeated,
            onSkip: _skip,
          ),
        ]),
      ),
    );
  }
}

/// The three steps, the current one in green, with how far each has come.
class _Steps extends StatelessWidget {
  final _Step step;
  final Plan plan;
  const _Steps({required this.step, required this.plan});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    Widget one(_Step s, IconData icon, String name, String? count) {
      final now = s == step, past = s.index < step.index;
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
          decoration: BoxDecoration(
            color: now ? c.primarySoft : null,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: now ? c.primary : c.line),
          ),
          child: Column(children: [
            Icon(past ? Icons.check_circle_rounded : icon, size: 20, color: now || past ? c.primary : c.faint),
            const SizedBox(height: 2),
            Text(name, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: now ? c.primaryText : c.soft)),
            if (count != null)
              Text(count, textDirection: TextDirection.ltr, style: TextStyle(fontSize: 11.5, color: c.soft)),
          ]),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Row(children: [
        one(_Step.listen, Icons.headphones_rounded, t.stepListen, '${min(plan.listened, plan.listens)}/${plan.listens}'),
        const SizedBox(width: 8),
        one(_Step.repeat, Icons.record_voice_over_rounded, t.stepRepeat, '${min(plan.repeated, plan.repeats)}/${plan.repeats}'),
        const SizedBox(width: 8),
        one(_Step.recite, Icons.visibility_off_rounded, t.stepRecite, null),
      ]),
    );
  }
}

/// The step's controls: play (listening), the microphone with the passes (repeating) or the stars (from memory).
class _Dock extends StatelessWidget {
  final _Step step;
  final Plan plan;
  final bool review;
  final ReciterPlayer player;
  final Recitation recitation;
  final int stars;
  final VoidCallback onListen, onMic, onCount, onSkip;

  const _Dock({
    required this.step,
    required this.plan,
    required this.review,
    required this.player,
    required this.recitation,
    required this.stars,
    required this.onListen,
    required this.onMic,
    required this.onCount,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final r = recitation;
    final Widget main;
    if (step == _Step.listen) {
      main = SizedBox.square(
        dimension: 64,
        child: FilledButton(
          style: FilledButton.styleFrom(shape: const CircleBorder(), padding: EdgeInsets.zero),
          onPressed: onListen,
          child: player.loading
              ? const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
              : Icon(player.playing && !player.paused ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 34),
        ),
      );
    } else {
      main = MicButton(
        state: switch (r.status) {
          Status.idle => MicState.idle,
          Status.connecting => MicState.connecting,
          Status.mic => MicState.listening,
          Status.finishing => MicState.finishing,
        },
        level: r.mic.level,
        size: 64,
        tooltip: r.status == Status.mic ? t.stop : t.startReciting,
        onPressed: r.status == Status.idle || r.status == Status.mic ? onMic : null,
      );
    }
    final Widget start = switch (step) {
      _Step.listen || _Step.repeat => review
          ? const SizedBox.shrink()
          : TextButton(onPressed: onSkip, child: Text(t.skipSteps, style: TextStyle(color: c.soft))),
      _Step.recite => Row(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < 3; i++)
            Icon(i < stars ? Icons.star_rounded : Icons.star_outline_rounded, size: 22, color: i < stars ? Palette.amber400 : c.faint),
        ]),
    };
    final Widget end = switch (step) {
      _Step.listen => Text('${t.stepListen} ${min(plan.listened, plan.listens)}/${plan.listens}',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.text)),
      _Step.repeat => Row(mainAxisSize: MainAxisSize.min, children: [
          Text('${min(plan.repeated, plan.repeats)}/${plan.repeats}',
              textDirection: TextDirection.ltr, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text)),
          const SizedBox(width: 6),
          IconButton.filledTonal(onPressed: onCount, tooltip: t.countPass, icon: const Icon(Icons.exposure_plus_1_rounded)),
        ]),
      _Step.recite => Text(t.peekCost, textAlign: TextAlign.end, style: TextStyle(fontSize: 11.5, color: c.faint, height: 1.4)),
    };
    return Container(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: c.line)),
      ),
      padding: EdgeInsets.fromLTRB(14, 10, 14, 10 + MediaQuery.paddingOf(context).bottom),
      child: Row(children: [
        Expanded(child: Align(alignment: AlignmentDirectional.centerStart, child: start)),
        main,
        Expanded(child: Align(alignment: AlignmentDirectional.centerEnd, child: end)),
      ]),
    );
  }
}
