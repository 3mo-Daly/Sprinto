import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sprinto/core/widgets/async_state_view.dart';
import 'package:sprinto/features/tasks/domain/entities/task.dart';
import 'package:sprinto/features/tasks/domain/usecases/add_task.dart';
import 'package:sprinto/features/tasks/domain/usecases/get_tasks_for_project.dart';
import 'package:sprinto/features/tasks/domain/usecases/update_task_status.dart';

part 'tasks_state.dart';
part 'tasks_cubit.freezed.dart';

/// Manages one project's tasks. Route-scoped: created at the Project Details
/// route with the project id injected, and disposed with the screen.
class TasksCubit extends Cubit<TasksState> {
  TasksCubit({
    required GetTasksForProject getTasks,
    required AddTask addTask,
    required UpdateTaskStatus updateTaskStatus,
    required this.projectId,
  }) : _getTasks = getTasks,
       _addTask = addTask,
       _updateTaskStatus = updateTaskStatus,
       super(const TasksState());

  final GetTasksForProject _getTasks;
  final AddTask _addTask;
  final UpdateTaskStatus _updateTaskStatus;
  final String projectId;

  Future<void> loadTasks() async {
    emit(state.copyWith(status: TasksStatus.loading, errorMessage: null));
    final result = await _getTasks(projectId);
    if (isClosed) return;

    result.match(
      (failure) => emit(
        state.copyWith(
          status: TasksStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (tasks) => emit(
        state.copyWith(
          status: TasksStatus.success,
          tasks: tasks,
          errorMessage: null,
        ),
      ),
    );
  }

  /// Optimistically toggles a task between done and pending.
  ///
  /// The list flips immediately; on failure it rolls back to the previous list
  /// and sets [TasksState.transientError] (a one-shot snackbar field, distinct
  /// from the persistent [TasksState.errorMessage] so a stale error can't
  /// re-toast on a later rebuild).
  Future<void> toggleDone(Task task) async {
    final previous = state.tasks;
    final target = task.isDone ? TaskStatus.pending : TaskStatus.done;

    emit(
      state.copyWith(
        tasks: _replace(task.id, task.copyWith(status: target)),
        transientError: null,
      ),
    );

    final result = await _updateTaskStatus(
      UpdateTaskStatusParams(taskId: task.id, status: target),
    );
    if (isClosed) return;

    result.match(
      (failure) => emit(
        state.copyWith(tasks: previous, transientError: failure.message),
      ),
      // Reconcile with the server's copy of the task.
      (updated) => emit(state.copyWith(tasks: _replace(updated.id, updated))),
    );
  }

  /// Non-optimistic add. Returns `null` on success (caller closes the sheet) or
  /// the error message on failure (caller keeps the sheet open and shows it).
  Future<String?> addTask({
    required String title,
    required TaskPriority priority,
  }) async {
    emit(state.copyWith(isMutating: true));
    final result = await _addTask(
      AddTaskParams(projectId: projectId, title: title, priority: priority),
    );
    if (isClosed) return null;

    return result.match(
      (failure) {
        emit(state.copyWith(isMutating: false));
        return failure.message;
      },
      (task) {
        emit(
          state.copyWith(
            isMutating: false,
            tasks: <Task>[...state.tasks, task],
          ),
        );
        return null;
      },
    );
  }

  List<Task> _replace(String id, Task replacement) => <Task>[
    for (final task in state.tasks)
      if (task.id == id) replacement else task,
  ];
}
