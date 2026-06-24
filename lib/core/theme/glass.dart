import 'package:flutter/material.dart';
import 'package:sprinto/core/theme/app_colors.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/theme/theme_extensions.dart';

/// Ergonomic accessors for the theme and its custom extensions.
///
/// Lets widgets read design tokens as `context.glass.border` or
/// `context.status.done.foreground` instead of the verbose
/// `Theme.of(context).extension<AppGlass>()!` at every call site.
extension ThemeContextX on BuildContext {
  /// The active [ColorScheme].
  ColorScheme get colors => Theme.of(this).colorScheme;

  /// The active [TextTheme].
  TextTheme get text => Theme.of(this).textTheme;

  /// Glass-surface tokens for the active theme.
  AppGlass get glass => Theme.of(this).extension<AppGlass>()!;

  /// Status swatches for the active theme.
  AppStatusColors get status => Theme.of(this).extension<AppStatusColors>()!;

  /// `true` when the dark theme is active.
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

/// Shared glass recipes. Centralized so every frosted surface — real-blur or
/// fake-blur — reads from the same tokens and stays visually consistent.
abstract final class Glass {
  /// The accent gradient as a [LinearGradient] (135° → top-left to bottom-right).
  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: AppColors.accentGradient,
    stops: AppColors.accentGradientStops,
  );

  /// Box decoration for a frosted surface.
  ///
  /// [strong] selects the more opaque fill (for inputs/sheets where legibility
  /// matters); [elevated] swaps in the heavier shadow used by raised surfaces.
  static BoxDecoration decoration(
    BuildContext context, {
    bool strong = false,
    bool elevated = false,
    BorderRadius? radius,
  }) {
    final glass = context.glass;
    return BoxDecoration(
      color: strong ? glass.surfaceStrong : glass.surface,
      borderRadius: radius ?? AppRadius.cardRadius,
      border: Border.all(color: glass.border),
      boxShadow: elevated ? glass.elevationStrong : glass.elevation,
    );
  }
}
