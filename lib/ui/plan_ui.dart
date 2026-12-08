// The reader's plan on the screens: its names, what checking has left and when it comes back, why checking stopped,
// the locked cards and pages ("available from Basic"), and what is asked before a recitation that checks mistakes
// (sign in, a plan, nothing left).
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../data/subscription.dart';
import '../l10n/app_localizations.dart';
import '../recite/recitation.dart';
import '../services.dart';
import 'mistakes_soon.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/sheet.dart';

/// A build for Google Play: no price, no buy button and no link to buy anywhere (--dart-define=TALQIN_PLAY=true).
const playBuild = bool.fromEnvironment('TALQIN_PLAY');

/// Each plan's colour and icon (the trial's too); Free has none: no badge, no ring.
(Color, IconData)? planLook(String plan) => switch (plan) {
      'basic' => (const Color(0xFF2563EB), Icons.verified_rounded),
      'medium' => (const Color(0xFF7C3AED), Icons.star_rounded),
      'pro' => (const Color(0xFFD97706), Icons.workspace_premium_rounded),
      'trial' => (const Color(0xFF0D9488), Icons.hourglass_top_rounded),
      _ => null,
    };

/// A plan's colour as text and lines in this theme (lighter in the dark one).
Color planTint(BuildContext context, Color c) =>
    Theme.of(context).brightness == Brightness.dark ? Color.lerp(c, Colors.white, 0.35)! : c;

/// The reader's plan as a badge: its icon and name in its colour. Nothing for Free.
class PlanBadge extends StatelessWidget {
  final String plan;
  const PlanBadge({super.key, required this.plan});

