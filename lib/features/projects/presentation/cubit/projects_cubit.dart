import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sprinto/core/usecase/usecase.dart';
import 'package:sprinto/core/widgets/async_state_view.dart';
import 'package:sprinto/features/projects/domain/entities/project.dart';
import 'package:sprinto/features/projects/domain/usecases/create_project.dart';
import 'package:sprinto/features/projects/domain/usecases/delete_project.dart';
import 'package:sprinto/features/projects/domain/usecases/get_projects.dart';
import 'package:sprinto/features/projects/domain/usecases/update_project.dart';

part 'projects_state.dart';
part 'projects_cubit.freezed.dart';

/// Loads and mutates the project list.
///
/// Created at the Home route and shared with the pushed Project Details route
/// (via `BlocProvider.value`), so edits/deletes made on details are reflected in
/// the same list the Home screen renders.
class ProjectsCubit extends Cubit<ProjectsState> {
  ProjectsCubit({
    required GetProjects getProjects,
    required CreateProject createProject,
    required UpdateProject updateProject,
    required DeleteProject deleteProject,
  }) : _getProjects = getProjects,
       _createProject = createProject,
       _updateProject = updateProject,
       _deleteProject = deleteProject,
       super(const ProjectsState());

  final GetProjects _getProjects;
  final CreateProject _createProject;
  final UpdateProject _updateProject;
  final DeleteProject _deleteProject;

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

  /// Non-optimistic create (mirrors add-task). Returns `null` on success — the
  /// new project is prepended and the caller closes the sheet — or the error
  /// message, which the sheet shows inline while staying open.
  Future<String?> createProject({
    required String title,
    required String description,
    required ProjectStatus status,
  }) async {
    emit(state.copyWith(isMutating: true));
    final result = await _createProject(
      CreateProjectParams(
        title: title,
        description: description,
        status: status,
      ),
    );
    if (isClosed) return null;

    return result.match(
      (failure) {
        emit(state.copyWith(isMutating: false));
        return failure.message;
      },
      (project) {
        emit(
          state.copyWith(
            isMutating: false,
            status: ProjectsStatus.success,
            projects: <Project>[project, ...state.projects],
          ),
        );
        return null;
      },
    );
  }

  /// Non-optimistic edit. Returns `null` on success (the project is replaced in
  /// place) or the error message on failure.
  Future<String?> updateProject({
    required String id,
    required String title,
    required String description,
    required ProjectStatus status,
  }) async {
    emit(state.copyWith(isMutating: true));
    final result = await _updateProject(
      UpdateProjectParams(
        id: id,
        title: title,
        description: description,
        status: status,
      ),
    );
    if (isClosed) return null;

    return result.match(
      (failure) {
        emit(state.copyWith(isMutating: false));
        return failure.message;
      },
      (updated) {
        emit(
          state.copyWith(
            isMutating: false,
            projects: <Project>[
              for (final project in state.projects)
                if (project.id == updated.id) updated else project,
            ],
          ),
        );
        return null;
      },
    );
  }

  /// Deletes a project. Returns `null` on success (it is removed from the list)
  /// or the error message on failure (the caller shows a snackbar).
  ///
  /// Deliberately non-optimistic: the details screen refetches the project list
  /// on return, so awaiting the delete before that refetch guarantees the server
  /// has processed it and the project cannot reappear.
  Future<String?> deleteProject(String id) async {
    final result = await _deleteProject(id);
    if (isClosed) return null;

    return result.match(
      (failure) => failure.message,
      (_) {
        emit(
          state.copyWith(
            projects: state.projects.where((p) => p.id != id).toList(),
          ),
        );
        return null;
      },
    );
  }
}
