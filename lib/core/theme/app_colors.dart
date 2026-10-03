import 'package:flutter/material.dart';

import '../../domain/cleaning_mode.dart';

// Colours. Light is the main theme, dark mirrors it.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.hairline,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.keep,
    required this.delete,
    required this.onSemantic,
    required this.brand,
    required this.brandSoft,
    required this.onBrand,
    required this.cardFrame,
    required this.shadow,
    required this.blue,
    required this.blueSoft,
    required this.violet,
    required this.violetSoft,
    required this.green,
    required this.greenSoft,
    required this.orange,
    required this.orangeSoft,
  });

  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color hairline;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color keep;
  final Color delete;

  // text/icons on keep/delete fills
  final Color onSemantic;

  final Color brand;
  final Color brandSoft;
  final Color onBrand;

  // frame around photos on the swipe cards
  final Color cardFrame;

  // warm shadow colour, plain black looked dirty on the beige background
  final Color shadow;

  final Color blue;
  final Color blueSoft;
  final Color violet;
  final Color violetSoft;
  final Color green;
  final Color greenSoft;
  final Color orange;
  final Color orangeSoft;

  // TODO: switch the remaining call sites to brand/onBrand and drop these
  Color get primaryFill => brand;
  Color get onPrimaryFill => onBrand;

  // (background, foreground)
  (Color, Color) tone(ModeTone tone) => switch (tone) {
    ModeTone.brand => (brandSoft, brand),
    ModeTone.blue => (blueSoft, blue),
    ModeTone.violet => (violetSoft, violet),
    ModeTone.green => (greenSoft, green),
    ModeTone.orange => (orangeSoft, orange),
  };

  static const light = AppColors(
    background: Color(0xFFF5F1EA),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFEDE7DD),
    hairline: Color(0x1A2B2016),
    textPrimary: Color(0xFF1C1814),
    textSecondary: Color(0xFF6B6258),
    textTertiary: Color(0xFF9A9084),
    keep: Color(0xFF12A45C),
    delete: Color(0xFFDC3126),
    onSemantic: Color(0xFFFFFFFF),
    brand: Color(0xFF5B3DF5),
    brandSoft: Color(0xFFE9E3FF),
    onBrand: Color(0xFFFFFFFF),
    cardFrame: Color(0xFFFFFFFF),
    shadow: Color(0xFF3B2A18),
    blue: Color(0xFF2563EB),
    blueSoft: Color(0xFFDDEAFF),
    violet: Color(0xFF7C3AED),
    violetSoft: Color(0xFFEDE4FF),
    green: Color(0xFF0E9354),
    greenSoft: Color(0xFFDAF4E6),
    orange: Color(0xFFD9530B),
    orangeSoft: Color(0xFFFFE6D3),
  );

  static const dark = AppColors(
    background: Color(0xFF0F0E13),
    surface: Color(0xFF1A1820),
    surfaceRaised: Color(0xFF26232E),
    hairline: Color(0x1FFFFFFF),
    textPrimary: Color(0xFFF6F4F1),
    textSecondary: Color(0xFFABA5B3),
    textTertiary: Color(0xFF7D7786),
    keep: Color(0xFF3DDC84),
    delete: Color(0xFFFF5A4F),
    onSemantic: Color(0xFF0F0E13),
    brand: Color(0xFF6E54FF),
    brandSoft: Color(0xFF2A2352),
    onBrand: Color(0xFFFFFFFF),
    cardFrame: Color(0xFF24212B),
    shadow: Color(0xFF000000),
    blue: Color(0xFF86B2FF),
    blueSoft: Color(0xFF1B2A45),
    violet: Color(0xFFB9A2FF),
    violetSoft: Color(0xFF2B2149),
    green: Color(0xFF63D59C),
    greenSoft: Color(0xFF15332A),
    orange: Color(0xFFFFA86F),
    orangeSoft: Color(0xFF3A2517),
  );

  static AppColors of(BuildContext context) => Theme.of(context).extension<AppColors>() ?? light;

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      background: l(background, other.background),
      surface: l(surface, other.surface),
      surfaceRaised: l(surfaceRaised, other.surfaceRaised),
      hairline: l(hairline, other.hairline),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      textTertiary: l(textTertiary, other.textTertiary),
      keep: l(keep, other.keep),
      delete: l(delete, other.delete),
      onSemantic: l(onSemantic, other.onSemantic),
      brand: l(brand, other.brand),
      brandSoft: l(brandSoft, other.brandSoft),
      onBrand: l(onBrand, other.onBrand),
      cardFrame: l(cardFrame, other.cardFrame),
      shadow: l(shadow, other.shadow),
      blue: l(blue, other.blue),
      blueSoft: l(blueSoft, other.blueSoft),
      violet: l(violet, other.violet),
      violetSoft: l(violetSoft, other.violetSoft),
      green: l(green, other.green),
      greenSoft: l(greenSoft, other.greenSoft),
      orange: l(orange, other.orange),
      orangeSoft: l(orangeSoft, other.orangeSoft),
    );
  }
}
