// A hidden word held (a review, the Quran page with the text hidden): see just that word, or its whole ayah.

import 'package:flutter/material.dart';

import '../data/library.dart';
import '../l10n/app_localizations.dart';
import 'theme.dart';

enum Peek { word, ayah }

/// Asks what to show; null: nothing (closed).
Future<Peek?> askPeek(BuildContext context) {
  final t = AppLocalizations.of(context);
  final c = context.colors;
  Widget choice(Peek p, IconData icon, String label) => Expanded(
        child: FilledButton.tonal(
          key: ValueKey('peek.${p.name}'),
          onPressed: () => Navigator.of(context).pop(p),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 26),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          ]),
        ),
      );
  return showDialog<Peek>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: c.card,
      insetPadding: const EdgeInsets.symmetric(horizontal: 40),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            choice(Peek.word, Icons.visibility_rounded, t.peekWord),
            const SizedBox(width: 10),
            choice(Peek.ayah, Icons.notes_rounded, t.peekAyah),
          ]),
        ),
      ),
    ),
  );
}

/// The words of word [w]'s ayah, within [from]..[to].
Iterable<int> ayahWordsOf(QuranIndex index, int w, {int from = 0, int? to}) sync* {
  final q = index.q;
  bool same(int x) => q.sura[x] == q.sura[w] && q.ayah[x] == q.ayah[w];
  var a = w;
  while (a > from && same(a - 1)) {
    a--;
  }
  final last = to ?? index.length - 1;
  for (var x = a; x <= last && same(x); x++) {
    yield x;
  }
}
