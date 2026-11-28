// Pro: the reader's saved mistakes (talqin-api mistakes.py): the statistics (mistakes per 100 words, week by week; the
// words and the letters or marks mistaken most), then each mistake, newest first, with what was expected and heard,
// and its clip to hear again. Everything can be deleted.
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../data/subscription.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../plan_ui.dart';
import '../report_sheet.dart';
import '../theme.dart';
import '../widgets/common.dart';

class MistakesScreen extends StatefulWidget {
  const MistakesScreen({super.key});

  /// For the screen pictures: the mistakes and statistics shown instead of the server's (none: the server's).
  @visibleForTesting
  static (List<Map<String, dynamic>>, Map<String, dynamic>)? debugData;

  @override
  State<MistakesScreen> createState() => _MistakesScreenState();
}

class _MistakesScreenState extends State<MistakesScreen> {
  final List<Map<String, dynamic>> _items = [];
  Map<String, dynamic>? _stats;
  bool _more = false, _loading = true, _failed = false;
  int? _fetching; // the clip coming from the server: its button turns a spinner
  final Map<int, Uint8List> _clips = {}; // each clip fetched once: played again at once

  Services? _services; // kept from the first use: never looked up again while closing (dispose)
  Services get s => _services ??= context.talqin;

  bool _soon = true; // mistake detection closed (core's TALQIN_MISTAKES): nothing asked of the server

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _soon = s.library.mistakesSoon;
      s.library.addListener(_opened);
      _load();
    });
  }

  /// Detection opened again while here: the mistakes asked for then.
  void _opened() {
    final soon = s.library.mistakesSoon;
    if (_soon && !soon) {
      _soon = false;
      _load();
    } else {
      _soon = soon;
    }
  }

  @override
  void dispose() {
    _services?.library.removeListener(_opened);
    _services?.recitation.playback.stop();
    super.dispose();
  }

  Future<(int, Object?)> _get(String path) async {
    final token = await s.account.token();
    if (token == null) return (401, null);
    return s.library.api.send('GET', path, token: token);
  }

  Future<void> _load({bool more = false}) async {
    if (!mounted || !s.subscription.has(Feature.voiceHistory) || s.library.mistakesSoon) {
      return setState(() => _loading = false); // not open, or detection closed: only the note that it is coming
    }
    if (MistakesScreen.debugData case (final items, final stats)) {
      _items
        ..clear()
        ..addAll(items);
      _stats = stats;
      return setState(() => _loading = false);
    }
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final before = more && _items.isNotEmpty ? _items.last['id'] as int : 0;
      final (status, json) = await _get('/v1/me/mistakes?before=$before');
      if (status != 200) throw Exception('$status');
      final j = json as Map<String, dynamic>;
      if (!more) _items.clear();
      _items.addAll((j['mistakes'] as List).cast<Map<String, dynamic>>());
      _more = j['more'] == true;
      if (!more && s.subscription.has(Feature.mistakeStats)) {
        final (st, sj) = await _get('/v1/me/mistakes/stats');
        if (st == 200) _stats = sj as Map<String, dynamic>;
      }
    } on Object catch (e) {
      debugPrint('mistakes: $e');
      _failed = true;
    }
    if (mounted) setState(() => _loading = false);
  }

  /// A clip played: fetched first (a spinner meanwhile, it may take a moment), unless it was already.
  Future<void> _play(int id) async {
    if (_fetching == id) return;
    var bytes = _clips[id];
    if (bytes == null) {
      final messenger = ScaffoldMessenger.of(context);
      final failed = AppLocalizations.of(context).mistakesClipFailed;
      setState(() => _fetching = id);
      try {
        final token = await s.account.token();
        bytes = _clips[id] = await s.library.api.bytes('/v1/me/mistakes/$id.flac', token: token);
      } on Object catch (e) {
        debugPrint('mistakes: clip $id: $e');
        if (mounted && _fetching == id) {
          setState(() => _fetching = null);
          messenger.showSnackBar(SnackBar(content: Text(failed)));
        }
        return;
      }
      if (!mounted || _fetching != id) return; // another one tapped meanwhile: that one plays
      setState(() => _fetching = null);
    }
    try {
      await s.recitation.playback.playBytes('mistake-$id', bytes);
    } on Object catch (e) {
      debugPrint('mistakes: clip $id: $e');
    }
  }

  Future<void> _deleteAll() async {
    final t = AppLocalizations.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.mistakesDelete),
        content: Text(t.mistakesDeleteSure),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(MaterialLocalizations.of(context).cancelButtonLabel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t.mistakesDelete)),
        ],
      ),
    );
    if (sure != true) return;
    final token = await s.account.token();
    if (token == null) return;
    try {
      await s.library.api.send('DELETE', '/v1/me/mistakes', token: token);
    } on Object catch (e) {
      debugPrint('mistakes: delete: $e');
    }
    _stats = null;
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final sub = s.subscription;
    final pro = sub.has(Feature.voiceHistory);
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(t.mistakesTitle), actions: [
          if (pro && _items.isNotEmpty)
            IconButton(tooltip: t.mistakesDelete, onPressed: _deleteAll, icon: const Icon(Icons.delete_outline_rounded)),
          const HomeButton(),
        ]),
        body: !pro
            ? LockedPage(icon: Icons.history_rounded, title: t.mistakesTitle, text: t.mistakesLocked)
            : _loading && _items.isEmpty
                ? const Center(child: LoadingDot(size: 12))
                : MoreBelow.list(
                    padding: EdgeInsets.fromLTRB(16, 4, 16, 28 + MediaQuery.paddingOf(context).bottom),
                    children: [
                      // mistake detection closed for now (the models being improved): said at the top
                      if (s.library.mistakesSoon) ...[
                        const SizedBox(height: 8),
                        Note(kind: NoteKind.info, icon: Icons.spellcheck_rounded, child: Text(t.lessonCheckSoon)),
                      ],
                      if (_failed) Note(kind: NoteKind.warn, child: Text(t.errorConnect)),
                      if (_items.isEmpty && !_failed && !s.library.mistakesSoon)
                        Padding(
                          padding: const EdgeInsets.only(top: 40),
                          child: Text(t.mistakesEmpty(90),
                              textAlign: TextAlign.center, style: TextStyle(color: c.soft, fontSize: 14.5, height: 1.7)),
                        ),
                      if (_stats != null && _items.isNotEmpty) ..._statsPart(context, _stats!),
                      if (_items.isNotEmpty) SectionLabel(t.mistakesHistory),
                      for (final m in _items)
                        _Mistake(m: m, loading: _fetching == m['id'], onPlay: () => _play(m['id'] as int)),
                      if (_more)
                        Center(
                          child: TextButton(onPressed: _loading ? null : () => _load(more: true), child: Text(t.mistakesMore)),
                        ),
                    ],
                  ),
      ),
    );
  }

  List<Widget> _statsPart(BuildContext context, Map<String, dynamic> st) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final index = s.library.index!;
    final weeks = (st['weeks'] as List).cast<Map<String, dynamic>>().where((w) => w['per_100_words'] != null).toList();
    final words = (st['words'] as List).cast<Map<String, dynamic>>();
    final letters = (st['letters'] as List).cast<Map<String, dynamic>>();
    final most = weeks.fold<double>(1, (m, w) => (w['per_100_words'] as num).toDouble() > m ? (w['per_100_words'] as num).toDouble() : m);
    return [
      SectionLabel(t.mistakesStats),
      if (weeks.isNotEmpty)
        SoftCard(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.mistakesWeeks, style: TextStyle(fontWeight: FontWeight.w700, color: c.text)),
            const SizedBox(height: 8),
            for (final w in weeks.reversed.take(8))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [
                  SizedBox(
                    width: 92,
                    child: Text(dayText(context, DateTime.parse(w['week'] as String)),
                        style: TextStyle(fontSize: 12.5, color: c.soft)),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                          value: (w['per_100_words'] as num) / most,
                          minHeight: 8,
                          backgroundColor: c.primarySoft,
                          color: c.danger),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(t.mistakesPer100('${w['per_100_words']}'), style: TextStyle(fontSize: 12, color: c.soft)),
                ]),
              ),
          ]),
        ),
      if (words.isNotEmpty) ...[
        const SizedBox(height: 10),
        SoftCard(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.mistakesWords, style: TextStyle(fontWeight: FontWeight.w700, color: c.text)),
            for (final w in words.take(8))
              Row(children: [
                Expanded(
                  child: Text(index.q.text[w['word'] as int],
                      textDirection: TextDirection.rtl,
                      style: TextStyle(fontFamily: quranFont, fontSize: 24, height: 1.9, color: c.quranText)),
                ),
                Text(
                    '${_where(context, w['word'] as int)} · '
                    '${t.mistakesTimes(w['count'] as int)}',
                    style: TextStyle(fontSize: 12.5, color: c.soft)),
              ]),
          ]),
        ),
      ],
      if (letters.isNotEmpty) ...[
        const SizedBox(height: 10),
        SoftCard(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.mistakesLetters, style: TextStyle(fontWeight: FontWeight.w700, color: c.text)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final l in letters)
                Pill(
                  background: c.dangerBg,
                  foreground: c.dangerText,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: Text('${_shown(l['letter'] as String)}  ${l['count']}',
                      textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 18)),
                ),
            ]),
          ]),
        ),
      ],
    ];
  }

  /// A mark alone on the line it sits on (ـَ), a letter as it is.
  static String _shown(String ch) {
    final code = ch.codeUnitAt(0);
    final mark = (code >= 0x064B && code <= 0x065F) || code == 0x0670 || (code >= 0x06D6 && code <= 0x06ED);
    return mark ? 'ـ$ch' : ch;
  }
}

