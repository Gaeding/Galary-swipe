import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../core/format/formatters.dart';
import '../../core/haptics/haptics.dart';
import '../../core/motion/motion.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/cleaning_mode.dart';
import '../../domain/media_item.dart';
import '../../domain/platform_models.dart';
import '../../domain/session_progress.dart';
import '../../domain/session_record.dart';
import '../../shared/widgets/empty_state.dart';
import '../complete/session_complete_view.dart';
import '../queue/confirmation_sheet.dart';
import '../queue/delete_queue_screen.dart';
import '../trash/trash_screen.dart';
import '../video/video_slot.dart';
import '../viewer/media_viewer.dart';
import 'session_controller.dart';
import 'swipe/swipe_controller.dart';
import 'swipe/swipe_deck.dart';
import 'widgets/action_bar.dart';
import 'widgets/edge_glow.dart';
import 'widgets/pause_sheet.dart';
import 'widgets/progress_header.dart';

class SessionScreen extends StatefulWidget {
  const SessionScreen({super.key, required this.mode, this.resume});

  final CleaningMode mode;

  final SessionProgress? resume;

  static Route<void> route(CleaningMode mode, {SessionProgress? resume}) => MaterialPageRoute<void>(
    builder: (_) => SessionScreen(mode: mode, resume: resume),
  );

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> with TickerProviderStateMixin, WidgetsBindingObserver {
  late final AppDependencies _deps = AppScope.of(context);
  late final SessionController _session = SessionController(
    mode: widget.mode,
    refs: _deps.library.sessionRefs(widget.mode, exclude: {...?widget.resume?.queuedIds}),
    repository: _deps.repository,
    reviewStore: _deps.reviewStore,
    resumeFrom: widget.resume,
  );
  // a finished reminder round starts the next one from when this list was built
  DateTime? _roundCutoff;
  late final SwipeController _swipe = SwipeController(vsync: this, haptics: _deps.haptics);
  final VideoSlot _video = VideoSlot();
  final GlobalKey<SwipeDeckState> _deck = GlobalKey();

  bool _initialized = false;
  bool _showSummary = false;
  bool _trashing = false;
  bool _finished = false;
  int _unavailableNoticed = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    _deps.library.suspended = true;
    if (widget.mode.id == CleaningMode.newPhotosId) _roundCutoff = _deps.library.indexLoadedAt;
    _session.addListener(_onSessionChanged);
    _session.queue.addListener(_autosave);
    WidgetsBinding.instance.addObserver(this);
    // resumed with only a selection left -> straight to the summary
    _showSummary = _session.isEmpty && widget.resume != null;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _session.removeListener(_onSessionChanged);
    _session.queue.removeListener(_autosave);
    if (!_finished) {
      // popped by something else, still save
      final session = _session;
      final deps = _deps;
      final cutoff = _roundCutoff;
      scheduleMicrotask(() => _persist(deps, session, cutoff));
    }
    _video.dispose();
    _swipe.dispose();
    _session.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      unawaited(_video.pause());
      _autosave();
      unawaited(_deps.reviewStore.flush());
    }
  }

  void _onSessionChanged() {
    _autosave();
    if (_session.skippedUnavailable > _unavailableNoticed) {
      final newlySkipped = _session.skippedUnavailable - _unavailableNoticed;
      _unavailableNoticed = _session.skippedUnavailable;
      _notify(
        newlySkipped == 1
            ? "Skipped an item that's no longer on your device"
            : 'Skipped $newlySkipped items that are no longer on your device',
      );
    }
    if (_session.isComplete && !_session.isEmpty && !_showSummary) {
      // let the last card fly off first
      Future<void>.delayed(const Duration(milliseconds: 320), () {
        if (mounted && _session.isComplete) setState(() => _showSummary = true);
      });
    }
  }

  // save on every change so a killed app doesn't lose the session
  void _autosave() {
    if (_finished) return;
    if (_session.reviewedCount == 0 && _session.queue.isEmpty && widget.resume == null) return;
    _deps.reviewStore.saveProgress(_session.snapshot());
  }

  Future<void> _pause() async {
    unawaited(_video.pause());
    final choice = await PauseSheet.show(context, selected: _session.queue.length, bytes: _session.queue.bytes);
    if (!mounted) return;
    switch (choice) {
      case PauseChoice.saveAndExit:
        await _exit();
      case PauseChoice.review:
        setState(() => _showSummary = true);
      case PauseChoice.keepSwiping:
        break;
    }
  }

  // pop first, save after. Home counters update during the transition.
  Future<void> _exit() async {
    if (_finished) return;
    _finished = true;
    final deps = _deps;
    final session = _session;
    final cutoff = _roundCutoff;
    Navigator.of(context).pop();
    await _persist(deps, session, cutoff);
  }

  static Future<void> _persist(AppDependencies deps, SessionController session, DateTime? roundCutoff) async {
    deps.library.suspended = false;
    final done = session.isComplete && session.queue.isEmpty;
    if (done) {
      await deps.reviewStore.clearProgress();
    } else if (session.reviewedCount > 0 || session.queue.isNotEmpty) {
      deps.reviewStore.saveProgress(session.snapshot());
    }
    if (session.reviewedCount > 0 && done) {
      await deps.reviewStore.recordSession(
        SessionRecord(
          reviewed: session.reviewedCount,
          deleted: session.deletedCount,
          bytesFreed: session.freedBytes,
          finishedAt: DateTime.now(),
        ),
      );
    }
    await deps.reviewStore.flush();
    if (done && roundCutoff != null) await deps.reminders.completeRound(roundCutoff);
    await deps.library.onSessionFinished();
  }

  Future<void> _openQueue() async {
    unawaited(_video.pause());
    final wantsTrash = await Navigator.of(
      context,
    ).push(DeleteQueueScreen.route(session: _session, supportsTrash: _deps.capabilities.supportsTrash));
    if (wantsTrash == true && mounted) await _moveToTrash();
  }

  Future<void> _moveToTrash() async {
    final items = _session.queue.items;
    if (items.isEmpty || _trashing) return;
    final confirmed = await ConfirmationSheet.show(
      context,
      items: items,
      supportsTrash: _deps.capabilities.supportsTrash,
    );
    if (!confirmed || !mounted) return;

    setState(() => _trashing = true);
    _video.release();
    final result = await _deps.repository.trash(items);
    if (!mounted) return;
    setState(() => _trashing = false);

    switch (result.status) {
      case TrashStatus.done:
        final removed = result.removedIds.length;
        final removedBytes = items
            .where((i) => result.removedIds.contains(i.id))
            .fold<int>(0, (sum, i) => sum + i.sizeBytes);
        _session.applyTrashResult(result);
        if (removed == 0) {
          _deps.haptics.play(HapticEvent.reject);
          _notify('Nothing was deleted. Please try again.');
          return;
        }
        _deps.haptics.play(HapticEvent.success);
        final failed = items.length - removed;
        if (failed > 0) {
          _notify("${plural(failed, 'item')} couldn't be deleted and stayed in your selection.");
        } else if (!_showSummary) {
          _notify(
            '${formatBytes(removedBytes)} freed · ${plural(removed, 'item')} '
            '${_deps.capabilities.supportsTrash ? 'moved to Trash' : 'deleted'}',
            showTrash: _deps.capabilities.supportsTrash,
          );
        }
      case TrashStatus.cancelled:
        // user hit cancel on the system dialog
        break;
      case TrashStatus.failed:
        _deps.haptics.play(HapticEvent.reject);
        _notify("Couldn't delete right now. Your selection is still here.");
    }
  }

  Future<void> _openViewer(MediaItem item) async {
    final decision = await MediaViewer.open(context, item: item, video: item.isVideo ? _video : null, fromCard: true);
    if (decision == null || !mounted) return;
    // wait for the hero to land before swiping
    await Future<void>.delayed(const Duration(milliseconds: 280));
    if (mounted) _deck.currentState?.swipe(decision);
  }

  void _notify(String message, {bool showTrash = false}) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: Duration(seconds: showTrash ? 5 : 3),
          action: showTrash
              ? SnackBarAction(label: 'View', onPressed: () => Navigator.of(context).push(TrashScreen.route()))
              : null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return PopScope(
      canPop: false,
      // already saved, back just leaves
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_exit());
      },
      child: Scaffold(
        backgroundColor: c.background,
        body: Stack(
          children: [
            Positioned.fill(
              child: EdgeGlow(swipe: _swipe, keep: c.keep, delete: c.delete),
            ),
            SafeArea(
              child: AnimatedSwitcher(
                duration: Motion.long,
                switchInCurve: Motion.enter,
                switchOutCurve: Motion.exit,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(scale: Tween<double>(begin: 0.96, end: 1).animate(animation), child: child),
                ),
                child: _showSummary || !_session.hasWork ? _buildSummary() : _buildReview(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummary() {
    if (!_session.hasWork) {
      return EmptyState(
        key: const ValueKey('empty'),
        icon: Icons.done_all_rounded,
        title: 'All caught up',
        message: "There's nothing left to review in ${widget.mode.title}.",
        actionLabel: 'Back home',
        onAction: _exit,
      );
    }
    return SessionCompleteView(
      key: const ValueKey('summary'),
      session: _session,
      supportsTrash: _deps.capabilities.supportsTrash,
      busy: _trashing,
      onTrash: _moveToTrash,
      onReview: _openQueue,
      onResume: () => setState(() => _showSummary = false),
      onDone: _exit,
      onOpenTrash: _deps.capabilities.supportsTrash ? () => Navigator.of(context).push(TrashScreen.route()) : null,
    );
  }

  Widget _buildReview() {
    return Column(
      key: const ValueKey('review'),
      children: [
        ProgressHeader(session: _session, onPause: _pause, onOpenQueue: _openQueue),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
            child: LayoutBuilder(
              builder: (context, constraints) {
                // don't let the card get super wide on tablets
                final width = math.min(constraints.maxWidth, constraints.maxHeight * 0.78);
                return Center(
                  child: SizedBox(
                    width: width,
                    height: constraints.maxHeight,
                    child: ListenableBuilder(
                      listenable: _session,
                      builder: (context, child) => _session.loadFailed && _session.peek(0) == null
                          ? EmptyState(
                              icon: Icons.cloud_off_rounded,
                              title: "Couldn't load your media",
                              message: 'Something went wrong while reading your gallery.',
                              actionLabel: 'Try again',
                              onAction: _session.retryLoading,
                            )
                          : child!,
                      child: SwipeDeck(
                        key: _deck,
                        session: _session,
                        swipe: _swipe,
                        video: _video,
                        haptics: _deps.haptics,
                        onOpen: _openViewer,
                        onUnavailable: _session.markUnavailable,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        ActionBar(
          session: _session,
          swipe: _swipe,
          onDelete: () => _deck.currentState?.swipe(Decision.delete),
          onKeep: () => _deck.currentState?.swipe(Decision.keep),
          onUndo: () => _deck.currentState?.undo(),
        ),
        const SizedBox(height: 18),
      ],
    );
  }
}
