import 'package:flutter/material.dart';

import '../../core/format/formatters.dart';
import '../../core/motion/motion.dart';
import '../../core/theme/app_theme.dart';

// Odometer style number, only the digits that changed roll.
class AnimatedCount extends StatefulWidget {
  const AnimatedCount({super.key, required this.value, this.style, this.format = formatCount, this.semanticsLabel});

  final int value;
  final TextStyle? style;
  final String Function(int value) format;
  final String? semanticsLabel;

  @override
  State<AnimatedCount> createState() => _AnimatedCountState();
}

class _AnimatedCountState extends State<AnimatedCount> {
  bool _rising = true;

  @override
  void didUpdateWidget(AnimatedCount oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) _rising = widget.value > oldWidget.value;
  }

  @override
  Widget build(BuildContext context) {
    final style = (widget.style ?? DefaultTextStyle.of(context).style).tabular;
    final text = widget.format(widget.value);
    final reduced = Motion.reduced(context);

    return Semantics(
      label: widget.semanticsLabel ?? text,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          for (var i = 0; i < text.length; i++)
            _RollingGlyph(
              // key from the right so 99 -> 100 rolls the right columns
              key: ValueKey(text.length - i),
              glyph: text[i],
              style: style,
              rising: _rising,
              animate: !reduced,
            ),
        ],
      ),
    );
  }
}

class _RollingGlyph extends StatelessWidget {
  const _RollingGlyph({
    super.key,
    required this.glyph,
    required this.style,
    required this.rising,
    required this.animate,
  });

  final String glyph;
  final TextStyle style;
  final bool rising;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final current = ValueKey(glyph);
    return ClipRect(
      child: AnimatedSwitcher(
        duration: animate ? Motion.short : Duration.zero,
        switchInCurve: Motion.standard,
        switchOutCurve: Motion.standard,
        layoutBuilder: (currentChild, previous) =>
            Stack(alignment: Alignment.center, children: [...previous, ?currentChild]),
        transitionBuilder: (child, animation) {
          final incoming = child.key == current;
          final travel = rising ? 0.7 : -0.7;
          final begin = Offset(0, incoming ? travel : -travel);
          return SlideTransition(
            position: Tween<Offset>(begin: begin, end: Offset.zero).animate(animation),
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        child: Text(glyph, key: current, style: style),
      ),
    );
  }
}
