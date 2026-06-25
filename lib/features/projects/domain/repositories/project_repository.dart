import 'package:fpdart/fpdart.dart';
import 'package:sprinto/core/error/failures.dart';
import 'package:sprinto/features/projects/domain/entities/project.dart';

/// Contract for reading and mutating projects.
abstract interface class ProjectRepository {
  Future<Either<Failure, List<Project>>> getProjects();

  Future<Either<Failure, Project>> createProject({
    required String title,
    required String description,
    required ProjectStatus status,
  });

  Future<Either<Failure, Project>> updateProject({
    required String id,
    required String title,
    required String description,
    required ProjectStatus status,
  });

  Future<Either<Failure, Unit>> deleteProject(String id);
}
