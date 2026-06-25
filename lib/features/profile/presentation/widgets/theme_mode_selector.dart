import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sprinto/core/theme/app_colors.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/theme/cubit/theme_cubit.dart';
import 'package:sprinto/core/theme/glass.dart';

/// A segmented Light / Dark / System control wired to the [ThemeCubit].
///
/// The selected mode is highlighted with the accent gradient. This is the one
/// real job of the otherwise-thin Profile feature.
class ThemeModeSelector extends StatelessWidget {
  const ThemeModeSelector({super.key});

  static const List<(ThemeMode, String, IconData)> _options =
      <(ThemeMode, String, IconData)>[
        (ThemeMode.light, 'Light', Icons.light_mode_rounded),
        (ThemeMode.dark, 'Dark', Icons.dark_mode_rounded),
        (ThemeMode.system, 'System', Icons.brightness_auto_rounded),
      ];

  @override
  Widget build(BuildContext context) {
    final current = context.watch<ThemeCubit>().state.mode;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.colors.primaryContainer,
        borderRadius: AppRadius.pillRadius,
      ),
      child: Row(
        children: <Widget>[
          for (final (mode, label, icon) in _options)
            Expanded(
              child: _Segment(
                label: label,
                icon: icon,
                selected: mode == current,
                onTap: () => context.read<ThemeCubit>().setMode(mode),
              ),
            ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.white : context.colors.onSurfaceVariant;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.pillRadius,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.x2),
          decoration: BoxDecoration(
            gradient: selected ? Glass.accentGradient : null,
            borderRadius: AppRadius.pillRadius,
            boxShadow: selected
                ? <BoxShadow>[
                    BoxShadow(color: context.glass.glow, blurRadius: 12),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: context.text.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
