import 'package:sprinto/features/projects/domain/entities/project.dart';
import 'package:sprinto/features/projects/presentation/cubit/projects_cubit.dart';

/// Navigation payload for the Project Details route.
///
/// Carries the tapped [project] (for the hero and initial render) and the
/// Home-scoped [projectsCubit], so details edits/deletes mutate the same list
/// the Home screen renders rather than a detached copy.
class ProjectDetailsArgs {
  const ProjectDetailsArgs({
    required this.project,
    required this.projectsCubit,
  });

  final Project project;
  final ProjectsCubit projectsCubit;
}
