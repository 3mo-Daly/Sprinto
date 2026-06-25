import 'package:fpdart/fpdart.dart' hide Task;
import 'package:sprinto/core/error/failures.dart';
import 'package:sprinto/features/tasks/domain/entities/task.dart';

/// Contract for reading and mutating a project's tasks.
abstract interface class TaskRepository {
  Future<Either<Failure, List<Task>>> getTasksForProject(String projectId);

  Future<Either<Failure, Task>> addTask({
    required String projectId,
    required String title,
    required TaskPriority priority,
  });

  Future<Either<Failure, Task>> updateTaskStatus({
    required String taskId,
    required TaskStatus status,
  });

  Future<Either<Failure, Task>> editTask({
    required String taskId,
    required String title,
    required TaskPriority priority,
  });

  Future<Either<Failure, Unit>> deleteTask(String taskId);
}
