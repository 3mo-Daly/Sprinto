import 'package:fpdart/fpdart.dart';
import 'package:sprinto/core/error/failures.dart';
import 'package:sprinto/features/projects/domain/entities/project.dart';

/// Contract for reading projects.
abstract interface class ProjectRepository {
  Future<Either<Failure, List<Project>>> getProjects();
}
