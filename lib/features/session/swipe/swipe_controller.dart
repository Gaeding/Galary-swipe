import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../../../core/haptics/haptics.dart';
import '../../../core/motion/motion.dart';
import '../session_controller.dart';

enum SwipeGesture {
  // hasn't moved enough to tell yet
  pending,

  swipe,

  // pull down = undo
  pull,
}

enum _Zone { idle, approaching, committed }

@immutable
class SwipeRelease {
  const SwipeRelease._(this.decision, this.undo, this.offset, this.velocity, this.rotation, this.grabSign);

  const SwipeRelease.none() : this._(null, false, Offset.zero, Offset.zero, 0, 1);

  const SwipeRelease.undo() : this._(null, true, Offset.zero, Offset.zero, 0, 1);

  const SwipeRelease.commit({
    required Decision decision,
    required Offset offset,
    required Offset velocity,
    required double rotation,
    required double grabSign,
  }) : this._(decision, false, offset, velocity, rotation, grabSign);

  final Decision? decision;
  final bool undo;

  // the flying card starts from here
  final Offset offset;
  final Offset velocity;
  final double rotation;
  final double grabSign;
}

// Drag physics for the top card. Rotation/scale are derived from the offset so
// there's nothing extra to keep in sync. Springs use the real release velocity.
// Widgets listen to this directly, no setState while dragging.
class SwipeController extends ChangeNotifier {
  SwipeController({required TickerProvider vsync, required Haptics haptics}) : _haptics = haptics {
    _ticker = vsync.createTicker(_onTick);
  }

  final Haptics _haptics;
  late final Ticker _ticker;

  Size _bounds = Size.zero;
  Offset _offset = Offset.zero;
  Offset _finger = Offset.zero;
  double _grabSign = 1;
  SwipeGesture? _gesture;
  _Zone _zone = _Zone.idle;
  bool _pullArmed = false;

  SpringSimulation? _springX;
  SpringSimulation? _springY;

  bool canUndo = false;

  // system "remove animations" setting
  bool reduceMotion = false;

  // radians
  static const maxRotation = 0.3;

  static const pullDistance = 110.0;

  Offset get offset => _offset;
  Size get bounds => _bounds;
  double get grabSign => _grabSign;
  bool get isDragging => _gesture != null;
  bool get isPulling => _gesture == SwipeGesture.pull;
  bool get isPullArmed => _pullArmed;
  bool get isSettling => _ticker.isActive;

  // 30% of the card width
  double get threshold => math.max(88, _bounds.width * 0.3);

  // -1..1 at the threshold, positive = keep
  double get progress => isPulling ? 0 : _offset.dx / threshold;

  double get pullProgress => isPulling ? (_finger.dy / pullDistance).clamp(0.0, 1.4) : 0;

  // x^2/(x+k) so small drags barely tilt. Flipped when grabbed by the bottom half,
  // like a real card pivoting under your finger.
  double get rotation {
    if (reduceMotion || _bounds.width == 0) return 0;
    final x = _offset.dx / _bounds.width;
    final a = x.abs();
    final eased = (a * a) / (a + 0.12);
    return x.sign * _grabSign * math.min(eased, 1.3) * maxRotation;
  }

  double get travelScale => 1 - 0.035 * progress.abs().clamp(0.0, 1.0);

  void setBounds(Size size) => _bounds = size;

  void start(Offset localPosition) {
    _stopSimulation();
    _grabSign = localPosition.dy < _bounds.height / 2 ? 1 : -1;
    _finger = _offset;
    _gesture = SwipeGesture.pending;
    _zone = _Zone.idle;
    _pullArmed = false;
  }

  void update(Offset delta) {
    if (_gesture == null) return;
    _finger += delta;

    if (_gesture == SwipeGesture.pending) {
      final dy = _finger.dy;
      final dx = _finger.dx;
      _gesture = dy > 0 && dy.abs() > dx.abs() * 1.4 ? SwipeGesture.pull : SwipeGesture.swipe;
      _haptics.play(HapticEvent.dragStart);
    }

    if (_gesture == SwipeGesture.swipe) {
      // damp vertical a bit
      _offset = Offset(_finger.dx, _finger.dy * 0.85);
      _updateZone();
    } else {
      // rubber band
      final limit = canUndo ? 96.0 : 36.0;
      _offset = Offset(0, _rubberBand(_finger.dy, limit));
      _updatePull();
    }
    notifyListeners();
  }

