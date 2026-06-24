import 'package:flutter/material.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/widgets/app_shimmer.dart';
import 'package:sprinto/core/widgets/glass_card.dart';

/// Shimmer skeletons mirroring the task tile layout.
class TasksLoading extends StatelessWidget {
  const TasksLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPad,
        AppSpacing.x2,
        AppSpacing.screenPad,
        AppSpacing.bottomNavInset,
      ),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 5,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.x3),
      itemBuilder: (_, _) => const _TileSkeleton(),
    );
  }
}

class _TileSkeleton extends StatelessWidget {
  const _TileSkeleton();

  @override
  Widget build(BuildContext context) {
    return const GlassCard(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.x3,
        vertical: AppSpacing.x3,
      ),
      child: Row(
        children: <Widget>[
          AppShimmer(width: 26, height: 26, borderRadius: 9),
          SizedBox(width: AppSpacing.x3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AppShimmer(width: 180, height: 13),
                SizedBox(height: AppSpacing.x2),
                AppShimmer(width: 56, height: 10),
              ],
            ),
          ),
          SizedBox(width: AppSpacing.x2),
          AppShimmer(width: 64, height: 22, borderRadius: 999),
        ],
      ),
    );
  }
}