  @override
  Widget build(BuildContext context) {
    final look = planLook(plan);
    if (look == null) return const SizedBox.shrink();
    final fg = planTint(context, look.$1);
    return Pill(
      background: look.$1.withValues(alpha: 0.14),
      foreground: fg,
      leading: Icon(look.$2),
      child: Text(planName(AppLocalizations.of(context), plan),
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
    );
  }
}

String planName(AppLocalizations t, String plan) => switch (plan) {
      'trial' => t.planTrial,
      'basic' => t.planBasic,
      'medium' => t.planMedium,
      'pro' => t.planPro,
      _ => t.planFree,
    };

/// Hours as the reader reads them: 12, 4.5.
String hoursText(double h) => h == h.roundToDouble() || h >= 10 ? h.round().toString() : h.toStringAsFixed(1);

/// When used words or hours come back: at midnight, on Sunday, else its date.
String resetsText(BuildContext context, DateTime? when) {
  final t = AppLocalizations.of(context);
  if (when == null) return '';
  final days = DateUtils.dateOnly(when).difference(DateUtils.dateOnly(DateTime.now())).inDays;
  if (days <= 1 && when.hour == 0) return t.subMidnight;
  if (when.weekday == DateTime.sunday && days <= 7) return t.subSunday;
  return dayText(context, when);
}

/// A date as the app writes them (digits 0-9 in every language, the month's name): 4 December, 4 December 2026, and
/// the time with [time].
String dayText(BuildContext context, DateTime d, {bool year = false, bool time = false}) {
  final month = DateFormat.MMMM(Localizations.localeOf(context).toString()).format(d);
  final hm = '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  return '${d.day} $month${year ? ' ${d.year}' : ''}${time ? ' · $hm' : ''}';
}

String waitText(AppLocalizations t, int seconds) =>
    seconds < 90 ? t.waitSeconds(math.max(5, seconds)) : t.waitMinutes((seconds / 60).round());

/// The reader's place in the waiting line ([q]: position, seconds); during the launch, why the line is long (it is free).
String queueText(BuildContext context, (int, int) q) {
  final t = AppLocalizations.of(context);
  final wait = waitText(t, q.$2);
  return context.talqin.subscription.launchOn ? t.lineQueueLaunch(q.$1, wait) : t.lineQueue(q.$1, wait);
}

/// Why checking stopped (or never started), and that following goes on.
String checkOffText(BuildContext context, CheckOff off) {
  final t = AppLocalizations.of(context);
  final sub = context.talqin.subscription;
  final launch = sub.launchOn; // free for everyone who asks: the server fills up, and says why
  return switch (off.why) {
    'full' => launch ? t.offFullLaunch : t.offFull,
    'down' => t.offDown,
    'plan' => t.offPlan,
    'sign-in' => t.offSignIn,
    'elsewhere' => t.offElsewhere, // the same account began a checking recitation elsewhere (one at a time)
    'limit' => sub.hoursWeek != null
        ? t.offHours(resetsText(context, off.resets ?? sub.resets))
        : t.offWords(resetsText(context, off.resets ?? sub.resets)),
    _ => launch ? t.offBusyLaunch : t.offBusy,
  };
}

/// What checking has left, live during a recitation: "60 left", "3.5 h left"; null when not counted.
String? leftText(AppLocalizations t, Subscription sub, Recitation r) {
  if (sub.wordsLeft != null) return t.leftWordsShort(math.max(0, sub.wordsLeft! - r.judgedWords));
  if (sub.hoursLeft != null) return t.leftHoursShort(hoursText(math.max(0, sub.hoursLeft! - r.sentS / 3600)));
  return null;
}

/// The plan's words or hours nearly used up (a fifth or less left, some still): what to tell the reader; else null.
String? quotaLow(AppLocalizations t, Subscription sub, Recitation r) {
  if (sub.wordsDay != null && sub.wordsLeft != null) {
    final left = sub.wordsLeft! - r.judgedWords;
    if (left > 0 && left <= math.max(10, sub.wordsDay! / 5)) return t.quotaLow(t.subWordsLeft(left));
  } else if (sub.hoursWeek != null && sub.hoursLeft != null) {
    final left = sub.hoursLeft! - r.sentS / 3600;
    if (left > 0 && left <= sub.hoursWeek! / 5) return t.quotaLow(t.subHoursLeft(hoursText(left)));
  }
  return null;
}

/// Before a recitation that checks mistakes: signed in, a plan with checking (or the trial still to start), and
/// something left. True: check. False: the reader was told why, with the way on (sign in, the plans).
Future<bool> mayCheck(BuildContext context) async {
  final s = context.talqin;
  final t = AppLocalizations.of(context);
  final sub = s.subscription;
  if (!s.account.signedIn) {
    await _ask(context, Icons.person_rounded, t.needSignIn,
        sub.trialDays > 0 ? t.needSignInHelp(sub.trialDays) : t.needSignInPlans, t.signIn, '/account');
    return false;
  }
  if (!sub.known) return true; // not known yet (no internet): the server decides
  if (!sub.checks && !sub.trialAvailable) {
    await _ask(context, Icons.spellcheck_rounded, t.needPlan,
        sub.plan == 'free' && sub.trialDays > 0 ? t.subTrialOver : t.offPlan,
        t.lockedSee, '/plan');
    return false;
  }
  if (sub.checks && sub.usedUp) {
    final when = resetsText(context, sub.resets);
    await _ask(context, Icons.hourglass_bottom_rounded, t.needPlan,
        sub.hoursWeek != null ? t.offHours(when) : t.offWords(when), t.lockedSee, '/plan');
    return false;
  }
  return true;
}

Future<void> _ask(BuildContext context, IconData icon, String title, String text, String action, String route) =>
    showSheet<void>(context, scrollControlled: false, builder: (sheet) {
      final c = sheet.colors;
      return Padding(
        padding: EdgeInsets.fromLTRB(22, 4, 22, 20 + MediaQuery.paddingOf(sheet).bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Icon(icon, size: 40, color: c.primary),
          const SizedBox(height: 10),
          Text(title,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: c.text)),
          const SizedBox(height: 8),
          Text(text, textAlign: TextAlign.center, style: TextStyle(fontSize: 14.5, color: c.soft, height: 1.7)),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: () {
              Navigator.of(sheet).pop();
              context.push(route);
            },
            child: Text(action),
          ),
        ]),
      );
    });

