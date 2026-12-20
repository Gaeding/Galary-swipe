import 'package:flutter/foundation.dart';

import 'media_kind.dart';

// must match the flags in MediaStoreBridge.kt
abstract final class MediaFlags {
  static const photo = 1;
  static const video = 2;
  static const screenshot = 4;
  static const screenRecording = 8;
}

@immutable
class MediaRef {
  const MediaRef({required this.id, required this.sizeBytes, required this.flags, this.albumId = 0, this.addedAt = 0});

  final int id;
  final int sizeBytes;
  final int flags;

  // bucket id (Camera, WhatsApp Images, ...)
  final int albumId;

  // seconds since epoch, when the file showed up on the phone (MediaStore DATE_ADDED).
  // 0 = unknown. Reminder rounds pick photos by this.
  final int addedAt;

  MediaKind get kind => isVideo ? MediaKind.video : MediaKind.photo;
  bool get isVideo => flags & MediaFlags.video != 0;
  bool get isPhoto => !isVideo;
  bool get isScreenshot => flags & MediaFlags.screenshot != 0;
  bool get isScreenRecording => flags & MediaFlags.screenRecording != 0;

  @override
  bool operator ==(Object other) => other is MediaRef && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
