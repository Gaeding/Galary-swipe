import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../data/media_repository.dart';
import '../../data/review_store.dart';
import '../../domain/cleaning_mode.dart';
import '../../domain/library_index.dart';
import '../../domain/media_ref.dart';
import '../../domain/platform_models.dart';
import '../../domain/session_progress.dart';
import '../../platform/permissions_api.dart';

enum LibraryStatus { idle, loading, ready, failed }

@immutable
class ModeSummary {
  const ModeSummary({required this.remaining, required this.remainingBytes, required this.total});

  static const zero = ModeSummary(remaining: 0, remainingBytes: 0, total: 0);

  final int remaining;
  final int remainingBytes;

  final int total;

  bool get isEmpty => total == 0;
  bool get isDone => total > 0 && remaining == 0;
  double get reviewedFraction => total == 0 ? 0 : (total - remaining) / total;
}

// Permission + library index + counts for every mode/album.
// Rechecks on resume, permission and files can change while we're in the background.
class LibraryController extends ChangeNotifier with WidgetsBindingObserver {
  LibraryController({
    required PermissionsApi permissions,
    required MediaRepository repository,
    required ReviewStore reviewStore,
  }) : _permissions = permissions,
       _repository = repository,
       _reviewStore = reviewStore;

  final PermissionsApi _permissions;
  final MediaRepository _repository;
  final ReviewStore _reviewStore;

  MediaAccess _access = MediaAccess.unknown;
  LibraryStatus _status = LibraryStatus.idle;
  LibraryIndex _index = LibraryIndex.empty;
  Map<String, ModeSummary> _summaries = const {};
  Map<String, List<MediaRef>> _previews = const {};
  List<CleaningMode> _albums = const [];
  bool _requesting = false;
  bool _suspended = false;
  int _refreshGeneration = 0;
  DateTime? _indexLoadedAt;
  CleaningMode? _newPhotosMode;

  MediaAccess get access => _access;
  LibraryStatus get status => _status;
  int get libraryCount => _index.length;
  int get keptCount => _reviewStore.keptCount;
  bool get hasLoaded => _status == LibraryStatus.ready || _index.length > 0;

  List<CleaningMode> get albums => _albums;

  // the reminder round, null until reminders were switched on once
  CleaningMode? get newPhotosMode => _newPhotosMode;

  // when the current index was queried. A finished reminder round starts the next one from here,
  // anything added later wasn't in that round's list.
  DateTime? get indexLoadedAt => _indexLoadedAt;

  set newPhotosSince(DateTime? since) {
    final current = _newPhotosMode;
    if (since == null ? current == null : current != null && _newPhotosSinceValue == since) return;
    _newPhotosSinceValue = since;
    _newPhotosMode = since == null ? null : CleaningMode.newSince(since);
    if (hasLoaded) _recompute();
    notifyListeners();
  }

  DateTime? _newPhotosSinceValue;

  SessionProgress? get pausedSession => _reviewStore.progress;

  ModeSummary summary(CleaningMode mode) => _summaries[mode.id] ?? ModeSummary.zero;

  // newest few unreviewed items, used for covers
  List<MediaRef> preview(CleaningMode mode) => _previews[mode.id] ?? const [];

  CleaningMode? modeById(String id) {
    if (id == CleaningMode.newPhotosId) return _newPhotosMode ?? CleaningMode.photos;
    for (final m in CleaningMode.values) {
      if (m.id == id) return m;
    }
    for (final m in _albums) {
      if (m.id == id) return m;
    }
    return null;
  }

