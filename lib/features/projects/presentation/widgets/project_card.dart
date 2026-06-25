import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sprinto/core/router/route_names.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/widgets/app_snackbar.dart';
import 'package:sprinto/core/widgets/glass_card.dart';
import 'package:sprinto/core/widgets/glass_confirm_dialog.dart';
import 'package:sprinto/features/projects/domain/entities/project.dart';
import 'package:sprinto/features/projects/presentation/cubit/projects_cubit.dart';
import 'package:sprinto/features/projects/presentation/project_details_args.dart';
import 'package:sprinto/features/projects/presentation/widgets/project_summary.dart';

/// A project card: tap to open details (flying in via a [Hero]), long-press to
/// delete.
class ProjectCard extends StatelessWidget {
  const ProjectCard({required this.project, super.key});

  final Project project;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'project-${project.id}',
      flightShuttleBuilder: projectHeroFlightShuttle,
      child: GlassCard(
        onTap: () => _openDetails(context),
        onLongPress: () => _confirmDelete(context),
        padding: const EdgeInsets.all(AppSpacing.x4 + 2),
        child: ProjectSummary(project: project),
      ),
    );
  }

  /// Opens details, then refreshes the list on return so the progress ring
  /// reflects any mark-done changes made on the details screen.
  Future<void> _openDetails(BuildContext context) async {
    final cubit = context.read<ProjectsCubit>();
    await context.push<void>(
      RouteNames.projectDetailsPath(project.id),
      extra: ProjectDetailsArgs(project: project, projectsCubit: cubit),
    );
    if (context.mounted) await cubit.loadProjects();
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final cubit = context.read<ProjectsCubit>();
    final confirmed = await GlassConfirmDialog.show(
      context,
      title: 'Delete project?',
      message:
          '“${project.title}” and all its tasks will be permanently '
          'deleted.',
    );
    if (!confirmed) return;
    final error = await cubit.deleteProject(project.id);
    if (error != null && context.mounted) {
      AppSnackbar.showError(context, error);
    }
  }
}
