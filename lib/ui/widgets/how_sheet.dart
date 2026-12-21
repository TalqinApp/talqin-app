// How something works, step by step, in a sheet: the memorization plans, the challenges (the ؟ over their pages).
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme.dart';
import '../tour.dart';
import 'common.dart';
import 'sheet.dart';

/// A step: its icon, its name, what to do.
typedef HowStep = (IconData icon, String title, String text);

/// The page's walk too, when it has one: a button for it under the steps.
Future<void> showHowSheet(BuildContext context, String title, List<HowStep> steps) async {
  final t = AppLocalizations.of(context);
  final page = context;
  final tour = PageTour.has(context);
  final again = await showSheet<bool>(
    context,
    builder: (context) {
      final c = context.colors;
      return MoreBelow(
        inSheet: true,
        builder: (scroll) => SingleChildScrollView(
          controller: scroll,
          padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.paddingOf(context).bottom),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(title,
                textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: c.text)),
            const SizedBox(height: 18),
            for (final (icon, name, text) in steps)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  TileIcon(icon),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(name, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text)),
                      const SizedBox(height: 2),
                      Text(text, style: TextStyle(fontSize: 13.5, color: c.soft, height: 1.6)),
                    ]),
                  ),
                ]),
              ),
            const SizedBox(height: 4),
            FilledButton(onPressed: () => Navigator.pop(context), child: Text(t.howPlansOk)),
            if (tour) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: const ValueKey('howTour'),
                onPressed: () => Navigator.pop(context, true),
                icon: const Icon(Icons.tour_outlined, size: 19),
                label: Text(t.tourShow),
              ),
            ],
          ]),
        ),
      );
    },
  );
  if (again == true && page.mounted) PageTour.replay(page);
}