  Future<void> start() async {
    WidgetsBinding.instance.addObserver(this);
    await _checkAccess();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> requestAccess() async {
    _requesting = true;
    try {
      _setAccess(await _permissions.request());
    } finally {
      _requesting = false;
    }
    if (_access.canRead) await refresh();
  }

  Future<void> openSettings() => _permissions.openSettings();

  // no point re-indexing in the background during a session, it has its own list
  set suspended(bool value) => _suspended = value;

  Future<void> refresh({bool silent = false}) async {
    if (!_access.canRead) return;
    final generation = ++_refreshGeneration;
    if (!silent || !hasLoaded) {
      _status = LibraryStatus.loading;
      notifyListeners();
    }
    try {
      final queriedAt = DateTime.now();
      final index = await _repository.loadIndex();
      if (generation != _refreshGeneration) return;
      _index = index;
      _indexLoadedAt = queriedAt;
      _recompute();
      _status = LibraryStatus.ready;
    } on Object catch (e) {
      if (generation != _refreshGeneration) return;
      debugPrint('LibraryController: index failed ($e)');
      // keep the old index if a background refresh fails
      if (!silent || !hasLoaded) _status = LibraryStatus.failed;
    }
    notifyListeners();
  }

  // exclude = ids already in a paused session's queue
  List<MediaRef> sessionRefs(CleaningMode mode, {Set<int> exclude = const {}}) =>
      mode.select(_index.refs.where((r) => !_reviewStore.isKept(r.id) && !exclude.contains(r.id)));

  Future<void> onSessionFinished() async {
    _recompute();
    notifyListeners();
    await refresh(silent: true);
  }

  Future<void> discardPausedSession() async {
    await _reviewStore.clearProgress();
    notifyListeners();
  }

  Future<void> resetReviewHistory() async {
    await _reviewStore.clearKept();
    _recompute();
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || _requesting) return;
    unawaited(_onResume());
  }

  Future<void> _onResume() async {
    final before = _access;
    final now = await _permissions.status();
    _setAccess(now);
    if (!now.canRead) return;
    if (!before.canRead || before != now) {
      await refresh();
    } else if (!_suspended) {
      await refresh(silent: true);
    }
  }

  Future<void> _checkAccess() async {
    _setAccess(await _permissions.status());
    if (_access.canRead) await refresh();
  }

  void _setAccess(MediaAccess access) {
    if (access == _access) return;
    _access = access;
    if (!access.canRead) {
      _index = LibraryIndex.empty;
      _summaries = const {};
      _previews = const {};
      _albums = const [];
      _status = LibraryStatus.idle;
    }
    notifyListeners();
  }

  // single pass over everything, a few ms even with 50k items
  void _recompute() {
    const previewCount = 4;
    final albumModes = {for (final e in _index.albumNames.entries) e.key: CleaningMode.album(e.key, e.value)};
    final modes = [...CleaningMode.values, ?_newPhotosMode];
    final counts = <String, List<int>>{
      for (final m in modes) m.id: [0, 0, 0],
    };
    final previews = <String, List<MediaRef>>{for (final m in modes) m.id: <MediaRef>[]};
    final albumAny = <String, MediaRef>{};

    void count(String id, MediaRef ref, bool kept) {
      final c = counts.putIfAbsent(id, () => [0, 0, 0]);
      c[2]++;
      if (kept) return;
      c[0]++;
      c[1] += ref.sizeBytes;
      final p = previews.putIfAbsent(id, () => <MediaRef>[]);
      if (p.length < previewCount) p.add(ref);
    }

    for (final ref in _index.refs) {
      final kept = _reviewStore.isKept(ref.id);
      for (final mode in modes) {
        if (mode.matches(ref)) count(mode.id, ref, kept);
      }
      final album = albumModes[ref.albumId];
      if (album != null) {
        count(album.id, ref, kept);
        albumAny.putIfAbsent(album.id, () => ref);
      }
    }

    // large files preview should match the session order (biggest first)
    previews[CleaningMode.largeFiles.id] = CleaningMode.largeFiles
        .select(_index.refs.where((r) => !_reviewStore.isKept(r.id)))
        .take(previewCount)
        .toList();

    // fully reviewed albums still need a cover
    for (final e in albumAny.entries) {
      final p = previews[e.key];
      if (p == null || p.isEmpty) previews[e.key] = [e.value];
    }

    _summaries = {
      for (final e in counts.entries)
        e.key: ModeSummary(remaining: e.value[0], remainingBytes: e.value[1], total: e.value[2]),
    };
    _previews = previews;
    _albums = albumModes.values.toList()..sort((a, b) => summary(b).total.compareTo(summary(a).total));
  }
}
