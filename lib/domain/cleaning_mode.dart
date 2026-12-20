import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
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
    required this.icon,
    required this.matches,
    this.albumName,
    this.order = MediaOrder.newestFirst,
    this.tone = ModeTone.brand,
    this.albumId,
  });

  factory CleaningMode.album(int albumId, String name) => CleaningMode(
    id: 'album:$albumId',
    albumName: name,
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
      icon: Icons.notifications_active_rounded,
      matches: (ref) => ref.isPhoto && ref.addedAt >= sinceSeconds,
      order: MediaOrder.oldestAddedFirst,
    );
  }

  static const newPhotosId = 'new';

  final String id;

  // albums are named by the phone, the fixed modes are translated (see title)
  final String? albumName;
  final IconData icon;
  final bool Function(MediaRef ref) matches;
  final MediaOrder order;
  final ModeTone tone;

  final int? albumId;

  bool get isAlbum => albumId != null;

  String title(AppLocalizations l10n) => albumName ?? titleForId(id, l10n) ?? id;

  String? caption(AppLocalizations l10n) => id == largeFiles.id ? l10n.modeLargeFilesCaption : null;

  // Title of a fixed mode by id, null for albums. A paused session only stores the id
  // (and the album name), so it shows up in whatever language the app is in now.
  static String? titleForId(String id, AppLocalizations l10n) => switch (id) {
    'all' => l10n.modeAll,
    'photos' => l10n.modePhotos,
    'videos' => l10n.modeVideos,
    'screenshots' => l10n.modeScreenshots,
    'large' => l10n.modeLargeFiles,
    newPhotosId => l10n.modeNewPhotos,
    _ => null,
  };

  static const all = CleaningMode(id: 'all', icon: Icons.photo_library_rounded, matches: _any);

  static const photos = CleaningMode(id: 'photos', icon: Icons.image_rounded, matches: _isPhoto, tone: ModeTone.blue);

  static const videos = CleaningMode(
    id: 'videos',
    icon: Icons.play_circle_rounded,
    matches: _isVideo,
    tone: ModeTone.violet,
  );

  static const screenshots = CleaningMode(
    id: 'screenshots',
    icon: Icons.screenshot_rounded,
    matches: _isScreenshot,
    tone: ModeTone.green,
  );

  static const largeFiles = CleaningMode(
    id: 'large',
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
