import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/motion/motion.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../domain/platform_models.dart';
import '../features/home/home_screen.dart';
import '../features/permission/permission_screen.dart';
import 'app_scope.dart';

class GalSwipeApp extends StatelessWidget {
  const GalSwipeApp({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      dependencies: dependencies,
      child: ListenableBuilder(
        listenable: dependencies.theme,
        builder: (context, _) => MaterialApp(
          title: 'GalSwipe',
          debugShowCheckedModeBanner: false,
          theme: _light,
          darkTheme: _dark,
          themeMode: dependencies.theme.mode,
          themeAnimationDuration: Motion.medium,
          builder: (context, child) {
            final dark = Theme.of(context).brightness == Brightness.dark;
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: Colors.transparent,
                systemNavigationBarContrastEnforced: false,
              ),
              // clamp text scaling, the layouts break past ~1.4x
              child: MediaQuery.withClampedTextScaling(maxScaleFactor: 1.4, child: child ?? const SizedBox.shrink()),
            );
          },
          home: const _Root(),
        ),
      ),
    );
  }

  static final ThemeData _light = AppTheme.light();
  static final ThemeData _dark = AppTheme.dark();
}

class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final library = AppScope.of(context).library;
    return ListenableBuilder(
      listenable: library,
      builder: (context, _) {
        final access = library.access;
        final Widget child = switch (access) {
          MediaAccess.unknown => ColoredBox(key: const ValueKey('boot'), color: AppColors.of(context).background),
          MediaAccess.granted || MediaAccess.limited => const HomeScreen(key: ValueKey('home')),
          MediaAccess.denied || MediaAccess.permanentlyDenied => const PermissionScreen(key: ValueKey('permission')),
        };
        return AnimatedSwitcher(duration: Motion.long, switchInCurve: Motion.enter, child: child);
      },
    );
  }
}
