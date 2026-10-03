// Formatting helpers. Didn't want to pull in intl just for these.
library;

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
  // no decimals below 1 MB
  if (unit <= 1) return (value: size.round().toString(), unit: units[unit]);
  final text = size < 10 ? size.toStringAsFixed(1) : size.round().toString();
  return (value: text.endsWith('.0') ? text.substring(0, text.length - 2) : text, unit: units[unit]);
}

/// 12480 -> "12,480".
String formatCount(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer(value < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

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

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// "Today", "Yesterday", "12 Mar", or "12 Mar 2023" for other years.
String formatDate(DateTime date, {DateTime? now}) {
  final today = _day(now ?? DateTime.now());
  final day = _day(date);
  final diff = today.difference(day).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  final base = '${date.day} ${_months[date.month - 1]}';
  return date.year == today.year ? base : '$base ${date.year}';
}

/// "Today", "Yesterday", "3 days ago", then a calendar date.
String formatRelativeDay(DateTime date, {DateTime? now}) {
  final today = _day(now ?? DateTime.now());
  final diff = today.difference(_day(date)).inDays;
  if (diff <= 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  if (diff < 7) return '$diff days ago';
  return formatDate(date, now: now);
}

String formatTime(DateTime date) {
  final h = date.hour.toString().padLeft(2, '0');
  final m = date.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

/// "1 photo", "3 videos".
String plural(int count, String singular, [String? pluralForm]) =>
    '${formatCount(count)} ${count == 1 ? singular : (pluralForm ?? '${singular}s')}';

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);
