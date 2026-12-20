import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/haptics/haptics.dart';
import '../../../core/motion/motion.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/pressable.dart';
import '../session_controller.dart';
import '../swipe/swipe_controller.dart';
import '../../../l10n/l10n.dart';

class ActionBar extends StatelessWidget {
  const ActionBar({
    super.key,
    required this.session,
    required this.swipe,
    required this.onDelete,
    required this.onKeep,
    required this.onUndo,
  });

  final SessionController session;
  final SwipeController swipe;
  final VoidCallback onDelete;
  final VoidCallback onKeep;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) {
        final hasCard = session.peek(0) != null;
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DecisionButton(decision: Decision.delete, swipe: swipe, enabled: hasCard, onPressed: onDelete),
            const SizedBox(width: 28),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: UndoButton(enabled: session.canUndo, decisionCount: session.reviewedCount, onPressed: onUndo),
            ),
            const SizedBox(width: 28),
            DecisionButton(decision: Decision.keep, swipe: swipe, enabled: hasCard, onPressed: onKeep),
          ],
        );
      },
    );
  }
}

class DecisionButton extends StatelessWidget {
  const DecisionButton({
    super.key,
    required this.decision,
    required this.swipe,
    required this.enabled,
    required this.onPressed,
  });

  final Decision decision;
  final SwipeController swipe;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final keep = decision == Decision.keep;
    final color = keep ? c.keep : c.delete;
    final label = keep ? context.l10n.keep : context.l10n.delete;

    return Pressable(
      onTap: onPressed,
      enabled: enabled,
      pressedScale: 0.9,
      haptic: null,
      semanticLabel: label,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: swipe,
            builder: (context, _) {
              final p = swipe.progress;
              final toward = (keep ? p : -p).clamp(0.0, 1.0);
              final away = (keep ? -p : p).clamp(0.0, 1.0);
              final committed = toward >= 1;
              // fills with colour as the card is dragged towards this button
              final fill = Color.lerp(c.surface, color, committed ? 1 : 0.1 + toward * 0.3)!;
              final iconColor = committed ? c.onSemantic : color;
              return Transform.scale(
                scale: 1 + 0.12 * toward - 0.08 * away,
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: fill,
                    shape: BoxShape.circle,
                    border: Border.all(color: color.withValues(alpha: 0.25 + 0.5 * toward), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.18 + 0.3 * toward),
                        blurRadius: 18 + 14 * toward,
                        offset: const Offset(0, 8),
                        spreadRadius: -4,
                      ),
                    ],
                  ),
                  child: Icon(
                    keep ? Icons.favorite_rounded : Icons.close_rounded,
                    size: keep ? 30 : 34,
                    color: iconColor,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: c.textSecondary)),
        ],
      ),
    );
  }
}

class UndoButton extends StatefulWidget {
  const UndoButton({super.key, required this.enabled, required this.decisionCount, required this.onPressed});

  final bool enabled;
  final int decisionCount;
  final VoidCallback onPressed;

  @override
  State<UndoButton> createState() => _UndoButtonState();
}

class _UndoButtonState extends State<UndoButton> with SingleTickerProviderStateMixin {
  late final AnimationController _nudge = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));

  @override
  void didUpdateWidget(UndoButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.decisionCount > oldWidget.decisionCount && widget.enabled && !Motion.reduced(context)) {
      _nudge.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _nudge.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Tooltip(
      message: context.l10n.undo,
      child: Pressable(
        onTap: widget.onPressed,
        enabled: widget.enabled,
        pressedScale: 0.88,
        haptic: HapticEvent.tap,
        semanticLabel: context.l10n.undoLastDecision,
        excludeSemantics: true,
        child: Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: c.surface,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: c.shadow.withValues(alpha: 0.12),
                blurRadius: 16,
                offset: const Offset(0, 6),
                spreadRadius: -4,
              ),
            ],
          ),
          child: AnimatedBuilder(
            animation: _nudge,
            builder: (context, child) {
              // little wiggle after each decision
              final t = _nudge.value;
              final angle = -0.5 * math.sin(t * math.pi) * (1 - t);
              return Transform.rotate(angle: angle, child: child);
            },
            child: Icon(Icons.undo_rounded, size: 24, color: c.brand),
          ),
        ),
      ),
    );
  }
}
