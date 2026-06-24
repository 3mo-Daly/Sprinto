part of 'tasks_cubit.dart';

enum TasksStatus { initial, loading, success, failure }

@freezed
abstract class TasksState with _$TasksState {
  const factory TasksState({
    @Default(TasksStatus.initial) TasksStatus status,
    @Default(<Task>[]) List<Task> tasks,
    @Default(false) bool isMutating, // add-task in flight
    String? errorMessage, // persistent — drives the whole-screen error frame
    String? transientError, // one-shot — drives a rollback snackbar
  }) = _TasksState;

  const TasksState._();

  /// Whole-screen frame to render, discriminated on whether data is present.
  ViewStatus get viewStatus {
    if (tasks.isNotEmpty) return ViewStatus.success;
    return switch (status) {
      TasksStatus.initial || TasksStatus.loading => ViewStatus.loading,
      TasksStatus.failure => ViewStatus.failure,
      TasksStatus.success => ViewStatus.empty,
    };
  }
}
