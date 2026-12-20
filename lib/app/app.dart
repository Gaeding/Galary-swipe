import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart';

import '../core/motion/motion.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../domain/platform_models.dart';
import '../features/home/home_screen.dart';
import '../features/permission/permission_screen.dart';
import '../l10n/app_localizations.dart';
import 'app_scope.dart';

class GalSwipeApp extends StatelessWidget {
  const GalSwipeApp({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      dependencies: dependencies,
      child: ListenableBuilder(
        listenable: Listenable.merge([dependencies.theme, dependencies.locale]),
        builder: (context, _) => MaterialApp(
          title: 'Galary-Swipe',
          debugShowCheckedModeBanner: false,
          theme: _light,
          darkTheme: _dark,
          themeMode: dependencies.theme.mode,
          themeAnimationDuration: Motion.medium,
          locale: dependencies.locale.language.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          // English for any phone language the app doesn't have
          localeResolutionCallback: (locale, supported) =>
              supported.firstWhere((s) => s.languageCode == locale?.languageCode, orElse: () => const Locale('en')),
          builder: (context, child) {
            // formatters (numbers, dates) read the default locale
            final languageCode = Localizations.localeOf(context).languageCode;
            Intl.defaultLocale = languageCode;
            dependencies.reminders.setLanguage(languageCode);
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
