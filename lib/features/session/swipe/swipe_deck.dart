import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/format/formatters.dart';
import '../../../core/haptics/haptics.dart';
import '../../../core/motion/motion.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/media_item.dart';
import '../../../platform/media_thumbnail.dart';
import '../../../shared/widgets/card_style.dart';
import '../../../shared/widgets/media_image.dart';
import '../../video/video_slot.dart';
import '../session_controller.dart';
import '../widgets/media_card.dart';
import 'swipe_controller.dart';
import 'swipe_indicator.dart';
import '../../../l10n/l10n.dart';

// The card pile. Decided cards turn into a _FlyingCard so the next one can be
// grabbed while the old one is still leaving.
class SwipeDeck extends StatefulWidget {
  const SwipeDeck({
    super.key,
    required this.session,
    required this.swipe,
    required this.video,
    required this.haptics,
    required this.onOpen,
    required this.onUnavailable,
  });

  final SessionController session;
  final SwipeController swipe;
  final VideoSlot video;
  final Haptics haptics;
  final ValueChanged<MediaItem> onOpen;
  final ValueChanged<int> onUnavailable;

  @override
  State<SwipeDeck> createState() => SwipeDeckState();
}

class SwipeDeckState extends State<SwipeDeck> with TickerProviderStateMixin {
  late final AnimationController _promotion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
    value: 1,
  )..addStatusListener(_onPromotionStatus);
  late final CurvedAnimation _promotionCurve = CurvedAnimation(parent: _promotion, curve: Curves.easeOutBack);

  late final AnimationController _lift = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 160),
    reverseDuration: const Duration(milliseconds: 260),
  );

  // how far the new top card still has to move up (0..1)
  double _lag = 0;
  final List<_Flight> _flights = [];
  final Set<int> _precached = {};
  int _flightSeq = 0;

  SessionController get _session => widget.session;
  SwipeController get _swipe => widget.swipe;

  static const pileInset = 26.0;

  @override
  void initState() {
    super.initState();
    _session.addListener(_onSessionChanged);
  }

  @override
  void didUpdateWidget(SwipeDeck oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.session != widget.session) {
      oldWidget.session.removeListener(_onSessionChanged);
      widget.session.addListener(_onSessionChanged);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _precacheAhead();
  }

  @override
  void dispose() {
    _session.removeListener(_onSessionChanged);
    _promotionCurve.dispose();
    _promotion.dispose();
    _lift.dispose();
    super.dispose();
  }

  void _onSessionChanged() {
    setState(() {});
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) _precacheAhead();
    });
  }

  void _onPromotionStatus(AnimationStatus status) {
    // small thunk when the pile settles after a button press
    if (status == AnimationStatus.completed && _lag > 0.5) {
      widget.haptics.play(HapticEvent.land);
    }
  }

  // for the buttons, the viewer and talkback actions
  void swipe(Decision decision) {
    if (_swipe.isDragging || _session.peek(0) == null) return;
    final direction = decision == Decision.keep ? 1.0 : -1.0;
    _commit(decision, velocity: Offset(direction * 1700, -260), rotation: direction * 0.04);
  }

  void undo() {
    if (_swipe.isDragging) return;
    final record = _session.undo();
    if (record == null) {
      widget.haptics.play(HapticEvent.reject);
      return;
    }
    setState(() => _flights.removeWhere((f) => f.item.id == record.item.id));
    _lag = 0;
    _promotion.value = 1;
    widget.haptics.play(HapticEvent.undo);
    _swipe.enterFrom(record.decision);
  }

  void _commit(
    Decision decision, {
    Offset from = Offset.zero,
    Offset velocity = Offset.zero,
    double rotation = 0,
    double grabSign = 1,
  }) {
    final item = _session.peek(0);
    if (item == null) return;
    final progressAtCommit = (from.dx.abs() / _swipe.threshold).clamp(0.0, 1.0);

    widget.video.release(item.id);
    widget.haptics.play(decision == Decision.keep ? HapticEvent.keep : HapticEvent.delete);

    setState(() {
      _flights.add(
        _Flight(
          key: ValueKey('flight-${_flightSeq++}'),
          item: item,
          decision: decision,
          from: from,
          velocity: velocity,
          rotation: rotation,
          grabSign: grabSign,
          lift: math.max(_lift.value, progressAtCommit),
        ),
      );
    });

    _lag = 1 - progressAtCommit;
    if (_lag > 0.01) {
      _promotion.forward(from: 0);
    } else {
      _promotion.value = 1;
    }
    _session.decide(decision);
    _swipe.reset();
  }

  void _onRelease(SwipeRelease release) {
    _lift.reverse();
    if (release.undo) {
      undo();
      return;
    }
    final decision = release.decision;
    if (decision == null) return;
    _commit(
      decision,
      from: release.offset,
      velocity: release.velocity,
      rotation: release.rotation,
      grabSign: release.grabSign,
    );
  }

  void _onTap(MediaItem item) {
    if (item.isVideo) {
      widget.haptics.play(HapticEvent.tap);
      unawaited(widget.video.toggle(item));
    } else {
      widget.onOpen(item);
    }
  }

  void _removeFlight(_Flight flight) {
    if (!mounted) return;
    setState(() => _flights.remove(flight));
  }

  void _precacheAhead() {
    final side = MediaThumbnail.cardSide(context);
    if (_precached.length > 300) _precached.clear();
    for (var i = 0; i <= 4; i++) {
      final item = _session.peek(i);
      if (item == null || !_precached.add(item.id)) continue;
      unawaited(precacheImage(MediaThumbnail.of(item, maxSide: side), context, onError: (_, _) {}));
      unawaited(precacheImage(MediaThumbnail.of(item, maxSide: 96, ambient: true), context, onError: (_, _) {}));
    }
  }

  String _describe(AppLocalizations l10n, MediaItem item) {
    final taken = item.takenAt;
    return [
      item.isVideo ? l10n.video : l10n.photo,
      if (taken != null) formatDate(l10n, taken),
      if (item.duration != null) formatDuration(item.duration!),
      formatBytes(item.sizeBytes),
    ].join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final reduce = Motion.reduced(context);
    _swipe
      ..reduceMotion = reduce
      ..canUndo = _session.canUndo;

    final cardSide = MediaThumbnail.cardSide(context);
    final top = _session.peek(0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        _swipe.setBounds(size);

        final pile = <Widget>[];
        // back to front
        for (var i = 2; i >= 0; i--) {
          final item = _session.peek(i);
          if (item == null) continue;
          pile.add(
            Positioned.fill(
              bottom: pileInset,
              key: ValueKey(item.id),
              child: _DeckCard(item: item, index: i, deck: this, cardSide: cardSide, reduceMotion: reduce),
            ),
          );
        }
        if (top == null && _session.hasItemAt(0)) {
          pile.add(const Positioned.fill(bottom: pileInset, child: _LoadingCard()));
        }

        final stack = Stack(
          clipBehavior: Clip.none,
          children: [
            ...pile,
            for (final flight in _flights)
              Positioned.fill(
                bottom: pileInset,
                key: flight.key,
                child: _FlyingCard(
                  flight: flight,
                  bounds: size,
                  cardSide: cardSide,
                  reduceMotion: reduce,
                  onDone: _removeFlight,
                ),
              ),
            Positioned(
              top: 14,
              left: 0,
              right: 0,
              child: _PullToUndoIndicator(swipe: _swipe, previous: _session.lastDecision?.item),
            ),
          ],
        );

        return Semantics(
          container: true,
          label: top == null ? context.l10n.loading : _describe(context.l10n, top),
          hint: top == null ? null : context.l10n.deckHint,
          customSemanticsActions: top == null
              ? null
              : {
                  CustomSemanticsAction(label: context.l10n.keep): () => swipe(Decision.keep),
                  CustomSemanticsAction(label: context.l10n.delete): () => swipe(Decision.delete),
                  if (_session.canUndo) CustomSemanticsAction(label: context.l10n.undo): undo,
                  CustomSemanticsAction(label: context.l10n.viewFullScreen): () => widget.onOpen(top),
                },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            dragStartBehavior: DragStartBehavior.down,
            onPanDown: top == null ? null : (_) => _lift.forward(),
            onPanStart: top == null ? null : (d) => _swipe.start(d.localPosition),
            onPanUpdate: top == null ? null : (d) => _swipe.update(d.delta),
            onPanEnd: top == null ? null : (d) => _onRelease(_swipe.end(d.velocity.pixelsPerSecond)),
            onPanCancel: () {
              _lift.reverse();
              _swipe.cancel();
            },
            onTap: top == null ? null : () => _onTap(top),
            onLongPress: top == null
                ? null
                : () {
                    _lift.reverse();
                    widget.haptics.play(HapticEvent.commit);
                    widget.onOpen(top);
                  },
            child: reduce
                ? stack
                : stack
                      .animate()
                      .fadeIn(duration: 260.ms)
                      .slideY(begin: 0.08, end: 0, duration: 520.ms, curve: Curves.easeOutBack),
          ),
        );
      },
    );
  }
}

