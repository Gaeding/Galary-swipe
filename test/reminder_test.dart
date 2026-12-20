import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:galswipe/core/format/formatters.dart';
import 'package:galswipe/data/media_repository.dart';
import 'package:galswipe/data/review_store.dart';
import 'package:galswipe/domain/cleaning_mode.dart';
import 'package:galswipe/domain/library_index.dart';
import 'package:galswipe/domain/media_item.dart';
import 'package:galswipe/domain/media_ref.dart';
import 'package:galswipe/domain/platform_models.dart';
import 'package:galswipe/domain/reminder.dart';
import 'package:galswipe/features/library/library_controller.dart';
import 'package:galswipe/features/reminders/reminder_controller.dart';
import 'package:galswipe/features/reminders/reminder_format.dart';
import 'package:galswipe/l10n/app_localizations.dart';
import 'package:galswipe/platform/media_store_api.dart';
import 'package:galswipe/platform/permissions_api.dart';
import 'package:galswipe/platform/reminder_api.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

int _seconds(DateTime d) => d.millisecondsSinceEpoch ~/ 1000;

MediaRef _ref(int id, DateTime added, {bool video = false}) =>
    MediaRef(id: id, sizeBytes: 1000, flags: video ? MediaFlags.video : MediaFlags.photo, addedAt: _seconds(added));

class _IndexApi extends MediaStoreApi {
  _IndexApi(this.refs);

  final List<MediaRef> refs;

  @override
  Future<LibraryIndex> loadIndex() async => LibraryIndex(refs);

  @override
  Future<List<MediaItem>> loadMetadata(List<int> ids) async => const [];
}

