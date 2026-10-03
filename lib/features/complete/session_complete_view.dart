import 'dart:math' as math;

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/format/formatters.dart';
import '../../core/motion/motion.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_button.dart';
import '../session/session_controller.dart';

class SessionCompleteView extends StatelessWidget {
  const SessionCompleteView({
    super.key,
    required this.session,
    required this.supportsTrash,
    required this.busy,
    required this.onTrash,
    required this.onReview,
    required this.onResume,
    required this.onDone,
    this.onOpenTrash,
  });

  final SessionController session;
  final bool supportsTrash;
  final bool busy;
  final VoidCallback onTrash;
  final VoidCallback onReview;
  final VoidCallback onResume;
  final VoidCallback onDone;

  // null below Android 11
  final VoidCallback? onOpenTrash;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([session, session.queue]),
      builder: (context, _) {
        final queue = session.queue;
        final hasSelection = queue.isNotEmpty;
        final freed = session.freedBytes;
        final canResume = !session.isComplete;

        final freedState = !hasSelection && freed > 0;
        final reduced = Motion.reduced(context);

        final content = LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: _stagger(reduced, [
                      const SizedBox(height: 32),
                      Center(
                        child: _CompletionMark(
                          key: ValueKey(hasSelection ? 'pending' : 'done'),
                          highlight: !hasSelection && freed > 0,
                        ),
                      ),
                      const SizedBox(height: 28),
                      if (!hasSelection && freed > 0)
                        _FreedHeadline(bytes: freed, count: session.deletedCount, supportsTrash: supportsTrash)
                      else
                        _Headline(session: session, canResume: canResume),
                      const SizedBox(height: 32),
                      _StatsRow(session: session),
                      const SizedBox(height: 32),
                      if (hasSelection) ...[
                        _SelectionPanel(session: session),
                        const SizedBox(height: 20),
                        AppButton(
                          label: supportsTrash
                              ? 'Move ${plural(queue.length, 'item')} to Trash'
                              : 'Delete ${plural(queue.length, 'item')}',
                          variant: AppButtonVariant.destructive,
                          busy: busy,
                          onPressed: onTrash,
                        ),
                        const SizedBox(height: 10),
                        AppButton(
                          label: 'Review selection',
                          variant: AppButtonVariant.secondary,
                          onPressed: busy ? null : onReview,
                        ),
                        const SizedBox(height: 4),
                        if (canResume)
                          AppButton(label: 'Keep swiping', variant: AppButtonVariant.quiet, onPressed: onResume),
                        AppButton(
                          label: 'Save for later',
                          variant: AppButtonVariant.quiet,
                          onPressed: busy ? null : onDone,
                        ),
                      ] else ...[
                        AppButton(label: 'Done', onPressed: onDone),
                        if (freedState && onOpenTrash != null) ...[
                          const SizedBox(height: 4),
                          AppButton(
                            label: 'Open Recently deleted',
                            icon: Icons.restore_from_trash_rounded,
                            variant: AppButtonVariant.quiet,
                            onPressed: onOpenTrash,
                          ),
                        ],
                        if (canResume) ...[
                          const SizedBox(height: 4),
                          AppButton(label: 'Keep swiping', variant: AppButtonVariant.quiet, onPressed: onResume),
                        ],
                      ],
                      const SizedBox(height: 24),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        );

        return Stack(
          children: [
            content,
            if (freedState && !reduced)
              const Align(
                alignment: Alignment.topCenter,
                child: _Celebration(key: ValueKey('confetti')),
              ),
          ],
        );
      },
    );
  }

  static List<Widget> _stagger(bool reduced, List<Widget> children) {
    if (reduced) return children;
    return children
        .animate(interval: 55.ms)
        .fadeIn(duration: 320.ms, curve: Curves.easeOut)
        .slideY(begin: 0.18, end: 0, duration: 520.ms, curve: Curves.easeOutBack);
  }
}

// only when something was actually deleted
class _Celebration extends StatefulWidget {
  const _Celebration({super.key});

  @override
  State<_Celebration> createState() => _CelebrationState();
}

class _CelebrationState extends State<_Celebration> {
  final ConfettiController _controller = ConfettiController(duration: const Duration(milliseconds: 700));

