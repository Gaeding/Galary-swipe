import 'dart:typed_data';

import 'package:galswipe/core/haptics/haptics.dart';
import 'package:galswipe/domain/library_index.dart';
import 'package:galswipe/domain/media_item.dart';
import 'package:galswipe/domain/media_kind.dart';
import 'package:galswipe/domain/media_ref.dart';
import 'package:galswipe/domain/platform_models.dart';
import 'package:galswipe/platform/media_store_api.dart';

MediaItem fakeItem(int id, {bool video = false, int size = 1000}) => MediaItem(
  id: id,
  kind: video ? MediaKind.video : MediaKind.photo,
  uri: 'content://media/external/${video ? 'video' : 'images'}/media/$id',
  name: 'IMG_$id.jpg',
  mimeType: video ? 'video/mp4' : 'image/jpeg',
  sizeBytes: size,
  width: 3000,
  height: 4000,
  duration: video ? const Duration(seconds: 12) : null,
  takenAt: DateTime(2024, 3, 12),
  album: 'Camera',
);

MediaRef refFor(MediaItem item) =>
    MediaRef(id: item.id, sizeBytes: item.sizeBytes, flags: item.isVideo ? MediaFlags.video : MediaFlags.photo);

// items in [missing] act like they were deleted outside the app
class FakeMediaStoreApi extends MediaStoreApi {
  FakeMediaStoreApi(List<MediaItem> items) : _items = {for (final i in items) i.id: i};

  final Map<int, MediaItem> _items;
  final Set<int> missing = {};
  int metadataCalls = 0;

  @override
  Future<LibraryIndex> loadIndex() async {
    final list = _items.values.toList();
    return LibraryIndex.fromColumns(
      ids: Int64List.fromList([for (final i in list) i.id]),
      sizes: Int64List.fromList([for (final i in list) i.sizeBytes]),
      flags: Uint8List.fromList([for (final i in list) i.isVideo ? MediaFlags.video : MediaFlags.photo]),
    );
  }

  @override
  Future<List<MediaItem>> loadMetadata(List<int> ids) async {
    metadataCalls++;
    return [
      for (final id in ids)
        if (!missing.contains(id) && _items[id] != null) _items[id]!,
    ];
  }

  @override
  Future<TrashResult> trash(List<MediaItem> items) async =>
      TrashResult(status: TrashStatus.done, removedIds: {for (final i in items) i.id});
}

class RecordingHaptics extends Haptics {
  final List<HapticEvent> events = [];

  @override
  void play(HapticEvent event) => events.add(event);
}
