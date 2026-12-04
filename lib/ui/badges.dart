// The badges as the reader sees them (the lessons' and reciting's, plans.dart, and the challenges', as `ch:id`,
// challenges.dart): an icon, a name, what earned it; and the celebration when a lesson or a review is done (its stars,
// the points it brought, any badge earned) with a small burst of light.
import 'dart:math';

import 'package:flutter/material.dart';

import '../data/challenges.dart' show challengeBadges, retiredChallengeBadges;
import '../data/plans.dart' show badgeIds;
import '../l10n/app_localizations.dart';
import 'theme.dart';
import 'widgets/common.dart';

/// The challenges' badges among all of them.
final challengeBadgeIds = [for (final b in challengeBadges) 'ch:$b'];

/// ...and those no longer given (shown only to whoever earned them).
final retiredBadgeIds = [for (final b in retiredChallengeBadges) 'ch:$b'];

/// Every badge, in the order shown: the lessons' and reciting's, then the challenges'.
final allBadges = [...badgeIds, ...challengeBadgeIds];

IconData badgeIcon(String id) => switch (id) {
      'first_lesson' => Icons.school_rounded,
      'ten_lessons' => Icons.military_tech_rounded,
      'first_surah' => Icons.menu_book_rounded,
      'ayahs_100' => Icons.auto_stories_rounded,
      'reviewer' => Icons.replay_circle_filled_rounded,
      'challenge' => Icons.flag_circle_rounded,
      'streak_7' => Icons.local_fire_department_rounded,
      'streak_30' => Icons.whatshot_rounded,
      'pages_100' => Icons.import_contacts_rounded,
      'khatma' => Icons.workspace_premium_rounded,
      'ch:first' => Icons.emoji_events_rounded,
      'ch:allGames' => Icons.apps_rounded,
      'ch:daily7' => Icons.event_available_rounded,
      'ch:daily30' => Icons.calendar_month_rounded,
      'ch:right100' => Icons.verified_rounded,
      'ch:similar25' => Icons.compare_arrows_rounded,
      'ch:hardPage' => Icons.visibility_off_rounded,
      'ch:hardHizb' => Icons.filter_vintage_rounded, // as the ۞ that marks the hizbs
      'ch:hardJuz' => Icons.diamond_rounded,
      _ => Icons.star_rounded,
    };

String badgeName(AppLocalizations t, String id) => switch (id) {
      'first_lesson' => t.badgeFirstLesson,
      'ten_lessons' => t.badgeTenLessons,
      'first_surah' => t.badgeFirstSurah,
      'ayahs_100' => t.badgeAyahs100,
      'reviewer' => t.badgeReviewer,
      'challenge' => t.badgeChallenge,
      'streak_7' => t.badgeStreak7,
      'streak_30' => t.badgeStreak30,
      'pages_100' => t.badgePages100,
      'khatma' => t.badgeKhatma,
      'ch:first' => t.chBadgeFirst,
      'ch:allGames' => t.chBadgeAll,
      'ch:daily7' => t.chBadgeDaily7,
      'ch:daily30' => t.chBadgeDaily30,
      'ch:right100' => t.chBadgeRight100,
      'ch:similar25' => t.chBadgeSimilar,
      'ch:hardPage' => t.chBadgeHardPage,
      'ch:hardHizb' => t.chBadgeHardHizb,
      'ch:hardJuz' => t.chBadgeHardJuz,
      _ => id,
    };

String badgeWhy(AppLocalizations t, String id) => switch (id) {
      'first_lesson' => t.badgeFirstLessonWhy,
      'ten_lessons' => t.badgeTenLessonsWhy,
      'first_surah' => t.badgeFirstSurahWhy,
      'ayahs_100' => t.badgeAyahs100Why,
      'reviewer' => t.badgeReviewerWhy,
      'challenge' => t.badgeChallengeWhy,
      'streak_7' => t.badgeStreak7Why,
      'streak_30' => t.badgeStreak30Why,
      'pages_100' => t.badgePages100Why,
      'khatma' => t.badgeKhatmaWhy,
      'ch:first' => t.chBadgeFirstHelp,
      'ch:allGames' => t.chBadgeAllHelp,
      'ch:daily7' => t.chBadgeDaily7Help,
      'ch:daily30' => t.chBadgeDaily30Help,
      'ch:right100' => t.chBadgeRight100Help,
      'ch:similar25' => t.chBadgeSimilarHelp,
      'ch:hardPage' => t.chBadgeHardPageHelp,
      'ch:hardHizb' => t.chBadgeHardHizbHelp,
      'ch:hardJuz' => t.chBadgeHardJuzHelp,
      _ => '',
    };

