import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../../app/app_scope.dart';
import '../../core/haptics/haptics.dart';
import '../../core/motion/motion.dart';

// Scale on press instead of ripples.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.pressedScale = 0.96,
    this.haptic = HapticEvent.tap,
    this.semanticLabel,
    this.enabled = true,
    this.excludeSemantics = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double pressedScale;

  final HapticEvent? haptic;
  final String? semanticLabel;
  final bool enabled;
  final bool excludeSemantics;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> with SingleTickerProviderStateMixin {
  late final AnimationController _press = AnimationController.unbounded(vsync: this);

  bool get _active => widget.enabled && (widget.onTap != null || widget.onLongPress != null);

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  void _down() {
    if (!_active) return;
    unawaited(_press.animateTo(1, duration: const Duration(milliseconds: 90), curve: Curves.easeOut));
  }

  Future<void> _release() async {
    // quick taps should still show the press
    if (_press.value < 0.6) {
      try {
        await _press.animateTo(1, duration: const Duration(milliseconds: 60), curve: Curves.easeOut).orCancel;
      } on TickerCanceled {
        return;
      }
    }
    if (!mounted) return;
    unawaited(
      _press.animateWith(
        SpringSimulation(
          Motion.pressSpring,
          _press.value,
          0,
          0,
          tolerance: const Tolerance(distance: 0.001, velocity: 0.01),
        ),
      ),
    );
  }

  void _tap() {
    final haptic = widget.haptic;
    if (haptic != null) AppScope.maybeOf(context)?.haptics.play(haptic);
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final depth = 1 - widget.pressedScale;
    return Semantics(
      button: true,
      enabled: _active,
      label: widget.semanticLabel,
      excludeSemantics: widget.excludeSemantics,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _down(),
        onTapUp: (_) => _release(),
        onTapCancel: _release,
        onTap: _active && widget.onTap != null ? _tap : null,
        onLongPress: _active ? widget.onLongPress : null,
        child: AnimatedBuilder(
          animation: _press,
          builder: (context, child) => Transform.scale(scale: 1 - depth * _press.value, child: child),
          child: AnimatedOpacity(opacity: widget.enabled ? 1 : 0.35, duration: Motion.short, child: widget.child),
        ),
      ),
    );
  }
}
