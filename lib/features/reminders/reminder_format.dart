import 'package:intl/intl.dart';

import '../../core/format/formatters.dart';
import '../../l10n/app_localizations.dart';

/// "today, 19:00", "morgen, 19:00", "Sa., 27. Dez., 19:00".
String formatReminderTime(AppLocalizations l10n, DateTime date, {DateTime? now}) {
  final current = now ?? DateTime.now();
  final today = DateTime(current.year, current.month, current.day);
  final day = DateTime(date.year, date.month, date.day);
  final diff = day.difference(today).inDays;
  final prefix = switch (diff) {
    0 => l10n.reminderToday,
    1 => l10n.reminderTomorrow,
    _ => (date.year == current.year ? DateFormat.MMMEd() : DateFormat.yMMMEd()).format(date),
  };
  return '$prefix, ${formatTime(date)}';
}

/// Time of day for the reminder settings, "19:00" / "7:00 PM".
String formatClock(int hour, int minute) => formatTime(DateTime(2000, 1, 1, hour, minute));
