import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/theme/glass.dart';
import 'package:sprinto/core/widgets/empty_state.dart';
import 'package:sprinto/core/widgets/glass_card.dart';
import 'package:sprinto/features/projects/domain/entities/project.dart';
import 'package:sprinto/features/projects/presentation/widgets/project_summary.dart';

/// Full-screen project details, pushed above the shell so the bottom nav hides
/// and the project card can fly into the header via a [Hero].
///
/// The task list, filter chips, and add-task sheet are wired here in the tasks
/// phase, where a route-scoped TasksCubit is injected with this project's id.
class ProjectDetailsPage extends StatelessWidget {
  const ProjectDetailsPage({required this.project, super.key});

  final Project project;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.x4,
                AppSpacing.x2,
                AppSpacing.x4,
                AppSpacing.x2,
              ),
              child: _GlassIconButton(
                icon: Icons.arrow_back_rounded,
                onTap: () => context.pop(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPad,
              ),
              child: Hero(
                tag: 'project-${project.id}',
                child: GlassCard(
                  strong: true,
                  padding: const EdgeInsets.all(AppSpacing.x5),
                  child: ProjectSummary(project: project, ringSize: 64),
                ),
              ),
            ),
            const Expanded(
              child: EmptyState(
                icon: Icons.checklist_rounded,
                title: 'Tasks are on the way',
                message:
                    'Task management for this project arrives in the next build.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassIconButton extends StatelessWidget {
  const _GlassIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: glass.surfaceStrong,
            border: Border.all(color: glass.border),
          ),
          child: Icon(icon, size: 20, color: context.colors.onSurface),
        ),
      ),
    );
  }
}
