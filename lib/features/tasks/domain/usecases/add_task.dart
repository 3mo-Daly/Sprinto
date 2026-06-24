import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart' hide Task;
import 'package:sprinto/core/error/failures.dart';
import 'package:sprinto/core/usecase/usecase.dart';
import 'package:sprinto/features/tasks/domain/entities/task.dart';
import 'package:sprinto/features/tasks/domain/repositories/task_repository.dart';

/// Creates a task in a project (server sets the initial status to pending).
class AddTask implements UseCase<Task, AddTaskParams> {
  const AddTask(this._repository);

  final TaskRepository _repository;

  @override
  Future<Either<Failure, Task>> call(AddTaskParams params) =>
      _repository.addTask(
        projectId: params.projectId,
        title: params.title,
        priority: params.priority,
      );
}

class AddTaskParams extends Equatable {
  const AddTaskParams({
    required this.projectId,
    required this.title,
    required this.priority,
  });

  final String projectId;
  final String title;
  final TaskPriority priority;

  @override
  List<Object?> get props => <Object?>[projectId, title, priority];
}
