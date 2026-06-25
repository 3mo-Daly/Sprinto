import 'dart:convert';

import 'package:hive_ce/hive.dart';
import 'package:sprinto/features/projects/data/models/project_model.dart';

/// Caches projects in a Hive box, keyed by project id with the raw model JSON as
/// the value (reusing `fromJson`/`toJson`, so no Hive codegen is needed).
abstract interface class ProjectLocalDataSource {
  Future<void> cacheProjects(List<ProjectModel> projects);
  Future<List<ProjectModel>> getCachedProjects();
}

class ProjectLocalDataSourceImpl implements ProjectLocalDataSource {
  const ProjectLocalDataSourceImpl(this._box);

  final Box<String> _box;

  @override
  Future<void> cacheProjects(List<ProjectModel> projects) async {
    // Replace the whole set so server-side deletions don't linger in the cache.
    await _box.clear();
    await _box.putAll(<String, String>{
      for (final project in projects) project.id: jsonEncode(project.toJson()),
    });
  }

  @override
  Future<List<ProjectModel>> getCachedProjects() async {
    try {
      return _box.values
          .map(
            (raw) =>
                ProjectModel.fromJson(jsonDecode(raw) as Map<String, dynamic>),
          )
          .toList();
    } on Object {
      // A corrupt cache should never crash a read; treat it as empty.
      return <ProjectModel>[];
    }
  }
}
