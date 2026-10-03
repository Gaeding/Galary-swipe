import 'package:flutter/material.dart';

import '../../core/haptics/haptics.dart';
import '../../core/motion/motion.dart';
import '../../core/theme/app_colors.dart';
import 'pressable.dart';

enum AppButtonVariant { primary, destructive, secondary, quiet }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.expand = true,
    this.busy = false,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool expand;
  final bool busy;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final (background, foreground) = switch (variant) {
      AppButtonVariant.primary => (c.primaryFill, c.onPrimaryFill),
      AppButtonVariant.destructive => (c.delete, c.onSemantic),
      AppButtonVariant.secondary => (c.surfaceRaised, c.textPrimary),
      AppButtonVariant.quiet => (Colors.transparent, c.textSecondary),
    };
    final textStyle = Theme.of(context).textTheme.labelLarge!.copyWith(color: foreground);
    final height = variant == AppButtonVariant.quiet ? 48.0 : 56.0;

    final content = AnimatedSwitcher(
      duration: Motion.short,
      child: busy
          ? SizedBox.square(
              key: const ValueKey('busy'),
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
            )
          : Row(
              key: ValueKey(label),
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(label, style: textStyle, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                if (icon != null) ...[const SizedBox(width: 8), Icon(icon, size: 18, color: foreground)],
              ],
            ),
    );

    return Pressable(
      onTap: busy ? null : onPressed,
      enabled: onPressed != null,
      pressedScale: 0.97,
      haptic: HapticEvent.tap,
      semanticLabel: semanticLabel ?? label,
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: Motion.short,
        curve: Motion.standard,
        height: height,
        width: expand ? double.infinity : null,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(16)),
        alignment: Alignment.center,
        child: content,
      ),
    );
  }
}

class IconCircleButton extends StatelessWidget {
  const IconCircleButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.size = 44,
    this.filled = true,
    this.foreground,
    this.background,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final double size;
  final bool filled;
  final Color? foreground;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Tooltip(
      message: label,
      child: Pressable(
        onTap: onPressed,
        enabled: onPressed != null,
        pressedScale: 0.9,
        semanticLabel: label,
        excludeSemantics: true,
        child: SizedBox.square(
          dimension: size < 48 ? 48 : size,
          child: Center(
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: filled ? (background ?? c.surfaceRaised) : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: size * 0.46, color: foreground ?? c.textPrimary),
            ),
          ),
        ),
      ),
    );
  }
}
