import 'dart:ui';

import 'package:sprinto/core/theme/theme_extensions.dart';
import 'package:sprinto/features/tasks/domain/entities/task.dart';

/// Presentation mapping for [TaskPriority]: label + a single accent color.
///
/// Priority reuses the status palette (emerald/amber/rose) but is rendered as a
/// subordinate marker (a flag + label), never a second pill.
extension TaskPriorityUi on TaskPriority {
  String get label => switch (this) {
    TaskPriority.low => 'Low',
    TaskPriority.medium => 'Medium',
    TaskPriority.high => 'High',
  };

  Color color(AppStatusColors colors) => switch (this) {
    TaskPriority.low => colors.done.foreground,
    TaskPriority.medium => colors.pending.foreground,
    TaskPriority.high => colors.error.foreground,
  };
}