// random looking but stable tilt per item
double _restAngle(int id) {
  final h = (id * 2654435761) & 0xFFFF;
  final t = h / 0xFFFF; // 0..1
  final magnitude = 0.018 + 0.035 * t; // ~1°..3°
  return (h & 1) == 0 ? magnitude : -magnitude;
}

class _DeckCard extends StatelessWidget {
  const _DeckCard({
    required this.item,
    required this.index,
    required this.deck,
    required this.cardSide,
    required this.reduceMotion,
  });

  final MediaItem item;
  final int index;
  final SwipeDeckState deck;
  final int cardSide;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final swipe = deck._swipe;
    final isTop = index == 0;
    final rest = reduceMotion ? 0.0 : _restAngle(item.id);

    // built once, only the transform changes per frame
    final content = Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: MediaCard(
            item: item,
            maxSide: cardSide,
            video: isTop ? deck.widget.video : null,
            heroEnabled: isTop,
            onUnavailable: deck.widget.onUnavailable,
            onExpand: isTop ? () => deck.widget.onOpen(item) : null,
          ),
        ),
        if (isTop) RepaintBoundary(child: SwipeIndicatorOverlay(swipe: swipe)),
      ],
    );

    return AnimatedBuilder(
      animation: Listenable.merge([swipe, deck._promotionCurve, deck._lift]),
      child: content,
      // keep the tree the same for every depth, otherwise the card gets rebuilt
      // (image reload, video flicker) when it moves up the pile
      builder: (context, child) {
        final lag = deck._lag * (1 - deck._promotionCurve.value);
        final travel = swipe.progress.abs().clamp(0.0, 1.0);
        final depth = isTop ? lag : (index + lag - travel).clamp(0.0, 3.0);
        final settled = depth.clamp(0.0, 2.0);

        final scale = 1 - 0.05 * settled;
        final dy = 13.0 * settled;
        final angle = rest * depth.clamp(0.0, 1.0);

        final size = swipe.bounds;
        final matrix = Matrix4.identity();
        double lift;
        if (isTop) {
          final offset = swipe.offset;
          lift = math.max(deck._lift.value, travel);
          final pickup = 1 + 0.025 * deck._lift.value;
          final s = scale * swipe.travelScale * pickup;
          matrix
            ..setEntry(3, 2, 0.0008)
            ..translateByDouble(offset.dx, offset.dy + dy, 0, 1)
            ..rotateZ(swipe.rotation + angle);
          if (!reduceMotion && size.width > 0) {
            matrix
              ..rotateY((offset.dx / size.width).clamp(-1.0, 1.0) * 0.28)
              ..rotateX(-(offset.dy / size.height).clamp(-1.0, 1.0) * 0.16);
          }
          matrix.scaleByDouble(s, s, 1, 1);
        } else {
          lift = 0;
          matrix
            ..translateByDouble(0, dy, 0, 1)
            ..rotateZ(angle)
            ..scaleByDouble(scale, scale, 1, 1);
        }

        return Opacity(
          opacity: (3 - depth).clamp(0.0, 1.0),
          child: Transform(
            transform: matrix,
            alignment: Alignment.center,
            child: Stack(
              fit: StackFit.expand,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(CardStyle.outerRadius),
                    boxShadow: CardStyle.shadows(c, lift: lift, opacity: isTop ? 1 : 0.75),
                  ),
                ),
                child!,
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
          decoration: BoxDecoration(
            color: c.cardFrame,
            borderRadius: BorderRadius.circular(CardStyle.outerRadius),
            boxShadow: CardStyle.shadows(c),
          ),
          padding: const EdgeInsets.fromLTRB(CardStyle.frame, CardStyle.frame, CardStyle.frame, CardStyle.caption),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: c.surfaceRaised,
              borderRadius: BorderRadius.circular(CardStyle.innerRadius),
            ),
          ),
        )
        .animate(onPlay: (controller) => controller.repeat())
        .shimmer(duration: 1400.ms, color: c.surface.withValues(alpha: 0.6));
  }
}

