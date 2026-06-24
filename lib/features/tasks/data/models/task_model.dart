import 'package:sprinto/features/tasks/domain/entities/task.dart';

/// Data-layer [Task]. Hand-written JSON to map the snake_case wire enums
/// (`in_progress`) without leaking serialization concerns into the domain.
///
/// The wire converters are exposed statically so the datasource can build
/// request bodies for POST/PATCH from the same mapping. `toJson` also serves the
/// read-through cache.
class TaskModel extends Task {
  const TaskModel({
    required super.id,
    required super.projectId,
    required super.title,
    required super.status,
    required super.priority,
    required super.createdAt,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) => TaskModel(
    id: json['id'].toString(),
    projectId: json['project_id'].toString(),
    title: json['title'] as String,
    status: statusFromWire(json['status'] as String?),
    priority: priorityFromWire(json['priority'] as String?),
    createdAt: DateTime.parse(json['created_at'] as String),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'project_id': projectId,
    'title': title,
    'status': statusToWire(status),
    'priority': priorityToWire(priority),
    'created_at': createdAt.toIso8601String(),
  };

  static TaskStatus statusFromWire(String? wire) => switch (wire) {
    'pending' => TaskStatus.pending,
    'in_progress' => TaskStatus.inProgress,
    'done' => TaskStatus.done,
    _ => TaskStatus.pending,
  };

  static String statusToWire(TaskStatus status) => switch (status) {
    TaskStatus.pending => 'pending',
    TaskStatus.inProgress => 'in_progress',
    TaskStatus.done => 'done',
  };

  static TaskPriority priorityFromWire(String? wire) => switch (wire) {
    'low' => TaskPriority.low,
    'medium' => TaskPriority.medium,
    'high' => TaskPriority.high,
    _ => TaskPriority.medium,
  };

  static String priorityToWire(TaskPriority priority) => switch (priority) {
    TaskPriority.low => 'low',
    TaskPriority.medium => 'medium',
    TaskPriority.high => 'high',
  };
}
