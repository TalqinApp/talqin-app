// What the memorization plans' screens say in the same way: a date, the days of the week, the most of a review day.
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../l10n/app_localizations.dart';

/// A date as the app writes them (digits 0-9 in every language, the month's name): 4 December, 4 December 2026, and
/// the time with [time].
String dayText(BuildContext context, DateTime d, {bool year = false, bool time = false}) {
  final month = DateFormat.MMMM(Localizations.localeOf(context).toString()).format(d);
  final hm = '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  return '${d.day} $month${year ? ' ${d.year}' : ''}${time ? ' · $hm' : ''}';
}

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
