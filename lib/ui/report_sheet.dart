// Reporting a verdict: a word the reader thinks was judged wrong (a mistake that was none, or a
// mistake judged correct), why (from a list), and a note; the phrase it was said in goes with it, with every word said
// in it and when, and all the judge said of the word (talqin-api reports.py), so the team can listen and see. Once per
// word: the button turns while it is sent (closing the sheet does not stop it; opened again, it is still turning) and
// says "reported" after. Another word of a phrase already sent does not send its sound again: it points to it.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../data/settings.dart' show appVersion;
import '../l10n/app_localizations.dart';
import '../services.dart';
import 'theme.dart';
import 'widgets/sheet.dart';
import 'widgets/alert.dart';
import 'mushaf/strip.dart';

const _reasons = ['heard_wrong', 'waqf', 'another_way', 'wrong_word', 'noise', 'other'];
const _reasonsCorrect = ['missed', 'wrong_word', 'other']; // a word judged correct

String reasonText(AppLocalizations t, String r) => switch (r) {
      'heard_wrong' => t.reportHeardWrong,
      'waqf' => t.reportWaqf,
      'another_way' => t.reportAnotherWay,
      'wrong_word' => t.reportWrongWord,
      'noise' => t.reportNoise,
      'missed' => t.reportMissed,
      _ => t.reportOther,
    };

/// A recitation's word reported with its sound: the stretch [a]..[b] of [recitation] (seconds) around the word
/// [t0]..[t1]; [sound]: the WAV of a stretch; [words]: the words said in a stretch, with their times in it.
class ReportClip {
  final String recitation;
  final double a, b, t0, t1;
  final Uint8List Function(double a, double b) sound;
  final List<Map<String, Object?>> Function(double a, double b) words;
  const ReportClip(
      {required this.recitation,
      required this.a,
      required this.b,
      required this.t0,
      required this.t1,
      required this.sound,
      required this.words});
}

/// The reports being sent now (their keys): their buttons turn until each is done, wherever they are shown again.
final reportsSending = ValueNotifier<Set<String>>(const {});

/// The phrases sent with a report while the app runs, by recitation: the stretch, and the report its sound is kept
/// with (null once known: not kept). A word inside one of them points to that report rather than sending it again.
final _sent = <String, List<({double a, double b, Future<int?> id})>>{};

/// A report sent (or still being sent: waited for) whose sound holds [c]'s word: its stretch and id.
Future<({double a, double b, int id})?> _sameSound(ReportClip c) async {
  for (final x in [...?_sent[c.recitation]]) {
    if (x.a > c.t0 || x.b < c.t1) continue;
    final id = await x.id;
    if (id != null) return (a: x.a, b: x.b, id: id);
  }
  return null;
}

/// Sends a report's data (JSON) and sound (a WAV, or none): the server's status and answer.
typedef ReportUpload = Future<(int, Object?)> Function(Map<String, Object?> data, Uint8List sound);

/// Sends report [key] ([data]: all but its sound; [clip]: where its sound is), once: while it is being sent, another
/// call for it does nothing (false). Its phrase's sound goes with it, unless a report sent before holds the word:
/// then it points to that one's (audio_of), or sends its own if the server no longer has it. True once the server has
/// it (or had it already).
Future<bool> sendReport(String key, Map<String, Object?> data, ReportClip? clip, ReportUpload upload) async {
  if (reportsSending.value.contains(key)) return false;
  reportsSending.value = {...reportsSending.value, key};
  try {
    final same = clip == null ? null : await _sameSound(clip);
    var status = await _post(data, clip, same, upload);
    if (status == 409 && same != null) status = await _post(data, clip, null, upload); // that sound is gone: its own
    return status == 200;
  } on Object {
    return false;
  } finally {
    reportsSending.value = {...reportsSending.value}..remove(key);
  }
}

/// One try: with the sound of the word's phrase, or pointing to [same]'s sound (which holds the word).
Future<int> _post(Map<String, Object?> data, ReportClip? c, ({double a, double b, int id})? same, ReportUpload upload) async {
  final details = <String, Object?>{...(data['details'] as Map? ?? const {}).cast<String, Object?>()};
  var sound = Uint8List(0);
  Completer<int?>? mine; // this report's sound, for the other words of its phrase
  if (c != null) {
    final a = same?.a ?? c.a, b = same?.b ?? c.b;
    details['clip'] = [a, b]; // the sound: this stretch of the recitation (seconds)
    details['word_at'] = double.parse((c.t0 - a).toStringAsFixed(2)); // where the word starts in it
    details['words'] = c.words(a, b); // every word said in it, with its times in it
    if (same == null) {
      sound = c.sound(a, b);
      mine = Completer<int?>();
      (_sent[c.recitation] ??= []).add((a: a, b: b, id: mine.future));
    }
  }
  int? kept;
  try {
    final (status, body) = await upload({...data, 'details': details, if (same != null) 'audio_of': same.id}, sound);
    if (status == 200 && body is Map && body['audio'] == true && body['id'] is int) kept = body['id'] as int;
    return status;
  } finally {
    mine?.complete(kept);
  }
}

