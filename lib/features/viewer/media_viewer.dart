import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import '../../app/app_scope.dart';
import '../../core/format/formatters.dart';
import '../../core/haptics/haptics.dart';
import '../../core/motion/motion.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/media_item.dart';
import '../../platform/media_thumbnail.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/media_image.dart';
import '../../shared/widgets/pressable.dart';
import '../session/session_controller.dart';
import '../session/widgets/media_card.dart';
import '../video/video_slot.dart';
import 'video_scrubber.dart';
import '../../l10n/l10n.dart';

// Full screen viewer. Pinch / double tap to zoom, drag down to close.
class MediaViewer extends StatefulWidget {
  const MediaViewer({super.key, required this.item, this.video, this.allowDecisions = true, this.fromCard = false});

  final MediaItem item;

  final VideoSlot? video;
  final bool allowDecisions;

  // hero only when opened from the deck
  final bool fromCard;

  static Future<Decision?> open(
    BuildContext context, {
    required MediaItem item,
    VideoSlot? video,
    bool allowDecisions = true,
    bool fromCard = false,
  }) {
    return Navigator.of(context).push<Decision>(
      _ViewerRoute<Decision>(
        builder: (_) => MediaViewer(item: item, video: video, allowDecisions: allowDecisions, fromCard: fromCard),
      ),
    );
  }

  @override
  State<MediaViewer> createState() => _MediaViewerState();
}

// not opaque so the deck shows through while dragging to dismiss
class _ViewerRoute<T> extends PageRoute<T> {
  _ViewerRoute({required this.builder});

  final WidgetBuilder builder;

  @override
  bool get opaque => false;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => Motion.medium;

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 260);

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) =>
      builder(context);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}

class _MediaViewerState extends State<MediaViewer> with TickerProviderStateMixin {
  final TransformationController _zoom = TransformationController();
  late final AnimationController _zoomAnimation = AnimationController(vsync: this, duration: Motion.medium);
  Animation<Matrix4>? _zoomTween;

  final ValueNotifier<double> _drag = ValueNotifier(0);
  late final AnimationController _dragReturn = AnimationController.unbounded(vsync: this);

  bool _chromeVisible = true;
  bool _dragging = false;
  bool _zoomed = false;
  bool _closing = false;
  Offset? _doubleTapAt;
  VideoSlot? _ownSlot;
  int? _fullSide;

  MediaItem get _item => widget.item;
  VideoSlot? get _slot => widget.video ?? _ownSlot;

  @override
  void initState() {
    super.initState();
    _zoom.addListener(_onZoomChanged);
    _zoomAnimation.addListener(() {
      final tween = _zoomTween;
      if (tween != null) _zoom.value = tween.value;
    });
    _dragReturn.addListener(() => _drag.value = _dragReturn.value);

    if (_item.isVideo) {
      if (widget.video == null) _ownSlot = VideoSlot();
      unawaited(_slot!.activate(_item));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _fullSide ??= MediaThumbnail.fullSide(context);
  }

  @override
  void dispose() {
    // full res image is big, don't keep it in the cache
    final side = _fullSide;
    if (side != null && !_item.isVideo) {
      unawaited(MediaThumbnail.of(_item, maxSide: side).evict());
    }
    _ownSlot?.dispose();
    _zoom.dispose();
    _zoomAnimation.dispose();
    _dragReturn.dispose();
    _drag.dispose();
    super.dispose();
  }

  void _onZoomChanged() {
    final zoomed = _zoom.value.getMaxScaleOnAxis() > 1.01;
    if (zoomed != _zoomed) setState(() => _zoomed = zoomed);
  }

  void _toggleChrome() => setState(() => _chromeVisible = !_chromeVisible);

  void _onDoubleTap() {
    final size = MediaQuery.sizeOf(context);
    final at = _doubleTapAt ?? size.center(Offset.zero);
    final Matrix4 target;
    if (_zoomed) {
      target = Matrix4.identity();
    } else {
      const scale = 2.5;
      target = Matrix4.identity()
        ..translateByDouble(-at.dx * (scale - 1), -at.dy * (scale - 1), 0, 1)
        ..scaleByDouble(scale, scale, 1, 1);
    }
    _zoomTween = Matrix4Tween(
      begin: _zoom.value,
      end: target,
    ).animate(CurvedAnimation(parent: _zoomAnimation, curve: Motion.standard));
    _zoomAnimation.forward(from: 0);
  }

  void _onDragStart(DragStartDetails _) {
    _dragReturn.stop();
    setState(() => _dragging = true);
  }

  void _onDragUpdate(DragUpdateDetails details) => _drag.value += details.delta.dy;

  void _onDragEnd(DragEndDetails details) {
    final dy = _drag.value;
    final velocity = details.velocity.pixelsPerSecond.dy;
    if (dy.abs() > 110 || velocity.abs() > 900) {
      _close();
      return;
    }
    setState(() => _dragging = false);
    _dragReturn.value = dy;
    _dragReturn.animateWith(SpringSimulation(Motion.cardSpring, dy, 0, velocity, tolerance: Motion.pixelTolerance));
  }

  void _close([Decision? decision]) {
    if (_closing) return;
    _closing = true;
    if (_zoomed) _zoom.value = Matrix4.identity();
    Navigator.of(context).pop(decision);
  }

  void _decide(Decision decision) {
    AppScope.maybeOf(context)?.haptics.play(HapticEvent.tap);
    _close(decision);
  }

  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context)!.animation!;
    final media = _buildMedia();

