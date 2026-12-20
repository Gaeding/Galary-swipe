import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';

import '../domain/library_index.dart';
import '../domain/media_item.dart';
import '../domain/media_kind.dart';
import '../domain/platform_models.dart';

class MediaStoreApi {
  MediaStoreApi({MethodChannel? channel}) : _channel = channel ?? const MethodChannel('galswipe/media');

  final MethodChannel _channel;

  Future<DeviceCapabilities> capabilities() async {
    final fallbackDir = Directory.systemTemp.path;
    try {
      final map = await _channel.invokeMapMethod<String, Object?>('capabilities');
      return DeviceCapabilities.fromMap(map ?? const {}, fallbackDir: fallbackDir);
    } on MissingPluginException {
      return DeviceCapabilities(sdkInt: 0, supportsTrash: false, filesDir: fallbackDir);
    } on PlatformException {
      return DeviceCapabilities(sdkInt: 0, supportsTrash: false, filesDir: fallbackDir);
    }
  }

  Future<LibraryIndex> loadIndex() async {
    final map = await _channel.invokeMapMethod<String, Object?>('loadIndex');
    if (map == null) return LibraryIndex.empty;
    final albumIds = map['albumIds'] as Int64List? ?? Int64List(0);
    final albumNames = map['albumNames'] as List<Object?>? ?? const [];
    return LibraryIndex.fromColumns(
      ids: map['ids'] as Int64List? ?? Int64List(0),
      sizes: map['sizes'] as Int64List? ?? Int64List(0),
      flags: map['flags'] as Uint8List? ?? Uint8List(0),
      albums: map['buckets'] as Int64List?,
      added: map['added'] as Int64List?,
      albumNames: {
        for (var i = 0; i < albumIds.length && i < albumNames.length; i++)
          albumIds[i]: (albumNames[i] as String?) ?? 'Album',
      },
    );
  }

  /// Same order as [ids], missing ones are dropped.
  Future<List<MediaItem>> loadMetadata(List<int> ids) async {
    if (ids.isEmpty) return const [];
    final list = await _channel.invokeListMethod<Object?>('loadMetadata', {'ids': Int64List.fromList(ids)});
    return [
      for (final entry in list ?? const <Object?>[])
        if (entry is Map) MediaItem.fromMap(entry),
    ];
  }

  // ambient = tiny blurred version for the letterbox background
  Future<Uint8List> loadThumbnail({
    required int id,
    required MediaKind kind,
    required int maxSide,
    bool ambient = false,
    int quality = 88,
    String? path,
  }) async {
    try {
      final bytes = await _channel.invokeMethod<Uint8List>('loadThumbnail', {
        'id': id,
        'isVideo': kind == MediaKind.video,
        'maxSide': maxSide,
        'ambient': ambient,
        'quality': quality,
        'path': ?path,
      });
      if (bytes == null || bytes.isEmpty) {
        throw MediaUnavailableException(id, missing: false, message: 'empty thumbnail');
      }
      return bytes;
    } on PlatformException catch (e) {
      throw MediaUnavailableException(id, missing: e.code == 'not_found', message: e.message);
    }
  }

  // Android 11+ shows the system confirm dialog, older versions delete directly
  Future<TrashResult> trash(List<MediaItem> items) => _systemAction('trash', items);

  Future<List<TrashedItem>> loadTrash() async {
    final list = await _channel.invokeListMethod<Object?>('loadTrash');
    return [
      for (final entry in list ?? const <Object?>[])
        if (entry is Map) TrashedItem.fromMap(entry),
    ];
  }

  // removedIds = restored ids here
  Future<TrashResult> restore(List<MediaItem> items) => _systemAction('restore', items);

  Future<TrashResult> deleteForever(List<MediaItem> items) => _systemAction('deleteForever', items);

  Future<TrashResult> _systemAction(String method, List<MediaItem> items) async {
    if (items.isEmpty) return const TrashResult(status: TrashStatus.done);
    try {
      final map = await _channel.invokeMapMethod<String, Object?>(method, {
        'ids': Int64List.fromList([for (final i in items) i.id]),
        'isVideo': Uint8List.fromList([for (final i in items) i.isVideo ? 1 : 0]),
      });
      final status = map?['status'];
      if (status == 'cancelled') return const TrashResult.cancelled();
      final affected = map?['affected'] as Int64List? ?? Int64List(0);
      return TrashResult(status: TrashStatus.done, removedIds: affected.toSet());
    } on PlatformException catch (e) {
      return TrashResult.failed(e.message);
    } on MissingPluginException catch (e) {
      return TrashResult.failed(e.message);
    }
  }
}
