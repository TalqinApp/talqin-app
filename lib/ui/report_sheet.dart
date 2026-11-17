// Reporting a verdict (Medium and Pro): a word the reader thinks was judged wrong (a mistake that was none, or a
// mistake judged correct), why (from a list), and a note; its sound and all the judge said of it go with it (talqin-api
// reports.py), so the team can listen and see. Once per word: the button says "reported" after.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../data/settings.dart' show appVersion;
import '../l10n/app_localizations.dart';
import '../services.dart';
import 'theme.dart';
import 'widgets/sheet.dart';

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

/// The report's button: "report this verdict", or "reported" once sent. [reportKey]: the word's (`recitation:word`,
/// or `m:id` for a saved mistake); [data]: what the judge said of it (word, verdict, kind, expected, heard, conf,
/// details, and session or mistake); [sound]: its WAV (none for a saved mistake: the server has its clip); [correct]:
/// the word was judged correct.
class ReportButton extends StatelessWidget {
  final String reportKey, text;
  final Map<String, Object?> data;
  final Uint8List Function()? sound;
  final bool correct;
  const ReportButton(
      {super.key, required this.reportKey, required this.text, required this.data, this.sound, this.correct = false});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    return ListenableBuilder(
      listenable: s.settings,
      builder: (context, _) {
        final done = s.settings.reported.contains(reportKey);
        return TextButton.icon(
          onPressed: done ? null : () => _report(context),
          icon: Icon(done ? Icons.check_rounded : Icons.flag_outlined, size: 18),
          label: Text(done ? t.reportDone : t.reportThis),
          style: TextButton.styleFrom(foregroundColor: c.soft),
        );
      },
    );
  }

  Future<void> _report(BuildContext context) async {
    final t = AppLocalizations.of(context);
    final s = context.talqin;
    final messenger = ScaffoldMessenger.of(context);
    final picked = await showSheet<(String, String)>(context,
        builder: (_) => _ReportForm(text: text, reasons: correct ? _reasonsCorrect : _reasons));
    if (picked == null) return;
    final token = await s.account.token();
    if (token == null) return;
    try {
      final (status, _) = await s.library.api.upload('POST', '/v1/me/reports',
          fields: {
            'data': jsonEncode({...data, 'reason': picked.$1, 'note': picked.$2, 'riwayah': s.library.riwayah,
              'details': {...(data['details'] as Map? ?? const {}), 'app': appVersion}}),
          },
          fileField: 'audio',
          bytes: sound?.call() ?? Uint8List(0),
          filename: 'word.wav',
          token: token);
      if (status == 200) {
        s.settings.addReported(reportKey);
        messenger.showSnackBar(SnackBar(content: Text(t.reportThanks)));
      } else {
        messenger.showSnackBar(SnackBar(content: Text(t.errorConnect)));
      }
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(t.errorConnect)));
    }
  }
}

/// Why, from the list, and a note: (reason, note), or null.
class _ReportForm extends StatefulWidget {
  final String text;
  final List<String> reasons;
  const _ReportForm({required this.text, required this.reasons});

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
        Text(widget.text,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: TextStyle(fontFamily: quranFont, fontSize: 34, height: 1.9, color: c.quranText)),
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
        Text(t.reportWhat, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: c.faint, height: 1.5)),
      ]),
    );
  }
}
