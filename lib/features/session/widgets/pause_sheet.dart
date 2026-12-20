import 'package:flutter/material.dart';

import '../../../core/format/formatters.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_button.dart';
import '../../queue/confirmation_sheet.dart';
import '../../../l10n/l10n.dart';

enum PauseChoice { saveAndExit, review, keepSwiping }

abstract final class PauseSheet {
  static Future<PauseChoice> show(BuildContext context, {required int selected, required int bytes}) async {
    final choice = await showModalBottomSheet<PauseChoice>(
      context: context,
      useSafeArea: true,
      builder: (context) {
        final c = AppColors.of(context);
        final text = Theme.of(context).textTheme;
        final l10n = context.l10n;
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
            Text(l10n.pauseTitle, style: text.headlineSmall, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              selected == 0
                  ? l10n.pauseMessage
                  : l10n.pauseMessageSelected(l10n.itemCount(selected), formatBytes(bytes)),
              style: text.bodyMedium?.copyWith(color: c.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            AppButton(
              label: l10n.saveAndContinueLater,
              icon: Icons.bookmark_rounded,
              onPressed: () => Navigator.of(context).pop(PauseChoice.saveAndExit),
            ),
            if (selected > 0) ...[
              const SizedBox(height: 10),
              AppButton(
                label: l10n.reviewAndDeleteNow,
                variant: AppButtonVariant.secondary,
                onPressed: () => Navigator.of(context).pop(PauseChoice.review),
              ),
            ],
            const SizedBox(height: 4),
            AppButton(
              label: l10n.keepSwiping,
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
