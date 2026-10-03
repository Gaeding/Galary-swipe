import 'package:flutter/material.dart';

import '../../core/format/formatters.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/media_item.dart';
import '../../platform/media_thumbnail.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/media_image.dart';

abstract final class ConfirmationSheet {
  static Future<bool> show(BuildContext context, {required List<MediaItem> items, required bool supportsTrash}) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => _ConfirmationContent(items: items, supportsTrash: supportsTrash),
    );
    return confirmed ?? false;
  }
}

class _ConfirmationContent extends StatelessWidget {
  const _ConfirmationContent({required this.items, required this.supportsTrash});

  final List<MediaItem> items;
  final bool supportsTrash;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final bytes = items.fold<int>(0, (sum, i) => sum + i.sizeBytes);
    final videos = items.where((i) => i.isVideo).length;
    final photos = items.length - videos;
    final kinds = [if (photos > 0) plural(photos, 'photo'), if (videos > 0) plural(videos, 'video')].join('  ·  ');

    return SheetFrame(
      children: [
        Center(child: _FannedThumbnails(items: items.take(3).toList())),
        const SizedBox(height: 24),
        Text(
          supportsTrash ? 'Move to Trash?' : 'Delete permanently?',
          style: text.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(plural(items.length, 'item'), style: text.titleLarge?.tabular),
            Text('  ·  ', style: text.titleLarge?.copyWith(color: c.textTertiary)),
            Text(formatBytes(bytes), style: text.titleLarge?.tabular),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          kinds,
          style: text.bodyMedium?.tabular.copyWith(color: c.textSecondary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: c.surfaceRaised, borderRadius: BorderRadius.circular(14)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                supportsTrash ? Icons.restore_rounded : Icons.warning_amber_rounded,
                size: 20,
                color: supportsTrash ? c.textSecondary : c.delete,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  supportsTrash
                      ? 'Android keeps trashed items for 30 days, so you can still restore them from your gallery app.'
                      : "This version of Android has no trash. Deleted items can't be recovered.",
                  style: text.bodySmall,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        AppButton(
          label: supportsTrash ? 'Move to Trash' : 'Delete permanently',
          variant: AppButtonVariant.destructive,
          onPressed: () => Navigator.of(context).pop(true),
        ),
        const SizedBox(height: 4),
        AppButton(label: 'Cancel', variant: AppButtonVariant.quiet, onPressed: () => Navigator.of(context).pop(false)),
      ],
    );
  }
}

// handle + padding shared by the bottom sheets
class SheetFrame extends StatelessWidget {
  const SheetFrame({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(color: c.hairline, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _FannedThumbnails extends StatelessWidget {
  const _FannedThumbnails({required this.items});

  final List<MediaItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final c = AppColors.of(context);
    final side = MediaThumbnail.bucket(64, MediaQuery.devicePixelRatioOf(context));
    const angles = [-0.14, 0.0, 0.14];
    const offsets = [-34.0, 0.0, 34.0];
    final positions = items.length == 1 ? [1] : (items.length == 2 ? [0, 2] : [0, 1, 2]);

    return SizedBox(
      width: 160,
      height: 88,
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (var i = 0; i < items.length; i++)
            Transform.translate(
              offset: Offset(offsets[positions[i]], positions[i] == 1 ? -4 : 2),
              child: Transform.rotate(
                angle: angles[positions[i]],
                child: Container(
                  width: 60,
                  height: 76,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(10)),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: MediaImage(
                      item: items[i],
                      maxSide: side,
                      fit: MediaFit.cover,
                      ambient: false,
                      showErrorLabel: false,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
