import 'package:flutter/material.dart';

import 'media_ref.dart';

enum MediaOrder { newestFirst, largestFirst, oldestAddedFirst }

const int largeFileThreshold = 25 * 1000 * 1000;

enum ModeTone { brand, blue, violet, green, orange }

// A filter + sort order. Albums are created at runtime (CleaningMode.album),
// the fixed ones are below. A new one only needs a flag from the native indexer.
@immutable
class CleaningMode {
  const CleaningMode({
    required this.id,
    required this.title,
    required this.itemNoun,
    required this.icon,
    required this.matches,
    this.caption,
    this.order = MediaOrder.newestFirst,
    this.tone = ModeTone.brand,
    this.albumId,
  });

  factory CleaningMode.album(int albumId, String name) => CleaningMode(
    id: 'album:$albumId',
    title: name,
    itemNoun: 'items',
    icon: Icons.folder_outlined,
    matches: (ref) => ref.albumId == albumId,
    albumId: albumId,
  );

  // Photos (not videos) that showed up on the phone since the last reminder round,
  // from every folder (camera, screenshots, WhatsApp, downloads...). Oldest first.
  // Same rule as ReminderManager.countNewPhotos on the native side.
  factory CleaningMode.newSince(DateTime since) {
    final sinceSeconds = since.millisecondsSinceEpoch ~/ 1000;
    return CleaningMode(
      id: newPhotosId,
      title: 'Neue Fotos',
      itemNoun: 'neue Fotos',
      icon: Icons.notifications_active_rounded,
      matches: (ref) => ref.isPhoto && ref.addedAt >= sinceSeconds,
      order: MediaOrder.oldestAddedFirst,
    );
  }

  static const newPhotosId = 'new';

  final String id;
  final String title;

  // "12 photos to review"
  final String itemNoun;
  final IconData icon;
  final bool Function(MediaRef ref) matches;

  final String? caption;
  final MediaOrder order;
  final ModeTone tone;

  final int? albumId;

  bool get isAlbum => albumId != null;

  static const all = CleaningMode(
    id: 'all',
    title: 'All media',
    itemNoun: 'items',
    icon: Icons.photo_library_rounded,
    matches: _any,
  );

  static const photos = CleaningMode(
    id: 'photos',
    title: 'Photos',
    itemNoun: 'photos',
    icon: Icons.image_rounded,
    matches: _isPhoto,
    tone: ModeTone.blue,
  );

  static const videos = CleaningMode(
    id: 'videos',
    title: 'Videos',
    itemNoun: 'videos',
    icon: Icons.play_circle_rounded,
    matches: _isVideo,
    tone: ModeTone.violet,
  );

  static const screenshots = CleaningMode(
    id: 'screenshots',
    title: 'Screenshots',
    itemNoun: 'screenshots',
    icon: Icons.screenshot_rounded,
    matches: _isScreenshot,
    tone: ModeTone.green,
  );

  static const largeFiles = CleaningMode(
    id: 'large',
    title: 'Large files',
    itemNoun: 'large files',
    caption: 'Over 25 MB',
    icon: Icons.data_usage_rounded,
    matches: _isLarge,
    order: MediaOrder.largestFirst,
    tone: ModeTone.orange,
  );

  static const values = [all, photos, videos, screenshots, largeFiles];

  // refs come in newest first
  List<MediaRef> select(Iterable<MediaRef> refs) {
    final selected = refs.where(matches).toList();
    if (order == MediaOrder.largestFirst) {
      selected.sort((a, b) => b.sizeBytes.compareTo(a.sizeBytes));
    } else if (order == MediaOrder.oldestAddedFirst) {
      selected.sort((a, b) => a.addedAt.compareTo(b.addedAt));
    }
    return selected;
  }

  @override
  bool operator ==(Object other) => other is CleaningMode && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

bool _any(MediaRef ref) => true;
bool _isPhoto(MediaRef ref) => ref.isPhoto;
bool _isVideo(MediaRef ref) => ref.isVideo;
bool _isScreenshot(MediaRef ref) => ref.isScreenshot;
bool _isLarge(MediaRef ref) => ref.sizeBytes >= largeFileThreshold;