/// On the dashboard, for a signed-in reader whose plan does not open it: what it is, locked, and the way to the plans
/// ([plan]: the first plan that opens it).
class LockedCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String help; // what it is (the lock says it is not in the reader's plan; a tap shows the plans)
  final bool compact; // a small tile (DashTile.compact)
  const LockedCard({super.key, required this.icon, required this.title, required this.help, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DashTile(
        leading: TileIcon(icon, locked: true, size: compact ? 36 : 46),
        title: title,
        // small: the lock beside it (else the lock in the corner)
        subtitle: compact
            ? Row(children: [
                Icon(Icons.lock_rounded, size: 13, color: c.faint),
                const SizedBox(width: 4),
                Flexible(child: Text(help)),
              ])
            : Text(help),
        locked: true,
        compact: compact,
        onTap: () => context.push('/plan'));
  }
}

/// On the dashboard: the saved mistakes and their statistics (Pro), locked for the other plans.
class MistakesCard extends StatelessWidget {
  const MistakesCard({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.talqin;
    return ListenableBuilder(
      listenable: Listenable.merge([s.account, s.subscription]),
      builder: (context, _) {
        if (!s.subscription.has(Feature.mistakeStats)) {
          return LockedCard(icon: Icons.history_rounded, title: t.mistakesTitle, help: t.mistakesCardHelp);
        }
        final pro = planLook('pro')!;
        return DashTile(
          leading: TileIcon(Icons.history_rounded, background: pro.$1.withValues(alpha: 0.14), color: planTint(context, pro.$1)),
          title: t.mistakesTitle,
          subtitle: WithSoonBadge(Text(t.mistakesCardHelp)),
          onTap: () => context.push('/mistakes'),
        );
      },
    );
  }
}

/// A page the reader's plan does not open: what it is, and the way to the plans.
class LockedPage extends StatelessWidget {
  final IconData icon;
  final String title, text;
  const LockedPage({super.key, required this.icon, required this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(color: c.primarySoft, shape: BoxShape.circle),
            child: Icon(icon, size: 44, color: c.primary),
          ),
          const SizedBox(height: 18),
          Text(title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 22, color: c.text)),
          const SizedBox(height: 8),
          Text(text, textAlign: TextAlign.center, style: TextStyle(fontSize: 14.5, color: c.soft, height: 1.7)),
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: () => context.push('/plan'),
            icon: const Icon(Icons.workspace_premium_rounded),
            label: Text(t.lockedSee),
          ),
        ]),
      ),
    );
  }
}

/// A signed-in reader whose plan does not open [feature] (not known yet: open; the server decides).
bool isLocked(Services s, String feature) =>
    s.account.signedIn && s.subscription.known && !s.subscription.has(feature);

/// The days of the week as the reader's week goes (Arabic: from Saturday; else from Monday), as DateTime.weekday.
List<int> weekOrder(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ar' ? const [6, 7, 1, 2, 3, 4, 5] : const [1, 2, 3, 4, 5, 6, 7];

/// A day of the week's name ([weekday]: DateTime.weekday), in the app's language.
String weekdayName(BuildContext context, int weekday) =>
    DateFormat.EEEE(Localizations.localeOf(context).toString()).format(DateTime(2024, 1, weekday)); // 1 Jan 2024: Monday

/// The most to review on a review day ([count] of [unit]: page, hizb or juz), said.
String reviewMostText(AppLocalizations t, int count, String unit) => switch (unit) {
      'page' => t.reviewPages(count),
      'juz' => t.reviewJuzs(count),
      _ => t.reviewHizbs(count),
    };
