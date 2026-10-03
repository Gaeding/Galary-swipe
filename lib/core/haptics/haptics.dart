import 'dart:async';

import 'package:flutter/services.dart';

enum HapticEvent {
  dragStart,
  approach,
  commit,
  release,

  // keep and delete get different patterns, see HapticsBridge.kt
  keep,
  delete,
  decide,
  land,
  undo,
  success,
  reject,
  tap,
  toggle,
}

// Goes through HapticsBridge.kt. Falls back to Flutter's HapticFeedback if
// the channel isn't registered (tests, desktop).
class Haptics {
  Haptics({MethodChannel? channel}) : _channel = channel ?? const MethodChannel('galswipe/haptics');

  final MethodChannel _channel;
  bool _nativeAvailable = true;
  final Map<HapticEvent, DateTime> _last = {};

  // drop repeats of the same event, otherwise fast drags turn into a buzz
  static const _minGap = Duration(milliseconds: 45);

  void play(HapticEvent event) {
    final now = DateTime.now();
    final last = _last[event];
    if (last != null && now.difference(last) < _minGap) return;
    _last[event] = now;

    if (!_nativeAvailable) {
      _fallback(event);
      return;
    }
    unawaited(_perform(event));
  }

  Future<void> _perform(HapticEvent event) async {
    try {
      await _channel.invokeMethod<bool>('perform', {'type': event.name});
    } on MissingPluginException {
      _nativeAvailable = false;
      _fallback(event);
    } on PlatformException {
      // no vibrator, nothing to do
    }
  }

  void _fallback(HapticEvent event) {
    switch (event) {
      case HapticEvent.dragStart:
      case HapticEvent.approach:
      case HapticEvent.release:
      case HapticEvent.undo:
      case HapticEvent.toggle:
      case HapticEvent.land:
        unawaited(HapticFeedback.selectionClick());
      case HapticEvent.commit:
      case HapticEvent.tap:
      case HapticEvent.decide:
      case HapticEvent.keep:
        unawaited(HapticFeedback.lightImpact());
      case HapticEvent.delete:
      case HapticEvent.success:
      case HapticEvent.reject:
        unawaited(HapticFeedback.mediumImpact());
    }
  }
}