class _GrantedPermissions extends PermissionsApi {
  @override
  Future<MediaAccess> status() async => MediaAccess.granted;
}

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final de = lookupAppLocalizations(const Locale('de'));

  setUpAll(initializeDateFormatting);

  TestWidgetsFlutterBinding.ensureInitialized();

  group('ReminderInterval', () {
    test('labels', () {
      expect(ReminderInterval.weekly.label(de), 'alle 7 Tage');
      expect(ReminderInterval.monthly.label(de), 'jeden Monat');
      expect(ReminderInterval.quarterly.label(de), 'alle 3 Monate');
      expect(const ReminderInterval.days(1).label(de), 'jeden Tag');
      expect(ReminderInterval.weekly.shortLabel(de), '1 Woche');
      expect(ReminderInterval.quarterly.shortLabel(de), '3 Monate');
      expect(ReminderInterval.weekly.label(en), 'every 7 days');
      expect(ReminderInterval.monthly.shortLabel(en), '1 month');
    });

    test('presets', () {
      expect(const ReminderInterval.days(7).isPreset, isTrue);
      expect(const ReminderInterval.days(14).isPreset, isFalse);
    });
  });

  test('ReminderState reads what the native side sends', () {
    final state = ReminderState.fromMap({
      'enabled': true,
      'unit': 'months',
      'count': 3,
      'hour': 20,
      'minute': 30,
      'sinceMillis': DateTime(2026, 12, 13).millisecondsSinceEpoch,
      'nextAtMillis': DateTime(2027, 3, 13, 20, 30).millisecondsSinceEpoch,
      'notificationsAllowed': false,
    });
    expect(state.enabled, isTrue);
    expect(state.interval, ReminderInterval.quarterly);
    expect(state.hour, 20);
    expect(state.minute, 30);
    expect(state.since, DateTime(2026, 12, 13));
    expect(state.nextAt, DateTime(2027, 3, 13, 20, 30));
    expect(state.notificationsAllowed, isFalse);

    final empty = ReminderState.fromMap({});
    expect(empty.enabled, isFalse);
    expect(empty.interval, ReminderInterval.weekly);
    expect(empty.since, isNull);
    expect(empty.nextAt, isNull);
  });

  group('CleaningMode.newSince', () {
    final since = DateTime(2026, 12, 13, 12);

    test('takes photos added since the date, from every folder, oldest first', () {
      final refs = [
        _ref(5, DateTime(2026, 12, 19)),
        _ref(4, DateTime(2026, 12, 18), video: true),
        _ref(3, DateTime(2026, 12, 15)),
        MediaRef(
          id: 6,
          sizeBytes: 1,
          flags: MediaFlags.photo | MediaFlags.screenshot,
          addedAt: _seconds(DateTime(2026, 12, 14)),
        ),
        _ref(2, since),
        _ref(1, DateTime(2026, 12, 13, 11, 59)),
      ];
      final selected = CleaningMode.newSince(since).select(refs);
      expect([for (final r in selected) r.id], [2, 6, 3, 5]);
    });

    test('has a stable id so a paused round can be resumed', () {
      expect(CleaningMode.newSince(since).id, CleaningMode.newPhotosId);
      expect(CleaningMode.newSince(since), CleaningMode.newSince(DateTime(2020)));
    });
  });

  test('LibraryController counts new photos that are not kept yet', () async {
    final since = DateTime(2026, 12, 13);
    final store = ReviewStore.memory();
    final library = LibraryController(
      permissions: _GrantedPermissions(),
      repository: MediaRepository(
        _IndexApi([_ref(3, DateTime(2026, 12, 18)), _ref(2, DateTime(2026, 12, 15)), _ref(1, DateTime(2026, 12, 1))]),
      ),
      reviewStore: store,
    );
    await library.start();
    expect(library.newPhotosMode, isNull);
    expect(library.indexLoadedAt, isNotNull);

    library.newPhotosSince = since;
    final mode = library.newPhotosMode!;
    expect(library.summary(mode).remaining, 2);
    expect(library.modeById(CleaningMode.newPhotosId), mode);

    store.markKept(2);
    await library.onSessionFinished();
    expect(library.summary(mode).remaining, 1);
    expect([for (final r in library.sessionRefs(mode)) r.id], [3]);

    library.dispose();
  });

  group('ReminderController', () {
    const channel = MethodChannel('galswipe/reminders');
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    late List<MethodCall> calls;
    late Map<String, Object?> nativeState;
    late bool grantOnRequest;

    setUp(() {
      calls = [];
      grantOnRequest = true;
      nativeState = {
        'enabled': false,
        'unit': 'days',
        'count': 7,
        'hour': 19,
        'minute': 0,
        'sinceMillis': 0,
        'nextAtMillis': 0,
        'notificationsAllowed': false,
      };
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        switch (call.method) {
          case 'configure':
            final args = call.arguments as Map<Object?, Object?>;
            nativeState = {
              ...nativeState,
              ...args.map((k, v) => MapEntry(k as String, v)),
              'sinceMillis': DateTime(2026, 12, 20).millisecondsSinceEpoch,
              'nextAtMillis': DateTime(2026, 12, 27, 19).millisecondsSinceEpoch,
            };
            return nativeState;
          case 'completeRound':
            nativeState = {...nativeState, 'sinceMillis': (call.arguments as Map<Object?, Object?>)['sinceMillis']};
            return nativeState;
          case 'requestNotificationPermission':
            nativeState = {...nativeState, 'notificationsAllowed': grantOnRequest};
            return grantOnRequest;
          case 'scheduleTest':
            return DateTime(2026, 12, 20, 12, 1).millisecondsSinceEpoch;
          case 'takeOpenRequest':
            return true;
          case 'state':
            return nativeState;
        }
        return null;
      });
    });

    tearDown(() => messenger.setMockMethodCallHandler(channel, null));

    test('asks for notifications when switching reminders on', () async {
      final controller = ReminderController(ReminderApi());
      await controller.start();
      expect(controller.openRequested, isTrue, reason: 'app was opened from the notification');
      expect(controller.takeOpenRequest(), isTrue);
      expect(controller.takeOpenRequest(), isFalse);

      final ok = await controller.configure(enabled: true, interval: ReminderInterval.monthly, hour: 8, minute: 15);
      expect(ok, isTrue);
      expect(calls.map((c) => c.method), containsAllInOrder(['requestNotificationPermission', 'configure']));
      final configure = calls.firstWhere((c) => c.method == 'configure').arguments as Map<Object?, Object?>;
      expect(configure, {'enabled': true, 'unit': 'months', 'count': 1, 'hour': 8, 'minute': 15});
      expect(controller.state.enabled, isTrue);
      expect(controller.roundSince, DateTime(2026, 12, 20));
      expect(controller.state.nextAt, DateTime(2026, 12, 27, 19));
      controller.dispose();
    });

    test('still saves when notifications stay blocked', () async {
      grantOnRequest = false;
      final controller = ReminderController(ReminderApi());
      await controller.start();
      final ok = await controller.configure(enabled: true, interval: ReminderInterval.weekly, hour: 19, minute: 0);
      expect(ok, isFalse);
      expect(controller.state.enabled, isTrue);
      controller.dispose();
    });

    test('test reminder asks for notifications first', () async {
      final controller = ReminderController(ReminderApi());
      await controller.start();
      expect(await controller.sendTest(), isTrue);
      expect(calls.map((c) => c.method), containsAllInOrder(['requestNotificationPermission', 'scheduleTest']));

      calls.clear();
      grantOnRequest = false;
      nativeState = {...nativeState, 'notificationsAllowed': false};
      await controller.requestNotifications();
      expect(await controller.sendTest(), isFalse);
      expect(calls.map((c) => c.method), isNot(contains('scheduleTest')));
      controller.dispose();
    });

    test('a finished round moves the start date', () async {
      final controller = ReminderController(ReminderApi());
      await controller.start();
      await controller.configure(enabled: true, interval: ReminderInterval.weekly, hour: 19, minute: 0);
      final cutoff = DateTime(2026, 12, 27, 19, 5);
      await controller.completeRound(cutoff);
      expect(controller.roundSince, cutoff);
      controller.dispose();
    });

    test('tapping the notification while the app is open requests the round', () async {
      final controller = ReminderController(ReminderApi());
      await controller.start();
      controller.takeOpenRequest();
      var notified = false;
      controller.addListener(() => notified = true);
      await messenger.handlePlatformMessage(
        channel.name,
        const StandardMethodCodec().encodeMethodCall(const MethodCall('openRound')),
        (_) {},
      );
      expect(notified, isTrue);
      expect(controller.openRequested, isTrue);
      controller.dispose();
    });
  });

  group('German formatting', () {
    final now = DateTime(2026, 12, 20, 11);

    setUp(() => Intl.defaultLocale = 'de');
    tearDown(() => Intl.defaultLocale = null);

    test('days', () {
      expect(formatDay(DateTime(2026, 12, 13), now: now), '13. Dez.');
      expect(formatDay(DateTime(2026, 3, 1), now: now), '1. März');
      expect(formatDay(DateTime(2025, 5, 2), now: now), '2. Mai 2025');
    });

    test('next reminder', () {
      expect(formatReminderTime(de, DateTime(2026, 12, 20, 19), now: now), 'heute, 19:00');
      expect(formatReminderTime(de, DateTime(2026, 12, 21, 8, 5), now: now), 'morgen, 08:05');
      expect(formatReminderTime(de, DateTime(2026, 12, 26, 19), now: now), 'Sa., 26. Dez., 19:00');
      expect(formatReminderTime(de, DateTime(2027, 1, 20, 19), now: now), 'Mi., 20. Jan. 2027, 19:00');
    });

    test('counts', () {
      expect(de.newPhotoCount(1), '1 neues Foto');
      expect(de.newPhotoCount(1432), '1.432 neue Fotos');
    });
  });

  group('English formatting', () {
    final now = DateTime(2026, 12, 20, 11);

    setUp(() => Intl.defaultLocale = 'en');
    tearDown(() => Intl.defaultLocale = null);

    test('next reminder', () {
      expect(formatReminderTime(en, DateTime(2026, 12, 21, 19), now: now), 'tomorrow, 7:00\u202fPM');
      expect(formatReminderTime(en, DateTime(2026, 12, 26, 19), now: now), 'Sat, Dec 26, 7:00\u202fPM');
      expect(en.newPhotoCount(1432), '1,432 new photos');
    });
  });

  test('LibraryIndex keeps the date column', () {
    final index = LibraryIndex.fromColumns(
      ids: Int64List.fromList([1, 2]),
      sizes: Int64List.fromList([10, 20]),
      flags: Uint8List.fromList([MediaFlags.photo, MediaFlags.photo]),
      added: Int64List.fromList([1700000000, 1700000100]),
    );
    expect([for (final r in index.refs) r.addedAt], [1700000000, 1700000100]);
  });
}
