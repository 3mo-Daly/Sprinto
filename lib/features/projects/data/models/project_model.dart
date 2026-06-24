import 'package:sprinto/features/projects/domain/entities/project.dart';

/// Data-layer [Project]. Maps the snake_case wire shape to the clean entity.
///
/// `fromJson`/`toJson` are written by hand rather than generated: the status
/// enum needs explicit wire-name mapping (`on_hold`), and keeping that here lets
/// the domain enum stay free of serialization annotations. `toJson` also serves
/// the read-through cache.
class ProjectModel extends Project {
  const ProjectModel({
    required super.id,
    required super.title,
    required super.description,
    required super.status,
    required super.createdAt,
    required super.taskCount,
    required super.doneCount,
  });

  factory ProjectModel.fromJson(Map<String, dynamic> json) => ProjectModel(
    id: json['id'].toString(),
    title: json['title'] as String,
    description: json['description'] as String? ?? '',
    status: _statusFromWire(json['status'] as String?),
    createdAt: DateTime.parse(json['created_at'] as String),
    taskCount: (json['task_count'] as num?)?.toInt() ?? 0,
    doneCount: (json['done_count'] as num?)?.toInt() ?? 0,
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'title': title,
    'description': description,
    'status': _statusToWire(status),
    'created_at': createdAt.toIso8601String(),
    'task_count': taskCount,
    'done_count': doneCount,
  };

  static ProjectStatus _statusFromWire(String? wire) => switch (wire) {
    'active' => ProjectStatus.active,
    'on_hold' => ProjectStatus.onHold,
    'completed' => ProjectStatus.completed,
    _ => ProjectStatus.active,
  };

  static String _statusToWire(ProjectStatus status) => switch (status) {
    ProjectStatus.active => 'active',
    ProjectStatus.onHold => 'on_hold',
    ProjectStatus.completed => 'completed',
  };
}
