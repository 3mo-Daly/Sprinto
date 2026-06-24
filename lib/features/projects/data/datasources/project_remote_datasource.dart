import 'package:dio/dio.dart';
import 'package:sprinto/core/constants/api_endpoints.dart';
import 'package:sprinto/core/network/dio_error_mapper.dart';
import 'package:sprinto/features/projects/data/models/project_model.dart';

/// Reads projects from the API.
abstract interface class ProjectRemoteDataSource {
  Future<List<ProjectModel>> getProjects();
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
}
