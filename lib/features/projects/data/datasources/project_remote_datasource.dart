import 'package:dio/dio.dart';
import 'package:sprinto/core/constants/api_endpoints.dart';
import 'package:sprinto/core/network/dio_error_mapper.dart';
import 'package:sprinto/features/projects/data/models/project_model.dart';
import 'package:sprinto/features/projects/domain/entities/project.dart';

/// Reads and mutates projects via the API.
abstract interface class ProjectRemoteDataSource {
  Future<List<ProjectModel>> getProjects();

  Future<ProjectModel> createProject({
    required String title,
    required String description,
    required ProjectStatus status,
  });

  Future<ProjectModel> updateProject({
    required String id,
    required String title,
    required String description,
    required ProjectStatus status,
  });

  Future<void> deleteProject(String id);
}

class ProjectRemoteDataSourceImpl implements ProjectRemoteDataSource {
  const ProjectRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<ProjectModel>> getProjects() async {
    try {
      final response = await _dio.get<List<dynamic>>(ApiEndpoints.projects);
      return (response.data ?? <dynamic>[])
          .map((e) => ProjectModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  @override
  Future<ProjectModel> createProject({
    required String title,
    required String description,
    required ProjectStatus status,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.projects,
        data: <String, dynamic>{
          'title': title,
          'description': description,
          'status': ProjectModel.statusToWire(status),
        },
      );
      return ProjectModel.fromJson(response.data!);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  @override
  Future<ProjectModel> updateProject({
    required String id,
    required String title,
    required String description,
    required ProjectStatus status,
  }) async {
    try {
      final response = await _dio.patch<Map<String, dynamic>>(
        ApiEndpoints.project(id),
        data: <String, dynamic>{
          'title': title,
          'description': description,
          'status': ProjectModel.statusToWire(status),
        },
      );
      return ProjectModel.fromJson(response.data!);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  @override
  Future<void> deleteProject(String id) async {
    try {
      await _dio.delete<void>(ApiEndpoints.project(id));
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }
}
