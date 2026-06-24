import 'package:equatable/equatable.dart';

/// Task workflow state, per the API contract (`pending | in_progress | done`).
/// `status` is the single source of truth — there is no redundant `is_done`.
enum TaskStatus { pending, inProgress, done }

/// Task priority, per the API contract (`low | medium | high`).
enum TaskPriority { low, medium, high }

/// A single task within a project.
class Task extends Equatable {
  const Task({
    required this.id,
    required this.projectId,
    required this.title,
    required this.status,
    required this.priority,
    required this.createdAt,
  });

  final String id;
  final String projectId;
  final String title;
  final TaskStatus status;
  final TaskPriority priority;
  final DateTime createdAt;

  bool get isDone => status == TaskStatus.done;

  /// Returns a copy with [status] changed — used for optimistic mark-done.
  Task copyWith({TaskStatus? status}) => Task(
    id: id,
    projectId: projectId,
    title: title,
    status: status ?? this.status,
    priority: priority,
    createdAt: createdAt,
  );

  @override
  List<Object?> get props => <Object?>[
    id,
    projectId,
    title,
    status,
    priority,
    createdAt,
  ];
}
