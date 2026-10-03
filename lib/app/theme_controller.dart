import 'package:flutter/material.dart';

import '../data/review_store.dart';

// light by default, can be changed from the home screen
class ThemeController extends ChangeNotifier {
  ThemeController(this._store) : _mode = _parse(_store.setting(_key));

  final ReviewStore _store;
  ThemeMode _mode;

  static const _key = 'theme';

  ThemeMode get mode => _mode;

  set mode(ThemeMode value) {
    if (value == _mode) return;
    _mode = value;
    notifyListeners();
    _store.saveSetting(_key, value.name);
  }

  static ThemeMode _parse(String? value) => switch (value) {
    'dark' => ThemeMode.dark,
    'system' => ThemeMode.system,
    _ => ThemeMode.light,
  };
}