/// The report's button: "report this verdict", turning while it is sent, "reported" once sent. [reportKey]: the
/// word's (`recitation:word`, or `m:id` for a saved mistake); [data]: what the judge said of it (word, verdict, kind,
/// expected, heard, conf, details, and session or mistake); [clip]: its sound (none for a saved mistake: the server
/// has its clip); [correct]: the word was judged correct.
class ReportButton extends StatelessWidget {
  final String reportKey, text;
  final Map<String, Object?> data;
  final ReportClip? clip;
  final bool correct;
  const ReportButton(
      {super.key, required this.reportKey, required this.text, required this.data, this.clip, this.correct = false});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    return ListenableBuilder(
      listenable: Listenable.merge([s.settings, reportsSending]),
      builder: (context, _) {
        final done = s.settings.reported.contains(reportKey);
        final sending = !done && reportsSending.value.contains(reportKey);
        return TextButton.icon(
          onPressed: done || sending ? null : () => _report(context),
          icon: sending
              ? SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2, color: c.soft))
              : Icon(done ? Icons.check_rounded : Icons.flag_outlined, size: 18),
          label: Text(done ? t.reportDone : (sending ? t.reportSending : t.reportThis)),
          style: TextButton.styleFrom(foregroundColor: c.soft, disabledForegroundColor: c.soft),
        );
      },
    );
  }

  Future<void> _report(BuildContext context) async {
    final t = AppLocalizations.of(context);
    final s = context.talqin;
    if (reportsSending.value.contains(reportKey)) return;
    final picked = await showSheet<(String, String)>(context,
        builder: (_) => _ReportForm(
            text: text, word: data['word'] is int ? data['word'] as int : null, reasons: correct ? _reasonsCorrect : _reasons));
    // sent meanwhile (the form opened twice): not again
    if (picked == null || reportsSending.value.contains(reportKey) || s.settings.reported.contains(reportKey)) return;
    final details = {...(data['details'] as Map? ?? const {}), 'app': appVersion};
    final ok = await sendReport(
        reportKey,
        {...data, 'reason': picked.$1, 'note': picked.$2, 'riwayah': s.library.riwayah, 'details': details},
        clip, (d, sound) async {
      final token = await s.account.token();
      if (token == null) return (401, null);
      return s.library.api.upload('POST', '/v1/me/reports',
          fields: {'data': jsonEncode(d)}, fileField: 'audio', bytes: sound, filename: 'word.wav', token: token);
    });
    if (ok) s.settings.addReported(reportKey);
    showAlert(ok ? t.reportThanks : t.errorConnect);
  }
}

/// Why, from the list, and a note: (reason, note), or null.
class _ReportForm extends StatefulWidget {
  final String text;
  final int? word; // the word itself (its line from the Warsh 6236 Mushaf), else its text
  final List<String> reasons;
  const _ReportForm({required this.text, this.word, required this.reasons});

  @override
  State<_ReportForm> createState() => _ReportFormState();
}

class _ReportFormState extends State<_ReportForm> {
  String? _reason;
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(t.reportThis, textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: c.text)),
        // the word on its line as the Warsh 6236 Mushaf prints it (else its text, in [wordsFont])
        if (widget.word case final w?)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ClipRRect(
                borderRadius: BorderRadius.circular(10), child: QuranStrip(from: w, to: w, tints: {w: stripAmber})),
          )
        else
          Text(widget.text,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: TextStyle(fontFamily: wordsFont(context, widget.text), fontSize: 34, height: 1.9, color: c.quranText)),
        Text(t.reportWhy, style: TextStyle(fontSize: 13.5, color: c.soft)),
        RadioGroup<String>(
          groupValue: _reason,
          onChanged: (v) => setState(() => _reason = v),
          child: Column(children: [
            for (final r in widget.reasons)
              RadioListTile<String>(
                value: r,
                title: Text(reasonText(t, r), style: const TextStyle(fontSize: 14.5)),
                contentPadding: EdgeInsets.zero,
                dense: true,
              ),
          ]),
        ),
        TextField(
          controller: _note,
          maxLines: 3,
          minLines: 1,
          maxLength: 500,
          decoration: InputDecoration(hintText: t.reportNote),
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: _reason == null ? null : () => Navigator.of(context).pop((_reason!, _note.text.trim())),
          child: Text(t.reportSend),
        ),
        const SizedBox(height: 6),
        Text(t.reportWhat, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: c.soft, height: 1.5)),
      ]),
    );
  }
}
