import 'package:flutter/foundation.dart';

enum ReminderUnit {
  days,
  months;

  static ReminderUnit parse(String? value) => value == 'months' ? months : days;
}

// How often the "review your new photos" reminder comes.
@immutable
class ReminderInterval {
  const ReminderInterval(this.unit, this.count) : assert(count > 0);

  const ReminderInterval.days(int count) : this(ReminderUnit.days, count);

  const ReminderInterval.months(int count) : this(ReminderUnit.months, count);

  static const weekly = ReminderInterval.days(7);
  static const monthly = ReminderInterval.months(1);
  static const quarterly = ReminderInterval.months(3);

  static const presets = [weekly, monthly, quarterly];

  static const maxDays = 365;

  final ReminderUnit unit;
  final int count;

  bool get isPreset => presets.contains(this);

  // "alle 7 Tage", "jeden Monat", "alle 3 Monate"
  String get label => switch (unit) {
    ReminderUnit.days when count == 1 => 'jeden Tag',
    ReminderUnit.days => 'alle $count Tage',
    ReminderUnit.months when count == 1 => 'jeden Monat',
    ReminderUnit.months => 'alle $count Monate',
  };

  // for the preset chips
  String get shortLabel => switch (unit) {
    ReminderUnit.days when count == 7 => '1 Woche',
    ReminderUnit.days when count == 1 => '1 Tag',
    ReminderUnit.days => '$count Tage',
    ReminderUnit.months when count == 1 => '1 Monat',
    ReminderUnit.months => '$count Monate',
  };

  @override
  bool operator ==(Object other) => other is ReminderInterval && other.unit == unit && other.count == count;

  @override
  int get hashCode => Object.hash(unit, count);
}

// What the native side (ReminderManager.kt) has stored. It owns these settings
// because the alarm has to work while the app isn't running.
@immutable
class ReminderState {
  const ReminderState({
    required this.enabled,
    required this.interval,
    required this.hour,
    required this.minute,
    required this.since,
    required this.nextAt,
    required this.notificationsAllowed,
  });

  factory ReminderState.fromMap(Map<Object?, Object?> map) {
    int number(String key, int fallback) => (map[key] as num?)?.toInt() ?? fallback;
    DateTime? time(String key) {
      final millis = number(key, 0);
      return millis > 0 ? DateTime.fromMillisecondsSinceEpoch(millis) : null;
    }

    final count = number('count', 7);
    return ReminderState(
      enabled: map['enabled'] == true,
      interval: ReminderInterval(ReminderUnit.parse(map['unit'] as String?), count < 1 ? 1 : count),
      hour: number('hour', 19),
      minute: number('minute', 0),
      since: time('sinceMillis'),
      nextAt: time('nextAtMillis'),
      notificationsAllowed: map['notificationsAllowed'] != false,
    );
  }

  static const initial = ReminderState(
    enabled: false,
    interval: ReminderInterval.weekly,
    hour: 19,
    minute: 0,
    since: null,
    nextAt: null,
    notificationsAllowed: true,
  );

  final bool enabled;
  final ReminderInterval interval;
  final int hour;
  final int minute;

  // start of the current round: photos added after this are "new". null until first enabled.
  final DateTime? since;

  // null when off
  final DateTime? nextAt;

  final bool notificationsAllowed;
}