    // always dark, even in light mode
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: Theme(
        data: _darkTheme,
        child: Material(
          type: MaterialType.transparency,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AnimatedBuilder(
                animation: Listenable.merge([route, _drag]),
                builder: (context, _) {
                  final dragFade = 1 - 0.75 * math.min(_drag.value.abs() / 320, 1.0);
                  return ColoredBox(color: Colors.black.withValues(alpha: route.value * dragFade));
                },
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _toggleChrome,
                onDoubleTapDown: _item.isVideo ? null : (d) => _doubleTapAt = d.localPosition,
                onDoubleTap: _item.isVideo ? null : _onDoubleTap,
                onVerticalDragStart: _zoomed ? null : _onDragStart,
                onVerticalDragUpdate: _zoomed ? null : _onDragUpdate,
                onVerticalDragEnd: _zoomed ? null : _onDragEnd,
                child: AnimatedBuilder(
                  animation: _drag,
                  child: media,
                  builder: (context, child) {
                    final dy = _drag.value;
                    final scale = 1.0 - math.min(dy.abs() / 1400, 0.18);
                    return Transform.translate(
                      offset: Offset(0, dy),
                      child: Transform.scale(scale: scale, child: child),
                    );
                  },
                ),
              ),
              _Chrome(
                visible: _chromeVisible && !_dragging,
                route: route,
                item: _item,
                slot: _slot,
                allowDecisions: widget.allowDecisions,
                onClose: _close,
                onDecide: _decide,
              ),
            ],
          ),
        ),
      ),
    );
  }

  static final ThemeData _darkTheme = AppTheme.dark();

  Widget _buildMedia() {
    final cardSide = MediaThumbnail.cardSide(context);
    Widget content;

    if (_item.isVideo) {
      final slot = _slot!;
      content = Stack(
        fit: StackFit.expand,
        children: [
          MediaImage(item: _item, maxSide: cardSide, fit: MediaFit.contain, ambient: false),
          ListenableBuilder(
            listenable: slot,
            builder: (context, _) {
              final controller = slot.isActive(_item.id) ? slot.controller : null;
              if (controller == null) {
                return slot.phaseOf(_item.id) == VideoPhase.error ? const _VideoError() : const SizedBox.expand();
              }
              return VideoSurface(controller: controller, item: _item, fit: MediaFit.contain);
            },
          ),
        ],
      );
    } else {
      content = Stack(
        fit: StackFit.expand,
        children: [
          MediaImage(item: _item, maxSide: cardSide, fit: MediaFit.contain, ambient: false),
          MediaImage(item: _item, maxSide: _fullSide ?? cardSide, fit: MediaFit.contain, ambient: false, layered: true),
        ],
      );
    }

    if (widget.fromCard) {
      content = Hero(tag: _item.heroTag, child: content);
    } else {
      final route = ModalRoute.of(context)!.animation!;
      content = FadeTransition(
        opacity: route,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1).animate(CurvedAnimation(parent: route, curve: Motion.enter)),
          child: content,
        ),
      );
    }

    if (_item.isVideo) return content;

    return InteractiveViewer(
      transformationController: _zoom,
      minScale: 1,
      maxScale: 5,
      panEnabled: _zoomed,
      clipBehavior: Clip.none,
      child: SizedBox.expand(child: content),
    );
  }
}

