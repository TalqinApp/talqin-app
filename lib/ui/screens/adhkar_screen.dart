// أذكار المسلم: a card for each time or occasion (morning, evening, after the prayer, sleep...); a tap opens its adhkar
// (adhkar_group_screen.dart).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/learn.dart';
import '../../l10n/app_localizations.dart';
import '../../services.dart';
import '../learn_ui.dart';
import '../widgets/common.dart';

IconData adhkarIcon(String name) => switch (name) {
      'sun' => Icons.wb_sunny_outlined,
      'moon' => Icons.nights_stay_outlined,
      'prayer' => Icons.mosque_outlined,
      'bed' => Icons.bedtime_outlined,
      'wake' => Icons.wb_twilight_rounded,
      'adhan' => Icons.campaign_outlined,
      'water' => Icons.water_drop_outlined,
      'mosque' => Icons.meeting_room_outlined,
      'home' => Icons.home_outlined,
      'food' => Icons.restaurant_rounded,
      'travel' => Icons.luggage_outlined,
      'quran' => Icons.menu_book_rounded,
      'heart' => Icons.favorite_border_rounded,
      'choice' => Icons.alt_route_rounded,
      'beads' => Icons.all_inclusive_rounded,
      'sick' => Icons.healing_rounded,
      'rain' => Icons.cloud_outlined,
      _ => Icons.auto_awesome_outlined,
    };

class AdhkarScreen extends StatelessWidget {
  const AdhkarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return LearnPage<List<AdhkarGroup>>(
      title: (_) => t.adhkarTitle,
      data: (context) => context.talqin.learn.adhkar,
      body: (context, groups) {
        Widget tile(AdhkarGroup g) => DashTile(
              leading: TileIcon(adhkarIcon(g.icon), warm: const {'morning', 'evening'}.contains(g.id)),
              title: inEnglish(context) ? g.english : g.title,
              subtitle: Text(t.adhkarCount(g.items.length)),
              onTap: () => context.push('/adhkar/${g.id}'),
            );
        return LayoutBuilder(builder: (context, box) {
          final across = box.maxWidth >= 620 ? 3 : 2;
          return MoreBelow.list(padding: learnPadding(context), children: [
            if (inEnglish(context)) const LearnIntro(''),
            for (var i = 0; i < groups.length; i += across) ...[
              IntrinsicHeight(
                child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  for (var k = i; k < i + across; k++) ...[
                    if (k > i) const SizedBox(width: 10),
                    Expanded(child: k < groups.length ? tile(groups[k]) : const SizedBox.shrink()),
                  ],
                ]),
              ),
              const SizedBox(height: 10),
            ],
            LearnCredit(t.adhkarCredit),
          ]);
        });
      },
    );
  }
}
