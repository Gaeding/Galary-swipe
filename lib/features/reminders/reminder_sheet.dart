import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../core/haptics/haptics.dart';
import '../../core/motion/motion.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/reminder.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/pressable.dart';
import '../queue/confirmation_sheet.dart';
import 'reminder_format.dart';

// Reminder settings: on/off, how often, what time.
class ReminderSheet extends StatefulWidget {
  const ReminderSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (_) => const ReminderSheet(),
  );

  @override
  State<ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends State<ReminderSheet> {
  late final ReminderState _initial = AppScope.of(context).reminders.state;
  // a fresh install has reminders off, but the sheet is opened to switch them on
  late bool _enabled = _initial.enabled || _initial.since == null;
  late ReminderInterval _interval = _initial.interval;
  late bool _custom = !_interval.isPreset;
  late int _customDays = _interval.unit == ReminderUnit.days && !_interval.isPreset ? _interval.count : 14;
  late int _hour = _initial.hour;
  late int _minute = _initial.minute;
  bool _saving = false;

  ReminderInterval get _selected => _custom ? ReminderInterval.days(_customDays) : _interval;

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _hour, minute: _minute),
      helpText: context.l10n.reminderTimeHelp,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _hour = picked.hour;
      _minute = picked.minute;
    });
  }

  Future<void> _save() async {
    final deps = AppScope.of(context);
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    final notificationsOk = await deps.reminders.configure(
      enabled: _enabled,
      interval: _selected,
      hour: _hour,
      minute: _minute,
    );
    if (!mounted) return;
    Navigator.of(context).pop();
    if (!notificationsOk) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.notificationsBlockedSave),
          action: SnackBarAction(label: l10n.settings, onPressed: deps.library.openSettings),
        ),
      );
    }
  }

  Future<void> _sendTest() async {
    final deps = AppScope.of(context);
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final ok = await deps.reminders.sendTest();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(ok ? l10n.testReminderScheduled : l10n.notificationsBlocked),
          action: ok ? null : SnackBarAction(label: l10n.settings, onPressed: deps.library.openSettings),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final time = formatClock(_hour, _minute);

    return SheetFrame(
      children: [
        Text(l10n.reminders, style: text.headlineSmall, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text(
          l10n.reminderSheetIntro,
          style: text.bodyMedium?.copyWith(color: c.textSecondary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        Container(
          decoration: BoxDecoration(color: c.surfaceRaised, borderRadius: BorderRadius.circular(18)),
          child: SwitchListTile(
            value: _enabled,
            onChanged: (value) => setState(() => _enabled = value),
            title: Text(l10n.remindersOn, style: text.titleSmall),
            activeThumbColor: c.brand,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          ),
        ),
        AnimatedSize(
          duration: Motion.medium,
          curve: Motion.standard,
          alignment: Alignment.topCenter,
          child: !_enabled
              ? const SizedBox(width: double.infinity)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 22),
                    Text(l10n.howOften, style: text.titleSmall),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final preset in ReminderInterval.presets)
                          _Choice(
                            label: preset.shortLabel(l10n),
                            selected: !_custom && _interval == preset,
                            onTap: () => setState(() {
                              _custom = false;
                              _interval = preset;
                            }),
                          ),
                        _Choice(
                          label: l10n.customInterval,
                          selected: _custom,
                          onTap: () => setState(() => _custom = true),
                        ),
                      ],
                    ),
                    if (_custom) ...[
                      const SizedBox(height: 14),
                      _DayStepper(days: _customDays, onChanged: (days) => setState(() => _customDays = days)),
                    ],
                    const SizedBox(height: 22),
                    Text(l10n.whatTime, style: text.titleSmall),
                    const SizedBox(height: 10),
                    Pressable(
                      onTap: _pickTime,
                      pressedScale: 0.98,
                      semanticLabel: l10n.timeSemantics(time),
                      excludeSemantics: true,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                        decoration: BoxDecoration(color: c.surfaceRaised, borderRadius: BorderRadius.circular(18)),
                        child: Row(
                          children: [
                            Icon(Icons.schedule_rounded, color: c.textSecondary, size: 22),
                            const SizedBox(width: 12),
                            Text(time, style: text.titleMedium),
                            const Spacer(),
                            Text(l10n.change, style: text.labelLarge?.copyWith(color: c.brand)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.reminderSummary(_selected.label(l10n), time),
                      style: text.bodySmall?.copyWith(color: c.textTertiary),
                    ),
                  ],
                ),
        ),
        if (kDebugMode) ...[
          const SizedBox(height: 16),
          AppButton(
            label: l10n.testReminderButton,
            icon: Icons.notifications_active_outlined,
            variant: AppButtonVariant.secondary,
            onPressed: _sendTest,
          ),
        ],
        const SizedBox(height: 24),
        AppButton(label: l10n.save, busy: _saving, onPressed: _saving ? null : _save),
        const SizedBox(height: 4),
        AppButton(label: l10n.cancel, variant: AppButtonVariant.quiet, onPressed: () => Navigator.of(context).pop()),
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Pressable(
        onTap: onTap,
        haptic: HapticEvent.toggle,
        semanticLabel: label,
        excludeSemantics: true,
        child: AnimatedContainer(
          duration: Motion.short,
          curve: Motion.standard,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? c.brandSoft : c.surfaceRaised,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: selected ? c.brand : Colors.transparent, width: 2),
          ),
          child: Text(label, style: text.labelLarge?.copyWith(color: selected ? c.brand : c.textPrimary)),
        ),
      ),
    );
  }
}

class _DayStepper extends StatelessWidget {
  const _DayStepper({required this.days, required this.onChanged});

  final int days;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(color: c.surfaceRaised, borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: [
          IconButton(
            tooltip: context.l10n.oneDayLess,
            onPressed: days > 1 ? () => onChanged(days - 1) : null,
            icon: const Icon(Icons.remove_rounded),
          ),
          Expanded(
            child: Text(context.l10n.everyDays(days), textAlign: TextAlign.center, style: text.titleMedium),
          ),
          IconButton(
            tooltip: context.l10n.oneDayMore,
            onPressed: days < ReminderInterval.maxDays ? () => onChanged(days + 1) : null,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
    );
  }
}
