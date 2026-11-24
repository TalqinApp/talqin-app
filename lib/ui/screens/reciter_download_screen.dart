// The reciters' audio on the phone, in the listening settings: each reciter with the surahs downloaded and their
// size (and the one downloading, how far); a reciter's page chooses surahs to download (one by one, or all), each
// with its size, then downloads them, the app kept open (the screen on, as the whole Mushaf's download), and deletes
// them. All the reciters' audio can go at once too. Not in a browser (it keeps no files).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/reciters.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/screen_on.dart';
import 'settings_screen.dart' show Group, SettingRow;

/// Megabytes, as the settings say them (a decimal under 10).
String sizeText(AppLocalizations t, num bytes) {
  final mb = bytes / (1024 * 1024);
  return t.settingAudioSize(mb < 10 ? mb.toStringAsFixed(1) : mb.round().toString());
}

/// The group in the listening settings: each reciter, and all the audio at once.
class ReciterDownloads extends StatefulWidget {
  const ReciterDownloads({super.key});

  @override
  State<ReciterDownloads> createState() => _ReciterDownloadsState();
}

class _ReciterDownloadsState extends State<ReciterDownloads> {
  late final AyahAudio audio = context.talqin.audio;
  late Future<Map<String, (Set<int>, int)>> _state = _read();
  late Future<int> _all = audio.size();

  /// Each reciter: the surahs downloaded, and the bytes of its audio on the phone.
  Future<Map<String, (Set<int>, int)>> _read() async {
    final riwayah = context.talqin.settings.riwayah;
    return {
      for (final r in reciters) r.id: (await audio.downloaded(riwayah, r.id), await audio.size(riwayah, r.id)),
    };
  }

  void _again() => setState(() {
        _state = _read();
        _all = audio.size();
      });

  @override
  void initState() {
    super.initState();
    audio.downloading.addListener(_ended);
  }

  @override
  void dispose() {
    audio.downloading.removeListener(_ended);
    super.dispose();
  }

  void _ended() {
    if (audio.downloading.value == null && mounted) _again(); // a download ended: what is on the phone now
  }

