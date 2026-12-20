import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/format/formatters.dart';
import '../../domain/reminder.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/pressable.dart';
import '../library/library_controller.dart';
import 'reminder_format.dart';

// Home screen card: either "set up reminders" or the current round of new photos.
class ReminderCard extends StatelessWidget {
  const ReminderCard({
    super.key,
    required this.state,
    required this.summary,
    required this.onStart,
    required this.onSettings,
    required this.onAllowNotifications,
  });

  final ReminderState state;

  // the "new photos" mode, zero while reminders were never set up
  final ModeSummary summary;
  final VoidCallback onStart;
  final VoidCallback onSettings;
  final Future<void> Function() onAllowNotifications;

  @override
  Widget build(BuildContext context) {
    final since = state.since;
    if (!state.enabled || since == null) return _SetupCard(onTap: onSettings);

    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final remaining = summary.remaining;
    final next = state.nextAt;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 18),
      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(26)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.notifications_active_rounded, color: c.brand, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.reminderSince(formatDay(since)),
                  style: text.labelMedium?.copyWith(color: c.textSecondary),
                ),
              ),
              IconButton(
                tooltip: l10n.reminderSettingsTooltip,
                onPressed: onSettings,
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.tune_rounded, color: c.textSecondary, size: 20),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  remaining == 0 ? l10n.allReviewed : l10n.newPhotoCount(remaining),
                  style: text.headlineSmall?.tabular,
                ),
                const SizedBox(height: 4),
                Text(
                  [
                    if (next != null) l10n.nextReminder(formatReminderTime(l10n, next)),
                    state.interval.label(l10n),
                  ].join(' · '),
                  style: text.bodySmall?.copyWith(color: c.textTertiary),
                ),
                if (!state.notificationsAllowed) ...[
                  const SizedBox(height: 12),
                  _NotificationsOff(onAllow: onAllowNotifications),
                ],
                if (remaining > 0) ...[
                  const SizedBox(height: 16),
                  AppButton(label: l10n.reviewNow, icon: Icons.play_arrow_rounded, onPressed: onStart),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SetupCard extends StatelessWidget {
  const _SetupCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    return Pressable(
      onTap: onTap,
      pressedScale: 0.98,
      semanticLabel: context.l10n.setUpReminders,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(20)),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: c.brandSoft, shape: BoxShape.circle),
              child: Icon(Icons.notifications_none_rounded, color: c.brand, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l10n.remindRegularly, style: text.titleSmall),
                  const SizedBox(height: 2),
                  Text(context.l10n.remindRegularlySubtitle, style: text.bodySmall?.copyWith(color: c.textSecondary)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: c.textTertiary),
          ],
        ),
      ),
    );
  }
}

class _NotificationsOff extends StatelessWidget {
  const _NotificationsOff({required this.onAllow});

  final Future<void> Function() onAllow;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
      decoration: BoxDecoration(color: c.orangeSoft, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          Icon(Icons.notifications_off_outlined, size: 18, color: c.orange),
          const SizedBox(width: 10),
          Expanded(child: Text(context.l10n.notificationsOff, style: text.bodySmall)),
          TextButton(
            onPressed: () => unawaited(onAllow()),
            child: Text(context.l10n.allow, style: text.labelLarge?.copyWith(color: c.orange)),
          ),
        ],
      ),
    );
  }
}
