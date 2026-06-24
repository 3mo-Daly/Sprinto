import 'package:flutter/material.dart';
import 'package:sprinto/core/theme/app_colors.dart';
import 'package:sprinto/core/theme/glass.dart';

/// The app-wide backdrop: a base vertical gradient with a few softly drifting
/// aurora blobs, painted once behind the transparent navigator.
///
/// The blobs are soft [RadialGradient]s rather than real blurred layers — a
/// `BackdropFilter` here would force a full-screen `saveLayer` every frame and
/// wreck scroll performance. The frosted look comes from the glass surfaces
/// stacked on top, not from blurring this layer.
class AuroraBackground extends StatefulWidget {
  const AuroraBackground({required this.child, super.key});

  final Widget child;

  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final topColor = isDark ? AppColors.darkBgTop : AppColors.lightBgTop;
    final bottomColor = isDark
        ? AppColors.darkBgBottom
        : AppColors.lightBgBottom;

    // Blobs are tinted with the brand violet; they read brighter on dark.
    final blobA = AppColors.violet400.withValues(alpha: isDark ? 0.28 : 0.22);
    final blobB = AppColors.violet200.withValues(alpha: isDark ? 0.24 : 0.18);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[topColor, bottomColor],
        ),
      ),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = Curves.easeInOut.transform(_controller.value);
          return Stack(
            fit: StackFit.expand,
            children: <Widget>[
              _Blob(
                color: blobA,
                alignment: Alignment.lerp(
                  const Alignment(-1.1, -0.9),
                  const Alignment(-0.4, -1.2),
                  t,
                )!,
              ),
              _Blob(
                color: blobB,
                alignment: Alignment.lerp(
                  const Alignment(1.2, -0.5),
                  const Alignment(0.8, 0.1),
                  t,
                )!,
              ),
              ?child,
            ],
          );
        },
        child: widget.child,
      ),
    );
  }
}

/// A single soft radial glow.
class _Blob extends StatelessWidget {
  const _Blob({required this.color, required this.alignment});

  final Color color;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: FractionallySizedBox(
        widthFactor: 0.9,
        heightFactor: 0.55,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: <Color>[color, color.withValues(alpha: 0)],
            ),
          ),
        ),
      ),
    );
  }
}
