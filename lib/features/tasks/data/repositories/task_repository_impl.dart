import 'package:fpdart/fpdart.dart' hide Task;
import 'package:sprinto/core/error/exceptions.dart';
import 'package:sprinto/core/error/failure_mapper.dart';
import 'package:sprinto/core/error/failures.dart';
import 'package:sprinto/core/network/network_status.dart';
import 'package:sprinto/features/tasks/data/datasources/task_local_datasource.dart';
import 'package:sprinto/features/tasks/data/datasources/task_remote_datasource.dart';
import 'package:sprinto/features/tasks/domain/entities/task.dart';
import 'package:sprinto/features/tasks/domain/repositories/task_repository.dart';

/// Read-through over the remote datasource and the Hive cache (same pattern as
/// the project repository). Reads fall back to a project's cached tasks on a
/// [NetworkException]; writes are online-only.
class TaskRepositoryImpl implements TaskRepository {
  const TaskRepositoryImpl({
    required TaskRemoteDataSource remote,
    required TaskLocalDataSource local,
    required NetworkStatus networkStatus,
  }) : _remote = remote,
       _local = local,
       _networkStatus = networkStatus;

  final TaskRemoteDataSource _remote;
  final TaskLocalDataSource _local;
  final NetworkStatus _networkStatus;

  @override
  Future<Either<Failure, List<Task>>> getTasksForProject(
    String projectId,
  ) async {
    try {
      final tasks = await _remote.getTasksForProject(projectId);
      await _local.cacheTasks(projectId, tasks);
      _networkStatus.markOnline();
      return Right(tasks);
    } on NetworkException {
      final cached = await _local.getCachedTasks(projectId);
      if (cached.isNotEmpty) {
        _networkStatus.markOffline();
        return Right(cached);
      }
      return const Left(NetworkFailure());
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
