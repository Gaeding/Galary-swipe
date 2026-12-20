import 'package:flutter/widgets.dart';

import '../data/review_store.dart';

enum AppLanguage {
  system(null),
  german('de'),
  english('en');

  const AppLanguage(this.code);

  // null = follow the phone's language
  final String? code;

  Locale? get locale => code == null ? null : Locale(code!);

  // shown in its own language so it can be found whatever the app is set to
  String? get nativeName => switch (this) {
    german => 'Deutsch',
    english => 'English',
    system => null,
  };

  static AppLanguage parse(String? value) => values.firstWhere((l) => l.code == value, orElse: () => system);
}

// app language, follows the phone unless picked in the settings sheet
class LocaleController extends ChangeNotifier {
  LocaleController(this._store) : _language = AppLanguage.parse(_store.setting(_key));

  final ReviewStore _store;
  AppLanguage _language;

  static const _key = 'language';

  AppLanguage get language => _language;

  set language(AppLanguage value) {
    if (value == _language) return;
    _language = value;
    notifyListeners();
    _store.saveSetting(_key, value.code ?? 'system');
  }
}