/// One saved mistake: the word, its kind, what was expected and heard, when, and its clip.
class _Mistake extends StatelessWidget {
  final Map<String, dynamic> m;
  final bool loading; // its clip is being fetched
  final VoidCallback onPlay;
  const _Mistake({required this.m, required this.onPlay, this.loading = false});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    final index = s.library.index!;
    final w = m['word'] as int;
    final at = DateTime.tryParse(m['at'] as String? ?? '')?.toLocal();
    // a mistake (red), or unsure (orange: kept too, with the kind it may be)
    final unsure = m['verdict'] == 'unsure';
    final kind = switch (m['verdict']) { 'letter' => t.verdictLetter, 'tashkeel' => t.verdictTashkeel, _ => t.verdictUnsure };
    final when = at == null ? '' : dayText(context, at, time: true);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SoftCard(
        padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(w < index.length ? index.q.text[w] : '',
                    textDirection: TextDirection.rtl,
                    style: TextStyle(fontFamily: quranFont, fontSize: 26, height: 1.8, color: c.quranText)),
                const SizedBox(width: 10),
                Pill(
                    background: unsure ? c.unsureBg : c.dangerBg,
                    foreground: unsure ? c.unsureText : c.dangerText,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    child: Text(kind, style: const TextStyle(fontSize: 12))),
              ]),
              Text.rich( // the words in the Mushaf's font (its marks drawn), and an arrow between
                  TextSpan(children: [
                    TextSpan(text: '${m['expected'] ?? ''}'),
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Icon(Icons.west_rounded, size: 16, color: c.soft), // from the expected to the heard
                      ),
                    ),
                    TextSpan(text: '${m['heard'] ?? ''}'),
                  ]),
                  textDirection: TextDirection.rtl,
                  style: TextStyle(fontFamily: quranFont, fontSize: 20, height: 1.7, color: c.text)),
              Text(
                  '${w < index.length ? '${_where(context, w)} · ' : ''}$when',
                  style: TextStyle(fontSize: 12, color: c.soft)),
              // judged wrong, the reader thinks: reported with its clip (the server has it) and what the judge said
              ReportButton(
                reportKey: 'm:${m['id']}',
                text: w < index.length ? index.q.text[w] : '',
                data: {
                  'word': w,
                  'verdict': m['verdict'],
                  'kind': m['kind'],
                  'expected': m['expected'],
                  'heard': m['heard'],
                  'mistake': m['id'],
                  'details': {
                    'at': m['at'],
                    'source': 'saved',
                    if (w < index.length) 'where': '${index.q.sura[w]}:${index.q.ayah[w]}',
                  },
                },
              ),
            ]),
          ),
          ListenableBuilder(
            listenable: s.recitation.playback,
            builder: (context, _) {
              final playing = s.recitation.playback.key == 'mistake-${m['id']}';
              return IconButton.filledTonal(
                tooltip: t.playWord,
                onPressed: loading ? null : (playing ? s.recitation.playback.stop : onPlay),
                icon: loading
                    ? SizedBox(
                        width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.2, color: c.primary))
                    : Icon(playing ? Icons.stop_rounded : Icons.play_arrow_rounded),
              );
            },
          ),
        ]),
      ),
    );
  }
}

/// Where word [w] is: its surah and ayah, or its surah's basmala (ayah 0).
String _where(BuildContext context, int w) {
  final q = context.talqin.library.index!.q;
  final sura = context.surahName(q.sura[w]);
  return q.ayah[w] == 0 ? '$sura · ${AppLocalizations.of(context).basmala}' : '$sura ${q.ayah[w]}';
}
