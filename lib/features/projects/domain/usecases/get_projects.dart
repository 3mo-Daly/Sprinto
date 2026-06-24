import 'package:fpdart/fpdart.dart';
import 'package:sprinto/core/error/failures.dart';
import 'package:sprinto/core/usecase/usecase.dart';
import 'package:sprinto/features/projects/domain/entities/project.dart';
import 'package:sprinto/features/projects/domain/repositories/project_repository.dart';

/// Fetches the current user's projects.
class GetProjects implements UseCase<List<Project>, NoParams> {
  const GetProjects(this._repository);

  final ProjectRepository _repository;

  @override
  Future<Either<Failure, List<Project>>> call(NoParams params) =>
      _repository.getProjects();
}
