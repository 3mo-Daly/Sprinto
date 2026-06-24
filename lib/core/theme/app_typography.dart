import 'package:flutter/material.dart';

/// Plus Jakarta Sans type scale from `tokens/typography.css`, mapped onto the
/// Material [TextTheme] slots.
///
/// Styles carry geometry only (size / weight / height / tracking); color is
/// applied per-theme in `app_theme.dart` via [TextTheme.apply], so a single
/// scale serves both light and dark.
abstract final class AppTypography {
  /// The bundled font family (declared in `pubspec.yaml`, served from
  /// `assets/fonts/`). No runtime fetch, so there is no first-frame flash.
  static const String fontFamily = 'Plus Jakarta Sans';

  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;

  /// Colorless base theme. Heights are unitless multiples of the font size,
  /// matching the CSS line-height tokens; tracking is converted from `em` to
  /// logical pixels at the token's size.
  static const TextTheme textTheme = TextTheme(
    // Display 28 / 1.2 / 700 — auth hero ("Welcome back").
    displaySmall: TextStyle(
      fontFamily: fontFamily,
      fontSize: 28,
      height: 1.2,
      fontWeight: bold,
      letterSpacing: -0.5,
    ),
    // 24 / 1.2 / 700 — screen greeting ("Good morning, Maya").
    headlineMedium: TextStyle(
      fontFamily: fontFamily,
      fontSize: 24,
      height: 1.2,
      fontWeight: bold,
      letterSpacing: -0.24,
    ),
    // H1 22 / 1.3 / 700 — section hero, profile name.
    headlineSmall: TextStyle(
      fontFamily: fontFamily,
      fontSize: 22,
      height: 1.3,
      fontWeight: bold,
      letterSpacing: -0.22,
    ),
    // H2 18 / 1.35 / 600 — section headers ("Projects").
    titleLarge: TextStyle(
      fontFamily: fontFamily,
      fontSize: 18,
      height: 1.35,
      fontWeight: semiBold,
    ),
    // 17 / 1.25 / 700 — card titles.
    titleMedium: TextStyle(
      fontFamily: fontFamily,
      fontSize: 17,
      height: 1.25,
      fontWeight: bold,
    ),
    // 15 / 1.35 / 600 — emphasized body (task titles).
    bodyLarge: TextStyle(
      fontFamily: fontFamily,
      fontSize: 15,
      height: 1.35,
      fontWeight: semiBold,
    ),
    // Body 15 / 1.5 / 500 — default copy.
    bodyMedium: TextStyle(
      fontFamily: fontFamily,
      fontSize: 15,
      height: 1.5,
      fontWeight: medium,
    ),
    // Caption 13 / 1.45 / 500.
    bodySmall: TextStyle(
      fontFamily: fontFamily,
      fontSize: 13,
      height: 1.45,
      fontWeight: medium,
    ),
    // Button label 14 / 1 / 600.
    labelLarge: TextStyle(
      fontFamily: fontFamily,
      fontSize: 14,
      height: 1,
      fontWeight: semiBold,
    ),
    // Label 12 / 1.4 / 600, +0.04em tracking — uppercased at the call site.
    labelMedium: TextStyle(
      fontFamily: fontFamily,
      fontSize: 12,
      height: 1.4,
      fontWeight: semiBold,
      letterSpacing: 0.48,
    ),
    labelSmall: TextStyle(
      fontFamily: fontFamily,
      fontSize: 12,
      height: 1,
      fontWeight: semiBold,
      letterSpacing: 0.48,
    ),
  );
}
