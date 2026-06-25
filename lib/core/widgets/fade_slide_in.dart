import 'package:flutter/material.dart';

/// A one-shot fade + upward slide, played once when the widget is first built.
///
/// Used to ease lists in on load. It is deliberately a single animation around
/// the whole list (not per scrolling row): once it settles, `Opacity(1)` and
/// the identity transform are no-ops, so there is zero scroll cost.
class FadeSlideIn extends StatelessWidget {
  const FadeSlideIn({
    required this.child,
    this.duration = const Duration(milliseconds: 280),
    this.offset = 12,
    super.key,
  });

  final Widget child;
  final Duration duration;
  final double offset;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: duration,
      curve: Curves.easeOut,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * offset),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
