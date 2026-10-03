import 'package:flutter/services.dart';

import '../domain/platform_models.dart';

class PermissionsApi {
  PermissionsApi({MethodChannel? channel}) : _channel = channel ?? const MethodChannel('galswipe/permissions');

  final MethodChannel _channel;

  Future<MediaAccess> status() => _call('status');

  Future<MediaAccess> request() => _call('request');

  Future<void> openSettings() async {
    try {
      await _channel.invokeMethod<void>('openSettings');
    } on PlatformException {
      // Nothing sensible to do if Settings can't be opened.
    } on MissingPluginException {
      // Not running on Android.
    }
  }

  Future<MediaAccess> _call(String method) async {
    try {
      return MediaAccess.parse(await _channel.invokeMethod<String>(method));
    } on PlatformException {
      return MediaAccess.denied;
    } on MissingPluginException {
      return MediaAccess.denied;
    }
  }
}
