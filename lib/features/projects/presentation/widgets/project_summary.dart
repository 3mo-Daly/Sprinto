import 'package:flutter/material.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/theme/glass.dart';
import 'package:sprinto/core/widgets/progress_ring.dart';
import 'package:sprinto/core/widgets/status_pill.dart';
import 'package:sprinto/features/projects/domain/entities/project.dart';
import 'package:sprinto/features/projects/presentation/widgets/project_status_ui.dart';

/// The project info block shared by the home card and the details header.
///
/// Sharing one widget makes the card→details Hero a clean grow rather than a
/// cross-fade of two different layouts.
class ProjectSummary extends StatelessWidget {
  const ProjectSummary({required this.project, this.ringSize = 56, super.key});

  final Project project;
  final double ringSize;

  @override
  Widget build(BuildContext context) {
    final swatch = project.status.swatch(context.status);
    final hasDescription = project.description.trim().isNotEmpty;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: swatch.foreground,
                      boxShadow: <BoxShadow>[
                        BoxShadow(color: swatch.foreground, blurRadius: 8),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.x2),
                  Expanded(
                    child: Text(
                      project.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleMedium,
                    ),
                  ),
                ],
              ),
              if (hasDescription) ...<Widget>[
                const SizedBox(height: AppSpacing.x2),
                Text(
                  project.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.x3),
              Row(
                children: <Widget>[
                  StatusPill(label: project.status.label, swatch: swatch),
                  const Spacer(),
                  Text(
                    '${project.doneCount}/${project.taskCount}',
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.x4),
        ProgressRing(progress: project.progress, size: ringSize),
      ],
    );
  }
}
