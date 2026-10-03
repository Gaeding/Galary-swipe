import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/motion/motion.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/card_style.dart';
import '../session/swipe/swipe_indicator.dart';

// Looping keep/delete animation on the onboarding screen.
class SwipeDemo extends StatefulWidget {
  const SwipeDemo({super.key, this.width = 150});

  final double width;

  @override
  State<SwipeDemo> createState() => _SwipeDemoState();
}

class _SwipeDemoState extends State<SwipeDemo> with SingleTickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(vsync: this, duration: const Duration(milliseconds: 5200));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _loop
        ..stop()
        ..value = 0.2;
    } else if (!_loop.isAnimating) {
      _loop.repeat();
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final width = widget.width;
    final height = width * 4 / 3;
    // 2 cards alternating so the loop restart isn't visible
    final tints = [c.blueSoft, c.violetSoft];

    return ExcludeSemantics(
      child: SizedBox(
        width: width * 2.2,
        height: height * 1.12,
        child: AnimatedBuilder(
          animation: _loop,
          builder: (context, _) {
            final t = _loop.value * 2;
            final half = t.floor() % 2;
            final u = t - t.floor();
            final direction = half == 0 ? 1.0 : -1.0;

            final drag = Curves.easeInOutCubic.transform(_interval(u, 0.12, 0.58));
            final fly = Curves.easeInCubic.transform(_interval(u, 0.62, 0.8));
            final promote = Curves.easeOutCubic.transform(_interval(u, 0.72, 0.95));

            final dx = direction * (width * 0.5 * drag + width * 1.6 * fly);
            final progress = direction * (1.15 * drag);
            final angle = direction * (0.16 * drag + 0.2 * fly);

            final top = tints[half];
            final next = tints[1 - half];

            return Stack(
              alignment: Alignment.center,
              children: [
                Transform.scale(
                  scale: 0.93 + 0.07 * math.max(promote, drag * 0.4),
                  child: _DemoCard(width: width, height: height, color: next),
                ),
                if (fly < 1)
                  Opacity(
                    opacity: 1 - fly,
                    child: Transform.translate(
                      offset: Offset(dx, -6 * drag),
                      child: Transform.rotate(
                        angle: angle,
                        child: Stack(
                          children: [
                            _DemoCard(width: width, height: height, color: top),
                            SizedBox(
                              width: width,
                              height: height,
                              child: DecisionBadges(progress: progress, compact: true),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  static double _interval(double t, double begin, double end) => ((t - begin) / (end - begin)).clamp(0.0, 1.0);
}

class _DemoCard extends StatelessWidget {
  const _DemoCard({required this.width, required this.height, required this.color});

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final (soft, strong) = color == c.blueSoft ? (c.blueSoft, c.blue) : (c.violetSoft, c.violet);
    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.fromLTRB(6, 6, 6, 0),
      decoration: BoxDecoration(
        color: c.cardFrame,
        borderRadius: BorderRadius.circular(20),
        boxShadow: CardStyle.shadows(c, lift: 0.3),
      ),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: CustomPaint(
                size: Size.infinite,
                painter: _LandscapePainter(background: soft, detail: strong),
              ),
            ),
          ),
          SizedBox(
            height: 30,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  Container(
                    width: width * 0.36,
                    height: 7,
                    decoration: BoxDecoration(color: c.surfaceRaised, borderRadius: BorderRadius.circular(4)),
                  ),
                  const Spacer(),
                  Container(
                    width: 18,
                    height: 12,
                    decoration: BoxDecoration(color: soft, borderRadius: BorderRadius.circular(6)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// fake photo: sun + hills
class _LandscapePainter extends CustomPainter {
  _LandscapePainter({required this.background, required this.detail});

  final Color background;
  final Color detail;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = background);
    final w = size.width;
    final h = size.height;
    canvas.drawCircle(Offset(w * 0.7, h * 0.3), w * 0.1, Paint()..color = detail.withValues(alpha: 0.35));
    final back = Path()
      ..moveTo(0, h * 0.78)
      ..quadraticBezierTo(w * 0.3, h * 0.52, w * 0.62, h * 0.74)
      ..lineTo(w * 0.62, h)
      ..lineTo(0, h)
      ..close();
    final front = Path()
      ..moveTo(w * 0.25, h)
      ..quadraticBezierTo(w * 0.65, h * 0.56, w, h * 0.7)
      ..lineTo(w, h)
      ..close();
    canvas
      ..drawPath(back, Paint()..color = detail.withValues(alpha: 0.22))
      ..drawPath(front, Paint()..color = detail.withValues(alpha: 0.32));
  }

  @override
  bool shouldRepaint(_LandscapePainter old) => old.background != background || old.detail != detail;
}
