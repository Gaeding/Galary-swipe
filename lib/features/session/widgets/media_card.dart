import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../core/format/formatters.dart';
import '../../../core/motion/motion.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/cleaning_mode.dart';
import '../../../domain/media_item.dart';
import '../../../domain/platform_models.dart';
import '../../../shared/widgets/card_style.dart';
import '../../../shared/widgets/media_hero.dart';
import '../../../shared/widgets/media_image.dart';
import '../../video/video_slot.dart';
import '../../../l10n/l10n.dart';

// Just the visuals, gestures and the shadow are handled in the deck.
class MediaCard extends StatelessWidget {
  const MediaCard({
    super.key,
    required this.item,
    required this.maxSide,
    this.video,
    this.heroEnabled = false,
    this.onUnavailable,
    this.onExpand,
  });

  final MediaItem item;
  final int maxSide;

  // only the top card gets the player
  final VideoSlot? video;
  final bool heroEnabled;
  final ValueChanged<int>? onUnavailable;
  final VoidCallback? onExpand;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.cardFrame,
        borderRadius: BorderRadius.circular(CardStyle.outerRadius),
        border: dark ? Border.all(color: c.hairline) : null,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(CardStyle.frame, CardStyle.frame, CardStyle.frame, 0),
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(CardStyle.innerRadius),
                child: ColoredBox(
                  color: c.surfaceRaised,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      HeroMode(
                        enabled: heroEnabled,
                        child: Hero(
                          tag: item.heroTag,
                          flightShuttleBuilder: MediaHero.shuttle,
                          child: MediaImage(
                            item: item,
                            maxSide: maxSide,
                            onError: (error) {
                              if (error is MediaUnavailableException && error.missing) {
                                onUnavailable?.call(item.id);
                              }
                            },
                          ),
                        ),
                      ),
                      if (item.isVideo) _VideoLayer(item: item, slot: video, onExpand: onExpand),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(
              height: CardStyle.caption,
              child: _Caption(item: item),
            ),
          ],
        ),
      ),
    );
  }
}

class _Caption extends StatelessWidget {
  const _Caption({required this.item});

  final MediaItem item;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final taken = item.takenAt;
    final (soft, strong) = c.tone(item.isVideo ? ModeTone.violet : ModeTone.blue);
    final details = [if (item.album != null) item.album!, formatBytes(item.sizeBytes)].join('  ·  ');

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 4, 2),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  taken == null ? item.name : formatDate(context.l10n, taken),
                  style: text.titleMedium?.copyWith(fontFamily: AppTheme.displayFamily, fontWeight: FontWeight.w700),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 1),
                Text(
                  details,
                  style: text.labelMedium?.tabular.copyWith(color: c.textSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(color: soft, borderRadius: BorderRadius.circular(100)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(item.isVideo ? Icons.play_arrow_rounded : Icons.image_rounded, size: 16, color: strong),
                if (item.duration != null) ...[
                  const SizedBox(width: 4),
                  Text(
                    formatDuration(item.duration!),
                    style: text.labelMedium?.tabular.copyWith(color: strong, fontWeight: FontWeight.w600),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VideoLayer extends StatelessWidget {
  const _VideoLayer({required this.item, required this.slot, required this.onExpand});

  final MediaItem item;
  final VideoSlot? slot;
  final VoidCallback? onExpand;

  @override
  Widget build(BuildContext context) {
    final slot = this.slot;
    final expand = onExpand == null
        ? const SizedBox.shrink()
        : Semantics(
            button: true,
            label: context.l10n.openVideoFullScreen,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onExpand,
              child: SizedBox.square(
                dimension: 48,
                child: Center(
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.38), shape: BoxShape.circle),
                    child: const Icon(Icons.open_in_full_rounded, color: Colors.white, size: 17),
                  ),
                ),
              ),
            ),
          );

    if (slot == null) {
      return const Center(child: _PlayGlyph(phase: VideoPhase.idle, playing: false));
    }

    return ListenableBuilder(
      listenable: slot,
      builder: (context, _) {
        final phase = slot.phaseOf(item.id);
        final controller = slot.isActive(item.id) ? slot.controller : null;
        // same children every time, otherwise the play icon fade resets
        return Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(
              child: controller == null ? const SizedBox.shrink() : VideoSurface(controller: controller, item: item),
            ),
            Center(
              child: _PlayGlyph(phase: phase, playing: slot.isPlaying(item.id)),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: controller == null ? const SizedBox.shrink() : _ProgressLine(controller: controller),
            ),
            Positioned(top: 2, right: 2, child: expand),
          ],
        );
      },
    );
  }
}

class VideoSurface extends StatelessWidget {
  const VideoSurface({super.key, required this.controller, required this.item, this.fit = MediaFit.adaptive});

  final VideoPlayerController controller;
  final MediaItem item;
  final MediaFit fit;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final value = controller.value;
        final aspect = value.isInitialized && value.aspectRatio > 0 ? value.aspectRatio : (item.aspectRatio ?? 16 / 9);
        final box = constraints.biggest;
        final boxFit = MediaImage.resolveFit(fit, aspect, box);
        return ClipRect(
          child: FittedBox(
            fit: boxFit,
            child: SizedBox(width: 1000 * aspect, height: 1000, child: VideoPlayer(controller)),
          ),
        );
      },
    );
  }
}

class _PlayGlyph extends StatelessWidget {
  const _PlayGlyph({required this.phase, required this.playing});

  final VideoPhase phase;
  final bool playing;

  @override
  Widget build(BuildContext context) {
    final visible = !playing || phase == VideoPhase.loading;
    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: Motion.short,
        child: AnimatedScale(
          scale: visible ? 1 : 1.3,
          duration: Motion.short,
          curve: Motion.standard,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  shape: BoxShape.circle,
                  boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 18, offset: Offset(0, 6))],
                ),
                child: switch (phase) {
                  VideoPhase.loading => const Padding(
                    padding: EdgeInsets.all(21),
                    child: CircularProgressIndicator(strokeWidth: 2.5, color: Color(0xFF1C1814)),
                  ),
                  VideoPhase.error => const Icon(Icons.videocam_off_outlined, color: Color(0xFF1C1814), size: 26),
                  _ => const Padding(
                    padding: EdgeInsets.only(left: 3),
                    child: Icon(Icons.play_arrow_rounded, color: Color(0xFF1C1814), size: 38),
                  ),
                },
              ),
              if (phase == VideoPhase.error) ...[
                const SizedBox(height: 10),
                Text(
                  context.l10n.cantPlayVideo,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Colors.white,
                    shadows: const [Shadow(blurRadius: 8, color: Color(0x99000000))],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressLine extends StatelessWidget {
  const _ProgressLine({required this.controller});

  final VideoPlayerController controller;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final total = value.duration.inMilliseconds;
        final fraction = total <= 0 ? 0.0 : (value.position.inMilliseconds / total).clamp(0.0, 1.0);
        return Container(
          height: 3,
          color: Colors.black.withValues(alpha: 0.25),
          alignment: Alignment.centerLeft,
          child: AnimatedFractionallySizedBox(
            // position only updates every ~500ms, animate between updates
            duration: const Duration(milliseconds: 450),
            widthFactor: fraction,
            child: Container(color: Colors.white),
          ),
        );
      },
    );
  }
}
