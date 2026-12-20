import 'package:flutter/material.dart';

import '../../core/format/formatters.dart';
import '../../core/haptics/haptics.dart';
import '../../core/motion/motion.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/media_item.dart';
import '../../platform/media_thumbnail.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/media_image.dart';
import '../../shared/widgets/pressable.dart';
import '../session/session_controller.dart';
import '../viewer/media_viewer.dart';
import '../../l10n/l10n.dart';

// Pops with true if the user wants to delete, the session screen does the rest.
class DeleteQueueScreen extends StatefulWidget {
  const DeleteQueueScreen({super.key, required this.session, required this.supportsTrash});

  final SessionController session;
  final bool supportsTrash;

  static Route<bool> route({required SessionController session, required bool supportsTrash}) =>
      MaterialPageRoute<bool>(
        builder: (_) => DeleteQueueScreen(session: session, supportsTrash: supportsTrash),
      );

  @override
  State<DeleteQueueScreen> createState() => _DeleteQueueScreenState();
}

class _DeleteQueueScreenState extends State<DeleteQueueScreen> {
  late final List<MediaItem> _items = widget.session.queue.items;
  final Set<int> _keep = {};

  List<MediaItem> get _selected => [
    for (final i in _items)
      if (!_keep.contains(i.id)) i,
  ];

  void _toggle(MediaItem item) {
    setState(() => _keep.contains(item.id) ? _keep.remove(item.id) : _keep.add(item.id));
  }

  void _applyKeeps() {
    if (_keep.isNotEmpty) widget.session.keepFromQueue(_keep);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final selected = _selected;
    final bytes = selected.fold<int>(0, (sum, i) => sum + i.sizeBytes);
    final videos = selected.where((i) => i.isVideo).length;
    final photos = selected.length - videos;
    final l10n = context.l10n;

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _applyKeeps();
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: _items.isEmpty
              ? Column(
                  children: [
                    _TopBar(onBack: () => Navigator.of(context).pop(false)),
                    Expanded(
                      child: EmptyState(
                        icon: Icons.delete_outline_rounded,
                        title: l10n.queueEmptyTitle,
                        message: l10n.queueEmptyMessage,
                        actionLabel: l10n.backToSwiping,
                        onAction: () => Navigator.of(context).pop(false),
                      ),
                    ),
                  ],
                )
              : CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(child: _TopBar(onBack: () => Navigator.of(context).pop(false))),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.deleteQueue, style: text.headlineMedium),
                            const SizedBox(height: 8),
                            AnimatedSwitcher(
                              duration: Motion.short,
                              child: Text(
                                selected.isEmpty
                                    ? l10n.nothingSelected
                                    : [
                                        formatBytes(bytes),
                                        if (photos > 0) l10n.photoCount(photos),
                                        if (videos > 0) l10n.videoCount(videos),
                                      ].join('  ·  '),
                                key: ValueKey('$bytes-$photos-$videos'),
                                style: text.bodyLarge?.tabular.copyWith(color: c.textSecondary),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(l10n.queueHint, style: text.bodySmall),
                          ],
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverGrid.builder(
                        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 160,
                          mainAxisSpacing: 4,
                          crossAxisSpacing: 4,
                        ),
                        itemCount: _items.length,
                        itemBuilder: (context, index) {
                          final item = _items[index];
                          return _QueueTile(
                            item: item,
                            selected: !_keep.contains(item.id),
                            onTap: () => _toggle(item),
                            onPreview: () => MediaViewer.open(context, item: item, allowDecisions: false),
                          );
                        },
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 120)),
                  ],
                ),
        ),
        bottomNavigationBar: _items.isEmpty
            ? null
            : DecoratedBox(
                decoration: BoxDecoration(
                  color: c.background,
                  border: Border(top: BorderSide(color: c.hairline)),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                    child: AppButton(
                      label: selected.isEmpty
                          ? l10n.nothingToDelete
                          : widget.supportsTrash
                          ? l10n.moveItemsToTrash(selected.length)
                          : l10n.deleteItems(selected.length),
                      variant: AppButtonVariant.destructive,
                      onPressed: selected.isEmpty ? null : () => Navigator.of(context).pop(true),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: IconCircleButton(
          icon: Icons.arrow_back_rounded,
          label: context.l10n.back,
          filled: false,
          onPressed: onBack,
        ),
      ),
    );
  }
}

class _QueueTile extends StatelessWidget {
  const _QueueTile({required this.item, required this.selected, required this.onTap, required this.onPreview});

  final MediaItem item;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onPreview;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final side = MediaThumbnail.gridSide(context);
    final l10n = context.l10n;

    return Semantics(
      selected: selected,
      label:
          '${item.isVideo ? l10n.video : l10n.photo}, ${formatBytes(item.sizeBytes)}, '
          '${selected ? l10n.willBeDeleted : l10n.keptLower}',
      hint: selected ? l10n.doubleTapToKeep : l10n.doubleTapToDelete,
      excludeSemantics: true,
      child: Pressable(
        onTap: onTap,
        onLongPress: onPreview,
        pressedScale: 0.95,
        haptic: HapticEvent.toggle,
        child: AnimatedScale(
          scale: selected ? 1 : 0.9,
          duration: Motion.short,
          curve: Motion.standard,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              fit: StackFit.expand,
              children: [
                MediaImage(item: item, maxSide: side, fit: MediaFit.cover, ambient: false, showErrorLabel: false),
                AnimatedOpacity(
                  opacity: selected ? 0 : 1,
                  duration: Motion.short,
                  child: ColoredBox(
                    color: c.background.withValues(alpha: 0.62),
                    child: Center(
                      child: Text(l10n.keep, style: text.labelLarge?.copyWith(color: c.textPrimary)),
                    ),
                  ),
                ),
                if (item.isVideo && item.duration != null)
                  Positioned(
                    left: 6,
                    bottom: 5,
                    child: Row(
                      children: [
                        const Icon(Icons.play_arrow_rounded, size: 14, color: Colors.white),
                        Text(
                          formatDuration(item.duration!),
                          style: text.labelSmall?.tabular.copyWith(
                            color: Colors.white,
                            shadows: const [Shadow(blurRadius: 6, color: Color(0x99000000))],
                          ),
                        ),
                      ],
                    ),
                  ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: AnimatedContainer(
                    duration: Motion.short,
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? c.delete : Colors.transparent,
                      border: Border.all(color: selected ? c.delete : Colors.white.withValues(alpha: 0.9), width: 1.5),
                    ),
                    child: selected ? Icon(Icons.check_rounded, size: 15, color: c.onSemantic) : null,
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
