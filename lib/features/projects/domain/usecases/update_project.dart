import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:sprinto/core/error/failures.dart';
import 'package:sprinto/core/usecase/usecase.dart';
import 'package:sprinto/features/projects/domain/entities/project.dart';
import 'package:sprinto/features/projects/domain/repositories/project_repository.dart';

/// Edits a project's title, description, and status.
class UpdateProject implements UseCase<Project, UpdateProjectParams> {
  const UpdateProject(this._repository);

  final ProjectRepository _repository;

  @override
  Future<Either<Failure, Project>> call(UpdateProjectParams params) =>
      _repository.updateProject(
        id: params.id,
        title: params.title,
        description: params.description,
        status: params.status,
      );
}

class UpdateProjectParams extends Equatable {
  const UpdateProjectParams({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
  });

  final String id;
  final String title;
  final String description;
  final ProjectStatus status;

  @override
  List<Object?> get props => <Object?>[id, title, description, status];
}
