import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart' hide Task;
import 'package:sprinto/core/error/failures.dart';
import 'package:sprinto/core/usecase/usecase.dart';
import 'package:sprinto/features/tasks/domain/entities/task.dart';
import 'package:sprinto/features/tasks/domain/repositories/task_repository.dart';

/// Edits a task's title and priority (partial `PATCH`).
class EditTask implements UseCase<Task, EditTaskParams> {
  const EditTask(this._repository);

  final TaskRepository _repository;

  @override
  Future<Either<Failure, Task>> call(EditTaskParams params) =>
      _repository.editTask(
        taskId: params.taskId,
        title: params.title,
        priority: params.priority,
      );
}

class EditTaskParams extends Equatable {
  const EditTaskParams({
    required this.taskId,
    required this.title,
    required this.priority,
  });

  final String taskId;
  final String title;
  final TaskPriority priority;

  @override
  List<Object?> get props => <Object?>[taskId, title, priority];
}
