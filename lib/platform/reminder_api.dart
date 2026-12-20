import 'package:flutter/services.dart';

import '../domain/reminder.dart';

// android/app/src/main/kotlin/com/galswipe/galswipe/reminders/ReminderBridge.kt
class ReminderApi {
  ReminderApi({MethodChannel? channel}) : _channel = channel ?? const MethodChannel('galswipe/reminders');

  final MethodChannel _channel;

  // tapped the reminder notification while the app was open
  set onOpenRound(VoidCallback? callback) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'openRound') callback?.call();
    });
  }

  Future<ReminderState> state() => _stateCall('state');

  Future<ReminderState> configure({
    required bool enabled,
    required ReminderInterval interval,
    required int hour,
    required int minute,
  }) => _stateCall('configure', {
    'enabled': enabled,
    'unit': interval.unit.name,
    'count': interval.count,
    'hour': hour,
    'minute': minute,
  });

  Future<ReminderState> completeRound(DateTime since) =>
      _stateCall('completeRound', {'sinceMillis': since.millisecondsSinceEpoch});

  // test notification in about a minute, returns when
  Future<DateTime> scheduleTest() async {
    final millis = await _channel.invokeMethod<int>('scheduleTest');
    return DateTime.fromMillisecondsSinceEpoch(millis ?? DateTime.now().millisecondsSinceEpoch);
  }

  Future<bool> requestNotificationPermission() async =>
      await _channel.invokeMethod<bool>('requestNotificationPermission') ?? false;

  // language for the notification texts ("de", "en"), the alarm fires while the app is closed
  Future<void> setLanguage(String languageCode) async {
    try {
      await _channel.invokeMethod<void>('setLanguage', {'language': languageCode});
    } on MissingPluginException {
      // tests / other platforms
    }
  }

  // true once if the app was started from the reminder notification
  Future<bool> takeOpenRequest() async {
    try {
      return await _channel.invokeMethod<bool>('takeOpenRequest') ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<ReminderState> _stateCall(String method, [Map<String, Object?>? args]) async {
    try {
      final map = await _channel.invokeMapMethod<Object?, Object?>(method, args);
      return map == null ? ReminderState.initial : ReminderState.fromMap(map);
    } on MissingPluginException {
      return ReminderState.initial;
    }
  }
}
