import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../../../core/format/formatters.dart';
import '../../../core/motion/motion.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/animated_count.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/pressable.dart';
import '../delete_queue.dart';
import '../session_controller.dart';
import '../../../l10n/l10n.dart';

class ProgressHeader extends StatelessWidget {
  const ProgressHeader({super.key, required this.session, required this.onPause, required this.onOpenQueue});

  final SessionController session;
  final VoidCallback onPause;
  final VoidCallback onOpenQueue;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: session,
      builder: (context, _) {
        final total = session.overallTotal;
        final current = total == 0 ? 0 : (session.overallPosition + 1).clamp(1, total);
        final countStyle = text.titleLarge!.tabular;
        final l10n = context.l10n;
        final title = session.mode.title(l10n);

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: IconCircleButton(
                        icon: Icons.pause_rounded,
                        label: l10n.pause,
                        background: c.surface,
                        foreground: c.textPrimary,
                        onPressed: onPause,
                      ),
                    ),
                  ),
                  Semantics(
                    label: l10n.progressSemantics(title, formatCount(current), formatCount(total)),
                    excludeSemantics: true,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 170),
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.labelMedium?.copyWith(color: c.brand, fontWeight: FontWeight.w600),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            AnimatedCount(value: current, style: countStyle),
                            Text(' / ${formatCount(total)}', style: countStyle.copyWith(color: c.textTertiary)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: QueueChip(queue: session.queue, onTap: onOpenQueue),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _ProgressTrack(progress: session.progress),
            ),
          ],
        );
      },
    );
  }
}

class _ProgressTrack extends StatelessWidget {
  const _ProgressTrack({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: progress.clamp(0.0, 1.0)),
      duration: Motion.medium,
      curve: Motion.standard,
      builder: (context, value, _) => ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: SizedBox(
          height: 6,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: c.brandSoft),
              FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: value,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: c.brand, borderRadius: BorderRadius.circular(3)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class QueueChip extends StatefulWidget {
  const QueueChip({super.key, required this.queue, required this.onTap});

  final DeleteQueue queue;
  final VoidCallback onTap;

  @override
  State<QueueChip> createState() => _QueueChipState();
}

class _QueueChipState extends State<QueueChip> with SingleTickerProviderStateMixin {
  late final AnimationController _bump = AnimationController.unbounded(vsync: this);
  int _lastCount = 0;

  @override
  void initState() {
    super.initState();
    _lastCount = widget.queue.length;
    widget.queue.addListener(_onQueue);
  }

  @override
  void didUpdateWidget(QueueChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.queue != widget.queue) {
      oldWidget.queue.removeListener(_onQueue);
      widget.queue.addListener(_onQueue);
    }
  }

  @override
  void dispose() {
    widget.queue.removeListener(_onQueue);
    _bump.dispose();
    super.dispose();
  }

  void _onQueue() {
    final count = widget.queue.length;
    if (count > _lastCount && !Motion.reduced(context)) {
      _bump.animateWith(SpringSimulation(Motion.pressSpring, 0, 0, 6));
    }
    _lastCount = count;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final queue = widget.queue;
    final empty = queue.isEmpty;
    final foreground = empty ? c.textTertiary : c.delete;

    return Pressable(
      onTap: widget.onTap,
      semanticLabel: empty
          ? context.l10n.deleteQueueEmptySemantics
          : context.l10n.deleteQueueSemantics(context.l10n.itemCount(queue.length), formatBytes(queue.bytes)),
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _bump,
        // spring peaks around 0.14, so ~7% bump
        builder: (context, child) => Transform.scale(scale: 1 + 0.5 * _bump.value, child: child),
        child: AnimatedContainer(
          duration: Motion.short,
          curve: Motion.standard,
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: empty ? c.surface : c.delete.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: empty ? c.hairline : c.delete.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.delete_outline_rounded, size: 17, color: foreground),
              const SizedBox(width: 6),
              AnimatedCount(
                value: queue.length,
                style: text.labelLarge?.copyWith(color: foreground),
              ),
              AnimatedSize(
                duration: Motion.short,
                curve: Motion.standard,
                child: empty
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: Text(
                          formatBytes(queue.bytes),
                          style: text.labelMedium?.tabular.copyWith(color: foreground.withValues(alpha: 0.8)),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