class _Chrome extends StatelessWidget {
  const _Chrome({
    required this.visible,
    required this.route,
    required this.item,
    required this.slot,
    required this.allowDecisions,
    required this.onClose,
    required this.onDecide,
  });

  final bool visible;
  final Animation<double> route;
  final MediaItem item;
  final VideoSlot? slot;
  final bool allowDecisions;
  final VoidCallback onClose;
  final ValueChanged<Decision> onDecide;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final taken = item.takenAt;
    final details = [
      if (item.width > 0 && item.height > 0) '${item.width} x ${item.height}',
      formatBytes(item.sizeBytes),
      if (item.album != null) item.album!,
    ].join('  ·  ');

    return FadeTransition(
      opacity: CurvedAnimation(parent: route, curve: const Interval(0.4, 1)),
      child: IgnorePointer(
        ignoring: !visible,
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: Motion.short,
          child: Column(
            children: [
              DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x99000000), Color(0x00000000)],
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 16, 24),
                    child: Row(
                      children: [
                        IconCircleButton(
                          icon: Icons.close_rounded,
                          label: context.l10n.close,
                          background: Colors.black.withValues(alpha: 0.35),
                          foreground: Colors.white,
                          onPressed: onClose,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                taken == null
                                    ? item.name
                                    : '${formatDate(context.l10n, taken)}  ·  ${formatTime(taken)}',
                                style: text.titleSmall?.copyWith(color: Colors.white),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                item.name,
                                style: text.labelMedium?.copyWith(color: Colors.white.withValues(alpha: 0.7)),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Spacer(),
              DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Color(0xB3000000), Color(0x00000000)],
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 32, 12, 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (slot != null)
                          ListenableBuilder(
                            listenable: slot!,
                            builder: (context, _) {
                              final controller = slot!.isActive(item.id) ? slot!.controller : null;
                              return AnimatedSize(
                                duration: Motion.short,
                                child: controller == null
                                    ? const SizedBox(width: double.infinity)
                                    : VideoControls(controller: controller),
                              );
                            },
                          ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                          child: Text(
                            details,
                            textAlign: TextAlign.center,
                            style: text.labelMedium?.copyWith(color: Colors.white.withValues(alpha: 0.7)),
                          ),
                        ),
                        if (allowDecisions) ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Expanded(
                                child: _ViewerDecision(decision: Decision.delete, onTap: onDecide),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _ViewerDecision(decision: Decision.keep, onTap: onDecide),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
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

class _ViewerDecision extends StatelessWidget {
  const _ViewerDecision({required this.decision, required this.onTap});

  final Decision decision;
  final ValueChanged<Decision> onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final keep = decision == Decision.keep;
    final label = keep ? context.l10n.keep : context.l10n.delete;
    return Pressable(
      onTap: () => onTap(decision),
      haptic: null,
      semanticLabel: label,
      excludeSemantics: true,
      child: Container(
        height: 52,
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(16)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(keep ? Icons.check_rounded : Icons.close_rounded, color: keep ? c.keep : c.delete, size: 22),
            const SizedBox(width: 8),
            Text(label, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Colors.white)),
          ],
        ),
      ),
    );
  }
}

class _VideoError extends StatelessWidget {
  const _VideoError();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.videocam_off_outlined, color: Colors.white, size: 32),
          const SizedBox(height: 12),
          Text(context.l10n.videoCantBePlayed, style: text.titleSmall?.copyWith(color: Colors.white)),
          const SizedBox(height: 4),
          Text(
            context.l10n.formatUnsupported,
            style: text.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.7)),
          ),
        ],
      ),
    );
  }
}
