import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../core/motion/motion.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/platform_models.dart';
import '../../shared/widgets/app_button.dart';
import 'swipe_demo.dart';

class PermissionScreen extends StatefulWidget {
  const PermissionScreen({super.key});

  @override
  State<PermissionScreen> createState() => _PermissionScreenState();
}

class _PermissionScreenState extends State<PermissionScreen> {
  bool _requesting = false;

  Future<void> _primaryAction(MediaAccess access) async {
    final library = AppScope.of(context).library;
    if (access == MediaAccess.permanentlyDenied) {
      await library.openSettings();
      return;
    }
    setState(() => _requesting = true);
    try {
      await library.requestAccess();
    } finally {
      if (mounted) setState(() => _requesting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final library = AppScope.of(context).library;

    return ListenableBuilder(
      listenable: library,
      builder: (context, _) {
        final access = library.access;
        final (String button, String? problem) = switch (access) {
          MediaAccess.permanentlyDenied => (
            'Open settings',
            'Access is turned off. In Settings, open Permissions, then Photos and videos, and choose Allow.',
          ),
          MediaAccess.denied => (
            'Allow access',
            "GalSwipe can't show anything to review without access to your photos and videos.",
          ),
          _ => ('Allow access', null),
        };

        return Scaffold(
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Spacer(flex: 3),
                        const Center(child: SwipeDemo()),
                        const Spacer(flex: 2),
                        Text('Swipe through\nyour gallery.', style: text.displaySmall),
                        const SizedBox(height: 12),
                        Text(
                          "Keep what matters. Clear out what doesn't.",
                          style: text.bodyLarge?.copyWith(color: c.textSecondary),
                        ),
                        const SizedBox(height: 28),
                        const _GestureHint(icon: Icons.arrow_forward_rounded, label: 'Swipe right to keep'),
                        const _GestureHint(icon: Icons.arrow_back_rounded, label: 'Swipe left to delete'),
                        const _GestureHint(icon: Icons.arrow_downward_rounded, label: 'Pull down to undo'),
                        const Spacer(),
                        const SizedBox(height: 24),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.lock_outline_rounded, size: 18, color: c.textSecondary),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Your media stays on your device. Access is only used to show your photos and '
                                'videos here, and nothing is deleted until you confirm.',
                                style: text.bodySmall,
                              ),
                            ),
                          ],
                        ),
                        AnimatedSize(
                          duration: Motion.short,
                          curve: Motion.standard,
                          child: problem == null
                              ? const SizedBox(width: double.infinity)
                              : Padding(
                                  padding: const EdgeInsets.only(top: 16),
                                  child: Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: c.delete.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Text(problem, style: text.bodySmall?.copyWith(color: c.textPrimary)),
                                  ),
                                ),
                        ),
                        const SizedBox(height: 20),
                        AppButton(
                          label: button,
                          busy: _requesting,
                          icon: access == MediaAccess.permanentlyDenied ? Icons.open_in_new_rounded : null,
                          onPressed: () => unawaited(_primaryAction(access)),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _GestureHint extends StatelessWidget {
  const _GestureHint({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(color: c.surfaceRaised, shape: BoxShape.circle),
            child: Icon(icon, size: 16, color: c.textPrimary),
          ),
          const SizedBox(width: 12),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
