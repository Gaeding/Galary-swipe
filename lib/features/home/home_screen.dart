import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../app/app_scope.dart';
import '../../core/format/formatters.dart';
import '../../core/haptics/haptics.dart';
import '../../core/motion/motion.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/cleaning_mode.dart';
import '../../domain/platform_models.dart';
import '../../domain/session_progress.dart';
import '../../domain/session_record.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/brand_mark.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/pressable.dart';
import '../library/library_controller.dart';
import '../queue/confirmation_sheet.dart';
import '../reminders/reminder_card.dart';
import '../reminders/reminder_sheet.dart';
import '../session/session_screen.dart';
import '../trash/trash_screen.dart';
import 'widgets/home_cards.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final library = AppScope.of(context).library;

    return ListenableBuilder(
      listenable: library,
      builder: (context, _) {
        final Widget body;
        if (library.status == LibraryStatus.failed && !library.hasLoaded) {
          body = EmptyState(
            key: const ValueKey('failed'),
            icon: Icons.error_outline_rounded,
            title: "Couldn't read your library",
            message: 'Something went wrong while looking through your photos and videos.',
            actionLabel: 'Try again',
            onAction: library.refresh,
          );
        } else if (!library.hasLoaded) {
          body = const _Loading(key: ValueKey('loading'));
        } else if (library.libraryCount == 0) {
          final limited = library.access == MediaAccess.limited;
          body = EmptyState(
            key: const ValueKey('empty'),
            icon: Icons.photo_library_outlined,
            title: limited ? 'No media shared yet' : 'No photos or videos yet',
            message: limited
                ? "You've given GalSwipe access to selected items only, and none are selected."
                : 'Photos and videos you take or save will show up here, ready to review.',
            actionLabel: limited ? 'Choose items' : 'Refresh',
            onAction: limited ? library.requestAccess : library.refresh,
          );
        } else {
          body = _ReminderLauncher(
            key: const ValueKey('dashboard'),
            child: _Dashboard(library: library),
          );
        }

        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                const _TopBar(),
                Expanded(
                  child: AnimatedSwitcher(duration: Motion.medium, child: body),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// if another mode has a paused session, ask before clearing its selection
Future<void> _startSession(BuildContext context, CleaningMode mode) async {
  final deps = AppScope.of(context);
  final library = deps.library;
  final summary = library.summary(mode);
  final paused = library.pausedSession;

  if (paused != null && paused.modeId == mode.id) {
    await _resume(context, paused);
    return;
  }
  if (summary.remaining == 0) {
    deps.haptics.play(HapticEvent.reject);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Everything in ${mode.title} has been reviewed')));
    return;
  }
  if (paused != null) {
    final startNew = await _confirmReplacePaused(context, paused, mode);
    if (!context.mounted || startNew == null) return;
    if (!startNew) {
      await _resume(context, paused);
      return;
    }
    await library.discardPausedSession();
    if (!context.mounted) return;
  }
  await Navigator.of(context).push(SessionScreen.route(mode));
}

Future<void> _resume(BuildContext context, SessionProgress progress) async {
  final library = AppScope.of(context).library;
  final mode = library.modeById(progress.modeId) ?? CleaningMode.all;
  await Navigator.of(context).push(SessionScreen.route(mode, resume: progress));
}

// true = start new, false = resume paused, null = cancelled
Future<bool?> _confirmReplacePaused(BuildContext context, SessionProgress paused, CleaningMode mode) {
  return showModalBottomSheet<bool>(
    context: context,
    useSafeArea: true,
    builder: (context) {
      final c = AppColors.of(context);
      final text = Theme.of(context).textTheme;
      final selected = paused.queuedIds.length;
      return SheetFrame(
        children: [
          Text('You have a paused session', style: text.headlineSmall, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            selected == 0
                ? 'You were cleaning ${paused.modeTitle}. Starting ${mode.title} will close it '
                      '(everything you kept stays kept).'
                : 'You were cleaning ${paused.modeTitle} and selected ${plural(selected, 'item')} to delete. '
                      'Starting ${mode.title} will clear that selection. Nothing gets deleted.',
            style: text.bodyMedium?.copyWith(color: c.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          AppButton(label: 'Continue ${paused.modeTitle}', onPressed: () => Navigator.of(context).pop(false)),
          const SizedBox(height: 10),
          AppButton(
            label: 'Start ${mode.title} instead',
            variant: AppButtonVariant.secondary,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      );
    },
  );
}

Future<void> _confirmDiscard(BuildContext context, SessionProgress paused) async {
  final library = AppScope.of(context).library;
  final selected = paused.queuedIds.length;
  final discard = await showModalBottomSheet<bool>(
    context: context,
    useSafeArea: true,
    builder: (context) {
      final c = AppColors.of(context);
      final text = Theme.of(context).textTheme;
      return SheetFrame(
        children: [
          Text('Close this session?', style: text.headlineSmall, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            selected == 0
                ? 'Everything you kept stays kept. Unreviewed items will show up in future sessions.'
                : 'Your selection of ${plural(selected, 'item')} will be cleared. Nothing gets deleted.',
            style: text.bodyMedium?.copyWith(color: c.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          AppButton(
            label: 'Close session',
            variant: AppButtonVariant.secondary,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: 4),
          AppButton(
            label: 'Keep it',
            variant: AppButtonVariant.quiet,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
      );
    },
  );
  if (discard == true) await library.discardPausedSession();
}

// Tapping the reminder notification opens the app straight into the new photos round.
class _ReminderLauncher extends StatefulWidget {
  const _ReminderLauncher({super.key, required this.child});

  final Widget child;

  @override
  State<_ReminderLauncher> createState() => _ReminderLauncherState();
}

class _ReminderLauncherState extends State<_ReminderLauncher> {
  late final AppDependencies _deps = AppScope.of(context);
  bool _listening = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_listening) return;
    _listening = true;
    _deps.reminders.addListener(_check);
    _deps.library.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    _deps.reminders.removeListener(_check);
    _deps.library.removeListener(_check);
    super.dispose();
  }

  void _check() {
    if (!mounted || !_deps.reminders.openRequested) return;
    final mode = _deps.library.newPhotosMode;
    // not ready yet, the next notify (index loaded / settings read) tries again
    if (mode == null || _deps.library.status != LibraryStatus.ready) return;
    _deps.reminders.takeOpenRequest();
    // something is already open on top (a session, the trash), leave it alone
    if (ModalRoute.of(context)?.isCurrent == false) return;
    unawaited(_startSession(context, mode));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 8, 0),
      child: Row(
        children: [
          const BrandMark(size: 26),
          const SizedBox(width: 10),
          Text('GalSwipe', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          const Spacer(),
          IconCircleButton(
            icon: Icons.notifications_none_rounded,
            label: 'Erinnerungen',
            background: AppColors.of(context).surface,
            onPressed: () => ReminderSheet.show(context),
          ),
          const TrashShortcut(),
          ListenableBuilder(
            listenable: deps.theme,
            builder: (context, _) => IconCircleButton(
              icon: switch (deps.theme.mode) {
                ThemeMode.dark => Icons.dark_mode_rounded,
                ThemeMode.system => Icons.brightness_auto_rounded,
                ThemeMode.light => Icons.light_mode_rounded,
              },
              label: 'Appearance',
              background: AppColors.of(context).surface,
              onPressed: () => _ThemeSheet.show(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BrandMark(size: 44)
              .animate(onPlay: (controller) => controller.repeat(reverse: true))
              .rotate(begin: -0.03, end: 0.03, duration: 700.ms, curve: Curves.easeInOut),
          const SizedBox(height: 18),
          Text(
            'Gathering your photos...',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _Dashboard extends StatelessWidget {
  const _Dashboard({required this.library});

  final LibraryController library;

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final text = Theme.of(context).textTheme;
    final c = AppColors.of(context);
    final paused = library.pausedSession;
    final lastSession = deps.reviewStore.lastSession;
    final reduced = Motion.reduced(context);
    final filters = CleaningMode.values.where((m) => m != CleaningMode.all).toList();
    final albums = library.albums;

    Widget rise(Widget child, int order) {
      if (reduced) return child;
      return child
          .animate(delay: (50 * order).ms)
          .fadeIn(duration: 320.ms)
          .slideY(begin: 0.14, end: 0, duration: 520.ms, curve: Curves.easeOutCubic);
    }

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          sliver: SliverList.list(
            children: [
              rise(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_greeting(), style: text.labelLarge?.copyWith(color: c.textSecondary)),
                    const SizedBox(height: 4),
                    Text("Let's tidy up\nyour gallery.", style: text.displaySmall),
                  ],
                ),
                0,
              ),
              const SizedBox(height: 22),
              if (paused != null) ...[
                rise(
                  ContinueCard(
                    progress: paused,
                    onResume: () => _resume(context, paused),
                    onDiscard: () => _confirmDiscard(context, paused),
                  ),
                  1,
                ),
                const SizedBox(height: 16),
              ],
              rise(
                ListenableBuilder(
                  listenable: deps.reminders,
                  builder: (context, _) {
                    final newPhotos = library.newPhotosMode;
                    return ReminderCard(
                      state: deps.reminders.state,
                      summary: newPhotos == null ? ModeSummary.zero : library.summary(newPhotos),
                      onStart: () {
                        if (newPhotos != null) unawaited(_startSession(context, newPhotos));
                      },
                      onSettings: () => ReminderSheet.show(context),
                      onAllowNotifications: () async {
                        if (!await deps.reminders.requestNotifications()) await library.openSettings();
                      },
                    );
                  },
                ),
                1,
              ),
              const SizedBox(height: 16),
              rise(
                HeroCard(
                  summary: library.summary(CleaningMode.all),
                  previews: library.preview(CleaningMode.all),
                  onStart: () => _startSession(context, CleaningMode.all),
                ),
                2,
              ),
              if (library.access == MediaAccess.limited) ...[
                const SizedBox(height: 16),
                _LimitedAccessNote(onManage: library.requestAccess),
              ],
              const SizedBox(height: 30),
              rise(const _SectionTitle('Quick filters'), 3),
              const SizedBox(height: 12),
            ],
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              mainAxisExtent: 138,
            ),
            itemCount: filters.length,
            itemBuilder: (context, i) => rise(
              FilterTile(
                mode: filters[i],
                summary: library.summary(filters[i]),
                onTap: () => _startSession(context, filters[i]),
              ),
              4 + i,
            ),
          ),
        ),
        if (albums.isNotEmpty) ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 32, 20, 12),
            sliver: SliverToBoxAdapter(child: rise(_SectionTitle('Albums', trailing: formatCount(albums.length)), 8)),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.8,
              ),
              itemCount: albums.length,
              itemBuilder: (context, i) {
                final album = albums[i];
                final preview = library.preview(album);
                return rise(
                  AlbumCard(
                    mode: album,
                    summary: library.summary(album),
                    cover: preview.isEmpty ? null : preview.first,
                    onTap: () => _startSession(context, album),
                  ),
                  // only stagger the first row, otherwise cards further down show up late while scrolling
                  i < 2 ? 9 + i : 0,
                );
              },
            ),
          ),
        ],
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 32, 20, 40),
          sliver: SliverList.list(
            children: [
              if (lastSession != null) _LastSession(record: lastSession),
              if (library.keptCount > 0) ...[
                const SizedBox(height: 12),
                _ReviewedNote(count: library.keptCount, onReset: () => _confirmReset(context)),
              ],
              SizedBox(height: MediaQuery.paddingOf(context).bottom),
            ],
          ),
        ),
      ],
    );
  }

  static String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 5) return 'Up late?';
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      builder: (context) {
        final c = AppColors.of(context);
        final text = Theme.of(context).textTheme;
        return SheetFrame(
          children: [
            Text('Start fresh?', style: text.headlineSmall, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              "Items you've already kept will show up again in future sessions. Nothing is deleted.",
              style: text.bodyMedium?.copyWith(color: c.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            AppButton(
              label: 'Reset review history',
              variant: AppButtonVariant.secondary,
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
    if (confirmed == true) await library.resetReviewHistory();
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label, {this.trailing});

  final String label;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    return Semantics(
      header: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(label, style: text.titleLarge),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            Text(trailing!, style: text.titleSmall?.tabular.copyWith(color: c.textTertiary)),
          ],
        ],
      ),
    );
  }
}

class _LimitedAccessNote extends StatelessWidget {
  const _LimitedAccessNote({required this.onManage});

  final Future<void> Function() onManage;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      decoration: BoxDecoration(color: c.orangeSoft, borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: [
          Icon(Icons.lock_outline_rounded, size: 20, color: c.orange),
          const SizedBox(width: 12),
          Expanded(child: Text('GalSwipe can only see the items you selected.', style: text.bodySmall)),
          TextButton(
            onPressed: () => unawaited(onManage()),
            child: Text('Change', style: text.labelLarge?.copyWith(color: c.orange)),
          ),
        ],
      ),
    );
  }
}

