import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../data/media_repository.dart';
import '../../data/review_store.dart';
import '../../domain/cleaning_mode.dart';
import '../../domain/media_item.dart';
import '../../domain/media_ref.dart';
import '../../domain/platform_models.dart';
import '../../domain/session_progress.dart';
import 'delete_queue.dart';

enum Decision { keep, delete }

@immutable
class DecisionRecord {
  const DecisionRecord(this.item, this.decision, this.position);

  final MediaItem item;
  final Decision decision;

  final int position;
}

// All the session logic, no widgets. Metadata only gets loaded for a small
// window ahead of the cursor so big sessions start instantly.
class SessionController extends ChangeNotifier {
  SessionController({
    required this.mode,
    required List<MediaRef> refs,
    required MediaRepository repository,
    required ReviewStore reviewStore,
    SessionProgress? resumeFrom,
  }) : _refs = List.of(refs),
       _repository = repository,
       _reviewStore = reviewStore,
       _sessionBytes = refs.fold(0, (sum, r) => sum + r.sizeBytes),
       _reviewedBefore = resumeFrom?.reviewed ?? 0,
       _keptBefore = resumeFrom?.kept ?? 0 {
    _ensureWindow();
    final queued = resumeFrom?.queuedIds ?? const [];
    if (queued.isNotEmpty) unawaited(_restoreQueue(queued));
  }

  // from before a pause
  final int _reviewedBefore;
  final int _keptBefore;
  bool _restoringQueue = false;

  final CleaningMode mode;
  final List<MediaRef> _refs;
  final MediaRepository _repository;
  final ReviewStore _reviewStore;
  final DeleteQueue queue = DeleteQueue();
  final List<DecisionRecord> _history = [];
  final Map<int, MediaItem> _items = {};
  final Set<int> _inFlight = {};

  int _cursor = 0;
  int _sessionBytes;
  int _reviewed = 0;
  int _kept = 0;
  int _skippedUnavailable = 0;
  int _deletedCount = 0;
  int _freedBytes = 0;
  bool _loadFailed = false;
  bool _disposed = false;

  static const _lookahead = 6;
  static const _pageSize = 24;

  // current run only, overall* includes what was reviewed before a pause
  int get total => _refs.length;
  int get position => _cursor;
  int get remaining => _refs.length - _cursor;
  bool get isComplete => _cursor >= _refs.length;
  bool get isEmpty => _refs.isEmpty;
  int get sessionBytes => _sessionBytes;

  int get overallPosition => _reviewedBefore + _cursor;
  int get overallTotal => _reviewedBefore + _refs.length;
  double get progress => overallTotal == 0 ? 1 : overallPosition / overallTotal;

  bool get hasWork => _refs.isNotEmpty || queue.isNotEmpty || _restoringQueue;

  int get reviewedCount => _reviewedBefore + _reviewed;
  int get keptCount => _keptBefore + _kept;
  int get skippedUnavailable => _skippedUnavailable;

  int get deletedCount => _deletedCount;
  int get freedBytes => _freedBytes;

  bool get loadFailed => _loadFailed;
  bool get canUndo => _history.isNotEmpty;
  DecisionRecord? get lastDecision => _history.isEmpty ? null : _history.last;

  // null while loading or past the end
  MediaItem? peek(int offset) {
    final index = _cursor + offset;
    if (index < 0 || index >= _refs.length) return null;
    return _items[_refs[index].id];
  }

  bool hasItemAt(int offset) => _cursor + offset < _refs.length;

  void decide(Decision decision) {
    final item = peek(0);
    if (item == null) return;
    _history.add(DecisionRecord(item, decision, _cursor));
    _reviewed++;
    if (decision == Decision.keep) {
      _kept++;
      _reviewStore.markKept(item.id);
    } else {
      queue.add(item);
    }
    _cursor++;
    _pruneBehind();
    _ensureWindow();
    notifyListeners();
  }

  // returns the record so the deck knows which side to bring the card back from
  DecisionRecord? undo() {
    if (_history.isEmpty) return null;
    final record = _history.removeLast();
    _reviewed--;
    if (record.decision == Decision.keep) {
      _kept--;
      _reviewStore.unmarkKept(record.item.id);
    } else {
      queue.remove(record.item.id);
    }
    _cursor = record.position;
    _items[record.item.id] = record.item;
    notifyListeners();
    return record;
  }

