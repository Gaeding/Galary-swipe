import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:video_player/video_player.dart';

import '../../domain/media_item.dart';

enum VideoPhase { idle, loading, ready, error }

// Only ever one VideoPlayerController. Shared with the full screen viewer so
// playback just continues when you open it.
class VideoSlot extends ChangeNotifier {
  VideoPlayerController? _controller;
  int? _itemId;
  VideoPhase _phase = VideoPhase.idle;
  int _generation = 0;
  bool _wasPlaying = false;
  bool _disposed = false;

  VideoPlayerController? get controller => _phase == VideoPhase.ready ? _controller : null;
  int? get activeId => _itemId;

  bool isActive(int id) => _itemId == id;
  VideoPhase phaseOf(int id) => _itemId == id ? _phase : VideoPhase.idle;
  bool isPlaying(int id) => _itemId == id && (_controller?.value.isPlaying ?? false);

  Future<void> toggle(MediaItem item) async {
    if (_itemId == item.id) {
      final c = _controller;
      if (_phase == VideoPhase.ready && c != null) {
        c.value.isPlaying ? await c.pause() : await c.play();
      } else if (_phase == VideoPhase.error) {
        await activate(item);
      }
      return;
    }
    await activate(item);
  }

  Future<void> activate(MediaItem item, {bool autoplay = true}) async {
    if (_itemId == item.id && _phase != VideoPhase.error) {
      if (autoplay) await _controller?.play();
      return;
    }
    final generation = ++_generation;
    _releaseController();
    _itemId = item.id;
    _phase = VideoPhase.loading;
    _notify();

    final controller = VideoPlayerController.contentUri(
      Uri.parse(item.uri),
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    try {
      await controller.initialize();
    } on Object catch (e) {
      debugPrint('VideoSlot: cannot play ${item.id} ($e)');
      await controller.dispose();
      if (generation == _generation) {
        _phase = VideoPhase.error;
        _notify();
      }
      return;
    }

    // swiped away while it was initializing
    if (generation != _generation || _disposed) {
      await controller.dispose();
      return;
    }

    _controller = controller;
    _phase = VideoPhase.ready;
    _wasPlaying = false;
    controller.addListener(_onValue);
    await controller.setLooping(true);
    if (autoplay) await controller.play();
    _notify();
  }

  Future<void> pause() async => _controller?.pause();

  void release([int? id]) {
    if (id != null && id != _itemId) return;
    if (_itemId == null) return;
    _generation++;
    _itemId = null;
    _phase = VideoPhase.idle;
    _releaseController();
    _notify();
  }

  void _onValue() {
    final value = _controller?.value;
    if (value == null) return;
    if (value.hasError && _phase != VideoPhase.error) {
      _phase = VideoPhase.error;
      _notify();
      return;
    }
    // only notify on play/pause changes, the progress bar listens to the controller itself
    if (value.isPlaying != _wasPlaying) {
      _wasPlaying = value.isPlaying;
      _notify();
    }
  }

  void _releaseController() {
    final old = _controller;
    _controller = null;
    if (old == null) return;
    old.removeListener(_onValue);
    unawaited(old.pause());
    // dispose after the next frame, VideoPlayer widgets still hold it until then
    SchedulerBinding.instance.addPostFrameCallback((_) => unawaited(old.dispose()));
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    _releaseController();
    super.dispose();
  }
}
