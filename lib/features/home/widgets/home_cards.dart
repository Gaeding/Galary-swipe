import 'package:flutter/material.dart';

import '../../../core/format/formatters.dart';
import '../../../core/haptics/haptics.dart';
import '../../../core/motion/motion.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/cleaning_mode.dart';
import '../../../domain/media_ref.dart';
import '../../../domain/session_progress.dart';
import '../../../l10n/l10n.dart';
import '../../../platform/media_thumbnail.dart';
import '../../../shared/widgets/animated_count.dart';
import '../../../shared/widgets/pressable.dart';
import '../../library/library_controller.dart';

// only needs id + kind, no metadata
class RefThumbnail extends StatelessWidget {
  const RefThumbnail({super.key, required this.ref, required this.maxSide});

  final MediaRef ref;
  final int maxSide;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Image(
      image: MediaThumbnail(ref.id, ref.kind, maxSide: maxSide),
      fit: BoxFit.cover,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      frameBuilder: (context, child, frame, sync) =>
          sync ? child : AnimatedOpacity(opacity: frame == null ? 0 : 1, duration: Motion.short, child: child),
      errorBuilder: (_, _, _) => ColoredBox(
        color: c.surfaceRaised,
        child: Icon(Icons.image_not_supported_outlined, color: c.textTertiary),
      ),
    );
  }
}

class PhotoFan extends StatelessWidget {
  const PhotoFan({super.key, required this.refs, this.cardWidth = 84});

  final List<MediaRef> refs;
  final double cardWidth;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final side = MediaThumbnail.bucket(cardWidth * 1.3, MediaQuery.devicePixelRatioOf(context));
    final shown = refs.take(3).toList().reversed.toList();
    const angles = [0.2, -0.16, 0.03];
    const offsets = [Offset(34, 10), Offset(-30, 8), Offset(0, -4)];
    final height = cardWidth * 1.3;

