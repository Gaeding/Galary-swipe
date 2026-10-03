import 'package:flutter_test/flutter_test.dart';
import 'package:galswipe/core/format/formatters.dart';
import 'package:galswipe/domain/cleaning_mode.dart';
import 'package:galswipe/domain/media_ref.dart';

void main() {
  group('formatBytes', () {
    test('uses decimal units and sensible precision', () {
      expect(formatBytes(0), '0 MB');
      expect(formatBytes(512), '512 B');
      expect(formatBytes(4200), '4 KB');
      expect(formatBytes(4200000), '4.2 MB');
      expect(formatBytes(845000000), '845 MB');
      expect(formatBytes(2800000000), '2.8 GB');
      expect(formatBytes(3000000000), '3 GB');
      expect(formatBytes(12400000000), '12 GB');
    });
  });

  test('formatCount groups thousands', () {
    expect(formatCount(7), '7');
    expect(formatCount(12480), '12,480');
    expect(formatCount(1234567), '1,234,567');
  });

  test('formatDuration', () {
    expect(formatDuration(const Duration(seconds: 42)), '0:42');
    expect(formatDuration(const Duration(minutes: 12, seconds: 3)), '12:03');
    expect(formatDuration(const Duration(hours: 1, minutes: 2, seconds: 33)), '1:02:33');
  });

  test('formatDate is relative when close, absolute otherwise', () {
    final now = DateTime(2026, 9, 30, 15);
    expect(formatDate(DateTime(2026, 9, 30, 8), now: now), 'Today');
    expect(formatDate(DateTime(2026, 9, 29, 23), now: now), 'Yesterday');
    expect(formatDate(DateTime(2026, 3, 12), now: now), '12 Mar');
    expect(formatDate(DateTime(2024, 3, 12), now: now), '12 Mar 2024');
    expect(formatRelativeDay(DateTime(2026, 9, 27), now: now), '3 days ago');
  });

  group('CleaningMode', () {
    const photo = MediaRef(id: 1, sizeBytes: 3000000, flags: MediaFlags.photo);
    const screenshot = MediaRef(id: 2, sizeBytes: 400000, flags: MediaFlags.photo | MediaFlags.screenshot);
    const smallVideo = MediaRef(id: 3, sizeBytes: 9000000, flags: MediaFlags.video);
    const bigVideo = MediaRef(id: 4, sizeBytes: 900000000, flags: MediaFlags.video);
    const bigPhoto = MediaRef(id: 5, sizeBytes: 30000000, flags: MediaFlags.photo);
    const all = [photo, screenshot, smallVideo, bigVideo, bigPhoto];

    List<int> ids(CleaningMode mode) => [for (final r in mode.select(all)) r.id];

    test('filters by kind and flags, keeping library order', () {
      expect(ids(CleaningMode.all), [1, 2, 3, 4, 5]);
      expect(ids(CleaningMode.photos), [1, 2, 5]);
      expect(ids(CleaningMode.videos), [3, 4]);
      expect(ids(CleaningMode.screenshots), [2]);
    });

    test('large files are sorted biggest first', () {
      expect(ids(CleaningMode.largeFiles), [4, 5]);
    });
  });
}
