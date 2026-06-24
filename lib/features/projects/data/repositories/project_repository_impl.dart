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
}