class _ReviewedNote extends StatelessWidget {
  const _ReviewedNote({required this.count, required this.onReset});

  final int count;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Text(
            '${plural(count, 'item')} you already kept are skipped.',
            style: text.bodySmall?.copyWith(color: c.textTertiary),
          ),
        ),
        TextButton(
          onPressed: onReset,
          child: Text('Reset', style: text.labelMedium?.copyWith(color: c.textSecondary)),
        ),
      ],
    );
  }
}

class _LastSession extends StatelessWidget {
  const _LastSession({required this.record});

  final SessionRecord record;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final freed = record.deleted > 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: freed ? c.greenSoft : c.surfaceRaised, shape: BoxShape.circle),
            child: Icon(
              freed ? Icons.auto_awesome_rounded : Icons.history_rounded,
              color: freed ? c.green : c.textSecondary,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Last session · ${formatRelativeDay(record.finishedAt)}', style: text.bodySmall),
                const SizedBox(height: 2),
                Text(
                  freed
                      ? '${formatBytes(record.bytesFreed)} freed from ${plural(record.reviewed, 'item')}'
                      : '${plural(record.reviewed, 'item')} reviewed',
                  style: text.titleSmall?.tabular,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

abstract final class _ThemeSheet {
  static Future<void> show(BuildContext context) {
    final controller = AppScope.of(context).theme;
    return showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (context) {
        final text = Theme.of(context).textTheme;
        return ListenableBuilder(
          listenable: controller,
          builder: (context, _) => SheetFrame(
            children: [
              Text('Appearance', style: text.headlineSmall, textAlign: TextAlign.center),
              const SizedBox(height: 20),
              Row(
                children: [
                  for (final (mode, icon, label) in const [
                    (ThemeMode.light, Icons.light_mode_rounded, 'Light'),
                    (ThemeMode.dark, Icons.dark_mode_rounded, 'Dark'),
                    (ThemeMode.system, Icons.brightness_auto_rounded, 'System'),
                  ])
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: _ThemeOption(
                          icon: icon,
                          label: label,
                          selected: controller.mode == mode,
                          onTap: () => controller.mode = mode,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({required this.icon, required this.label, required this.selected, required this.onTap});

  final IconData icon;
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
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            color: selected ? c.brandSoft : c.surfaceRaised,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: selected ? c.brand : Colors.transparent, width: 2),
          ),
          child: Column(
            children: [
              Icon(icon, color: selected ? c.brand : c.textSecondary, size: 26),
              const SizedBox(height: 8),
              Text(
                label,
                style: text.labelLarge?.copyWith(
                  color: selected ? c.brand : c.textPrimary,
                  fontFamily: AppTheme.fontFamily,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
