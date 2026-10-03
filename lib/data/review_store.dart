import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../domain/session_progress.dart';
import '../domain/session_record.dart';

// Everything saved between launches, all in the app's private files dir:
// kept ids (raw int64s), the paused session, last session summary, settings.
// Writes go to a .tmp file first and get renamed so a crash can't leave half a file.
class ReviewStore {
  ReviewStore._(this._dir, this._kept, this._lastSession, this._progress, this._settings);

  static Future<ReviewStore> open(String directoryPath) async {
    final dir = Directory(directoryPath);
    final kept = <int>{};

    try {
      final keptFile = File('${dir.path}/$_keptFileName');
      if (await keptFile.exists()) {
        final bytes = Uint8List.fromList(await keptFile.readAsBytes());
        kept.addAll(bytes.buffer.asInt64List(0, bytes.lengthInBytes ~/ 8));
      }
    } on Object catch (e) {
      debugPrint('ReviewStore: could not read kept ids ($e)');
    }

    final last = await _readJson(dir, _sessionFileName);
    final progress = await _readJson(dir, _progressFileName);
    final settings = await _readJson(dir, _settingsFileName);

    return ReviewStore._(
      dir,
      kept,
      last == null ? null : SessionRecord.fromJson(last),
      progress == null ? null : SessionProgress.fromJson(progress),
      settings ?? <String, Object?>{},
    );
  }

  // for tests
  @visibleForTesting
  ReviewStore.memory() : this._(null, <int>{}, null, null, <String, Object?>{});

  static const _keptFileName = 'kept_ids.bin';
  static const _sessionFileName = 'last_session.json';
  static const _progressFileName = 'session_progress.json';
  static const _settingsFileName = 'settings.json';

  final Directory? _dir;
  final Set<int> _kept;
  SessionRecord? _lastSession;
  SessionProgress? _progress;
  bool _progressDirty = false;
  final Map<String, Object?> _settings;
  Timer? _saveTimer;

  int get keptCount => _kept.length;
  bool isKept(int id) => _kept.contains(id);
  SessionRecord? get lastSession => _lastSession;

  SessionProgress? get progress => _progress?.isResumable == true ? _progress : null;

  void markKept(int id) {
    if (_kept.add(id)) _scheduleSave();
  }

  void markAllKept(Iterable<int> ids) {
    var changed = false;
    for (final id in ids) {
      changed = _kept.add(id) || changed;
    }
    if (changed) _scheduleSave();
  }

  void unmarkKept(int id) {
    if (_kept.remove(id)) _scheduleSave();
  }

  Future<void> clearKept() async {
    _kept.clear();
    await flush();
  }

  // called on every swipe, the actual write is debounced
  void saveProgress(SessionProgress progress) {
    _progress = progress;
    _progressDirty = true;
    _scheduleSave();
  }

  Future<void> clearProgress() async {
    _progress = null;
    _progressDirty = false;
    final dir = _dir;
    if (dir == null) return;
    try {
      final file = File('${dir.path}/$_progressFileName');
      if (await file.exists()) await file.delete();
    } on Object catch (e) {
      debugPrint('ReviewStore: could not clear progress ($e)');
    }
  }

  Future<void> recordSession(SessionRecord record) async {
    _lastSession = record;
    final dir = _dir;
    if (dir == null) return;
    await _writeAtomic(File('${dir.path}/$_sessionFileName'), utf8.encode(jsonEncode(record.toJson())));
  }

  String? setting(String key) => _settings[key] as String?;

  Future<void> saveSetting(String key, String value) async {
    _settings[key] = value;
    final dir = _dir;
    if (dir == null) return;
    await _writeAtomic(File('${dir.path}/$_settingsFileName'), utf8.encode(jsonEncode(_settings)));
  }

  Future<void> flush() async {
    _saveTimer?.cancel();
    _saveTimer = null;
    final dir = _dir;
    if (dir == null) return;
    final bytes = Int64List.fromList(_kept.toList(growable: false)).buffer.asUint8List();
    await _writeAtomic(File('${dir.path}/$_keptFileName'), bytes);

    final progress = _progress;
    if (_progressDirty && progress != null) {
      _progressDirty = false;
      await _writeAtomic(File('${dir.path}/$_progressFileName'), utf8.encode(jsonEncode(progress.toJson())));
    }
  }

  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 800), () => unawaited(flush()));
  }

  static Future<Map<String, Object?>?> _readJson(Directory dir, String name) async {
    try {
      final file = File('${dir.path}/$name');
      if (!await file.exists()) return null;
      final json = jsonDecode(await file.readAsString());
      return json is Map<String, Object?> ? json : null;
    } on Object catch (e) {
      debugPrint('ReviewStore: could not read $name ($e)');
      return null;
    }
  }

  Future<void> _writeAtomic(File target, List<int> bytes) async {
    try {
      await target.parent.create(recursive: true);
      final temp = File('${target.path}.tmp');
      await temp.writeAsBytes(bytes, flush: true);
      await temp.rename(target.path);
    } on Object catch (e) {
      debugPrint('ReviewStore: write failed for ${target.path} ($e)');
    }
  }
}
