// Before a recitation starts, with Bluetooth earbuds or a headset connected (Android): which microphone hears the
// reader. Theirs comes as in a phone call (often 8 kHz, compressed, their own noise cutting) and the model follows far
// fewer words in it, so the device's own is offered first. Asked once each time the app opens, or never again with the
// tick (Settings changes it).
import 'package:flutter/material.dart';

import '../data/settings.dart';
import '../l10n/app_localizations.dart';
import '../recite/audio.dart';
import '../services.dart';
import 'theme.dart';

/// The microphone chosen for the next recitation (asked if need be); false: the reader closed the question, nothing
/// starts. [settings] and [mic]: the tests' own (otherwise the app's).
Future<bool> chooseMic(BuildContext context, {Settings? settings, Mic? mic}) async {
  final kept = settings ?? context.talqin.settings;
  final input = mic ?? context.talqin.recitation.mic;
  if (!await input.headsetConnected()) return true;
  final known = kept.headsetMic ?? kept.headsetMicNow;
  if (known != null) {
    input.headset = known;
    return true;
  }
  if (!context.mounted) return false;
  final t = AppLocalizations.of(context);
  final c = context.colors;
  var keep = false;
  final headset = await showDialog<bool>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, set) => AlertDialog(
        title: Text(t.micAskTitle),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(t.micAskText),
          const SizedBox(height: 8),
          CheckboxListTile(
            key: const ValueKey('micKeep'),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: keep,
            onChanged: (v) => set(() => keep = v ?? false),
            title: Text(t.micDontAsk),
            subtitle: keep ? Text(t.micDontAskHelp) : null,
          ),
        ]),
        actionsOverflowButtonSpacing: 8, // stacked when they do not fit side by side
        actions: [
          FilledButton(
              key: const ValueKey('micHeadset'),
              style: FilledButton.styleFrom(backgroundColor: c.primarySoft, foregroundColor: c.primary), // the other, dimmer
              onPressed: () => Navigator.pop(context, true),
              child: Text(t.micHeadset)),
          FilledButton(
              key: const ValueKey('micDevice'), onPressed: () => Navigator.pop(context, false), child: Text(t.micDevice)),
        ],
      ),
    ),
  );
  if (headset == null) return false;
  if (keep) {
    kept.headsetMic = headset;
  } else {
    kept.headsetMicNow = headset;
  }
  input.headset = headset;
  return true;
}
