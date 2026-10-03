import 'package:flutter/widgets.dart';

abstract final class Motion {
  static const Duration quick = Duration(milliseconds: 140);
  static const Duration short = Duration(milliseconds: 220);
  static const Duration medium = Duration(milliseconds: 320);
  static const Duration long = Duration(milliseconds: 480);

  // M3 emphasized decelerate
  static const Curve enter = Cubic(0.05, 0.7, 0.1, 1.0);

  // M3 emphasized accelerate
  static const Curve exit = Cubic(0.3, 0.0, 0.8, 0.15);

  static const Curve standard = Cubic(0.2, 0.0, 0.0, 1.0);

  // small overshoot, no wobble
  static final SpringDescription cardSpring = SpringDescription.withDampingRatio(mass: 1, stiffness: 460, ratio: 0.8);

  // a bit softer for undo so you can actually see it come back
  static final SpringDescription returnSpring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 300,
    ratio: 0.86,
  );

  static final SpringDescription pressSpring = SpringDescription.withDampingRatio(mass: 1, stiffness: 700, ratio: 0.7);

  static const Tolerance pixelTolerance = Tolerance(distance: 0.4, velocity: 8);

  static bool reduced(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}
