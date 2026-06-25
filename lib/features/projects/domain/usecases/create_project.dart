import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:sprinto/core/error/failures.dart';
import 'package:sprinto/core/usecase/usecase.dart';
import 'package:sprinto/features/projects/domain/entities/project.dart';
import 'package:sprinto/features/projects/domain/repositories/project_repository.dart';

/// Creates a project.
class CreateProject implements UseCase<Project, CreateProjectParams> {
  const CreateProject(this._repository);

  final ProjectRepository _repository;

  @override
  Future<Either<Failure, Project>> call(CreateProjectParams params) =>
      _repository.createProject(
        title: params.title,
        description: params.description,
        status: params.status,
      );
}

class CreateProjectParams extends Equatable {
  const CreateProjectParams({
    required this.title,
    required this.description,
    required this.status,
  });

  final String title;
  final String description;
  final ProjectStatus status;

  @override
  List<Object?> get props => <Object?>[title, description, status];
}
