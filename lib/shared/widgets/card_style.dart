import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

abstract final class CardStyle {
  static const outerRadius = 30.0;

  static const innerRadius = 20.0;

  static const frame = 10.0;

  static const caption = 62.0;

  // lift 0..1, shadow gets bigger/softer when the card is picked up
  static List<BoxShadow> shadows(AppColors c, {double lift = 0, double opacity = 1}) {
    final l = lift.clamp(0.0, 1.0);
    return [
      BoxShadow(
        color: c.shadow.withValues(alpha: (0.16 + 0.1 * l) * opacity),
        blurRadius: 26 + 30 * l,
        offset: Offset(0, 12 + 16 * l),
        spreadRadius: -4,
      ),
      BoxShadow(
        color: c.shadow.withValues(alpha: 0.08 * opacity),
        blurRadius: 3,
        offset: const Offset(0, 1),
      ),
    ];
  }
}
