import 'package:flutter/material.dart';
import 'package:sprinto/core/theme/app_colors.dart';
import 'package:sprinto/core/theme/glass.dart';

/// The app mark: a rounded gradient tile with a bolt, glowing softly.
class SprintoLogo extends StatelessWidget {
  const SprintoLogo({this.size = 56, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: Glass.accentGradient,
        borderRadius: BorderRadius.circular(size * 0.32),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: context.glass.glow,
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Icon(
        Icons.bolt_rounded,
        color: AppColors.white,
        size: size * 0.5,
      ),
    );
  }
}