@immutable
class _Flight {
  const _Flight({
    required this.key,
    required this.item,
    required this.decision,
    required this.from,
    required this.velocity,
    required this.rotation,
    required this.grabSign,
    required this.lift,
  });

  final Key key;
  final MediaItem item;
  final Decision decision;
  final Offset from;
  final Offset velocity;
  final double rotation;
  final double grabSign;
  final double lift;
}

// Keeps the release velocity and accelerates off screen instead of a fixed tween.
class _FlyingCard extends StatefulWidget {
  const _FlyingCard({
    required this.flight,
    required this.bounds,
    required this.cardSide,
    required this.reduceMotion,
    required this.onDone,
  });

  final _Flight flight;
  final Size bounds;
  final int cardSide;
  final bool reduceMotion;
  final ValueChanged<_Flight> onDone;

  @override
  State<_FlyingCard> createState() => _FlyingCardState();
}

class _FlyingCardState extends State<_FlyingCard> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final ValueNotifier<double> _time = ValueNotifier(0);
  late final double _direction;
  late final double _vx;
  late final double _vy;
  late final double _ax;
  late final double _spin;
  bool _finished = false;

  static const _minSpeed = 1500.0;
  static const _maxSpeed = 6500.0;
  static const _reducedDuration = 0.18;

  @override
  void initState() {
    super.initState();
    final f = widget.flight;
    _direction = f.decision == Decision.keep ? 1.0 : -1.0;
    final width = math.max(widget.bounds.width, 1.0);
    var vx = f.velocity.dx;
    if (vx * _direction < _minSpeed) vx = _direction * _minSpeed;
    _vx = vx.clamp(-_maxSpeed, _maxSpeed);
    _vy = f.velocity.dy.clamp(-1500.0, 1500.0) * 0.5;
    _ax = _direction * 2600;
    _spin = _direction * (f.grabSign == 0 ? 1 : f.grabSign) * (_vx.abs() / width) * 0.22;
    _ticker = createTicker(_tick)..start();
  }

  void _tick(Duration elapsed) {
    _time.value = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
    final done = widget.reduceMotion
        ? _time.value >= _reducedDuration
        : _position.dx.abs() > widget.bounds.width * 1.4 || _time.value > 1.2;
    if (done && !_finished) {
      _finished = true;
      _ticker.stop();
      widget.onDone(widget.flight);
    }
  }

  Offset get _position {
    final t = _time.value;
    final from = widget.flight.from;
    return Offset(from.dx + _vx * t + 0.5 * _ax * t * t, from.dy + _vy * t + 0.5 * 700 * t * t);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final card = Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(CardStyle.outerRadius),
            boxShadow: CardStyle.shadows(c, lift: math.max(widget.flight.lift, 0.8)),
          ),
        ),
        RepaintBoundary(
          child: Stack(
            fit: StackFit.expand,
            children: [
              MediaCard(item: widget.flight.item, maxSide: widget.cardSide),
              DecisionBadges(progress: _direction * 1.2),
            ],
          ),
        ),
      ],
    );

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _time,
        child: card,
        builder: (context, child) {
          if (widget.reduceMotion) {
            final t = (_time.value / _reducedDuration).clamp(0.0, 1.0);
            return Opacity(
              opacity: 1 - t,
              child: Transform.translate(offset: Offset(_direction * 40 * t, 0), child: child),
            );
          }
          final p = _position;
          final width = math.max(widget.bounds.width, 1.0);
          final matrix = Matrix4.identity()
            ..setEntry(3, 2, 0.0008)
            ..translateByDouble(p.dx, p.dy, 0, 1)
            ..rotateZ(widget.flight.rotation + _spin * _time.value)
            ..rotateY((p.dx / width).clamp(-1.0, 1.0) * 0.28)
            ..scaleByDouble(0.97, 0.97, 1, 1);
          return Transform(transform: matrix, alignment: Alignment.center, child: child);
        },
      ),
    );
  }
}

