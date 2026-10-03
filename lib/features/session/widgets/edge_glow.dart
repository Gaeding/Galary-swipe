import 'package:flutter/material.dart';

import '../swipe/swipe_controller.dart';

// Coloured glow on the side you're dragging to. Repaints from the controller, no rebuilds.
class EdgeGlow extends StatelessWidget {
  const EdgeGlow({super.key, required this.swipe, required this.keep, required this.delete});

  final SwipeController swipe;
  final Color keep;
  final Color delete;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: _EdgeGlowPainter(swipe: swipe, keep: keep, delete: delete),
        size: Size.infinite,
      ),
    );
  }
}

class _EdgeGlowPainter extends CustomPainter {
  _EdgeGlowPainter({required this.swipe, required this.keep, required this.delete}) : super(repaint: swipe);

  final SwipeController swipe;
  final Color keep;
  final Color delete;

  @override
  void paint(Canvas canvas, Size size) {
    final p = swipe.progress.clamp(-1.0, 1.0);
    if (p.abs() < 0.03) return;
    final toKeep = p > 0;
    final color = toKeep ? keep : delete;
    final strength = Curves.easeOut.transform(p.abs()) * 0.16;
    final rect = Offset.zero & size;
    final shader = LinearGradient(
      begin: toKeep ? Alignment.centerRight : Alignment.centerLeft,
      end: toKeep ? Alignment.centerLeft : Alignment.centerRight,
      colors: [
        color.withValues(alpha: strength),
        color.withValues(alpha: 0),
      ],
      stops: const [0, 0.6],
    ).createShader(rect);
    canvas.drawRect(rect, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_EdgeGlowPainter old) => old.swipe != swipe || old.keep != keep || old.delete != delete;
}
