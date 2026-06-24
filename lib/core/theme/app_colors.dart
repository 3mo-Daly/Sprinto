import 'package:flutter/painting.dart';

/// Raw color tokens for Sprinto, transcribed verbatim from the design system
/// (`tokens/colors.css`).
///
/// These are the single source of truth for the palette. The color schemes and
/// the theme extensions are built explicitly from these hexes — we never run
/// them through `ColorScheme.fromSeed`, which would tonally remap the bespoke
/// violet away from the designed values.
///
/// Opacity-based tokens are expressed with `Color.fromARGB` (which is `const`)
/// rather than `withOpacity`, so the whole palette stays compile-time constant.
abstract final class AppColors {
  // ---- Brand accent (shared across themes) ----
  static const Color violet500 = Color(0xFF6D5DF6); // primary, light theme
  static const Color violet400 = Color(0xFF8B7BFF); // primary, dark theme
  static const Color violet300 = Color(0xFF9C7BFF); // gradient mid
  static const Color violet200 = Color(0xFFB06AFF); // gradient end

  /// The one accent gradient used for primary buttons, the FAB, active nav, and
  /// progress fills. `135deg` in CSS maps to top-left → bottom-right.
  static const List<Color> accentGradient = <Color>[
    violet500,
    violet300,
    violet200,
  ];
  static const List<double> accentGradientStops = <double>[0, 0.55, 1];

  // ---- Semantic / task status (shared) ----
  static const Color statusPending = Color(0xFFF5A623); // amber
  static const Color statusProgress = Color(0xFF7C8BFF); // violet
  static const Color statusDone = Color(0xFF33C58C); // emerald
  static const Color statusError = Color(0xFFFF5C7A); // rose

  // ===================== LIGHT THEME =====================
  static const Color lightBgTop = Color(0xFFF6F4FF);
  static const Color lightBgBottom = Color(0xFFFBFAFF);
  static const Color lightAccent = violet500;
  static const Color lightAccentSoft = Color.fromARGB(31, 109, 93, 246); // 0.12

  static const Color lightSurfaceGlass = Color.fromARGB(153, 255, 255, 255);
  static const Color lightSurfaceGlassStrong = Color.fromARGB(
    199,
    255,
    255,
    255,
  );
  static const Color lightSurfaceBorder = Color.fromARGB(153, 255, 255, 255);
  static const Color lightShadow = Color.fromARGB(26, 109, 93, 246); // elev-1
  static const Color lightShadowStrong = Color.fromARGB(
    41,
    109,
    93,
    246,
  ); // elev-2
  static const Color lightGlow = Color.fromARGB(71, 109, 93, 246); // 0.28

  static const Color lightTextPrimary = Color(0xFF1A1530);
  static const Color lightTextSecondary = Color(0xFF6B6685);
  static const Color lightTextMuted = Color(0xFF9A95B0);

  static const Color lightStroke = Color.fromARGB(20, 26, 21, 48); // 0.08
  static const Color lightStrokeStrong = Color.fromARGB(36, 26, 21, 48); // 0.14

  static const Color lightPillPending = Color.fromARGB(33, 245, 166, 35);
  static const Color lightPillProgress = Color.fromARGB(33, 124, 139, 255);
  static const Color lightPillDone = Color.fromARGB(33, 51, 197, 140);
  static const Color lightPillError = Color.fromARGB(33, 255, 92, 122);

  // ===================== DARK THEME =====================
  static const Color darkBgTop = Color(0xFF0D0A1A);
  static const Color darkBgBottom = Color(0xFF14101F);
  static const Color darkAccent = violet400;
  static const Color darkAccentSoft = Color.fromARGB(41, 139, 123, 255); // 0.16

  static const Color darkSurfaceGlass = Color.fromARGB(26, 255, 255, 255);
  static const Color darkSurfaceGlassStrong = Color.fromARGB(36, 255, 255, 255);
  static const Color darkSurfaceBorder = Color.fromARGB(31, 255, 255, 255);
  static const Color darkShadow = Color.fromARGB(46, 139, 123, 255); // elev-1
  static const Color darkShadowStrong = Color.fromARGB(
    56,
    139,
    123,
    255,
  ); // elev-2
  static const Color darkGlow = Color.fromARGB(82, 139, 123, 255); // 0.32

  static const Color darkTextPrimary = Color(0xFFECEAF6);
  static const Color darkTextSecondary = Color(0xFFA09CB8);
  static const Color darkTextMuted = Color(0xFF6E6986);

  static const Color darkStroke = Color.fromARGB(20, 255, 255, 255); // 0.08
  static const Color darkStrokeStrong = Color.fromARGB(
    36,
    255,
    255,
    255,
  ); // 0.14

  static const Color darkPillPending = Color.fromARGB(41, 245, 166, 35);
  static const Color darkPillProgress = Color.fromARGB(46, 124, 139, 255);
  static const Color darkPillDone = Color.fromARGB(41, 51, 197, 140);
  static const Color darkPillError = Color.fromARGB(41, 255, 92, 122);

  // ---- Shared neutrals ----
  static const Color white = Color(0xFFFFFFFF);
}
