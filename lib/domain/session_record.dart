import 'package:flutter/foundation.dart';

// shown as "Last session" on the home screen
@immutable
class SessionRecord {
  const SessionRecord({
    required this.reviewed,
    required this.deleted,
    required this.bytesFreed,
    required this.finishedAt,
  });

  factory SessionRecord.fromJson(Map<String, Object?> json) => SessionRecord(
    reviewed: (json['reviewed'] as num?)?.toInt() ?? 0,
    deleted: (json['deleted'] as num?)?.toInt() ?? 0,
    bytesFreed: (json['bytesFreed'] as num?)?.toInt() ?? 0,
    finishedAt: DateTime.fromMillisecondsSinceEpoch((json['finishedAt'] as num?)?.toInt() ?? 0),
  );

  final int reviewed;
  final int deleted;
  final int bytesFreed;
  final DateTime finishedAt;

  Map<String, Object?> toJson() => {
    'reviewed': reviewed,
    'deleted': deleted,
    'bytesFreed': bytesFreed,
    'finishedAt': finishedAt.millisecondsSinceEpoch,
  };
}
