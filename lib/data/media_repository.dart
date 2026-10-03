import 'dart:collection';

import '../domain/library_index.dart';
import '../domain/media_item.dart';
import '../domain/platform_models.dart';
import '../platform/media_store_api.dart';

// Platform api + a small LRU of metadata so going back / undo doesn't
// query MediaStore again.
class MediaRepository {
  MediaRepository(this._api);

  final MediaStoreApi _api;
  final LinkedHashMap<int, MediaItem> _cache = LinkedHashMap();

  static const _cacheCapacity = 600;

  Future<LibraryIndex> loadIndex() => _api.loadIndex();

  /// Ids that no longer exist just aren't in the map.
  Future<Map<int, MediaItem>> resolve(List<int> ids) async {
    final result = <int, MediaItem>{};
    final toFetch = <int>[];
    for (final id in ids) {
      final hit = _cache.remove(id);
      if (hit != null) {
        _cache[id] = hit;
        result[id] = hit;
      } else {
        toFetch.add(id);
      }
    }
    if (toFetch.isNotEmpty) {
      for (final item in await _api.loadMetadata(toFetch)) {
        _put(item);
        result[item.id] = item;
      }
    }
    return result;
  }

  Future<TrashResult> trash(List<MediaItem> items) async {
    final result = await _api.trash(items);
    result.removedIds.forEach(_cache.remove);
    return result;
  }

  Future<List<TrashedItem>> loadTrash() => _api.loadTrash();

  Future<TrashResult> restore(List<MediaItem> items) => _api.restore(items);

  Future<TrashResult> deleteForever(List<MediaItem> items) => _api.deleteForever(items);

  void _put(MediaItem item) {
    _cache.remove(item.id);
    _cache[item.id] = item;
    while (_cache.length > _cacheCapacity) {
      _cache.remove(_cache.keys.first);
    }
  }
}