    return SizedBox(
      width: cardWidth * 2.1,
      height: height + 26,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          for (var i = 0; i < shown.length; i++)
            Transform.translate(
              offset: offsets[3 - shown.length + i],
              child: Transform.rotate(
                angle: angles[3 - shown.length + i],
                child: Container(
                  width: cardWidth,
                  height: height,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: c.cardFrame,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: c.shadow.withValues(alpha: 0.18),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                        spreadRadius: -2,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: RefThumbnail(ref: shown[i], maxSide: side),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ContinueCard extends StatelessWidget {
  const ContinueCard({super.key, required this.progress, required this.onResume, required this.onDiscard});

  final SessionProgress progress;
  final VoidCallback onResume;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final title = progress.title(l10n);
    final selected = progress.queuedIds.length;
    final detail = [
      l10n.reviewedOfTotal(formatCount(progress.reviewed), formatCount(progress.total)),
      if (selected > 0) l10n.itemsSelected(l10n.itemCount(selected)),
    ].join('  ·  ');

    return Pressable(
      onTap: onResume,
      pressedScale: 0.98,
      semanticLabel: l10n.continueCleaningSemantics(title, detail),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 18, 16, 18),
        decoration: BoxDecoration(
          color: c.brand,
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: c.brand.withValues(alpha: 0.35),
              blurRadius: 24,
              offset: const Offset(0, 12),
              spreadRadius: -6,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.bookmark_rounded, color: c.onBrand.withValues(alpha: 0.85), size: 18),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.continueWhereLeftOff,
                    style: text.labelMedium?.copyWith(color: c.onBrand.withValues(alpha: 0.85)),
                  ),
                ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onDiscard,
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Semantics(
                      button: true,
                      label: l10n.discardPausedSession,
                      child: Icon(Icons.close_rounded, color: c.onBrand.withValues(alpha: 0.7), size: 20),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.headlineSmall?.copyWith(color: c.onBrand),
                      ),
                      const SizedBox(height: 4),
                      Text(detail, style: text.bodySmall?.tabular.copyWith(color: c.onBrand.withValues(alpha: 0.85))),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(color: c.onBrand, shape: BoxShape.circle),
                  child: Icon(Icons.play_arrow_rounded, color: c.brand, size: 28),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: progress.fraction,
                minHeight: 6,
                color: c.onBrand,
                backgroundColor: c.onBrand.withValues(alpha: 0.25),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HeroCard extends StatelessWidget {
  const HeroCard({super.key, required this.summary, required this.previews, required this.onStart});

  final ModeSummary summary;
  final List<MediaRef> previews;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final bytes = byteParts(summary.remainingBytes);
    final done = summary.remaining == 0;
    final l10n = context.l10n;

    return Pressable(
      onTap: onStart,
      enabled: onStart != null,
      pressedScale: 0.98,
      semanticLabel: done
          ? l10n.allMediaReviewed
          : l10n.startSwipingSemantics(l10n.itemCount(summary.remaining), formatBytes(summary.remainingBytes)),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(22, 22, 14, 20),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: c.shadow.withValues(alpha: 0.1),
              blurRadius: 30,
              offset: const Offset(0, 14),
              spreadRadius: -8,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.wholeGallery, style: text.labelLarge?.copyWith(color: c.textSecondary)),
                      const SizedBox(height: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: AnimatedCount(value: summary.remaining, style: text.displayMedium),
                      ),
                      Text(
                        done ? l10n.allReviewedLower : l10n.leftToReview,
                        style: text.bodyMedium?.copyWith(color: c.textSecondary),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: c.brandSoft, borderRadius: BorderRadius.circular(100)),
                        child: Text(
                          '${bytes.value} ${bytes.unit}',
                          style: text.labelLarge?.tabular.copyWith(color: c.brand),
                        ),
                      ),
                    ],
                  ),
                ),
                if (previews.isNotEmpty) PhotoFan(refs: previews),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              height: 54,
              decoration: BoxDecoration(
                color: done ? c.surfaceRaised : c.brand,
                borderRadius: BorderRadius.circular(18),
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    done ? l10n.allCaughtUp : l10n.startSwiping,
                    style: text.labelLarge?.copyWith(color: done ? c.textSecondary : c.onBrand, fontSize: 16),
                  ),
                  if (!done) ...[
                    const SizedBox(width: 8),
                    Icon(Icons.arrow_forward_rounded, color: c.onBrand, size: 20),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FilterTile extends StatelessWidget {
  const FilterTile({super.key, required this.mode, required this.summary, required this.onTap});

  final CleaningMode mode;
  final ModeSummary summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final (soft, strong) = c.tone(mode.tone);
    final l10n = context.l10n;
    final title = mode.title(l10n);
    final caption = mode.caption(l10n);
    final String detail;
    if (summary.isEmpty) {
      detail = l10n.noneFound;
    } else if (summary.isDone) {
      detail = l10n.allReviewed;
    } else {
      detail = '${formatCount(summary.remaining)}  ·  ${formatBytes(summary.remainingBytes)}';
    }

    return Pressable(
      onTap: onTap,
      enabled: !summary.isEmpty,
      pressedScale: 0.95,
      haptic: HapticEvent.tap,
      semanticLabel: '$title, $detail',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
        decoration: BoxDecoration(color: soft, borderRadius: BorderRadius.circular(24)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(color: c.surface.withValues(alpha: 0.85), shape: BoxShape.circle),
                  child: Icon(mode.icon, color: strong, size: 22),
                ),
                const Spacer(),
                if (summary.isDone) Icon(Icons.check_circle_rounded, color: strong, size: 22),
              ],
            ),
            const SizedBox(height: 18),
            Text(title, style: text.titleMedium?.copyWith(fontFamily: AppTheme.displayFamily)),
            const SizedBox(height: 2),
            Text(
              caption == null ? detail : '$caption  ·  $detail',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.labelMedium?.tabular.copyWith(color: strong),
            ),
          ],
        ),
      ),
    );
  }
}

class AlbumCard extends StatelessWidget {
  const AlbumCard({super.key, required this.mode, required this.summary, required this.cover, required this.onTap});

  final CleaningMode mode;
  final ModeSummary summary;
  final MediaRef? cover;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final side = MediaThumbnail.bucket(
      MediaQuery.sizeOf(context).shortestSide * 0.5,
      MediaQuery.devicePixelRatioOf(context),
    );
    final done = summary.isDone;
    final l10n = context.l10n;
    final title = mode.title(l10n);
    final detail = done
        ? l10n.allReviewed
        : '${l10n.albumLeft(formatCount(summary.remaining))}  ·  ${formatBytes(summary.remainingBytes)}';

    return Pressable(
      onTap: onTap,
      pressedScale: 0.95,
      haptic: HapticEvent.tap,
      semanticLabel: l10n.albumSemantics(title, detail),
      excludeSemantics: true,
      child: Container(
        decoration: BoxDecoration(
          color: c.cardFrame,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: c.shadow.withValues(alpha: 0.1),
              blurRadius: 18,
              offset: const Offset(0, 8),
              spreadRadius: -6,
            ),
          ],
        ),
        padding: const EdgeInsets.all(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (cover != null) RefThumbnail(ref: cover!, maxSide: side) else ColoredBox(color: c.surfaceRaised),
                    if (done)
                      ColoredBox(
                        color: c.background.withValues(alpha: 0.55),
                        child: Center(child: Icon(Icons.check_circle_rounded, color: c.keep, size: 34)),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 10, 8, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall?.copyWith(fontFamily: AppTheme.displayFamily, fontSize: 16),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelMedium?.tabular.copyWith(color: done ? c.keep : c.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
