import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sprinto/core/usecase/usecase.dart';
import 'package:sprinto/core/widgets/async_state_view.dart';
import 'package:sprinto/features/projects/domain/entities/project.dart';
import 'package:sprinto/features/projects/domain/usecases/get_projects.dart';

part 'projects_state.dart';
part 'projects_cubit.freezed.dart';

/// Loads the project list and exposes a [ViewStatus] the UI switches on.
///
/// Route-scoped (created at the Home route), so it is disposed with the screen.
class ProjectsCubit extends Cubit<ProjectsState> {
  ProjectsCubit(this._getProjects) : super(const ProjectsState());

  final GetProjects _getProjects;

  Future<void> loadProjects() async {
    // Keep any existing list in place so a pull-to-refresh never blanks the
    // screen; the view-status getter decides whether to show the shimmer.
    emit(state.copyWith(status: ProjectsStatus.loading, errorMessage: null));
    final result = await _getProjects(const NoParams());
    if (isClosed) return;

    result.match(
      (failure) => emit(
        state.copyWith(
          status: ProjectsStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (projects) => emit(
        state.copyWith(
          status: ProjectsStatus.success,
          projects: projects,
          errorMessage: null,
        ),
      ),
    );
  }
}
