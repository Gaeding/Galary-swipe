import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/card_style.dart';
import 'swipe_controller.dart';
import '../../../l10n/l10n.dart';

class SwipeIndicatorOverlay extends StatelessWidget {
  const SwipeIndicatorOverlay({super.key, required this.swipe});

  final SwipeController swipe;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: swipe,
      builder: (context, _) => DecisionBadges(progress: swipe.progress),
    );
  }
}

// progress: -1 (delete) to 1 (keep). Stamp scales in, frame lights up at the threshold.
class DecisionBadges extends StatelessWidget {
  const DecisionBadges({super.key, required this.progress, this.compact = false});

  final double progress;

  // onboarding demo cards are tiny
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final magnitude = progress.abs();
    if (magnitude < 0.08) return const SizedBox.expand();

    final c = AppColors.of(context);
    final keep = progress > 0;
    final color = keep ? c.keep : c.delete;
    final strength = ((magnitude - 0.1) / 0.7).clamp(0.0, 1.0);
    final committed = magnitude >= 1;
    final press = Curves.easeOutCubic.transform(strength);

    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1 * strength),
              borderRadius: BorderRadius.circular(compact ? 20 : CardStyle.outerRadius),
              border: Border.all(
                color: color.withValues(alpha: committed ? 1 : 0.4 * strength),
                width: compact ? 2 : 3,
              ),
            ),
          ),
          Positioned(
            top: compact ? 14 : 34,
            left: keep ? (compact ? 8 : 26) : null,
            right: keep ? null : (compact ? 8 : 26),
            child: Opacity(
              opacity: strength,
              child: Transform.rotate(
                angle: keep ? -0.24 : 0.24,
                child: Transform.scale(
                  scale: (1.45 - 0.45 * press + (committed ? 0.04 : 0)) * (compact ? 0.48 : 1),
                  child: _Stamp(
                    label: keep ? context.l10n.stampKeep : context.l10n.stampDelete,
                    color: color,
                    inked: committed,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stamp extends StatelessWidget {
  const _Stamp({required this.label, required this.color, required this.inked});

  final String label;
  final Color color;
  final bool inked;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 6),
      decoration: BoxDecoration(
        color: inked ? color.withValues(alpha: 0.18) : Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 4),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: AppTheme.displayFamily,
          fontWeight: FontWeight.w800,
          fontSize: 34,
          height: 1.1,
          letterSpacing: 2,
          color: color,
          shadows: const [Shadow(color: Color(0x33000000), blurRadius: 6)],
        ),
      ),
    );
  }
}
