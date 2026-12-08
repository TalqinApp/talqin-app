// The lessons' reminder: each day at the time the reader chose (Settings.lessonRemindAt), or by the prayers (salah.dart),
// while a plan has lessons left;
// not today once its lessons and reviews are done (planned again as they are). Planned for the next days as the wird's
// are (reminders.dart), on their own.
import 'dart:convert';
import 'dart:ui' show Locale;

import '../l10n/app_localizations.dart';
import 'plans.dart';
import 'reminders.dart';
import 'settings.dart';
import 'stats.dart' show dayOf;
import 'wird.dart' show remindTimes;

class LessonReminders {
  final Settings settings;
  final Plans plans;
  final Reminders reminders;
  String _planned = ''; // the reminders last planned, not to plan the same again

  LessonReminders(this.settings, this.plans, this.reminders) {
    settings.addListener(_plan); // the time, and the reminders' language
    plans.addListener(_plan);
  }

  /// Plans the reminders again (the notifications are ready now); off, any the phone still has go (left by an older
  /// app, whose switch did not clear them).
  void replan() {
    _planned = '?'; // not known: planned again, or cleared
    _plan();
  }

  void _plan() {
    final at = settings.lessonRemindAt;
    final going = plans.plans.where((p) => !p.finished).toList();
    if (at == null || plans.plans.isEmpty) {
      if (_planned.isNotEmpty) reminders.clear(kind: 'lessons');
      _planned = '';
      return;
    }
    // today: a lesson not learned yet (none on a review day), a review due (a finished plan still has its reviews), or
    // a review day's share not begun
    final today = dayOf(DateTime.now());
    final work = going.any((p) => !p.learnedOn(today) && !p.reviewsOn(today)) ||
        plans.plans.any((p) => p.due(today).isNotEmpty) ||
        plans.plans.any((p) => p.reviewsOn(today) && !p.reviewedOn.values.contains(today));
    final times = remindTimes(settings, 'lessons', DateTime.now(), at, todayDone: !work);
    final t = _texts();
    final title = t.lessonReminderTitle, body = t.lessonReminderBody, channel = t.lessonChannel;
    final plan = jsonEncode([for (final x in times) x.toIso8601String(), title, body]);
    if (plan == _planned) return;
    _planned = plan;
    reminders.plan(times, title: title, body: body, channel: channel, kind: 'lessons');
  }

  /// The app's texts in the reader's language, for the reminders (written before they are shown).
  AppLocalizations _texts() {
    final l = settings.locale;
    final known = AppLocalizations.supportedLocales.any((s) => s.languageCode == l.languageCode);
    return lookupAppLocalizations(known ? Locale(l.languageCode) : const Locale('ar'));
  }
}
