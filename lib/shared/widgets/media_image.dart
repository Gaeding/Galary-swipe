import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/motion/motion.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/media_item.dart';
import '../../platform/media_thumbnail.dart';
import '../../l10n/l10n.dart';

enum MediaFit {
  // cover if the aspect ratios are close, otherwise contain + blurred bg
  adaptive,
  contain,
  cover,
}

class MediaImage extends StatefulWidget {
  const MediaImage({
    super.key,
    required this.item,
    required this.maxSide,
    this.fit = MediaFit.adaptive,
    this.ambient = true,
    this.onError,
    this.showErrorLabel = true,
    this.layered = false,
  });

  final MediaItem item;
  final int maxSide;
  final MediaFit fit;

  final bool ambient;
  final void Function(Object error)? onError;
  final bool showErrorLabel;

  // viewer's hi-res layer, transparent until it's loaded
  final bool layered;

  // videos use this too
  static BoxFit resolveFit(MediaFit fit, double mediaAspect, Size box) {
    switch (fit) {
      case MediaFit.contain:
        return BoxFit.contain;
      case MediaFit.cover:
        return BoxFit.cover;
      case MediaFit.adaptive:
        if (box.isEmpty || mediaAspect <= 0) return BoxFit.cover;
        final boxAspect = box.width / box.height;
        // ~22% difference is roughly where cropping starts to cut off too much
        return (math.log(mediaAspect / boxAspect)).abs() < 0.22 ? BoxFit.cover : BoxFit.contain;
    }
  }

  @override
  State<MediaImage> createState() => _MediaImageState();
}

class _MediaImageState extends State<MediaImage> {
  ImageStream? _stream;
  ImageInfo? _info;
  Object? _error;
  bool _fadeIn = false;
  late final ImageStreamListener _listener = ImageStreamListener(_onImage, onError: _onError);

  MediaThumbnail get _provider => MediaThumbnail.of(widget.item, maxSide: widget.maxSide);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolve();
  }

  @override
  void didUpdateWidget(MediaImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.id != widget.item.id || oldWidget.maxSide != widget.maxSide) {
      _resolve();
    }
  }

  void _resolve() {
    final stream = _provider.resolve(createLocalImageConfiguration(context));
    if (stream.key == _stream?.key) return;
    _stream?.removeListener(_listener);
    _stream = stream;
    stream.addListener(_listener);
  }

  void _onImage(ImageInfo info, bool synchronousCall) {
    setState(() {
      _info?.dispose();
      _info = info;
      _error = null;
      // no fade for cached images
      _fadeIn = !synchronousCall;
    });
  }

  void _onError(Object error, StackTrace? stackTrace) {
    if (!mounted) return;
    setState(() => _error = error);
    widget.onError?.call(error);
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    _info?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    if (_error != null) {
      if (widget.layered) return const SizedBox.expand();
      return _UnavailablePlaceholder(item: widget.item, showLabel: widget.showErrorLabel);
    }
    final image = _info?.image;
    if (image == null) {
      return widget.layered ? const SizedBox.expand() : ColoredBox(color: c.surface);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final box = constraints.biggest;
        final fit = MediaImage.resolveFit(widget.fit, image.width / image.height, box);
        Widget content = RawImage(
          image: image,
          fit: fit,
          width: box.width,
          height: box.height,
          filterQuality: FilterQuality.medium,
        );
        if (fit == BoxFit.contain && widget.ambient) {
          content = Stack(
            fit: StackFit.expand,
            children: [
              AmbientFill(item: widget.item),
              content,
            ],
          );
        }
        if (!_fadeIn || Motion.reduced(context)) return content;
        return TweenAnimationBuilder<double>(
          key: ValueKey(image),
          tween: Tween(begin: 0, end: 1),
          duration: Motion.short,
          curve: Curves.easeOut,
          builder: (context, t, child) => Opacity(opacity: t, child: child),
          child: content,
        );
      },
    );
  }
}

// blurry background for letterboxed photos (96px thumbnail scaled up)
class AmbientFill extends StatelessWidget {
  const AmbientFill({super.key, required this.item});

  final MediaItem item;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: c.surface),
        Image(
          image: MediaThumbnail.of(item, maxSide: 96, ambient: true),
          fit: BoxFit.cover,
          filterQuality: FilterQuality.medium,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
        const ColoredBox(color: Color(0x73000000)),
      ],
    );
  }
}

class _UnavailablePlaceholder extends StatelessWidget {
  const _UnavailablePlaceholder({required this.item, required this.showLabel});

  final MediaItem item;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    return ColoredBox(
      color: c.surface,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                item.isVideo ? Icons.videocam_off_outlined : Icons.hide_image_outlined,
                color: c.textTertiary,
                size: showLabel ? 32 : 20,
              ),
              if (showLabel) ...[
                const SizedBox(height: 12),
                Text(context.l10n.previewUnavailable, style: text.titleSmall),
                const SizedBox(height: 4),
                Text(
                  item.name,
                  style: text.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
