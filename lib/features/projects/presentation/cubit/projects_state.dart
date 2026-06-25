part of 'projects_cubit.dart';

enum ProjectsStatus { initial, loading, success, failure }

@freezed
abstract class ProjectsState with _$ProjectsState {
  const factory ProjectsState({
    @Default(ProjectsStatus.initial) ProjectsStatus status,
    @Default(<Project>[]) List<Project> projects,
    @Default(false) bool isMutating, // create/edit in flight
    String? errorMessage, // persistent — drives the whole-screen error frame
  }) = _ProjectsState;

  const ProjectsState._();

  /// Collapses the raw status + data into the four-way frame the UI renders.
  ///
  /// The discriminator is `projects.isEmpty`: when data is present we always
  /// show it (so refreshes and failures-with-data never take over the screen);
  /// only when the list is empty does the raw status pick loading/empty/error.
  ViewStatus get viewStatus {
    if (projects.isNotEmpty) return ViewStatus.success;
    return switch (status) {
      ProjectsStatus.initial || ProjectsStatus.loading => ViewStatus.loading,
      ProjectsStatus.failure => ViewStatus.failure,
      ProjectsStatus.success => ViewStatus.empty,
    };
  }
}
