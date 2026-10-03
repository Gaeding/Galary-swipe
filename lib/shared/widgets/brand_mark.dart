import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

// launcher icon, drawn in code
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 24});

  final double size;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _BrandMarkPainter(front: c.brand, back: const Color(0xFFFF8A7A)),
        ),
      ),
    );
  }
}

class _BrandMarkPainter extends CustomPainter {
  _BrandMarkPainter({required this.front, required this.back});

  final Color front;
  final Color back;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 42;
    final card = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 26 * s, height: 34 * s),
      Radius.circular(4.5 * s),
    );

    void draw(double dx, double dy, double angle, Color color) {
      canvas
        ..save()
        ..translate(size.width / 2 + dx * s, size.height / 2 + dy * s)
        ..rotate(angle)
        ..drawRRect(card, Paint()..color = color)
        ..restore();
    }

    draw(-4.5, 0.8, -0.23, back);
    draw(4, -0.8, 0.12, front);
  }

  @override
  bool shouldRepaint(_BrandMarkPainter old) => old.front != front || old.back != back;
}