  @override
  void initState() {
    super.initState();
    _controller.play();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return IgnorePointer(
      child: ConfettiWidget(
        confettiController: _controller,
        blastDirectionality: BlastDirectionality.explosive,
        emissionFrequency: 0.08,
        numberOfParticles: 18,
        maxBlastForce: 26,
        minBlastForce: 10,
        gravity: 0.25,
        particleDrag: 0.06,
        colors: [c.brand, c.keep, c.orange, c.blue, c.violet],
        minimumSize: const Size(8, 5),
        maximumSize: const Size(14, 8),
      ),
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline({required this.session, required this.canResume});

  final SessionController session;
  final bool canResume;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final title = canResume ? 'Your selection' : 'Session complete';
    final String message;
    if (session.queue.isNotEmpty) {
      message = 'Nothing has been deleted yet. Review your selection, then free up the space.';
    } else if (session.reviewedCount == 0) {
      message = "You haven't reviewed anything in this session.";
    } else {
      message = 'You kept everything you reviewed.';
    }
    return Column(
      children: [
        Text(title, style: text.headlineMedium, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text(
          message,
          style: text.bodyMedium?.copyWith(color: c.textSecondary),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _FreedHeadline extends StatelessWidget {
  const _FreedHeadline({required this.bytes, required this.count, required this.supportsTrash});

  final int bytes;
  final int count;
  final bool supportsTrash;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final reduced = Motion.reduced(context);

    return Column(
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: reduced ? bytes.toDouble() : 0, end: bytes.toDouble()),
          duration: const Duration(milliseconds: 1100),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) {
            final parts = byteParts(value.round());
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(parts.value, style: text.displayLarge?.tabular),
                const SizedBox(width: 8),
                Text(parts.unit, style: text.headlineSmall?.copyWith(color: c.textSecondary)),
              ],
            );
          },
        ),
        const SizedBox(height: 10),
        Text('freed', style: text.titleMedium?.copyWith(color: c.keep)),
        const SizedBox(height: 12),
        Text(
          supportsTrash
              ? "${plural(count, 'item')} moved to Trash. They'll be removed for good after 30 days."
              : '${plural(count, 'item')} deleted.',
          style: text.bodyMedium?.copyWith(color: c.textSecondary),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.session});

  final SessionController session;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        border: Border.symmetric(horizontal: BorderSide(color: c.hairline)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _Stat(value: session.reviewedCount, label: 'reviewed'),
          ),
          Expanded(
            child: _Stat(value: session.keptCount, label: 'kept'),
          ),
          Expanded(
            child: session.deletedCount > 0 && session.queue.isEmpty
                ? _Stat(value: session.deletedCount, label: 'deleted')
                : _Stat(value: session.queue.length, label: 'selected', accent: c.delete),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, this.accent});

  final int value;
  final String label;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    return Semantics(
      label: '${formatCount(value)} $label',
      excludeSemantics: true,
      child: Column(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: Motion.reduced(context) ? value.toDouble() : 0, end: value.toDouble()),
            duration: Motion.long * 1.6,
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => Text(
              formatCount(v.round()),
              style: text.headlineSmall?.tabular.copyWith(
                color: value > 0 ? (accent ?? c.textPrimary) : c.textTertiary,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: text.labelMedium?.copyWith(color: c.textSecondary)),
        ],
      ),
    );
  }
}

class _SelectionPanel extends StatelessWidget {
  const _SelectionPanel({required this.session});

  final SessionController session;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final queue = session.queue;
    final kinds = [
      if (queue.photoCount > 0) plural(queue.photoCount, 'photo'),
      if (queue.videoCount > 0) plural(queue.videoCount, 'video'),
    ].join('  ·  ');
    final parts = byteParts(queue.bytes);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ready to free up', style: text.labelMedium?.copyWith(color: c.textSecondary)),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(parts.value, style: text.displaySmall?.tabular),
                    const SizedBox(width: 6),
                    Text(parts.unit, style: text.titleMedium?.copyWith(color: c.textSecondary)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(kinds, style: text.bodySmall?.tabular),
              ],
            ),
          ),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: c.delete.withValues(alpha: 0.14), shape: BoxShape.circle),
            child: Icon(Icons.delete_outline_rounded, color: c.delete),
          ),
        ],
      ),
    );
  }
}

class _CompletionMark extends StatefulWidget {
  const _CompletionMark({super.key, required this.highlight});

  final bool highlight;

  @override
  State<_CompletionMark> createState() => _CompletionMarkState();
}

class _CompletionMarkState extends State<_CompletionMark> with SingleTickerProviderStateMixin {
  late final AnimationController _draw = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _draw.value = 1;
    } else if (!_draw.isAnimating && _draw.value == 0) {
      _draw.forward();
    }
  }

  @override
  void dispose() {
    _draw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return SizedBox.square(
      dimension: 72,
      child: CustomPaint(
        painter: _MarkPainter(progress: _draw, color: widget.highlight ? c.keep : c.textPrimary, track: c.hairline),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  _MarkPainter({required this.progress, required this.color, required this.track}) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final ring = Curves.easeInOutCubic.transform((t / 0.65).clamp(0.0, 1.0));
    final check = Curves.easeOutCubic.transform(((t - 0.5) / 0.5).clamp(0.0, 1.0));
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 2;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, stroke..color = track);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * ring,
      false,
      stroke..color = color,
    );

    if (check <= 0) return;
    final path = Path()
      ..moveTo(size.width * 0.32, size.height * 0.52)
      ..lineTo(size.width * 0.45, size.height * 0.64)
      ..lineTo(size.width * 0.69, size.height * 0.39);
    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * check),
      stroke
        ..color = color
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.color != color || old.track != track;
}
