import 'package:flutter/material.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/widgets/app_shimmer.dart';
import 'package:sprinto/core/widgets/glass_card.dart';

/// Shimmer skeletons that mirror the project card layout, shown while the first
/// load is in flight. Matching the real layout means no reflow on load.
class ProjectsLoading extends StatelessWidget {
  const ProjectsLoading({super.key});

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
      itemCount: 4,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.x3),
      itemBuilder: (_, _) => const _CardSkeleton(),
    );
  }
}

class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton();

  @override
  Widget build(BuildContext context) {
    return const GlassCard(
      padding: EdgeInsets.all(AppSpacing.x4 + 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AppShimmer(width: 160, height: 16),
                SizedBox(height: AppSpacing.x3),
                AppShimmer(height: 11),
                SizedBox(height: AppSpacing.x2),
                AppShimmer(width: 200, height: 11),
                SizedBox(height: AppSpacing.x4),
                AppShimmer(width: 80, height: 22, borderRadius: 999),
              ],
            ),
          ),
          SizedBox(width: AppSpacing.x4),
          AppShimmer(width: 56, height: 56, borderRadius: 999),
        ],
      ),
    );
  }
}
