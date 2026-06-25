import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/theme/glass.dart';

/// The single frosted-surface primitive every glass element is built from.
///
/// Performance note: a real [BackdropFilter] forces a `saveLayer`, and stacking
/// many of them destroys scroll performance. So [blur] defaults to `false` — the
/// surface reads as glass via a translucent fill alone. Reserve `blur: true` for
/// the few stationary surfaces where it pays off (bottom nav, sheets, hero
/// card); list tiles use the cheap fake-blur fill.
class GlassCard extends StatelessWidget {
  const GlassCard({
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.x4),
    this.blur = false,
    this.strong = false,
    this.elevated = false,
    this.borderRadius,
    this.onTap,
    this.onLongPress,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// Whether to apply a real Gaussian blur behind the surface.
  final bool blur;

  /// Use the more opaque fill (better text legibility on busy backdrops).
  final bool strong;

  /// Use the heavier elevation shadow.
  final bool elevated;

  final BorderRadius? borderRadius;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final radius = borderRadius ?? AppRadius.cardRadius;
    final fill = strong ? glass.surfaceStrong : glass.surface;

    Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: radius,
        border: Border.all(color: glass.border),
      ),
      child: Padding(padding: padding, child: child),
    );

    if (onTap != null || onLongPress != null) {
      surface = Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: radius,
          child: surface,
        ),
      );
    }

    if (blur) {
      surface = BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: glass.blurSigma,
          sigmaY: glass.blurSigma,
        ),
        child: surface,
      );
    }

    // The shadow lives on an outer box so the clip doesn't crop it.
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: elevated ? glass.elevationStrong : glass.elevation,
      ),
      child: ClipRRect(borderRadius: radius, child: surface),
    );
  }
}
