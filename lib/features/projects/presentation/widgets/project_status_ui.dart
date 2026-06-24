import 'package:sprinto/core/theme/theme_extensions.dart';
import 'package:sprinto/features/projects/domain/entities/project.dart';

/// Presentation mapping for [ProjectStatus]: human label + theme swatch.
///
/// Lives in the presentation layer so the domain enum carries no UI concerns,
/// and pulls colors from [AppStatusColors] so nothing is hardcoded.
extension ProjectStatusUi on ProjectStatus {
  String get label => switch (this) {
    ProjectStatus.active => 'Active',
    ProjectStatus.onHold => 'On hold',
    ProjectStatus.completed => 'Completed',
  };

  StatusSwatch swatch(AppStatusColors colors) => switch (this) {
    ProjectStatus.active => colors.progress,
    ProjectStatus.onHold => colors.pending,
    ProjectStatus.completed => colors.done,
  };
}
