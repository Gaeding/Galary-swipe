import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:galswipe/core/haptics/haptics.dart';
import 'package:galswipe/features/session/session_controller.dart';
import 'package:galswipe/features/session/swipe/swipe_controller.dart';

import 'support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late RecordingHaptics haptics;
  late SwipeController swipe;

  setUp(() {
    haptics = RecordingHaptics();
    swipe = SwipeController(vsync: const TestVSync(), haptics: haptics)..setBounds(const Size(400, 600));
  });

  tearDown(() => swipe.dispose());

  // small steps like a real finger
  void drag(Offset total, {int steps = 20, Offset from = const Offset(200, 150)}) {
    swipe.start(from);
    for (var i = 0; i < steps; i++) {
      swipe.update(total / steps.toDouble());
    }
  }

  test('threshold is 30% of the width with a sensible minimum', () {
    expect(swipe.threshold, 120);
    swipe.setBounds(const Size(200, 400));
    expect(swipe.threshold, 88);
  });

  test('a slow drag past the threshold commits in its direction', () {
    drag(const Offset(140, 10));
    final release = swipe.end(Offset.zero);
    expect(release.decision, Decision.keep);
    expect(swipe.offset, Offset.zero, reason: 'the controller is ready for the next card');

    drag(const Offset(-140, 0));
    expect(swipe.end(Offset.zero).decision, Decision.delete);
  });

  test('a short drag springs back instead of committing', () {
    drag(const Offset(60, 0));
    final release = swipe.end(Offset.zero);
    expect(release.decision, isNull);
    expect(release.undo, isFalse);
    expect(swipe.isSettling, isTrue);
  });

  test('a quick flick commits even before the threshold', () {
    drag(const Offset(-45, 0), steps: 3);
    expect(swipe.end(const Offset(-1400, 0)).decision, Decision.delete);
  });

  test('flicking back toward the centre cancels a committed drag', () {
    drag(const Offset(160, 0));
    expect(swipe.end(const Offset(-1200, 0)).decision, isNull);
  });

  test('rotation is tiny near the centre and follows the grab point', () {
    drag(const Offset(8, 0), steps: 2);
    expect(swipe.rotation.abs(), lessThan(0.005));

    swipe.cancel();
    swipe.reset();
    drag(const Offset(200, 0), from: const Offset(200, 100));
    final topGrab = swipe.rotation;
    swipe.reset();
    drag(const Offset(200, 0), from: const Offset(200, 500));
    final bottomGrab = swipe.rotation;

    expect(topGrab, greaterThan(0));
    expect(bottomGrab, lessThan(0));
  });

  test('haptics mark approach and commit once, with hysteresis', () {
    drag(const Offset(130, 0));
    expect(haptics.events, [HapticEvent.dragStart, HapticEvent.approach, HapticEvent.commit]);

    // Hover just under the threshold: still inside the hysteresis band.
    swipe.update(const Offset(-15, 0));
    expect(haptics.events.last, HapticEvent.commit);

    // Back out properly.
    swipe.update(const Offset(-20, 0));
    expect(haptics.events.last, HapticEvent.release);
  });

  test('pulling down requests undo only when there is something to undo', () {
    swipe.canUndo = true;
    drag(const Offset(0, 140));
    expect(swipe.isPulling, isTrue);
    expect(swipe.offset.dx, 0, reason: 'pull is vertical only');
    expect(swipe.offset.dy, lessThan(96), reason: 'the card rubber-bands');
    expect(swipe.end(Offset.zero).undo, isTrue);

    swipe.reset();
    swipe.canUndo = false;
    drag(const Offset(0, 140));
    expect(swipe.end(Offset.zero).undo, isFalse);
  });
}