  SwipeRelease end(Offset velocity) {
    final gesture = _gesture;
    _gesture = null;
    final wasArmed = _pullArmed;
    _pullArmed = false;
    _zone = _Zone.idle;

    if (gesture == SwipeGesture.pull) {
      final flicked = velocity.dy > 900 && _finger.dy > 40;
      _settle(Offset(0, velocity.dy.clamp(-2000, 2000)));
      return canUndo && (wasArmed || flicked) ? const SwipeRelease.undo() : const SwipeRelease.none();
    }
    if (gesture != SwipeGesture.swipe) {
      _settle(Offset.zero);
      return const SwipeRelease.none();
    }

    final dx = _offset.dx;
    final vx = velocity.dx;
    final flick = vx.abs() > 650 && vx.sign == dx.sign && dx.abs() > 24;
    // flicking back towards the middle cancels, even past the threshold
    final flickedBack = vx.abs() > 650 && vx.sign != dx.sign && dx != 0;
    final commit = !flickedBack && (dx.abs() >= threshold || flick);

    if (!commit) {
      _settle(velocity);
      return const SwipeRelease.none();
    }

    final release = SwipeRelease.commit(
      decision: dx > 0 ? Decision.keep : Decision.delete,
      offset: _offset,
      velocity: velocity,
      rotation: rotation,
      grabSign: _grabSign,
    );
    // the deck takes it from here (flying card), reset for the next one
    _offset = Offset.zero;
    _finger = Offset.zero;
    notifyListeners();
    return release;
  }

  void cancel() {
    if (_gesture == null) return;
    _gesture = null;
    _pullArmed = false;
    _zone = _Zone.idle;
    _settle(Offset.zero);
  }

  // undo: start off screen on the side it left and spring back in
  void enterFrom(Decision side) {
    _stopSimulation();
    _gesture = null;
    _grabSign = 1;
    if (reduceMotion || _bounds.isEmpty) {
      _offset = Offset.zero;
      notifyListeners();
      return;
    }
    final direction = side == Decision.keep ? 1.0 : -1.0;
    _offset = Offset(direction * _bounds.width * 1.1, -_bounds.height * 0.03);
    _runSpring(Motion.returnSpring, Offset(-direction * 900, 0));
  }

  void reset() {
    _stopSimulation();
    _gesture = null;
    _offset = Offset.zero;
    _finger = Offset.zero;
    notifyListeners();
  }

  void _settle(Offset velocity) {
    if (reduceMotion) {
      _offset = Offset.zero;
      notifyListeners();
      return;
    }
    _runSpring(Motion.cardSpring, velocity);
  }

  void _runSpring(SpringDescription spring, Offset velocity) {
    _springX = SpringSimulation(spring, _offset.dx, 0, velocity.dx, tolerance: Motion.pixelTolerance);
    _springY = SpringSimulation(spring, _offset.dy, 0, velocity.dy, tolerance: Motion.pixelTolerance);
    _ticker
      ..stop()
      ..start();
  }

  void _onTick(Duration elapsed) {
    final sx = _springX;
    final sy = _springY;
    if (sx == null || sy == null) {
      _ticker.stop();
      return;
    }
    final t = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
    if (sx.isDone(t) && sy.isDone(t)) {
      _offset = Offset.zero;
      _stopSimulation();
    } else {
      _offset = Offset(sx.x(t), sy.x(t));
    }
    notifyListeners();
  }

  void _stopSimulation() {
    _ticker.stop();
    _springX = null;
    _springY = null;
  }

  // hysteresis so hovering around the threshold doesn't keep buzzing
  void _updateZone() {
    final p = _offset.dx.abs() / threshold;
    final next = switch (_zone) {
      _Zone.idle => p >= 1 ? _Zone.committed : (p >= 0.6 ? _Zone.approaching : _Zone.idle),
      _Zone.approaching => p >= 1 ? _Zone.committed : (p < 0.45 ? _Zone.idle : _Zone.approaching),
      _Zone.committed => p < 0.92 ? (p >= 0.45 ? _Zone.approaching : _Zone.idle) : _Zone.committed,
    };
    if (next == _zone) return;
    if (next == _Zone.committed) {
      _haptics.play(HapticEvent.commit);
    } else if (_zone == _Zone.committed) {
      _haptics.play(HapticEvent.release);
    } else if (next == _Zone.approaching) {
      _haptics.play(HapticEvent.approach);
    }
    _zone = next;
  }

  void _updatePull() {
    if (!canUndo) return;
    final d = _finger.dy;
    if (!_pullArmed && d >= pullDistance) {
      _pullArmed = true;
      _haptics.play(HapticEvent.commit);
    } else if (_pullArmed && d < pullDistance * 0.85) {
      _pullArmed = false;
      _haptics.play(HapticEvent.release);
    }
  }

  static double _rubberBand(double distance, double limit) {
    if (distance <= 0) return distance * 0.25;
    return limit * (1 - 1 / (distance / limit + 1));
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}
