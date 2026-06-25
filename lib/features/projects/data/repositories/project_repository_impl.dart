import 'package:fpdart/fpdart.dart';
import 'package:sprinto/core/error/exceptions.dart';
import 'package:sprinto/core/error/failure_mapper.dart';
import 'package:sprinto/core/error/failures.dart';
import 'package:sprinto/core/network/network_status.dart';
import 'package:sprinto/features/projects/data/datasources/project_local_datasource.dart';
import 'package:sprinto/features/projects/data/datasources/project_remote_datasource.dart';
import 'package:sprinto/features/projects/domain/entities/project.dart';
import 'package:sprinto/features/projects/domain/repositories/project_repository.dart';

/// Read-through over the remote datasource and the Hive cache.
///
/// Reads fetch remote → cache → return; on a [NetworkException] they fall back
/// to the cache (if any), else surface a [NetworkFailure]. Writes are
/// online-only. The Cubit/domain/UI are unaware of where the data came from.
class ProjectRepositoryImpl implements ProjectRepository {
  const ProjectRepositoryImpl({
    required ProjectRemoteDataSource remote,
    required ProjectLocalDataSource local,
    required NetworkStatus networkStatus,
  }) : _remote = remote,
       _local = local,
       _networkStatus = networkStatus;

  final ProjectRemoteDataSource _remote;
  final ProjectLocalDataSource _local;
  final NetworkStatus _networkStatus;

  @override
  Future<Either<Failure, List<Project>>> getProjects() async {
    try {
      final projects = await _remote.getProjects();
      await _local.cacheProjects(projects);
      _networkStatus.markOnline();
      return Right(projects);
    } on NetworkException {
      final cached = await _local.getCachedProjects();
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
