import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../../domain/media_item.dart';
import '../../platform/media_thumbnail.dart';
import 'card_style.dart';
import 'media_image.dart';

// Custom hero shuttle: goes from the card's crop to the viewer's contain
// instead of snapping between the two.
abstract final class MediaHero {
  static const cardRadius = CardStyle.innerRadius;

  static Widget shuttle(
    BuildContext flightContext,
    Animation<double> animation,
    HeroFlightDirection direction,
    BuildContext fromHeroContext,
    BuildContext toHeroContext,
  ) {
    final cardContext = direction == HeroFlightDirection.push ? fromHeroContext : toHeroContext;
    final hero = cardContext.widget as Hero;
    final item = (hero.child as MediaImage).item;
    final cardSize = (cardContext.findRenderObject() as RenderBox?)?.size ?? Size.zero;
    return _MediaHeroFlight(
      item: item,
      animation: animation,
      cardSize: cardSize,
      maxSide: MediaThumbnail.cardSide(flightContext),
    );
  }
}

class _MediaHeroFlight extends StatefulWidget {
  const _MediaHeroFlight({required this.item, required this.animation, required this.cardSize, required this.maxSide});

  final MediaItem item;

  // 0 = card, 1 = viewer (same for push and pop)
  final Animation<double> animation;
  final Size cardSize;
  final int maxSide;

  @override
  State<_MediaHeroFlight> createState() => _MediaHeroFlightState();
}

class _MediaHeroFlightState extends State<_MediaHeroFlight> {
  ImageStream? _stream;
  ImageInfo? _info;
  late final ImageStreamListener _listener = ImageStreamListener((info, _) {
    if (!mounted) {
      info.dispose();
      return;
    }
    setState(() {
      _info?.dispose();
      _info = info;
    });
  });

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stream?.removeListener(_listener);
    _stream = MediaThumbnail.of(widget.item, maxSide: widget.maxSide).resolve(createLocalImageConfiguration(context))
      ..addListener(_listener);
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    _info?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = _info?.image;
    return AnimatedBuilder(
      animation: widget.animation,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(widget.animation.value.clamp(0.0, 1.0));
        final radius = lerpDouble(MediaHero.cardRadius, 0, t)!;
        return ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final box = constraints.biggest;
              if (image == null) return const SizedBox.expand();
              final imageSize = Size(image.width.toDouble(), image.height.toDouble());
              final cardFit = MediaImage.resolveFit(MediaFit.adaptive, imageSize.aspectRatio, widget.cardSize);
              final from = _fitted(cardFit, imageSize, box);
              final to = _fitted(BoxFit.contain, imageSize, box);
              final rect = Rect.lerp(from, to, t)!;
              return Stack(
                children: [
                  Positioned.fromRect(
                    rect: rect,
                    child: RawImage(image: image, fit: BoxFit.fill, filterQuality: FilterQuality.medium),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  static Rect _fitted(BoxFit fit, Size image, Size box) {
    final sizes = applyBoxFit(fit, image, box);
    return Alignment.center.inscribe(sizes.destination, Offset.zero & box);
  }
}
