// Formatting helpers. Numbers and dates follow Intl.defaultLocale, which the app
// sets from the active language (see GalSwipeApp). Words come from AppLocalizations.
library;

import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';

// decimal units (1000), same as Android's storage settings
String formatBytes(int bytes) {
  final parts = byteParts(bytes);
  return '${parts.value} ${parts.unit}';
}

// value and unit separately so the UI can style them differently
({String value, String unit}) byteParts(int bytes) {
  if (bytes <= 0) return (value: '0', unit: 'MB');
  const units = ['B', 'KB', 'MB', 'GB', 'TB'];
  var size = bytes.toDouble();
  var unit = 0;
  while (size >= 1000 && unit < units.length - 1) {
    size /= 1000;
    unit++;
  }
  // no decimals below 1 MB, one below 10 (dropped when it's .0)
  if (unit <= 1) return (value: size.round().toString(), unit: units[unit]);
  final rounded = size < 10 ? (size * 10).round() / 10 : size.roundToDouble();
  final format = NumberFormat.decimalPattern()
    ..minimumFractionDigits = 0
    ..maximumFractionDigits = 1;
  return (value: format.format(rounded), unit: units[unit]);
}

/// 12480 -> "12,480" (English), "12.480" (German).
String formatCount(int value) => NumberFormat.decimalPattern().format(value);

/// "0:42", "12:03", "1:02:33".
String formatDuration(Duration duration) {
  final totalSeconds = duration.inMilliseconds < 0 ? 0 : (duration.inMilliseconds / 1000).round();
  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  final seconds = totalSeconds % 60;
  final ss = seconds.toString().padLeft(2, '0');
  if (hours > 0) return '$hours:${minutes.toString().padLeft(2, '0')}:$ss';
  return '$minutes:$ss';
}

/// "Mar 12" / "12. März", with the year if it isn't this year.
String formatDay(DateTime date, {DateTime? now}) {
  final thisYear = date.year == (now ?? DateTime.now()).year;
  return (thisYear ? DateFormat.MMMd() : DateFormat.yMMMd()).format(date);
}

/// "Today", "Yesterday", or a calendar date.
String formatDate(AppLocalizations l10n, DateTime date, {DateTime? now}) {
  final today = _day(now ?? DateTime.now());
  final diff = today.difference(_day(date)).inDays;
  if (diff == 0) return l10n.today;
  if (diff == 1) return l10n.yesterday;
  return formatDay(date, now: now);
}

/// "Today", "Yesterday", "3 days ago", then a calendar date.
String formatRelativeDay(AppLocalizations l10n, DateTime date, {DateTime? now}) {
  final today = _day(now ?? DateTime.now());
  final diff = today.difference(_day(date)).inDays;
  if (diff <= 0) return l10n.today;
  if (diff == 1) return l10n.yesterday;
  if (diff < 7) return l10n.daysAgo(diff);
  return formatDate(l10n, date, now: now);
}

/// "19:00" (German), "7:00 PM" (English).
String formatTime(DateTime date) => DateFormat.jm().format(date);

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);
