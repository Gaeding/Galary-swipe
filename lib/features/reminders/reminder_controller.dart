import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../domain/reminder.dart';
import '../../platform/reminder_api.dart';

// Reminder settings + "open the round" requests from the notification.
// Refreshes on resume: the alarm may have fired (next date moved) or
// notifications may have been switched off in system settings.
class ReminderController extends ChangeNotifier with WidgetsBindingObserver {
  ReminderController(this._api) {
    _api.onOpenRound = _requestOpen;
  }

  final ReminderApi _api;

  ReminderState _state = ReminderState.initial;
  bool _openRequested = false;

  ReminderState get state => _state;

  // start of the current round, null while reminders are off
  DateTime? get roundSince => _state.enabled ? _state.since : null;

  // the home screen starts the round when this is set, see takeOpenRequest
  bool get openRequested => _openRequested;

  Future<void> start() async {
    WidgetsBinding.instance.addObserver(this);
    _state = await _api.state();
    if (await _api.takeOpenRequest()) _openRequested = true;
    notifyListeners();
  }

  // returns false if notifications are blocked, reminders are still saved then
  Future<bool> configure({
    required bool enabled,
    required ReminderInterval interval,
    required int hour,
    required int minute,
  }) async {
    var allowed = _state.notificationsAllowed;
    if (enabled && !allowed) {
      try {
        allowed = await _api.requestNotificationPermission();
      } on Object catch (e) {
        debugPrint('ReminderController: notification permission failed ($e)');
      }
    }
    _state = await _api.configure(enabled: enabled, interval: interval, hour: hour, minute: minute);
    notifyListeners();
    return !enabled || allowed;
  }

  // from the "notifications are off" note. Asks once, after that only system settings can fix it.
  Future<bool> requestNotifications() async {
    var allowed = false;
    try {
      allowed = await _api.requestNotificationPermission();
    } on Object catch (e) {
      debugPrint('ReminderController: notification permission failed ($e)');
    }
    await _reload();
    return allowed;
  }

  // debug builds: real alarm + notification in about a minute, schedule stays as it is.
  // false if notifications are blocked.
  Future<bool> sendTest() async {
    var allowed = _state.notificationsAllowed;
    if (!allowed) allowed = await requestNotifications();
    if (!allowed) return false;
    await _api.scheduleTest();
    return true;
  }

  // round finished: photos added after [since] go into the next one.
  // Also when reminders are off, so switching them back on doesn't bring old photos back.
  Future<void> completeRound(DateTime since) async {
    _state = await _api.completeRound(since);
    notifyListeners();
  }

  // the notification is built natively, so it needs to know the app's language
  void setLanguage(String languageCode) {
    if (languageCode == _language) return;
    _language = languageCode;
    unawaited(_api.setLanguage(languageCode));
  }

  String? _language;

  bool takeOpenRequest() {
    final requested = _openRequested;
    _openRequested = false;
    return requested;
  }

  void _requestOpen() {
    _openRequested = true;
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_reload());
  }

  Future<void> _reload() async {
    _state = await _api.state();
    notifyListeners();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _api.onOpenRound = null;
    super.dispose();
  }
}
