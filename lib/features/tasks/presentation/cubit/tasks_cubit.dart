import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sprinto/core/widgets/async_state_view.dart';
import 'package:sprinto/features/tasks/domain/entities/task.dart';
import 'package:sprinto/features/tasks/domain/usecases/add_task.dart';
import 'package:sprinto/features/tasks/domain/usecases/delete_task.dart';
import 'package:sprinto/features/tasks/domain/usecases/edit_task.dart';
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
    required EditTask editTask,
    required DeleteTask deleteTask,
    required this.projectId,
  }) : _getTasks = getTasks,
       _addTask = addTask,
       _updateTaskStatus = updateTaskStatus,
       _editTask = editTask,
       _deleteTask = deleteTask,
       super(const TasksState());

  final GetTasksForProject _getTasks;
  final AddTask _addTask;
  final UpdateTaskStatus _updateTaskStatus;
  final EditTask _editTask;
  final DeleteTask _deleteTask;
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

  /// The checkbox quick-toggle: done ⇄ pending.
  Future<void> toggleDone(Task task) =>
      updateStatus(task, task.isDone ? TaskStatus.pending : TaskStatus.done);

  /// Optimistically sets a task's status (used by both the checkbox and the
  /// status picker). On failure it rolls back to the previous list and sets
  /// [TasksState.transientError] — the one-shot snackbar field, kept distinct
  /// from the persistent [TasksState.errorMessage].
  Future<void> updateStatus(Task task, TaskStatus status) async {
    if (task.status == status) return;
    final previous = state.tasks;

    emit(
      state.copyWith(
        tasks: _replace(task.id, task.copyWith(status: status)),
        transientError: null,
      ),
    );

    final result = await _updateTaskStatus(
      UpdateTaskStatusParams(taskId: task.id, status: status),
    );
    if (isClosed) return;

    result.match(
      (failure) => emit(
        state.copyWith(tasks: previous, transientError: failure.message),
      ),
      (updated) => emit(state.copyWith(tasks: _replace(updated.id, updated))),
    );
  }

  /// Optimistically removes a task; rolls back and sets `transientError` on
  /// failure.
  Future<void> deleteTask(Task task) async {
    final previous = state.tasks;
    emit(
      state.copyWith(
        tasks: state.tasks.where((t) => t.id != task.id).toList(),
        transientError: null,
      ),
    );

    final result = await _deleteTask(task.id);
    if (isClosed) return;

    result.match(
      (failure) => emit(
        state.copyWith(tasks: previous, transientError: failure.message),
      ),
      (_) {},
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

  /// Non-optimistic edit of a task's title/priority. Returns `null` on success
  /// (replaced in place) or the error message on failure.
  Future<String?> editTask({
    required String taskId,
    required String title,
    required TaskPriority priority,
  }) async {
    emit(state.copyWith(isMutating: true));
    final result = await _editTask(
      EditTaskParams(taskId: taskId, title: title, priority: priority),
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
            tasks: _replace(updated.id, updated),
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
