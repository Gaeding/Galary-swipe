import 'package:flutter_test/flutter_test.dart';
import 'package:galswipe/data/media_repository.dart';
import 'package:galswipe/data/review_store.dart';
import 'package:galswipe/domain/cleaning_mode.dart';
import 'package:galswipe/domain/media_item.dart';
import 'package:galswipe/domain/media_ref.dart';
import 'package:galswipe/domain/session_progress.dart';
import 'package:galswipe/domain/platform_models.dart';
import 'package:galswipe/features/session/session_controller.dart';

import 'support/fakes.dart';

void main() {
  late List<MediaItem> items;
  late FakeMediaStoreApi api;
  late ReviewStore store;

  SessionController createSession() {
    final session = SessionController(
      mode: CleaningMode.all,
      refs: [for (final i in items) refFor(i)],
      repository: MediaRepository(api),
      reviewStore: store,
    );
    addTearDown(session.dispose);
    return session;
  }

  setUp(() {
    items = [
      fakeItem(1, size: 100),
      fakeItem(2, size: 200, video: true),
      fakeItem(3, size: 300),
      fakeItem(4, size: 400),
    ];
    api = FakeMediaStoreApi(items);
    store = ReviewStore.memory();
  });

  test('resolves metadata lazily and exposes the top card', () async {
    final session = createSession();
    expect(session.peek(0), isNull, reason: 'nothing is loaded synchronously');
    await pumpEventQueue();
    expect(session.peek(0)?.id, 1);
    expect(session.peek(1)?.id, 2);
    expect(session.total, 4);
    expect(session.sessionBytes, 1000);
  });

  test('keep marks the item as reviewed; delete only queues it', () async {
    final session = createSession();
    await pumpEventQueue();

    session.decide(Decision.keep);
    session.decide(Decision.delete);

    expect(session.position, 2);
    expect(session.reviewedCount, 2);
    expect(store.isKept(1), isTrue);
    expect(store.isKept(2), isFalse);
    expect(session.queue.length, 1);
    expect(session.queue.videoCount, 1);
    expect(session.queue.bytes, 200);
  });

  test('undo restores position, queue and kept state in order', () async {
    final session = createSession();
    await pumpEventQueue();
    session
      ..decide(Decision.keep)
      ..decide(Decision.delete);

    final second = session.undo();
    expect(second?.decision, Decision.delete);
    expect(session.queue.isEmpty, isTrue);
    expect(session.peek(0)?.id, 2);

    final first = session.undo();
    expect(first?.decision, Decision.keep);
    expect(store.isKept(1), isFalse);
    expect(session.position, 0);
    expect(session.canUndo, isFalse);
    expect(session.undo(), isNull);
  });

  test('items that vanished from the device are skipped', () async {
    api.missing.add(2);
    final session = createSession();
    await pumpEventQueue();

    expect(session.total, 3);
    expect(session.skippedUnavailable, 1);
    session.decide(Decision.keep);
    expect(session.peek(0)?.id, 3);
  });

  test('keeping from the queue moves items to kept', () async {
    final session = createSession();
    await pumpEventQueue();
    session
      ..decide(Decision.delete)
      ..decide(Decision.delete);

    session.keepFromQueue([1]);
    expect(session.queue.length, 1);
    expect(store.isKept(1), isTrue);

    // Undoing that decision now reverts a "keep".
    session.undo();
    session.undo();
    expect(store.isKept(1), isFalse);
  });

  test('a trash result frees space and closes undo history', () async {
    final session = createSession();
    await pumpEventQueue();
    session
      ..decide(Decision.delete)
      ..decide(Decision.delete)
      ..decide(Decision.keep);

    session.applyTrashResult(const TrashResult(status: TrashStatus.done, removedIds: {1}));

    expect(session.deletedCount, 1);
    expect(session.freedBytes, 100);
    expect(session.queue.length, 1, reason: 'item 2 was not removed and stays queued');
    expect(session.canUndo, isFalse);
  });

  test('a snapshot captures the selection and counts for pausing', () async {
    final session = createSession();
    await pumpEventQueue();
    session
      ..decide(Decision.keep)
      ..decide(Decision.delete);

    final progress = session.snapshot();
    expect(progress.modeId, 'all');
    expect(progress.queuedIds, [2]);
    expect(progress.reviewed, 2);
    expect(progress.kept, 1);
    expect(progress.remaining, 2);
    expect(progress.queuedBytes, 200);
    expect(progress.isResumable, isTrue);
  });

  test('resuming restores the selection and continues the counts', () async {
    final paused = SessionProgress(
      modeId: 'all',
      modeTitle: 'All media',
      queuedIds: const [2],
      reviewed: 2,
      kept: 1,
      remaining: 2,
      queuedBytes: 200,
      updatedAt: DateTime(2026),
    );
    final session = SessionController(
      mode: CleaningMode.all,
      // Items 1 (kept) and 2 (queued) are excluded by the caller.
      refs: [refFor(items[2]), refFor(items[3])],
      repository: MediaRepository(api),
      reviewStore: store,
      resumeFrom: paused,
    );
    addTearDown(session.dispose);
    await pumpEventQueue();

    expect(session.queue.items.map((i) => i.id), [2]);
    expect(session.overallPosition, 2);
    expect(session.overallTotal, 4);
    expect(session.peek(0)?.id, 3);

    session.decide(Decision.keep);
    expect(session.reviewedCount, 3);
    expect(session.keptCount, 2);
  });

  test('album modes match by gallery folder', () {
    final camera = CleaningMode.album(7, 'Camera');
    expect(camera.id, 'album:7');
    expect(camera.isAlbum, isTrue);
    const inCamera = MediaRef(id: 1, sizeBytes: 1, flags: MediaFlags.photo, albumId: 7);
    const inWhatsApp = MediaRef(id: 2, sizeBytes: 1, flags: MediaFlags.photo, albumId: 9);
    expect(camera.select([inCamera, inWhatsApp]).map((r) => r.id), [1]);
  });

  test('completes after the last decision', () async {
    final session = createSession();
    await pumpEventQueue();
    for (var i = 0; i < 4; i++) {
      await pumpEventQueue();
      session.decide(Decision.keep);
    }
    expect(session.isComplete, isTrue);
    expect(session.progress, 1);
  });
}
