import 'package:flutter/material.dart';
import 'package:sprinto/core/theme/app_colors.dart';
import 'package:sprinto/core/theme/glass.dart';

/// The floating action button: a round accent-gradient surface with a glow.
///
/// Not Material's [FloatingActionButton] because the glass design system styles
/// it from the same gradient and glow tokens as the primary button.
class GradientFab extends StatelessWidget {
  const GradientFab({
    required this.onPressed,
    this.icon = Icons.add_rounded,
    this.tooltip,
    super.key,
  });

  final VoidCallback onPressed;
  final IconData icon;
  final String? tooltip;

  static const double _size = 58;

  @override
  Widget build(BuildContext context) {
    final button = DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: Glass.accentGradient,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: context.glass.glow,
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            height: _size,
            width: _size,
            child: Icon(icon, color: AppColors.white, size: 26),
          ),
        ),
      ),
    );

    return tooltip == null ? button : Tooltip(message: tooltip, child: button);
  }
}
