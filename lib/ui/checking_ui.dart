// The day's time for mistake checking on the screens: what is left of it and when it comes back, the waiting line, why
// checking stopped, and what is asked before a recitation that checks mistakes (signed in, some time left).
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/checking.dart';
import '../l10n/app_localizations.dart';
import '../recite/recitation.dart';
import '../services.dart';
import 'ai_note.dart';
import 'mistakes_soon.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/sheet.dart';

/// When the day's minutes come back: midnight in Algeria, as this device's clock has it.
String resetsText(AppLocalizations t, DateTime? when) {
  if (when == null || (when.hour == 0 && when.minute == 0)) return t.atMidnight;
  return t.atHour('${when.hour.toString().padLeft(2, '0')}:${when.minute.toString().padLeft(2, '0')}');
}

/// Minutes as the reader reads them: whole, never 0 while some are left.
String minutesText(AppLocalizations t, double minutes) => t.waitMinutes(math.max(1, minutes.floor()));

/// The day's time used up, and when it comes back.
String _limitText(AppLocalizations t, Checking checking, [DateTime? resets]) =>
    t.offLimit(minutesText(t, checking.minutesDay ?? 60), resetsText(t, resets ?? checking.resets));

String waitText(AppLocalizations t, int seconds) =>
    seconds < 90 ? t.waitSeconds(math.max(5, seconds)) : t.waitMinutes((seconds / 60).round());

/// The reader's place in the waiting line ([q]: position, seconds).
String queueText(AppLocalizations t, (int, int) q) => t.lineQueue(q.$1, waitText(t, q.$2));

/// Why checking stopped (or never started), and that following goes on.
String checkOffText(BuildContext context, CheckOff off) {
  final t = AppLocalizations.of(context);
  return switch (off.why) {
    'full' => t.offFull,
    'down' => t.offDown,
    'sign-in' => t.offSignIn,
    'elsewhere' => t.offElsewhere, // the same account began a checking recitation elsewhere (one at a time)
    'limit' => _limitText(t, context.talqin.checking, off.resets),
    _ => t.offBusy,
  };
}

/// The minutes left during a recitation ([r]: what it sent so far); null when not counted.
double? _leftNow(Checking checking, Recitation r) =>
    checking.minutesLeft == null ? null : math.max(0, checking.minutesLeft! - r.sentS / 60);

/// What checking has left, live during a recitation: "35 min left"; null when not counted.
String? leftText(AppLocalizations t, Checking checking, Recitation r) {
  final left = _leftNow(checking, r);
  return left == null ? null : t.leftMinutesShort(left.ceil());
}

/// The day's minutes nearly used up (5 or less left, some still): what to tell the reader; else null.
String? timeLow(AppLocalizations t, Checking checking, Recitation r) {
  final left = _leftNow(checking, r);
  return left != null && left > 0 && left <= 5 ? t.timeLow(t.waitMinutes(left.ceil())) : null;
}

/// Before a recitation that checks mistakes: signed in, some of the day's time left, and the notice about AI seen.
/// True: check. False: the
/// reader was told why (and the way to sign in).
Future<bool> mayCheck(BuildContext context) async {
  final s = context.talqin;
  final t = AppLocalizations.of(context);
  final checking = s.checking;
  if (!s.account.signedIn) {
    await _ask(context, Icons.person_rounded, t.needSignIn, t.needSignInFree(minutesText(t, 60)), t.signIn, '/account');
    return false;
  }
  if (checking.known && checking.usedUp) {
    await _ask(context, Icons.hourglass_bottom_rounded, t.limitTitle, _limitText(t, checking),
        MaterialLocalizations.of(context).okButtonLabel, null);
    return false;
  }
  await aiNoteOnce(context); // found by AI, no teacher: told before the first recitation checked
  return context.mounted; // the time left not known yet (no internet): the server decides
}

Future<void> _ask(BuildContext context, IconData icon, String title, String text, String action, String? route) =>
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
              if (route != null) context.push(route);
            },
            child: Text(action),
          ),
        ]),
      );
    });

/// On the account page: what is left of today's checking time, and when it comes back. Nothing while checking is closed
/// for now, or with no limit.
class CheckingToday extends StatelessWidget {
  const CheckingToday({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final s = context.talqin;
    return ListenableBuilder(
      listenable: Listenable.merge([s.account, s.checking, s.library]),
      builder: (context, _) {
        final day = s.checking.minutesDay, left = s.checking.minutesLeft;
        if (!s.account.signedIn || s.library.mistakesSoon || day == null || left == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 16),
          child: SoftCard(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(children: [
              const TileIcon(Icons.spellcheck_rounded, size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t.checkingToday, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text)),
                  const SizedBox(height: 2),
                  Text(
                      s.checking.usedUp
                          ? _limitText(t, s.checking)
                          : t.checkingLeft(minutesText(t, left), minutesText(t, day), resetsText(t, s.checking.resets)),
                      style: TextStyle(fontSize: 13, color: c.soft, height: 1.6)),
                ]),
              ),
            ]),
          ),
        );
      },
    );
  }
}

/// On the dashboard: the saved mistakes and their statistics (a guest: the page asks to sign in).
class MistakesCard extends StatelessWidget {
  const MistakesCard({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    void open() => context.push('/mistakes');
    final library = context.talqin.library;
    return ListenableBuilder(
      listenable: library,
      builder: (context, _) {
        if (!library.mistakesSoon) {
          return DashTile(
              wide: true,
              leading: const TileIcon(Icons.history_rounded),
              title: t.mistakesTitle,
              subtitle: Text(t.mistakesCardHelp),
              onTap: open);
        }
        // closed for now: grey, its outline dashed (a tap still opens the page)
        return CustomPaint(
          foregroundPainter: DashedOutline(color: c.faint.withValues(alpha: 0.7)),
          child: Material(
            color: c.cardHigh.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(20),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: open,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: DashRow(
                    leading: const TileIcon(Icons.history_rounded, locked: true),
                    title: t.mistakesTitle,
                    subtitle: Text(t.mistakesCardHelp),
                    badge: const SoonBadge(short: true),
                    muted: true),
              ),
            ),
          ),
        );
      },
    );
  }
}
