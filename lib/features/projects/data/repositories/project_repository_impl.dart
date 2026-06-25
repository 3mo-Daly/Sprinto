import 'package:fpdart/fpdart.dart';
import 'package:sprinto/core/error/exceptions.dart';
import 'package:sprinto/core/error/failure_mapper.dart';
import 'package:sprinto/core/error/failures.dart';
import 'package:sprinto/features/projects/data/datasources/project_remote_datasource.dart';
import 'package:sprinto/features/projects/domain/entities/project.dart';
import 'package:sprinto/features/projects/domain/repositories/project_repository.dart';

/// Fetches projects from the remote datasource and maps errors to failures.
///
/// A read-through Hive cache is layered in behind this same interface in the
/// caching phase; nothing above the repository changes when it is.
class ProjectRepositoryImpl implements ProjectRepository {
  const ProjectRepositoryImpl({required ProjectRemoteDataSource remote})
    : _remote = remote;

  final ProjectRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<Project>>> getProjects() async {
    try {
      final projects = await _remote.getProjects();
      return Right(projects);
    } on AppException catch (error) {
      return Left(error.toFailure());
    }
  }

  @override
  Future<Either<Failure, Project>> createProject({
    required String title,
    required String description,
    required ProjectStatus status,
  }) async {
    try {
      final project = await _remote.createProject(
        title: title,
        description: description,
        status: status,
      );
      return Right(project);
    } on AppException catch (error) {
      return Left(error.toFailure());
    }
  }

  @override
  Future<Either<Failure, Project>> updateProject({
    required String id,
    required String title,
    required String description,
    required ProjectStatus status,
  }) async {
    try {
      final project = await _remote.updateProject(
        id: id,
        title: title,
        description: description,
        status: status,
      );
      return Right(project);
    } on AppException catch (error) {
      return Left(error.toFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteProject(String id) async {
    try {
      await _remote.deleteProject(id);
      return const Right(unit);
    } on AppException catch (error) {
      return Left(error.toFailure());
    }
  }
}
