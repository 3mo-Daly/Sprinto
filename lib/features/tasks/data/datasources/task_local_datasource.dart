import 'dart:convert';

import 'package:hive_ce/hive.dart';
import 'package:sprinto/features/tasks/data/models/task_model.dart';

/// Caches a project's tasks in a Hive box, keyed by project id with the raw JSON
/// array of that project's tasks as the value (no Hive codegen).
abstract interface class TaskLocalDataSource {
  Future<void> cacheTasks(String projectId, List<TaskModel> tasks);
  Future<List<TaskModel>> getCachedTasks(String projectId);
}

class TaskLocalDataSourceImpl implements TaskLocalDataSource {
  const TaskLocalDataSourceImpl(this._box);

  final Box<String> _box;

  @override
  Future<void> cacheTasks(String projectId, List<TaskModel> tasks) {
    final encoded = jsonEncode(
      tasks.map((task) => task.toJson()).toList(),
    );
    return _box.put(projectId, encoded);
  }

  @override
  Future<List<TaskModel>> getCachedTasks(String projectId) async {
    final raw = _box.get(projectId);
    if (raw == null) return <TaskModel>[];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => TaskModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on Object {
      return <TaskModel>[];
    }
  }
}