/// A badge's round icon: in colour when earned, grey when not yet.
class BadgeIcon extends StatelessWidget {
  final String id;
  final bool earned;
  final double size;
  const BadgeIcon(this.id, {super.key, this.earned = true, this.size = 52});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: earned
            ? const LinearGradient(
                begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Palette.amber300, Palette.amber500])
            : null,
        color: earned ? null : c.cardHigh,
        border: Border.all(color: earned ? Palette.amber600.withValues(alpha: 0.5) : c.line, width: 1.5),
      ),
      child: Icon(badgeIcon(id), size: size * 0.52, color: earned ? Colors.white : c.faint),
    );
  }
}

/// A lesson or a review done: [stars] (0 to 3), the [points] it brought, the [badges] it earned, and a [note] under.
Future<void> celebrate(BuildContext context,
        {required String title,
        required int stars,
        required int points,
        List<String> badges = const [],
        String? note}) =>
    showDialog<void>(
      context: context,
      builder: (_) => _Celebration(title: title, stars: stars, points: points, badges: badges, note: note),
    );

class _Celebration extends StatefulWidget {
  final String title;
  final int stars, points;
  final List<String> badges;
  final String? note;
  const _Celebration(
      {required this.title, required this.stars, required this.points, required this.badges, required this.note});

  @override
  State<_Celebration> createState() => _CelebrationState();
}

class _CelebrationState extends State<_Celebration> with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))
    ..forward();

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return Dialog(
      backgroundColor: c.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 26, 22, 18),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
            height: 92,
            child: AnimatedBuilder(
              animation: _a,
              builder: (context, _) => CustomPaint(
                painter: _Burst(_a.value, [c.primary, Palette.amber400, Palette.emerald300, Palette.amber600]),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  for (var i = 0; i < 3; i++)
                    Transform.scale(
                      // one after another, each with a little bounce
                      scale: Curves.elasticOut.transform(((_a.value - 0.15 * i) / 0.55).clamp(0.0, 1.0)),
                      child: Padding(
                        padding: EdgeInsets.only(bottom: i == 1 ? 18 : 0),
                        child: Icon(i < widget.stars ? Icons.star_rounded : Icons.star_outline_rounded,
                            size: i == 1 ? 62 : 50, color: i < widget.stars ? Palette.amber400 : c.faint),
                      ),
                    ),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(t.wellDone, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 24, color: c.text)),
          const SizedBox(height: 4),
          Text(widget.title, textAlign: TextAlign.center, style: TextStyle(fontSize: 14.5, color: c.soft, height: 1.5)),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(99)),
            child: Text('+${t.pointsN(widget.points)}',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.primaryText)),
          ),
          for (final b in widget.badges) ...[
            const SizedBox(height: 14),
            Row(children: [
              BadgeIcon(b, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t.badgeNew, style: TextStyle(fontSize: 12, color: c.soft)),
                  Text(badgeName(t, b), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text)),
                ]),
              ),
            ]),
          ],
          if (widget.note != null) ...[
            const SizedBox(height: 14),
            Note(
              kind: NoteKind.info,
              child: Text(widget.note!, style: const TextStyle(fontSize: 12.5, height: 1.5)),
            ),
          ],
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton(onPressed: () => Navigator.pop(context), child: Text(t.continueAction)),
          ),
        ]),
      ),
    );
  }
}

/// Small bits of light flying out from the middle and fading.
class _Burst extends CustomPainter {
  final double t;
  final List<Color> colors;
  _Burst(this.t, this.colors);

  @override
  void paint(Canvas canvas, Size size) {
    final r = Random(3);
    final centre = size.center(Offset.zero);
    final p = Paint();
    for (var i = 0; i < 26; i++) {
      final angle = r.nextDouble() * 2 * pi;
      final speed = 60 + r.nextDouble() * 90;
      final d = Curves.easeOutCubic.transform(t) * speed;
      final o = centre + Offset(cos(angle) * d * 1.6, sin(angle) * d * 0.6);
      p.color = colors[i % colors.length].withValues(alpha: (1 - t).clamp(0, 1) * 0.9);
      canvas.drawCircle(o, 2.2 + r.nextDouble() * 2.2, p);
    }
  }

  @override
  bool shouldRepaint(_Burst old) => old.t != t;
}
