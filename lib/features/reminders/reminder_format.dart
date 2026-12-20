import '../../core/format/formatters.dart';

// German texts for the reminder feature. The rest of the app is still English.

const _monthsDe = ['Jan.', 'Feb.', 'März', 'Apr.', 'Mai', 'Juni', 'Juli', 'Aug.', 'Sept.', 'Okt.', 'Nov.', 'Dez.'];
const _weekdaysDe = ['Mo.', 'Di.', 'Mi.', 'Do.', 'Fr.', 'Sa.', 'So.'];

/// "13. Dez.", with the year if it isn't this year.
String formatDayDe(DateTime date, {DateTime? now}) {
  final base = '${date.day}. ${_monthsDe[date.month - 1]}';
  return date.year == (now ?? DateTime.now()).year ? base : '$base ${date.year}';
}

/// "heute, 19:00", "morgen, 19:00", "Sa., 27. Dez., 19:00".
String formatReminderTimeDe(DateTime date, {DateTime? now}) {
  final current = now ?? DateTime.now();
  final today = DateTime(current.year, current.month, current.day);
  final day = DateTime(date.year, date.month, date.day);
  final diff = day.difference(today).inDays;
  final prefix = switch (diff) {
    0 => 'heute',
    1 => 'morgen',
    _ => '${_weekdaysDe[date.weekday - 1]}, ${formatDayDe(date, now: now)}',
  };
  return '$prefix, ${formatTime(date)}';
}

String formatClockDe(int hour, int minute) => '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

/// "1 neues Foto", "143 neue Fotos".
String newPhotosDe(int count) => count == 1 ? '1 neues Foto' : '${formatCountDe(count)} neue Fotos';

/// "1.234"
String formatCountDe(int count) => formatCount(count).replaceAll(',', '.');
