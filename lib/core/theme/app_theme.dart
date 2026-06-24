import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sprinto/core/theme/app_colors.dart';
import 'package:sprinto/core/theme/app_typography.dart';
import 'package:sprinto/core/theme/theme_extensions.dart';

/// Builds the light and dark [ThemeData] for Sprinto.
///
/// The [ColorScheme]s are assembled explicitly from [AppColors]. We deliberately
/// avoid `ColorScheme.fromSeed`, which would tonally remap the bespoke violet
/// palette away from the exact designed hexes. Material 3 stays on for widget
/// plumbing, but every visible token is pinned by hand.
abstract final class AppTheme {
  static ThemeData get light => _build(
    brightness: Brightness.light,
    scheme: _lightScheme,
    textColor: AppColors.lightTextPrimary,
    glass: AppGlass.light,
    status: AppStatusColors.light,
    overlay: SystemUiOverlayStyle.dark,
  );

  static ThemeData get dark => _build(
    brightness: Brightness.dark,
    scheme: _darkScheme,
    textColor: AppColors.darkTextPrimary,
    glass: AppGlass.dark,
    status: AppStatusColors.dark,
    overlay: SystemUiOverlayStyle.light,
  );

  static const ColorScheme _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.lightAccent,
    onPrimary: AppColors.white,
    primaryContainer: AppColors.lightAccentSoft,
    onPrimaryContainer: AppColors.lightAccent,
    secondary: AppColors.violet300,
    onSecondary: AppColors.white,
    secondaryContainer: AppColors.lightAccentSoft,
    onSecondaryContainer: AppColors.lightAccent,
    error: AppColors.statusError,
    onError: AppColors.white,
    errorContainer: AppColors.lightPillError,
    onErrorContainer: AppColors.statusError,
    surface: AppColors.lightBgBottom,
    onSurface: AppColors.lightTextPrimary,
    onSurfaceVariant: AppColors.lightTextSecondary,
    outline: AppColors.lightStrokeStrong,
    outlineVariant: AppColors.lightStroke,
  );

  static const ColorScheme _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.darkAccent,
    onPrimary: AppColors.white,
    primaryContainer: AppColors.darkAccentSoft,
    onPrimaryContainer: AppColors.darkAccent,
    secondary: AppColors.violet300,
    onSecondary: AppColors.white,
    secondaryContainer: AppColors.darkAccentSoft,
    onSecondaryContainer: AppColors.darkAccent,
    error: AppColors.statusError,
    onError: AppColors.white,
    errorContainer: AppColors.darkPillError,
    onErrorContainer: AppColors.statusError,
    surface: AppColors.darkBgBottom,
    onSurface: AppColors.darkTextPrimary,
    onSurfaceVariant: AppColors.darkTextSecondary,
    outline: AppColors.darkStrokeStrong,
    outlineVariant: AppColors.darkStroke,
  );

  static ThemeData _build({
    required Brightness brightness,
    required ColorScheme scheme,
    required Color textColor,
    required AppGlass glass,
    required AppStatusColors status,
    required SystemUiOverlayStyle overlay,
  }) {
    final textTheme = AppTypography.textTheme.apply(
      bodyColor: textColor,
      displayColor: textColor,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: AppTypography.fontFamily,
      textTheme: textTheme,
      // The aurora gradient is painted once behind a transparent Scaffold.
      scaffoldBackgroundColor: Colors.transparent,
      canvasColor: Colors.transparent,
      splashColor: scheme.primary.withValues(alpha: 0.08),
      highlightColor: Colors.transparent,
      extensions: <ThemeExtension<dynamic>>[glass, status],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        foregroundColor: textColor,
        systemOverlayStyle: overlay,
        titleTextStyle: textTheme.titleLarge,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }
}
