import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sprinto/core/router/route_names.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/widgets/glass_card.dart';
import 'package:sprinto/features/projects/domain/entities/project.dart';
import 'package:sprinto/features/projects/presentation/cubit/projects_cubit.dart';
import 'package:sprinto/features/projects/presentation/widgets/project_summary.dart';

/// A tappable project card that flies into the details header via a [Hero].
class ProjectCard extends StatelessWidget {
  const ProjectCard({required this.project, super.key});

  final Project project;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'project-${project.id}',
      child: GlassCard(
        onTap: () => _openDetails(context),
        padding: const EdgeInsets.all(AppSpacing.x4 + 2),
        child: ProjectSummary(project: project),
      ),
    );
  }

  /// Opens details, then refreshes the list on return so the progress ring
  /// reflects any mark-done changes made on the details screen.
  Future<void> _openDetails(BuildContext context) async {
    await context.push<void>(
      RouteNames.projectDetailsPath(project.id),
      extra: project,
    );
    if (context.mounted) {
      await context.read<ProjectsCubit>().loadProjects();
    }
  }
}
