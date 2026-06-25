import 'package:dio/dio.dart';
import 'package:sprinto/core/constants/api_endpoints.dart';
import 'package:sprinto/core/network/dio_error_mapper.dart';
import 'package:sprinto/features/tasks/data/models/task_model.dart';
import 'package:sprinto/features/tasks/domain/entities/task.dart';

/// Reads and mutates tasks via the API.
abstract interface class TaskRemoteDataSource {
  Future<List<TaskModel>> getTasksForProject(String projectId);

  Future<TaskModel> addTask({
    required String projectId,
    required String title,
    required TaskPriority priority,
  });

  Future<TaskModel> updateTaskStatus({
    required String taskId,
    required TaskStatus status,
  });

  Future<TaskModel> editTask({
    required String taskId,
    required String title,
    required TaskPriority priority,
  });

  Future<void> deleteTask(String taskId);
}

class TaskRemoteDataSourceImpl implements TaskRemoteDataSource {
  const TaskRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<TaskModel>> getTasksForProject(String projectId) async {
    try {
      final response = await _dio.get<List<dynamic>>(
        ApiEndpoints.tasksForProject(projectId),
      );
      return (response.data ?? <dynamic>[])
          .map((e) => TaskModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  @override
  Future<TaskModel> addTask({
    required String projectId,
    required String title,
    required TaskPriority priority,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.tasksForProject(projectId),
        data: <String, dynamic>{
          'title': title,
          'priority': TaskModel.priorityToWire(priority),
        },
      );
      return TaskModel.fromJson(response.data!);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  @override
  Future<TaskModel> updateTaskStatus({
    required String taskId,
    required TaskStatus status,
  }) async {
    try {
      final response = await _dio.patch<Map<String, dynamic>>(
        ApiEndpoints.task(taskId),
        data: <String, dynamic>{'status': TaskModel.statusToWire(status)},
      );
      return TaskModel.fromJson(response.data!);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  @override
  Future<TaskModel> editTask({
    required String taskId,
    required String title,
    required TaskPriority priority,
  }) async {
    try {
      final response = await _dio.patch<Map<String, dynamic>>(
        ApiEndpoints.task(taskId),
        data: <String, dynamic>{
          'title': title,
          'priority': TaskModel.priorityToWire(priority),
        },
      );
      return TaskModel.fromJson(response.data!);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  @override
  Future<void> deleteTask(String taskId) async {
    try {
      await _dio.delete<void>(ApiEndpoints.task(taskId));
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }
}
