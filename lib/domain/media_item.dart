import 'package:flutter/foundation.dart';

import 'media_kind.dart';

@immutable
class MediaItem {
  const MediaItem({
    required this.id,
    required this.kind,
    required this.uri,
    required this.name,
    required this.mimeType,
    required this.sizeBytes,
    required this.width,
    required this.height,
    required this.duration,
    required this.takenAt,
    required this.album,
  });

  factory MediaItem.fromMap(Map<Object?, Object?> map) {
    final isVideo = map['isVideo'] == true;
    final durationMs = _int(map['durationMs']);
    final takenAtMs = _int(map['takenAt']);
    return MediaItem(
      id: _int(map['id']),
      kind: isVideo ? MediaKind.video : MediaKind.photo,
      uri: map['uri'] as String? ?? '',
      name: map['name'] as String? ?? '',
      mimeType: map['mime'] as String? ?? '',
      sizeBytes: _int(map['size']),
      width: _int(map['width']),
      height: _int(map['height']),
      duration: isVideo && durationMs > 0 ? Duration(milliseconds: durationMs) : null,
      takenAt: takenAtMs > 0 ? DateTime.fromMillisecondsSinceEpoch(takenAtMs) : null,
      album: (map['album'] as String?)?.trim().isNotEmpty == true ? map['album'] as String : null,
    );
  }

  final int id;
  final MediaKind kind;

  final String uri;
  final String name;
  final String mimeType;
  final int sizeBytes;

  // already rotated, 0 if unknown
  final int width;
  final int height;
  final Duration? duration;
  final DateTime? takenAt;
  final String? album;

  bool get isVideo => kind == MediaKind.video;

  double? get aspectRatio => width > 0 && height > 0 ? width / height : null;

  String get heroTag => 'media-$id';

  @override
  bool operator ==(Object other) => other is MediaItem && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'MediaItem($id, ${kind.name}, $name)';
}

int _int(Object? value) => value is num ? value.toInt() : 0;
