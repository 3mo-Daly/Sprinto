import 'package:fpdart/fpdart.dart';
import 'package:sprinto/core/error/failures.dart';
import 'package:sprinto/core/usecase/usecase.dart';
import 'package:sprinto/features/tasks/domain/repositories/task_repository.dart';

/// Deletes a task. The param is the task id.
class DeleteTask implements UseCase<Unit, String> {
  const DeleteTask(this._repository);

  final TaskRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String taskId) =>
      _repository.deleteTask(taskId);
}
