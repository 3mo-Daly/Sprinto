import 'package:flutter/widgets.dart';

/// Spacing scale from `tokens/spacing.css`.
abstract final class AppSpacing {
  static const double x1 = 4;
  static const double x2 = 8;
  static const double x3 = 12;
  static const double x4 = 16;
  static const double x5 = 20;
  static const double x6 = 24;
  static const double x8 = 32;

  /// Default horizontal padding for a screen body.
  static const double screenPad = 20;
  static const double screenPadLg = 24;

  /// Bottom inset that keeps scrollable content clear of the floating nav/FAB.
  static const double bottomNavInset = 120;
}

/// Corner radii from `tokens/effects.css`.
abstract final class AppRadius {
  static const double card = 24;
  static const double sheet = 28;
  static const double button = 16;
  static const double chip = 12;
  static const double pill = 999;

  static const BorderRadius cardRadius = BorderRadius.all(
    Radius.circular(card),
  );
  static const BorderRadius sheetRadius = BorderRadius.vertical(
    top: Radius.circular(sheet),
  );
  static const BorderRadius buttonRadius = BorderRadius.all(
    Radius.circular(button),
  );
  static const BorderRadius pillRadius = BorderRadius.all(
    Radius.circular(pill),
  );
}

/// Glass blur strength (`--glass-blur: 24px`). Reused everywhere a real
/// [BackdropFilter] is justified so the frost looks identical across surfaces.
abstract final class AppBlur {
  static const double sigma = 24;
}
