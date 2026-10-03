import 'package:flutter/material.dart';

import '../motion/motion.dart';
import 'app_colors.dart';

abstract final class AppTheme {
  static const fontFamily = 'Geist';
  static const displayFamily = 'Bricolage';

  static ThemeData dark() => _build(AppColors.dark, Brightness.dark);
  static ThemeData light() => _build(AppColors.light, Brightness.light);

  static ThemeData _build(AppColors c, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.brand,
      onPrimary: c.onBrand,
      secondary: c.keep,
      onSecondary: c.onSemantic,
      error: c.delete,
      onError: c.onSemantic,
      surface: c.background,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      surfaceContainerLowest: c.background,
      surfaceContainerLow: c.surface,
      surfaceContainer: c.surface,
      surfaceContainerHigh: c.surfaceRaised,
      surfaceContainerHighest: c.surfaceRaised,
      outline: c.hairline,
      outlineVariant: c.hairline,
      inverseSurface: c.textPrimary,
      onInverseSurface: c.background,
    );

    final text = _textTheme(c);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.background,
      canvasColor: c.background,
      fontFamily: fontFamily,
      textTheme: text,
      extensions: [c],
      // no ripples, Pressable does a scale instead
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      iconTheme: IconThemeData(color: c.textPrimary, size: 22),
      dividerTheme: DividerThemeData(color: c.hairline, thickness: 1, space: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.brand,
        linearTrackColor: c.hairline,
        circularTrackColor: Colors.transparent,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.textPrimary,
        contentTextStyle: text.bodyMedium?.copyWith(color: c.background),
        actionTextColor: c.background,
        elevation: 0,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        modalBackgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        modalElevation: 0,
        showDragHandle: false,
        modalBarrierColor: Colors.black.withValues(alpha: 0.55),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(color: c.textPrimary, borderRadius: BorderRadius.circular(8)),
        textStyle: text.labelMedium?.copyWith(color: c.background),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeScaleTransitionsBuilder(),
          TargetPlatform.iOS: FadeScaleTransitionsBuilder(),
        },
      ),
    );
  }

  static TextTheme _textTheme(AppColors c) {
    TextStyle style(double size, FontWeight weight, double tracking, {double? height, String family = fontFamily}) =>
        TextStyle(
          fontFamily: family,
          fontSize: size,
          fontWeight: weight,
          letterSpacing: tracking,
          height: height,
          color: c.textPrimary,
        );

    // Bricolage for headings, Geist for everything else
    return TextTheme(
      displayLarge: style(60, FontWeight.w800, -2.2, height: 1.0, family: displayFamily),
      displayMedium: style(46, FontWeight.w800, -1.6, height: 1.02, family: displayFamily),
      displaySmall: style(36, FontWeight.w800, -1.1, height: 1.06, family: displayFamily),
      headlineMedium: style(28, FontWeight.w700, -0.7, height: 1.12, family: displayFamily),
      headlineSmall: style(24, FontWeight.w700, -0.5, height: 1.18, family: displayFamily),
      titleLarge: style(20, FontWeight.w700, -0.3, height: 1.25, family: displayFamily),
      titleMedium: style(17, FontWeight.w600, -0.25, height: 1.3),
      titleSmall: style(15, FontWeight.w600, -0.15, height: 1.3),
      bodyLarge: style(16, FontWeight.w400, -0.1, height: 1.45),
      bodyMedium: style(15, FontWeight.w400, -0.05, height: 1.45),
      bodySmall: style(13, FontWeight.w400, 0, height: 1.4).copyWith(color: c.textSecondary),
      labelLarge: style(15, FontWeight.w600, -0.1, height: 1.2),
      labelMedium: style(13, FontWeight.w500, 0, height: 1.25),
      labelSmall: style(11, FontWeight.w500, 0.2, height: 1.2),
    );
  }
}

extension TabularFigures on TextStyle {
  // tabular figures so counters don't jitter
  TextStyle get tabular => copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}

// fade + slight scale, the default zoom transition felt too heavy
class FadeScaleTransitionsBuilder extends PageTransitionsBuilder {
  const FadeScaleTransitionsBuilder();

  @override
  Duration get transitionDuration => Motion.medium;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (Motion.reduced(context)) {
      return FadeTransition(opacity: animation, child: child);
    }

    final incoming = CurvedAnimation(parent: animation, curve: Motion.enter, reverseCurve: Motion.exit);
    final outgoing = CurvedAnimation(parent: secondaryAnimation, curve: Motion.standard);

    return FadeTransition(
      opacity: Tween<double>(begin: 1, end: 0.6).animate(outgoing),
      child: ScaleTransition(
        scale: Tween<double>(begin: 1, end: 0.97).animate(outgoing),
        child: FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: const Interval(0, 0.6, curve: Curves.easeOut),
            reverseCurve: const Interval(0.3, 1, curve: Curves.easeIn),
          ),
          child: ScaleTransition(scale: Tween<double>(begin: 0.96, end: 1).animate(incoming), child: child),
        ),
      ),
    );
  }
}
