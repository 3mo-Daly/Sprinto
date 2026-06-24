import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart' hide Task;
import 'package:sprinto/core/error/failures.dart';
import 'package:sprinto/core/usecase/usecase.dart';
import 'package:sprinto/features/tasks/domain/entities/task.dart';
import 'package:sprinto/features/tasks/domain/repositories/task_repository.dart';

/// Updates a task's status (mark-done is `status: done`).
class UpdateTaskStatus implements UseCase<Task, UpdateTaskStatusParams> {
  const UpdateTaskStatus(this._repository);

  final TaskRepository _repository;

  @override
  Future<Either<Failure, Task>> call(UpdateTaskStatusParams params) =>
      _repository.updateTaskStatus(
        taskId: params.taskId,
        status: params.status,
      );
}

class UpdateTaskStatusParams extends Equatable {
  const UpdateTaskStatusParams({required this.taskId, required this.status});

  final String taskId;
  final TaskStatus status;

  @override
  List<Object?> get props => <Object?>[taskId, status];
}
