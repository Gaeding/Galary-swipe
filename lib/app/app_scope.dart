import 'package:flutter/widgets.dart';

import '../core/haptics/haptics.dart';
import '../data/media_repository.dart';
import '../data/review_store.dart';
import '../domain/platform_models.dart';
import '../features/library/library_controller.dart';
import '../features/reminders/reminder_controller.dart';
import 'locale_controller.dart';
import 'theme_controller.dart';

class AppDependencies {
  const AppDependencies({
    required this.capabilities,
    required this.repository,
    required this.reviewStore,
    required this.haptics,
    required this.library,
    required this.theme,
    required this.locale,
    required this.reminders,
  });

  final DeviceCapabilities capabilities;
  final MediaRepository repository;
  final ReviewStore reviewStore;
  final Haptics haptics;
  final LibraryController library;
  final ThemeController theme;
  final LocaleController locale;
  final ReminderController reminders;
}

// Plain InheritedWidget. Services never change after startup so there's
// no need for provider/riverpod here.
class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.dependencies, required super.child});

  final AppDependencies dependencies;

  static AppDependencies of(BuildContext context) {
    final dependencies = maybeOf(context);
    assert(dependencies != null, 'AppScope missing from the widget tree');
    return dependencies!;
  }

  static AppDependencies? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()?.dependencies;

  @override
  bool updateShouldNotify(AppScope oldWidget) => dependencies != oldWidget.dependencies;
}
