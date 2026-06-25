import 'package:fpdart/fpdart.dart' hide Task;
import 'package:sprinto/core/error/exceptions.dart';
import 'package:sprinto/core/error/failure_mapper.dart';
import 'package:sprinto/core/error/failures.dart';
import 'package:sprinto/features/tasks/data/datasources/task_remote_datasource.dart';
import 'package:sprinto/features/tasks/domain/entities/task.dart';
import 'package:sprinto/features/tasks/domain/repositories/task_repository.dart';

/// Maps task datasource calls to the domain, translating exceptions to failures.
class TaskRepositoryImpl implements TaskRepository {
  const TaskRepositoryImpl({required TaskRemoteDataSource remote})
    : _remote = remote;

  final TaskRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<Task>>> getTasksForProject(
    String projectId,
  ) async {
    try {
      final tasks = await _remote.getTasksForProject(projectId);
      return Right(tasks);
    } on AppException catch (error) {
      return Left(error.toFailure());
    }
  }

  @override
  Future<Either<Failure, Task>> addTask({
    required String projectId,
    required String title,
    required TaskPriority priority,
  }) async {
    try {
      final task = await _remote.addTask(
        projectId: projectId,
        title: title,
        priority: priority,
      );
      return Right(task);
    } on AppException catch (error) {
      return Left(error.toFailure());
    }
  }

  @override
  Future<Either<Failure, Task>> updateTaskStatus({
    required String taskId,
    required TaskStatus status,
  }) async {
    try {
      final task = await _remote.updateTaskStatus(
        taskId: taskId,
        status: status,
      );
      return Right(task);
    } on AppException catch (error) {
      return Left(error.toFailure());
    }
  }

  @override
  Future<Either<Failure, Task>> editTask({
    required String taskId,
    required String title,
    required TaskPriority priority,
  }) async {
    try {
      final task = await _remote.editTask(
        taskId: taskId,
        title: title,
        priority: priority,
      );
      return Right(task);
    } on AppException catch (error) {
      return Left(error.toFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteTask(String taskId) async {
    try {
      await _remote.deleteTask(taskId);
      return const Right(unit);
    } on AppException catch (error) {
      return Left(error.toFailure());
    }
  }
}
