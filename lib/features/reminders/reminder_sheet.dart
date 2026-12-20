import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../core/haptics/haptics.dart';
import '../../core/motion/motion.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/reminder.dart';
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
      helpText: 'Uhrzeit der Erinnerung',
      cancelText: 'Abbrechen',
      builder: (context, child) =>
          MediaQuery(data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), child: child!),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _hour = picked.hour;
      _minute = picked.minute;
    });
  }

  Future<void> _save() async {
    final deps = AppScope.of(context);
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
          content: const Text('Benachrichtigungen sind blockiert. Erlaube sie, damit die Erinnerung ankommt.'),
          action: SnackBarAction(label: 'Einstellungen', onPressed: deps.library.openSettings),
        ),
      );
    }
  }

  Future<void> _sendTest() async {
    final deps = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await deps.reminders.sendTest();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            ok
                ? 'Test-Erinnerung kommt in etwa einer Minute. Du kannst die App schließen.'
                : 'Benachrichtigungen sind blockiert.',
          ),
          action: ok ? null : SnackBarAction(label: 'Einstellungen', onPressed: deps.library.openSettings),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;

    return SheetFrame(
      children: [
        Text('Erinnerungen', style: text.headlineSmall, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text(
          'GalSwipe meldet sich regelmäßig und zeigt dir alle Fotos, '
          'die seit der letzten Runde dazugekommen sind: Kamera, Screenshots, WhatsApp, Downloads.',
          style: text.bodyMedium?.copyWith(color: c.textSecondary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        Container(
          decoration: BoxDecoration(color: c.surfaceRaised, borderRadius: BorderRadius.circular(18)),
          child: SwitchListTile(
            value: _enabled,
            onChanged: (value) => setState(() => _enabled = value),
            title: Text('Erinnerungen an', style: text.titleSmall),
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
                    Text('Wie oft?', style: text.titleSmall),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final preset in ReminderInterval.presets)
                          _Choice(
                            label: preset.shortLabel,
                            selected: !_custom && _interval == preset,
                            onTap: () => setState(() {
                              _custom = false;
                              _interval = preset;
                            }),
                          ),
                        _Choice(label: 'Eigene', selected: _custom, onTap: () => setState(() => _custom = true)),
                      ],
                    ),
                    if (_custom) ...[
                      const SizedBox(height: 14),
                      _DayStepper(days: _customDays, onChanged: (days) => setState(() => _customDays = days)),
                    ],
                    const SizedBox(height: 22),
                    Text('Um wie viel Uhr?', style: text.titleSmall),
                    const SizedBox(height: 10),
                    Pressable(
                      onTap: _pickTime,
                      pressedScale: 0.98,
                      semanticLabel: 'Uhrzeit ${formatClockDe(_hour, _minute)}, ändern',
                      excludeSemantics: true,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                        decoration: BoxDecoration(color: c.surfaceRaised, borderRadius: BorderRadius.circular(18)),
                        child: Row(
                          children: [
                            Icon(Icons.schedule_rounded, color: c.textSecondary, size: 22),
                            const SizedBox(width: 12),
                            Text(formatClockDe(_hour, _minute), style: text.titleMedium),
                            const Spacer(),
                            Text('Ändern', style: text.labelLarge?.copyWith(color: c.brand)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Erinnerung ${_selected.label} um ${formatClockDe(_hour, _minute)} Uhr. '
                      'Gibt es keine neuen Fotos, bleibt es still.',
                      style: text.bodySmall?.copyWith(color: c.textTertiary),
                    ),
                  ],
                ),
        ),
        if (kDebugMode) ...[
          const SizedBox(height: 16),
          AppButton(
            label: 'Test-Erinnerung in 1 Minute',
            icon: Icons.notifications_active_outlined,
            variant: AppButtonVariant.secondary,
            onPressed: _sendTest,
          ),
        ],
        const SizedBox(height: 24),
        AppButton(label: 'Speichern', busy: _saving, onPressed: _saving ? null : _save),
        const SizedBox(height: 4),
        AppButton(label: 'Abbrechen', variant: AppButtonVariant.quiet, onPressed: () => Navigator.of(context).pop()),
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
            tooltip: 'Ein Tag weniger',
            onPressed: days > 1 ? () => onChanged(days - 1) : null,
            icon: const Icon(Icons.remove_rounded),
          ),
          Expanded(
            child: Text(
              days == 1 ? 'jeden Tag' : 'alle $days Tage',
              textAlign: TextAlign.center,
              style: text.titleMedium,
            ),
          ),
          IconButton(
            tooltip: 'Ein Tag mehr',
            onPressed: days < ReminderInterval.maxDays ? () => onChanged(days + 1) : null,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
    );
  }
}
