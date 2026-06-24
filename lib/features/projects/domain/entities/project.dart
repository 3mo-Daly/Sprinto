import 'package:equatable/equatable.dart';

/// Lifecycle of a project, per the API contract (`active | on_hold | completed`).
enum ProjectStatus { active, onHold, completed }

/// A project: a named bucket of tasks with a status and progress counts.
///
/// `taskCount`/`doneCount` come straight from `GET /projects`, so the home card
/// can show real progress without an extra round-trip per project.
class Project extends Equatable {
  const Project({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.createdAt,
    required this.taskCount,
    required this.doneCount,
  });

  final String id;
  final String title;
  final String description;
  final ProjectStatus status;
  final DateTime createdAt;
  final int taskCount;
  final int doneCount;

  /// Completion fraction in `0.0..1.0` (0 when there are no tasks yet).
  double get progress => taskCount == 0 ? 0 : doneCount / taskCount;

  @override
  List<Object?> get props => <Object?>[
    id,
    title,
    description,
    status,
    createdAt,
    taskCount,
    doneCount,
  ];
}
