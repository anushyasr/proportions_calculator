import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// "Today", "Yesterday" or the date, in local time.
String dayLabel(BuildContext context, DateTime at, DateTime now) {
  final l10n = AppLocalizations.of(context);
  final day = DateUtils.dateOnly(at.toLocal());
  final today = DateUtils.dateOnly(now.toLocal());
  if (day == today) return l10n.historyToday;
  if (day == DateTime(today.year, today.month, today.day - 1)) {
    return l10n.historyYesterday;
  }
  return MaterialLocalizations.of(context).formatMediumDate(day) +
      (day.year == today.year ? '' : ' ${day.year}');
}

String timeLabel(BuildContext context, DateTime at) =>
    MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(at.toLocal()),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

/// The time today, the day otherwise.
String dayAndTime(BuildContext context, DateTime at, DateTime now) {
  final day = dayLabel(context, at, now);
  return day == AppLocalizations.of(context).historyToday
      ? timeLabel(context, at)
      : day;
}
