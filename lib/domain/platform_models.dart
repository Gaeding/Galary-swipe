import 'package:flutter/foundation.dart';

import 'media_item.dart';

enum MediaAccess {
  unknown,
  granted,

  // Android 14 "select photos" access
  limited,
  denied,

  // don't ask again, only Settings can fix it
  permanentlyDenied;

  bool get canRead => this == granted || this == limited;

  static MediaAccess parse(String? value) => switch (value) {
    'granted' => granted,
    'limited' => limited,
    'permanentlyDenied' => permanentlyDenied,
    'denied' => denied,
    _ => unknown,
  };
}

@immutable
class DeviceCapabilities {
  const DeviceCapabilities({required this.sdkInt, required this.supportsTrash, required this.filesDir});

  factory DeviceCapabilities.fromMap(Map<String, Object?> map, {required String fallbackDir}) {
    return DeviceCapabilities(
      sdkInt: (map['sdkInt'] as num?)?.toInt() ?? 0,
      supportsTrash: map['supportsTrash'] == true,
      filesDir: map['filesDir'] as String? ?? fallbackDir,
    );
  }

  final int sdkInt;

  // Android 11+. Below that deletes are permanent.
  final bool supportsTrash;

  final String filesDir;
}

@immutable
class TrashedItem {
  const TrashedItem({required this.item, required this.expiresAt, required this.path});

  factory TrashedItem.fromMap(Map<Object?, Object?> map) {
    final expires = (map['expiresAt'] as num?)?.toInt() ?? 0;
    return TrashedItem(
      item: MediaItem.fromMap(map),
      expiresAt: expires > 0 ? DateTime.fromMillisecondsSinceEpoch(expires) : null,
      path: map['path'] as String?,
    );
  }

  final MediaItem item;

  final DateTime? expiresAt;

  // trashed files can't be opened by uri, the path is needed for thumbnails
  final String? path;

  int daysLeft(DateTime now) {
    final expires = expiresAt;
    if (expires == null) return 30;
    final hours = expires.difference(now).inHours;
    return hours <= 0 ? 0 : (hours / 24).ceil();
  }
}

enum TrashStatus { done, cancelled, failed }

@immutable
class TrashResult {
  const TrashResult({required this.status, this.removedIds = const {}, this.message});

  const TrashResult.cancelled() : this(status: TrashStatus.cancelled);

  const TrashResult.failed(String? message) : this(status: TrashStatus.failed, message: message);

  final TrashStatus status;

  // ids that actually changed (re-checked against MediaStore)
  final Set<int> removedIds;
  final String? message;
}

class MediaUnavailableException implements Exception {
  const MediaUnavailableException(this.id, {required this.missing, this.message});

  final int id;
  final bool missing;
  final String? message;

  @override
  String toString() => 'MediaUnavailableException($id, missing: $missing, $message)';
}
