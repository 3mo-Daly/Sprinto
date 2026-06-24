import 'package:sprinto/core/theme/theme_extensions.dart';
import 'package:sprinto/features/tasks/domain/entities/task.dart';

/// Presentation mapping for [TaskStatus]: label + theme swatch.
extension TaskStatusUi on TaskStatus {
  String get label => switch (this) {
    TaskStatus.pending => 'To do',
    TaskStatus.inProgress => 'In progress',
    TaskStatus.done => 'Done',
  };

  StatusSwatch swatch(AppStatusColors colors) => switch (this) {
    TaskStatus.pending => colors.pending,
    TaskStatus.inProgress => colors.progress,
    TaskStatus.done => colors.done,
  };
}
