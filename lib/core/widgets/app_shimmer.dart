import 'package:flutter/material.dart';
import 'package:sprinto/core/theme/glass.dart';

/// A single shimmering placeholder block.
///
/// Loading screens compose these into skeletons that mirror the real card
/// layout, so the transition to loaded content has no reflow. A sweeping
/// highlight conveys "working" far better than a spinner for list content.
class AppShimmer extends StatefulWidget {
  const AppShimmer({
    this.width,
    this.height = 12,
    this.borderRadius = 8,
    super.key,
  });

  final double? width;
  final double height;
  final double borderRadius;

  @override
  State<AppShimmer> createState() => _AppShimmerState();
}

class _AppShimmerState extends State<AppShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = context.colors.onSurface.withValues(alpha: 0.06);
    final highlight = context.colors.onSurface.withValues(alpha: 0.13);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              colors: <Color>[base, highlight, base],
              stops: const <double>[0.1, 0.5, 0.9],
              transform: _SlideGradient(_controller.value),
            ),
          ),
        );
      },
    );
  }
}

/// Translates the gradient horizontally across the box to produce the sweep.
class _SlideGradient extends GradientTransform {
  const _SlideGradient(this.progress);

  final double progress;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final dx = (progress * 2 - 1) * bounds.width;
    return Matrix4.translationValues(dx, 0, 0);
  }
}
