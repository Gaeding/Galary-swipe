import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../../domain/media_item.dart';

class DeleteQueue extends ChangeNotifier {
  final LinkedHashMap<int, MediaItem> _items = LinkedHashMap();
  int _bytes = 0;
  int _videos = 0;

  int get length => _items.length;
  bool get isEmpty => _items.isEmpty;
  bool get isNotEmpty => _items.isNotEmpty;
  int get bytes => _bytes;
  int get videoCount => _videos;
  int get photoCount => _items.length - _videos;
  List<MediaItem> get items => List.unmodifiable(_items.values);

  bool contains(int id) => _items.containsKey(id);

  void add(MediaItem item) {
    if (_items.containsKey(item.id)) return;
    _items[item.id] = item;
    _bytes += item.sizeBytes;
    if (item.isVideo) _videos++;
    notifyListeners();
  }

  void remove(int id) {
    if (_remove(id)) notifyListeners();
  }

  void removeAll(Iterable<int> ids) {
    var changed = false;
    for (final id in ids) {
      changed = _remove(id) || changed;
    }
    if (changed) notifyListeners();
  }

  bool _remove(int id) {
    final item = _items.remove(id);
    if (item == null) return false;
    _bytes -= item.sizeBytes;
    if (item.isVideo) _videos--;
    return true;
  }
}
