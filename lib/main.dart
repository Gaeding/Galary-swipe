import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/app.dart';
import 'app/app_scope.dart';
import 'app/locale_controller.dart';
import 'app/theme_controller.dart';
import 'core/haptics/haptics.dart';
import 'data/media_repository.dart';
import 'data/review_store.dart';
import 'features/library/library_controller.dart';
import 'features/reminders/reminder_controller.dart';
import 'platform/media_store_api.dart';
import 'platform/media_thumbnail.dart';
import 'platform/permissions_api.dart';
import 'platform/reminder_api.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['Geist'], await rootBundle.loadString('assets/fonts/OFL.txt'));
    yield LicenseEntryWithLineBreaks([
      'Bricolage Grotesque',
    ], await rootBundle.loadString('assets/fonts/OFL-Bricolage.txt'));
  });

  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await _lockPortraitOnPhones();

  // card thumbnails are a few MB each once decoded, keep the cache bounded
  PaintingBinding.instance.imageCache
    ..maximumSize = 300
    ..maximumSizeBytes = 160 << 20;

  final mediaStore = MediaStoreApi();
  MediaThumbnail.loader = mediaStore;
  final capabilities = await mediaStore.capabilities();
  final reviewStore = await ReviewStore.open(capabilities.filesDir);
  final repository = MediaRepository(mediaStore);
  final library = LibraryController(permissions: PermissionsApi(), repository: repository, reviewStore: reviewStore);
  final reminders = ReminderController(ReminderApi());
  // the "new photos" round follows the reminder's start date
  reminders.addListener(() => library.newPhotosSince = reminders.state.since);

  runApp(
    GalSwipeApp(
      dependencies: AppDependencies(
        capabilities: capabilities,
        repository: repository,
        reviewStore: reviewStore,
        haptics: Haptics(),
        library: library,
        theme: ThemeController(reviewStore),
        locale: LocaleController(reviewStore),
        reminders: reminders,
      ),
    ),
  );

  unawaited(reminders.start());
  unawaited(library.start());
}

// portrait only on phones
Future<void> _lockPortraitOnPhones() async {
  final view = ui.PlatformDispatcher.instance.implicitView;
  if (view == null) return;
  final shortestSide = view.physicalSize.shortestSide / view.devicePixelRatio;
  if (shortestSide < 600) {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }
}
