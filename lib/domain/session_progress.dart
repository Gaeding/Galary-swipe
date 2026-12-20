import 'package:flutter/foundation.dart';

import '../l10n/app_localizations.dart';
import 'cleaning_mode.dart';

// Saved on pause (or when the app gets killed) so a session can be resumed.
// Kept ids are stored separately in ReviewStore, this is just the queue + counts.
@immutable
class SessionProgress {
  const SessionProgress({
    required this.modeId,
    required this.modeTitle,
    required this.queuedIds,
    required this.reviewed,
    required this.kept,
    required this.remaining,
    required this.queuedBytes,
    required this.updatedAt,
  });

  factory SessionProgress.fromJson(Map<String, Object?> json) => SessionProgress(
    modeId: json['modeId'] as String? ?? 'all',
    modeTitle: json['modeTitle'] as String? ?? 'All media',
    queuedIds: [for (final id in (json['queuedIds'] as List<Object?>? ?? const [])) (id as num).toInt()],
    reviewed: (json['reviewed'] as num?)?.toInt() ?? 0,
    kept: (json['kept'] as num?)?.toInt() ?? 0,
    remaining: (json['remaining'] as num?)?.toInt() ?? 0,
    queuedBytes: (json['queuedBytes'] as num?)?.toInt() ?? 0,
    updatedAt: DateTime.fromMillisecondsSinceEpoch((json['updatedAt'] as num?)?.toInt() ?? 0),
  );

  final String modeId;

  // album name for album sessions, fixed modes are looked up by id (see title)
  final String modeTitle;

  String title(AppLocalizations l10n) => CleaningMode.titleForId(modeId, l10n) ?? modeTitle;

  final List<int> queuedIds;
  final int reviewed;
  final int kept;

  final int remaining;
  final int queuedBytes;
  final DateTime updatedAt;

  int get total => reviewed + remaining;
  double get fraction => total == 0 ? 1 : reviewed / total;

  bool get isResumable => remaining > 0 || queuedIds.isNotEmpty;

  Map<String, Object?> toJson() => {
    'modeId': modeId,
    'modeTitle': modeTitle,
    'queuedIds': queuedIds,
    'reviewed': reviewed,
    'kept': kept,
    'remaining': remaining,
    'queuedBytes': queuedBytes,
    'updatedAt': updatedAt.millisecondsSinceEpoch,
  };
}
