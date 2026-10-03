import 'package:flutter/material.dart';

import '../../../core/format/formatters.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_button.dart';
import '../../queue/confirmation_sheet.dart';

enum PauseChoice { saveAndExit, review, keepSwiping }

abstract final class PauseSheet {
  static Future<PauseChoice> show(BuildContext context, {required int selected, required int bytes}) async {
    final choice = await showModalBottomSheet<PauseChoice>(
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
                decoration: BoxDecoration(color: c.brandSoft, shape: BoxShape.circle),
                child: Icon(Icons.pause_rounded, color: c.brand, size: 32),
              ),
            ),
            const SizedBox(height: 18),
            Text('Take a break?', style: text.headlineSmall, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              selected == 0
                  ? 'Your progress is saved. Pick up right where you left off from the home screen.'
                  : 'Your progress is saved, including the ${plural(selected, 'item')} (${formatBytes(bytes)}) '
                        'you selected. Nothing is deleted until you confirm.',
              style: text.bodyMedium?.copyWith(color: c.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            AppButton(
              label: 'Save and continue later',
              icon: Icons.bookmark_rounded,
              onPressed: () => Navigator.of(context).pop(PauseChoice.saveAndExit),
            ),
            if (selected > 0) ...[
              const SizedBox(height: 10),
              AppButton(
                label: 'Review and delete now',
                variant: AppButtonVariant.secondary,
                onPressed: () => Navigator.of(context).pop(PauseChoice.review),
              ),
            ],
            const SizedBox(height: 4),
            AppButton(
              label: 'Keep swiping',
              variant: AppButtonVariant.quiet,
              onPressed: () => Navigator.of(context).pop(PauseChoice.keepSwiping),
            ),
          ],
        );
      },
    );
    return choice ?? PauseChoice.keepSwiping;
  }
}