  // file was deleted outside the app etc, just skip it
  void markUnavailable(int id) {
    if (_removeRefAtOrAfterCursor(id)) {
      _ensureWindow();
      notifyListeners();
    }
  }

  void keepFromQueue(Iterable<int> ids) {
    final list = ids.toList();
    if (list.isEmpty) return;
    queue.removeAll(list);
    _reviewStore.markAllKept(list);
    _kept += list.length;
    for (var i = 0; i < _history.length; i++) {
      final r = _history[i];
      if (list.contains(r.item.id)) _history[i] = DecisionRecord(r.item, Decision.keep, r.position);
    }
    notifyListeners();
  }

  void applyTrashResult(TrashResult result) {
    if (result.removedIds.isEmpty) return;
    final removed = queue.items.where((i) => result.removedIds.contains(i.id)).toList();
    _deletedCount += removed.length;
    _freedBytes += removed.fold<int>(0, (sum, i) => sum + i.sizeBytes);
    queue.removeAll(result.removedIds);
    // can't undo past a real delete
    _history.clear();
    notifyListeners();
  }

  SessionProgress snapshot() => SessionProgress(
    modeId: mode.id,
    modeTitle: mode.albumName ?? mode.id,
    queuedIds: [for (final i in queue.items) i.id],
    reviewed: reviewedCount,
    kept: keptCount,
    remaining: remaining,
    queuedBytes: queue.bytes,
    updatedAt: DateTime.now(),
  );

  Future<void> _restoreQueue(List<int> ids) async {
    _restoringQueue = true;
    try {
      final found = await _repository.resolve(ids);
      if (_disposed) return;
      for (final id in ids) {
        final item = found[id];
        if (item != null) queue.add(item);
      }
    } on Object catch (e) {
      debugPrint('SessionController: could not restore selection ($e)');
    } finally {
      _restoringQueue = false;
      if (!_disposed) notifyListeners();
    }
  }

  void retryLoading() {
    _loadFailed = false;
    _ensureWindow();
    notifyListeners();
  }

  void _ensureWindow() {
    if (_disposed) return;
    final end = math.min(_refs.length, _cursor + _lookahead);
    var needsFetch = false;
    for (var i = _cursor; i < end; i++) {
      final id = _refs[i].id;
      if (!_items.containsKey(id) && !_inFlight.contains(id)) {
        needsFetch = true;
        break;
      }
    }
    if (!needsFetch) return;

    // grab a whole page so the next few swipes don't wait
    final pageEnd = math.min(_refs.length, _cursor + _pageSize);
    final batch = <int>[
      for (var i = _cursor; i < pageEnd; i++)
        if (!_items.containsKey(_refs[i].id) && !_inFlight.contains(_refs[i].id)) _refs[i].id,
    ];
    if (batch.isEmpty) return;
    _inFlight.addAll(batch);
    unawaited(_fetch(batch));
  }

  Future<void> _fetch(List<int> batch) async {
    try {
      final found = await _repository.resolve(batch);
      if (_disposed) return;
      _inFlight.removeAll(batch);
      for (final id in batch) {
        final item = found[id];
        if (item != null) {
          _items[id] = item;
        } else {
          _removeRefAtOrAfterCursor(id);
        }
      }
      _loadFailed = false;
      _ensureWindow();
      notifyListeners();
    } on Object catch (e) {
      if (_disposed) return;
      debugPrint('SessionController: metadata failed ($e)');
      _inFlight.removeAll(batch);
      _loadFailed = true;
      notifyListeners();
    }
  }

  bool _removeRefAtOrAfterCursor(int id) {
    for (var i = _cursor; i < _refs.length; i++) {
      if (_refs[i].id == id) {
        _sessionBytes -= _refs[i].sizeBytes;
        _refs.removeAt(i);
        _items.remove(id);
        _skippedUnavailable++;
        return true;
      }
    }
    return false;
  }

  // undo history keeps its own refs, no need to hold these
  void _pruneBehind() {
    final index = _cursor - 40;
    if (index >= 0 && index < _refs.length) _items.remove(_refs[index].id);
  }

  @override
  void dispose() {
    _disposed = true;
    queue.dispose();
    super.dispose();
  }
}
