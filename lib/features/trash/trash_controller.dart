import 'package:flutter/foundation.dart';

import '../../data/media_repository.dart';
import '../../domain/media_item.dart';
import '../../domain/platform_models.dart';

enum TrashLoad { loading, ready, failed }

class TrashController extends ChangeNotifier {
  TrashController(this._repository);

  final MediaRepository _repository;

  List<TrashedItem> _items = const [];
  final Set<int> _selected = {};
  TrashLoad _state = TrashLoad.loading;
  bool _busy = false;
  bool _disposed = false;

  List<TrashedItem> get items => _items;
  TrashLoad get state => _state;
  bool get busy => _busy;
  bool get hasSelection => _selected.isNotEmpty;
  int get selectedCount => _selected.length;
  bool isSelected(int id) => _selected.contains(id);

  // nothing selected = everything
  List<TrashedItem> get targets => _selected.isEmpty
      ? _items
      : [
          for (final t in _items)
            if (_selected.contains(t.item.id)) t,
        ];

  int get totalBytes => _items.fold(0, (sum, t) => sum + t.item.sizeBytes);
  int bytesOf(List<TrashedItem> list) => list.fold(0, (sum, t) => sum + t.item.sizeBytes);

  Future<void> load() async {
    _state = TrashLoad.loading;
    _notify();
    try {
      _items = await _repository.loadTrash();
      _selected.retainAll({for (final t in _items) t.item.id});
      _state = TrashLoad.ready;
    } on Object catch (e) {
      debugPrint('TrashController: could not read trash ($e)');
      _state = TrashLoad.failed;
    }
    _notify();
  }

  void toggle(int id) {
    if (!_selected.remove(id)) _selected.add(id);
    _notify();
  }

  void clearSelection() {
    if (_selected.isEmpty) return;
    _selected.clear();
    _notify();
  }

  Future<TrashResult> restore() => _run(_repository.restore);

  Future<TrashResult> deleteForever() => _run(_repository.deleteForever);

  Future<TrashResult> _run(Future<TrashResult> Function(List<MediaItem>) action) async {
    final targets = this.targets;
    if (targets.isEmpty || _busy) return const TrashResult(status: TrashStatus.done);
    _busy = true;
    _notify();
    try {
      final result = await action([for (final t in targets) t.item]);
      if (result.status == TrashStatus.done && result.removedIds.isNotEmpty) {
        _items = [
          for (final t in _items)
            if (!result.removedIds.contains(t.item.id)) t,
        ];
        _selected.removeAll(result.removedIds);
      }
      return result;
    } finally {
      _busy = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