class _PullToUndoIndicator extends StatelessWidget {
  const _PullToUndoIndicator({required this.swipe, required this.previous});

  final SwipeController swipe;
  final MediaItem? previous;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: swipe,
        builder: (context, _) {
          final pulling = swipe.isPulling;
          final p = swipe.pullProgress;
          final armed = swipe.isPullArmed;
          final canUndo = swipe.canUndo;
          final l10n = context.l10n;
          final label = !canUndo ? l10n.nothingToUndo : (armed ? l10n.releaseToUndo : l10n.pullToUndo);

          return AnimatedOpacity(
            opacity: pulling ? math.min(1.0, p * 1.8) : 0,
            duration: pulling ? Duration.zero : Motion.short,
            child: Transform.translate(
              offset: Offset(0, -18 + 24 * math.min(p, 1.0)),
              child: Center(
                child: AnimatedContainer(
                  duration: Motion.quick,
                  padding: const EdgeInsets.fromLTRB(6, 6, 16, 6),
                  decoration: BoxDecoration(
                    color: armed ? c.brand : c.surface,
                    borderRadius: BorderRadius.circular(100),
                    boxShadow: CardStyle.shadows(c, opacity: 0.6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (previous != null && canUndo)
                        ClipOval(
                          child: SizedBox.square(
                            dimension: 28,
                            child: MediaImage(
                              item: previous!,
                              maxSide: 256,
                              fit: MediaFit.cover,
                              ambient: false,
                              showErrorLabel: false,
                            ),
                          ),
                        )
                      else
                        const SizedBox(width: 6),
                      const SizedBox(width: 10),
                      Icon(Icons.undo_rounded, size: 18, color: armed ? c.onBrand : c.textSecondary),
                      const SizedBox(width: 6),
                      Text(label, style: text.labelLarge?.copyWith(color: armed ? c.onBrand : c.textPrimary)),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
