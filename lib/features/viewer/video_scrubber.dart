import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../core/format/formatters.dart';
import '../../core/motion/motion.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/l10n.dart';

// Seeks are throttled while dragging, otherwise the decoder can't keep up.
class VideoControls extends StatefulWidget {
  const VideoControls({super.key, required this.controller});

  final VideoPlayerController controller;

  @override
  State<VideoControls> createState() => _VideoControlsState();
}

class _VideoControlsState extends State<VideoControls> {
  double? _scrub;
  bool _resumeAfterScrub = false;
  DateTime _lastSeek = DateTime.fromMillisecondsSinceEpoch(0);

  VideoPlayerController get _c => widget.controller;

  void _startScrub(double fraction) {
    _resumeAfterScrub = _c.value.isPlaying;
    unawaited(_c.pause());
    setState(() => _scrub = fraction);
    _seek(fraction, force: true);
  }

  void _updateScrub(double fraction) {
    setState(() => _scrub = fraction);
    _seek(fraction);
  }

  void _endScrub() {
    final fraction = _scrub;
    if (fraction != null) _seek(fraction, force: true);
    if (_resumeAfterScrub) unawaited(_c.play());
    setState(() => _scrub = null);
  }

  void _seek(double fraction, {bool force = false}) {
    final now = DateTime.now();
    if (!force && now.difference(_lastSeek) < const Duration(milliseconds: 60)) return;
    _lastSeek = now;
    final target = _c.value.duration * fraction;
    unawaited(_c.seekTo(target));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final timeStyle = text.labelMedium?.tabular.copyWith(color: Colors.white.withValues(alpha: 0.85));

    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: _c,
      builder: (context, value, _) {
        final total = value.duration;
        final fraction =
            _scrub ?? (total.inMilliseconds <= 0 ? 0.0 : value.position.inMilliseconds / total.inMilliseconds);
        final shown = total * fraction.clamp(0.0, 1.0);

        return Row(
          children: [
            Semantics(
              button: true,
              label: value.isPlaying ? context.l10n.pause : context.l10n.play,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => value.isPlaying ? _c.pause() : _c.play(),
                child: SizedBox.square(
                  dimension: 48,
                  child: AnimatedSwitcher(
                    duration: Motion.quick,
                    transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
                    child: Icon(
                      value.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      key: ValueKey(value.isPlaying),
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 44, child: Text(formatDuration(shown), style: timeStyle)),
            Expanded(
              child: _Track(
                fraction: fraction.clamp(0.0, 1.0),
                buffered: _bufferedFraction(value),
                active: _scrub != null,
                onStart: _startScrub,
                onUpdate: _updateScrub,
                onEnd: _endScrub,
                semanticValue: context.l10n.positionOfDuration(formatDuration(shown), formatDuration(total)),
              ),
            ),
            const SizedBox(width: 12),
            Text(formatDuration(total), style: timeStyle),
            const SizedBox(width: 8),
          ],
        );
      },
    );
  }

  static double _bufferedFraction(VideoPlayerValue value) {
    final total = value.duration.inMilliseconds;
    if (total <= 0 || value.buffered.isEmpty) return 0;
    return (value.buffered.last.end.inMilliseconds / total).clamp(0.0, 1.0);
  }
}

class _Track extends StatelessWidget {
  const _Track({
    required this.fraction,
    required this.buffered,
    required this.active,
    required this.onStart,
    required this.onUpdate,
    required this.onEnd,
    required this.semanticValue,
  });

  final double fraction;
  final double buffered;
  final bool active;
  final ValueChanged<double> onStart;
  final ValueChanged<double> onUpdate;
  final VoidCallback onEnd;
  final String semanticValue;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        double at(Offset local) => (local.dx / width).clamp(0.0, 1.0);

        return Semantics(
          slider: true,
          value: semanticValue,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (d) => onStart(at(d.localPosition)),
            onHorizontalDragUpdate: (d) => onUpdate(at(d.localPosition)),
            onHorizontalDragEnd: (_) => onEnd(),
            onTapDown: (d) => onStart(at(d.localPosition)),
            onTapUp: (_) => onEnd(),
            child: SizedBox(
              height: 44,
              child: CustomPaint(
                painter: _TrackPainter(fraction: fraction, buffered: buffered, active: active),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TrackPainter extends CustomPainter {
  _TrackPainter({required this.fraction, required this.buffered, required this.active});

  final double fraction;
  final double buffered;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final thickness = active ? 5.0 : 3.0;
    final track = RRect.fromLTRBR(0, y - thickness / 2, size.width, y + thickness / 2, Radius.circular(thickness));
    canvas.drawRRect(track, Paint()..color = Colors.white.withValues(alpha: 0.22));

    if (buffered > 0) {
      canvas.drawRRect(
        RRect.fromLTRBR(0, y - thickness / 2, size.width * buffered, y + thickness / 2, Radius.circular(thickness)),
        Paint()..color = Colors.white.withValues(alpha: 0.3),
      );
    }

    final x = size.width * fraction;
    canvas.drawRRect(
      RRect.fromLTRBR(0, y - thickness / 2, x, y + thickness / 2, Radius.circular(thickness)),
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(Offset(x, y), active ? 9 : 6, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_TrackPainter old) => old.fraction != fraction || old.buffered != buffered || old.active != active;
}
