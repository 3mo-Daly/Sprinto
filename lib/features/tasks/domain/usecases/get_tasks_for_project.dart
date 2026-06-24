import 'package:fpdart/fpdart.dart' hide Task;
import 'package:sprinto/core/error/failures.dart';
import 'package:sprinto/core/usecase/usecase.dart';
import 'package:sprinto/features/tasks/domain/entities/task.dart';
import 'package:sprinto/features/tasks/domain/repositories/task_repository.dart';

/// Fetches the tasks for a project (the param is the project id).
class GetTasksForProject implements UseCase<List<Task>, String> {
  const GetTasksForProject(this._repository);

  final TaskRepository _repository;

  @override
  Future<Either<Failure, List<Task>>> call(String projectId) =>
      _repository.getTasksForProject(projectId);
}
