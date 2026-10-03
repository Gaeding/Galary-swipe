import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../app/app_scope.dart';
import '../../core/format/formatters.dart';
import '../../core/haptics/haptics.dart';
import '../../core/motion/motion.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart' show TabularFigures;
import '../../domain/platform_models.dart';
import '../../platform/media_thumbnail.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/pressable.dart';
import '../queue/confirmation_sheet.dart';
import 'trash_controller.dart';

// Android's system trash, so it also shows things other apps trashed.
class TrashScreen extends StatefulWidget {
  const TrashScreen({super.key});

  static Route<void> route() => MaterialPageRoute<void>(builder: (_) => const TrashScreen());

  @override
  State<TrashScreen> createState() => _TrashScreenState();
}

class _TrashScreenState extends State<TrashScreen> {
  late final AppDependencies _deps = AppScope.of(context);
  late final TrashController _trash = TrashController(_deps.repository);
  bool _loaded = false;
  bool _changedLibrary = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    if (_deps.capabilities.supportsTrash) unawaited(_trash.load());
  }

  @override
  void dispose() {
    if (_changedLibrary) unawaited(_deps.library.onSessionFinished());
    _trash.dispose();
    super.dispose();
  }

  Future<void> _restore() async {
    final count = _trash.targets.length;
    final result = await _trash.restore();
    if (!mounted) return;
    _report(result, count, done: (n) => '${plural(n, 'item')} restored to your gallery');
  }

  Future<void> _deleteForever() async {
    final targets = _trash.targets;
    if (targets.isEmpty) return;
    final confirmed = await _confirmDeleteForever(targets.length, _trash.bytesOf(targets));
    if (!confirmed || !mounted) return;
    final result = await _trash.deleteForever();
    if (!mounted) return;
    _report(result, targets.length, done: (n) => '${plural(n, 'item')} permanently deleted');
  }

  void _report(TrashResult result, int requested, {required String Function(int) done}) {
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    switch (result.status) {
      case TrashStatus.done:
        final affected = result.removedIds.length;
        if (affected == 0) {
          _deps.haptics.play(HapticEvent.reject);
          messenger.showSnackBar(const SnackBar(content: Text('Nothing changed. Please try again.')));
          return;
        }
        _changedLibrary = true;
        _deps.haptics.play(HapticEvent.success);
        final skipped = requested - affected;
        messenger.showSnackBar(
          SnackBar(
            content: Text(skipped > 0 ? '${done(affected)} · ${plural(skipped, 'item')} unchanged' : done(affected)),
          ),
        );
      case TrashStatus.cancelled:
        break;
      case TrashStatus.failed:
        _deps.haptics.play(HapticEvent.reject);
        messenger.showSnackBar(const SnackBar(content: Text("Couldn't do that right now. Please try again.")));
    }
  }

  Future<bool> _confirmDeleteForever(int count, int bytes) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      builder: (context) {
        final c = AppColors.of(context);
        final text = Theme.of(context).textTheme;
        return SheetFrame(
          children: [
            Center(
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(color: c.delete.withValues(alpha: 0.12), shape: BoxShape.circle),
                child: Icon(Icons.delete_forever_rounded, color: c.delete, size: 30),
              ),
            ),
            const SizedBox(height: 18),
            Text('Delete forever?', style: text.headlineSmall, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              '${plural(count, 'item')} (${formatBytes(bytes)}) will be permanently removed from your phone. '
              "This can't be undone.",
              style: text.bodyMedium?.copyWith(color: c.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            AppButton(
              label: 'Delete forever',
              variant: AppButtonVariant.destructive,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: 4),
            AppButton(
              label: 'Cancel',
              variant: AppButtonVariant.quiet,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        );
      },
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: _trash,
          builder: (context, _) {
            final Widget body;
            if (!_deps.capabilities.supportsTrash) {
              body = const EmptyState(
                icon: Icons.info_outline_rounded,
                title: 'No trash on this Android version',
                message: "Android 10 and older delete items permanently, so there's nothing to restore here.",
              );
            } else if (_trash.state == TrashLoad.loading && _trash.items.isEmpty) {
              body = Center(child: CircularProgressIndicator(strokeWidth: 2.5, color: c.brand));
            } else if (_trash.state == TrashLoad.failed) {
              body = EmptyState(
                icon: Icons.error_outline_rounded,
                title: "Couldn't open the trash",
                message: "Something went wrong while reading Android's trash.",
                actionLabel: 'Try again',
                onAction: _trash.load,
              );
            } else if (_trash.items.isEmpty) {
              body = const EmptyState(
                icon: Icons.delete_outline_rounded,
                title: 'Trash is empty',
                message: 'Things you delete with GalSwipe wait here for 30 days, so you can always change your mind.',
              );
            } else {
              body = _TrashGrid(trash: _trash);
            }

            return Column(
              children: [
                _Header(trash: _trash, onBack: () => Navigator.of(context).pop()),
                Expanded(
                  child: AnimatedSwitcher(duration: Motion.medium, child: body),
                ),
                if (_trash.items.isNotEmpty) _ActionBar(trash: _trash, onRestore: _restore, onDelete: _deleteForever),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.trash, required this.onBack});

  final TrashController trash;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final count = trash.items.length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconCircleButton(icon: Icons.arrow_back_rounded, label: 'Back', filled: false, onPressed: onBack),
              const Spacer(),
              if (trash.hasSelection)
                TextButton(
                  onPressed: trash.clearSelection,
                  child: Text('Clear selection', style: text.labelLarge?.copyWith(color: c.brand)),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Recently deleted', style: text.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  count == 0
                      ? 'Kept for 30 days, then removed for good'
                      : '${plural(count, 'item')}  ·  ${formatBytes(trash.totalBytes)}  ·  kept for 30 days',
                  style: text.bodyMedium?.tabular.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrashGrid extends StatelessWidget {
  const _TrashGrid({required this.trash});

  final TrashController trash;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final now = DateTime.now();
    final reduced = Motion.reduced(context);

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          sliver: SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: c.blueSoft, borderRadius: BorderRadius.circular(18)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, color: c.blue, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "This is Android's system trash. Your phone's Gallery app has its own 'Recently deleted' "
                      "for things deleted there, which is why these don't show up in it.",
                      style: text.bodySmall?.copyWith(color: c.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 140,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemCount: trash.items.length,
            itemBuilder: (context, i) {
              final entry = trash.items[i];
              final tile = _TrashTile(
                entry: entry,
                daysLeft: entry.daysLeft(now),
                selected: trash.isSelected(entry.item.id),
                onTap: () => trash.toggle(entry.item.id),
              );
              if (reduced || i > 11) return tile;
              return tile.animate(delay: (25 * i).ms).fadeIn(duration: 260.ms).scaleXY(begin: 0.92, end: 1);
            },
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

class _TrashTile extends StatelessWidget {
  const _TrashTile({required this.entry, required this.daysLeft, required this.selected, required this.onTap});

  final TrashedItem entry;
  final int daysLeft;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final item = entry.item;
    final side = MediaThumbnail.gridSide(context);
    final urgent = daysLeft <= 3;
    final label = daysLeft == 0 ? 'Today' : '${daysLeft}d';

    return Semantics(
      selected: selected,
      label:
          '${item.isVideo ? 'Video' : 'Photo'}, ${formatBytes(item.sizeBytes)}, '
          '${daysLeft == 0 ? 'removed today' : '$daysLeft days left'}',
      excludeSemantics: true,
      child: Pressable(
        onTap: onTap,
        pressedScale: 0.94,
        haptic: HapticEvent.toggle,
        child: AnimatedScale(
          scale: selected ? 0.92 : 1,
          duration: Motion.short,
          curve: Motion.standard,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image(
                  image: MediaThumbnail(item.id, item.kind, maxSide: side, path: entry.path),
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) => ColoredBox(
                    color: c.surfaceRaised,
                    child: Center(
                      child: Icon(item.isVideo ? Icons.videocam_outlined : Icons.image_outlined, color: c.textTertiary),
                    ),
                  ),
                ),
                AnimatedOpacity(
                  opacity: selected ? 1 : 0,
                  duration: Motion.short,
                  child: ColoredBox(color: c.brand.withValues(alpha: 0.28)),
                ),
                Positioned(
                  left: 6,
                  bottom: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: urgent ? c.delete : Colors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (item.isVideo) ...[
                          const Icon(Icons.play_arrow_rounded, size: 12, color: Colors.white),
                          const SizedBox(width: 2),
                        ],
                        Text(
                          label,
                          style: text.labelSmall?.tabular.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: AnimatedContainer(
                    duration: Motion.short,
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? c.brand : Colors.black.withValues(alpha: 0.2),
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: selected ? const Icon(Icons.check_rounded, size: 15, color: Colors.white) : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionBar extends StatelessWidget {
  const _ActionBar({required this.trash, required this.onRestore, required this.onDelete});

  final TrashController trash;
  final VoidCallback onRestore;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final selected = trash.selectedCount;
    final scope = selected == 0 ? 'all' : formatCount(selected);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.background,
        border: Border(top: BorderSide(color: c.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Delete $scope',
                  variant: AppButtonVariant.secondary,
                  icon: Icons.delete_forever_rounded,
                  onPressed: trash.busy ? null : onDelete,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton(
                  label: 'Restore $scope',
                  icon: Icons.restore_rounded,
                  busy: trash.busy,
                  onPressed: onRestore,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TrashShortcut extends StatelessWidget {
  const TrashShortcut({super.key});

  @override
  Widget build(BuildContext context) {
    return IconCircleButton(
      icon: Icons.restore_from_trash_rounded,
      label: 'Recently deleted',
      background: AppColors.of(context).surface,
      onPressed: () => Navigator.of(context).push(TrashScreen.route()),
    );
  }
}
