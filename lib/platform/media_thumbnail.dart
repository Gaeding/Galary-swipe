import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../domain/media_item.dart';
import '../domain/media_kind.dart';
import 'media_store_api.dart';

// ImageProvider so thumbnails go through Flutter's ImageCache (dedupe, LRU, precache).
@immutable
class MediaThumbnail extends ImageProvider<MediaThumbnail> {
  const MediaThumbnail(this.id, this.kind, {required this.maxSide, this.ambient = false, this.path});

  MediaThumbnail.of(MediaItem item, {required int maxSide, bool ambient = false})
    : this(item.id, item.kind, maxSide: maxSide, ambient: ambient);

  // set in main(). Can't be a field, providers compare by value
  static late MediaStoreApi loader;

  final int id;
  final MediaKind kind;
  final int maxSide;
  final bool ambient;

  // for trashed items (uri doesn't work). Not part of ==, the id is enough
  final String? path;

  static const _buckets = [256, 384, 512, 768, 1080, 1440, 1920, 2560];

  // round up to a bucket so different widgets share cache entries
  static int bucket(double logicalSide, double devicePixelRatio) {
    final pixels = logicalSide * devicePixelRatio;
    for (final b in _buckets) {
      if (pixels <= b) return b;
    }
    return _buckets.last;
  }

  // card, viewer placeholder and precache all use this so they hit the same entry
  static int cardSide(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return bucket(size.longestSide * 0.72, MediaQuery.devicePixelRatioOf(context));
  }

  static int gridSide(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return bucket(size.shortestSide / 3, MediaQuery.devicePixelRatioOf(context));
  }

  static int fullSide(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return bucket(size.longestSide * 1.4, MediaQuery.devicePixelRatioOf(context));
  }

  @override
  Future<MediaThumbnail> obtainKey(ImageConfiguration configuration) => SynchronousFuture<MediaThumbnail>(this);

  @override
  ImageStreamCompleter loadImage(MediaThumbnail key, ImageDecoderCallback decode) {
    return OneFrameImageStreamCompleter(
      _load(key, decode),
      informationCollector: () => [DiagnosticsProperty<MediaThumbnail>('Thumbnail', key)],
    );
  }

  Future<ImageInfo> _load(MediaThumbnail key, ImageDecoderCallback decode) async {
    final bytes = await loader.loadThumbnail(
      id: key.id,
      kind: key.kind,
      maxSide: key.maxSide,
      ambient: key.ambient,
      path: key.path,
    );
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final codec = await decode(buffer);
    try {
      final frame = await codec.getNextFrame();
      return ImageInfo(image: frame.image);
    } finally {
      codec.dispose();
    }
  }

  @override
  bool operator ==(Object other) =>
      other is MediaThumbnail &&
      other.id == id &&
      other.kind == kind &&
      other.maxSide == maxSide &&
      other.ambient == ambient;

  @override
  int get hashCode => Object.hash(id, kind, maxSide, ambient);

  @override
  String toString() => 'MediaThumbnail($id, $maxSide${ambient ? ', ambient' : ''})';
}
