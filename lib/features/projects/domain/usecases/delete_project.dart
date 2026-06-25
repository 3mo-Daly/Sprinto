import 'package:fpdart/fpdart.dart';
import 'package:sprinto/core/error/failures.dart';
import 'package:sprinto/core/usecase/usecase.dart';
import 'package:sprinto/features/projects/domain/repositories/project_repository.dart';

/// Deletes a project (its tasks cascade server-side). The param is the id.
class DeleteProject implements UseCase<Unit, String> {
  const DeleteProject(this._repository);

  final ProjectRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String projectId) =>
      _repository.deleteProject(projectId);
}
