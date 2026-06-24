import 'package:flutter/material.dart';
import 'package:sprinto/core/theme/app_colors.dart';
import 'package:sprinto/core/theme/app_spacing.dart';

/// Glass-surface tokens that have no native [ColorScheme] slot.
///
/// Kept in a [ThemeExtension] (rather than scattered constants) so they are
/// theme-aware and animate on a light↔dark switch via [lerp]. Widgets read them
/// with `Theme.of(context).extension<AppGlass>()!`.
@immutable
class AppGlass extends ThemeExtension<AppGlass> {
  const AppGlass({
    required this.surface,
    required this.surfaceStrong,
    required this.border,
    required this.shadow,
    required this.shadowStrong,
    required this.glow,
    required this.blurSigma,
  });

  /// Light-theme glass tokens.
  static const AppGlass light = AppGlass(
    surface: AppColors.lightSurfaceGlass,
    surfaceStrong: AppColors.lightSurfaceGlassStrong,
    border: AppColors.lightSurfaceBorder,
    shadow: AppColors.lightShadow,
    shadowStrong: AppColors.lightShadowStrong,
    glow: AppColors.lightGlow,
    blurSigma: AppBlur.sigma,
  );

  /// Dark-theme glass tokens.
  static const AppGlass dark = AppGlass(
    surface: AppColors.darkSurfaceGlass,
    surfaceStrong: AppColors.darkSurfaceGlassStrong,
    border: AppColors.darkSurfaceBorder,
    shadow: AppColors.darkShadow,
    shadowStrong: AppColors.darkShadowStrong,
    glow: AppColors.darkGlow,
    blurSigma: AppBlur.sigma,
  );

  /// Translucent fill for a frosted card.
  final Color surface;

  /// A more opaque fill, used where text must stay legible (inputs, sheets).
  final Color surfaceStrong;

  /// 1px luminous border that gives the glass its edge.
  final Color border;

  /// Soft, accent-tinted elevation shadow (never hard black).
  final Color shadow;

  /// Stronger elevation for raised surfaces (sheets, hero card).
  final Color shadowStrong;

  /// Accent glow used under the gradient FAB and primary actions.
  final Color glow;

  /// Gaussian blur sigma for real [BackdropFilter] surfaces.
  final double blurSigma;

  /// The standard soft elevation shadow as a ready-to-use list.
  List<BoxShadow> get elevation => <BoxShadow>[
    BoxShadow(color: shadow, blurRadius: 32, offset: const Offset(0, 8)),
  ];

  /// The stronger elevation for raised surfaces.
  List<BoxShadow> get elevationStrong => <BoxShadow>[
    BoxShadow(
      color: shadowStrong,
      blurRadius: 48,
      offset: const Offset(0, 16),
    ),
  ];

  @override
  AppGlass copyWith({
    Color? surface,
    Color? surfaceStrong,
    Color? border,
    Color? shadow,
    Color? shadowStrong,
    Color? glow,
    double? blurSigma,
  }) {
    return AppGlass(
      surface: surface ?? this.surface,
      surfaceStrong: surfaceStrong ?? this.surfaceStrong,
      border: border ?? this.border,
      shadow: shadow ?? this.shadow,
      shadowStrong: shadowStrong ?? this.shadowStrong,
      glow: glow ?? this.glow,
      blurSigma: blurSigma ?? this.blurSigma,
    );
  }

  @override
  AppGlass lerp(covariant AppGlass? other, double t) {
    if (other == null) return this;
    return AppGlass(
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceStrong: Color.lerp(surfaceStrong, other.surfaceStrong, t)!,
      border: Color.lerp(border, other.border, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      shadowStrong: Color.lerp(shadowStrong, other.shadowStrong, t)!,
      glow: Color.lerp(glow, other.glow, t)!,
      blurSigma: lerpDouble(blurSigma, other.blurSigma, t),
    );
  }
}

/// A foreground status color paired with its soft pill background.
@immutable
class StatusSwatch {
  const StatusSwatch(this.foreground, this.surface);

  factory StatusSwatch.lerp(StatusSwatch a, StatusSwatch b, double t) {
    return StatusSwatch(
      Color.lerp(a.foreground, b.foreground, t)!,
      Color.lerp(a.surface, b.surface, t)!,
    );
  }

  /// The vivid status color (dot, label, flag).
  final Color foreground;

  /// The soft tinted fill behind a status pill.
  final Color surface;
}

/// The four status swatches (pending / progress / done / error).
///
/// Status colors are constant across themes; only the soft pill fill shifts with
/// the backdrop. Keeping them here means a status pill never hardcodes a hex.
@immutable
class AppStatusColors extends ThemeExtension<AppStatusColors> {
  const AppStatusColors({
    required this.pending,
    required this.progress,
    required this.done,
    required this.error,
  });

  static const AppStatusColors light = AppStatusColors(
    pending: StatusSwatch(AppColors.statusPending, AppColors.lightPillPending),
    progress: StatusSwatch(
      AppColors.statusProgress,
      AppColors.lightPillProgress,
    ),
    done: StatusSwatch(AppColors.statusDone, AppColors.lightPillDone),
    error: StatusSwatch(AppColors.statusError, AppColors.lightPillError),
  );

  static const AppStatusColors dark = AppStatusColors(
    pending: StatusSwatch(AppColors.statusPending, AppColors.darkPillPending),
    progress: StatusSwatch(
      AppColors.statusProgress,
      AppColors.darkPillProgress,
    ),
    done: StatusSwatch(AppColors.statusDone, AppColors.darkPillDone),
    error: StatusSwatch(AppColors.statusError, AppColors.darkPillError),
  );

  final StatusSwatch pending;
  final StatusSwatch progress;
  final StatusSwatch done;
  final StatusSwatch error;

  @override
  AppStatusColors copyWith({
    StatusSwatch? pending,
    StatusSwatch? progress,
    StatusSwatch? done,
    StatusSwatch? error,
  }) {
    return AppStatusColors(
      pending: pending ?? this.pending,
      progress: progress ?? this.progress,
      done: done ?? this.done,
      error: error ?? this.error,
    );
  }

  @override
  AppStatusColors lerp(covariant AppStatusColors? other, double t) {
    if (other == null) return this;
    return AppStatusColors(
      pending: StatusSwatch.lerp(pending, other.pending, t),
      progress: StatusSwatch.lerp(progress, other.progress, t),
      done: StatusSwatch.lerp(done, other.done, t),
      error: StatusSwatch.lerp(error, other.error, t),
    );
  }
}

/// Linear interpolation for a non-null double (mirrors `ui.lerpDouble` without
/// the nullable plumbing, since both inputs are always present here).
double lerpDouble(double a, double b, double t) => a + (b - a) * t;