  Future<void> _clearAll() async {
    final t = AppLocalizations.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.settingAudioClearTitle),
        content: Text(t.settingAudioClearBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t.settingAudioClear)),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    await audio.clear();
    if (mounted) _again();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final lang = Localizations.localeOf(context).languageCode;
    return ValueListenableBuilder<ReciterDownload?>(
      valueListenable: audio.downloading,
      builder: (context, job, _) => FutureBuilder<Map<String, (Set<int>, int)>>(
        future: _state,
        builder: (context, got) => Group(t.sectionDownloads, [
          for (final r in reciters)
            SettingRow(
              icon: job?.reciter == r.id ? Icons.downloading_rounded : Icons.download_for_offline_outlined,
              title: r.name(lang),
              subtitle: job?.reciter == r.id
                  ? t.reciterDownloadingNow(
                      job!.sura == null ? '' : context.surahName(job.sura!), job.surasDone, job.suras)
                  : _onPhone(t, got.data?[r.id]),
              onTap: () async {
                await context.push('/settings/listening/download/${r.id}');
                if (mounted) _again();
              },
            ),
          FutureBuilder<int>(
            future: _all,
            builder: (context, all) => SettingRow(
              icon: Icons.download_done_rounded,
              title: t.settingAudio,
              subtitle: all.hasData ? sizeText(t, all.data!) : t.settingAudioHelp,
              trailing: TextButton(
                onPressed: (all.data ?? 0) > 0 && job == null ? _clearAll : null,
                style: TextButton.styleFrom(foregroundColor: c.dangerText),
                child: Text(t.settingAudioClear),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  String _onPhone(AppLocalizations t, (Set<int>, int)? r) {
    if (r == null) return '';
    final (suras, bytes) = r;
    if (suras.isEmpty && bytes == 0) return t.reciterNotDownloaded;
    return [if (suras.isNotEmpty) t.reciterSurahsOnPhone(suras.length), sizeText(t, bytes)].join(' · ');
  }
}

/// A reciter's surahs to download: each with its size (or downloaded), chosen one by one or all, then downloaded with
/// the app kept open; and the reciter's audio deleted.
class ReciterDownloadScreen extends StatefulWidget {
  final String reciter;
  const ReciterDownloadScreen({super.key, required this.reciter});

  @override
  State<ReciterDownloadScreen> createState() => _ReciterDownloadScreenState();
}

class _ReciterDownloadScreenState extends State<ReciterDownloadScreen> {
  late final Services s = context.talqin;
  late final AyahAudio audio = s.audio;
  late final String riwayah = s.settings.riwayah;
  Map<int, Map<int, double>>? _index; // surah -> ayah -> seconds (null: not to be had now)
  bool _read = false;
  Set<int> _downloaded = {};
  int _bytes = 0;
  final Set<int> _chosen = {};

  @override
  void initState() {
    super.initState();
    _load();
    audio.downloading.addListener(_changed);
  }

  @override
  void dispose() {
    audio.downloading.removeListener(_changed);
    super.dispose();
  }

  Future<void> _load() async {
    final index = await audio.index(riwayah, widget.reciter);
    final downloaded = await audio.downloaded(riwayah, widget.reciter);
    final bytes = await audio.size(riwayah, widget.reciter);
    if (!mounted) return;
    setState(() {
      _index = index;
      _read = true;
      _downloaded = downloaded;
      _bytes = bytes;
      _chosen.removeAll(downloaded);
    });
  }

  void _changed() {
    if (!mounted) return;
    final job = audio.downloading.value;
    // a surah done: shown downloaded at once; the download ended: everything read again
    if (job == null) {
      _load();
      return;
    }
    if (job.reciter == widget.reciter) setState(() {});
  }

  /// A surah's size, from its seconds on the server.
  int _sizeOf(int sura) =>
      ((_index?[sura]?.values.fold<double>(0, (a, b) => a + b) ?? 0) * audioBytesPerSecond).round();

  List<int> get _canChoose => [
        for (var sura = 1; sura <= 114; sura++)
          if (_index?[sura] != null && !_downloaded.contains(sura)) sura
      ];

  Future<void> _download() async {
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final suras = _chosen.toList()..sort();
    final size = sizeText(t, suras.fold<int>(0, (n, s) => n + _sizeOf(s)));
    final go = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.download_rounded),
        title: Text(t.reciterDownloadAskTitle),
        content: Text(t.reciterDownloadAskBody(size)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t.reciterDownloadGo)),
        ],
      ),
    );
    if (go != true || !mounted) return;
    setState(_chosen.clear);
    try {
      // the screen kept on while it goes on, as the whole Mushaf's download (here or not: it goes on)
      if (await keepScreenOnWhile(audio.download(riwayah, widget.reciter, suras))) {
        messenger.showSnackBar(SnackBar(content: Text(t.reciterDownloadDone)));
      }
    } on Object catch (e) {
      debugPrint('audio: download: $e');
      messenger.showSnackBar(SnackBar(content: Text(t.reciterDownloadFailed)));
    }
  }

  Future<void> _delete() async {
    final t = AppLocalizations.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.reciterDelete),
        content: Text(t.reciterDeleteBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t.settingAudioClear)),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    await audio.clear(riwayah, widget.reciter);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final lang = Localizations.localeOf(context).languageCode;
    final reciter = reciterOf(widget.reciter);
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(t.reciterDownloadTitle(reciter.shortName(lang))), actions: const [HomeButton()]),
        body: ValueListenableBuilder<ReciterDownload?>(
          valueListenable: audio.downloading,
          builder: (context, job, _) {
            final mine = job?.reciter == widget.reciter, other = job != null && !mine;
            final can = _canChoose;
            final chosenBytes = _chosen.fold<int>(0, (n, s) => n + _sizeOf(s));
            return Column(children: [
              Expanded(
                child: CustomScrollView(slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    sliver: SliverList.list(children: [
                      Text(t.reciterDownloadHelp, style: TextStyle(fontSize: 13.5, color: c.soft, height: 1.6)),
                      const SizedBox(height: 10),
                      SoftCard(
                        padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          Row(children: [
                            Icon(mine ? Icons.downloading_rounded : Icons.download_done_rounded, color: c.primary),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                mine
                                    ? t.reciterDownloadingNow(
                                        job!.sura == null ? '' : context.surahName(job.sura!), job.surasDone, job.suras)
                                    : [
                                        t.reciterSurahsOnPhone(_downloaded.length),
                                        sizeText(t, _bytes),
                                      ].join(' · '),
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.text),
                              ),
                            ),
                            if (mine) TextButton(onPressed: audio.stopDownload, child: Text(t.mushafDownloadStop)),
                          ]),
                          if (mine) ...[
                            const SizedBox(height: 10),
                            LinearProgressIndicator(value: job!.share, borderRadius: BorderRadius.circular(9)),
                          ],
                          // its audio on the phone: deleted here
                          if (_bytes > 0 && job == null)
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: TextButton.icon(
                                onPressed: _delete,
                                style: TextButton.styleFrom(
                                    foregroundColor: c.dangerText, padding: const EdgeInsets.symmetric(horizontal: 4)),
                                icon: const Icon(Icons.delete_outline_rounded, size: 20),
                                label: Text(t.reciterDelete),
                              ),
                            ),
                        ]),
                      ),
                      if (other) ...[
                        const SizedBox(height: 10),
                        Note(kind: NoteKind.info, child: Text(t.reciterDownloadBusy)),
                      ],
                      if (_read && _index == null) ...[
                        // its list of files could not be had (no internet): once more on a tap
                        const SizedBox(height: 10),
                        Note(kind: NoteKind.warn, child: Text(t.reciterNotForDownload)),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton.icon(
                            onPressed: () {
                              setState(() => _read = false);
                              _load();
                            },
                            icon: const Icon(Icons.refresh_rounded),
                            label: Text(t.retry),
                          ),
                        ),
                      ],
                      if (can.isNotEmpty && job == null)
                        CheckboxListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                          controlAffinity: ListTileControlAffinity.trailing,
                          tristate: true,
                          value: _chosen.isEmpty ? false : (_chosen.length == can.length ? true : null),
                          onChanged: (_) => setState(() {
                            if (_chosen.length == can.length) {
                              _chosen.clear();
                            } else {
                              _chosen.addAll(can);
                            }
                          }),
                          title: Text(t.reciterSelectAll, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(sizeText(t, can.fold<int>(0, (n, s) => n + _sizeOf(s)))),
                        ),
                    ]),
                  ),
                  if (_index != null)
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      sliver: SliverList.builder(
                        itemCount: 114,
                        itemBuilder: (context, i) => _SurahRow(
                          sura: i + 1,
                          size: sizeText(t, _sizeOf(i + 1)),
                          downloaded: _downloaded.contains(i + 1),
                          busy: mine && job!.sura == i + 1,
                          chosen: _chosen.contains(i + 1),
                          onChanged: job != null || _index![i + 1] == null
                              ? null
                              : (on) => setState(() => on ? _chosen.add(i + 1) : _chosen.remove(i + 1)),
                        ),
                      ),
                    ),
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),
                ]),
              ),
              if (_chosen.isNotEmpty && job == null)
                Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 12 + MediaQuery.paddingOf(context).bottom),
                  child: SizedBox(
                    height: 52,
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _download,
                      icon: const Icon(Icons.download_rounded),
                      label: Text(t.reciterDownloadSelected(sizeText(t, chosenBytes))),
                    ),
                  ),
                ),
            ]);
          },
        ),
      ),
    );
  }
}

/// A surah: its number and name, its size (or downloaded), and its box.
class _SurahRow extends StatelessWidget {
  final int sura;
  final String size;
  final bool downloaded, busy, chosen;
  final ValueChanged<bool>? onChanged;
  const _SurahRow(
      {required this.sura,
      required this.size,
      required this.downloaded,
      required this.busy,
      required this.chosen,
      required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: downloaded || onChanged == null ? null : () => onChanged!(!chosen),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Row(children: [
          NumberBadge(sura, size: 38),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(context.surahName(sura), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text)),
              Text(downloaded ? t.reciterDownloaded : size,
                  style: TextStyle(fontSize: 12.5, color: downloaded ? c.primaryText : c.soft)),
            ]),
          ),
          if (busy)
            const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.4))
          else if (downloaded)
            Padding(padding: const EdgeInsets.all(12), child: Icon(Icons.check_circle_rounded, color: c.primary))
          else
            Checkbox(value: chosen, onChanged: onChanged == null ? null : (v) => onChanged!(v ?? false)),
        ]),
      ),
    );
  }
}
