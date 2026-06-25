import 'package:flutter/material.dart';
import 'package:sprinto/core/theme/app_colors.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/theme/glass.dart';
import 'package:sprinto/core/widgets/glass_card.dart';
import 'package:sprinto/core/widgets/status_pill.dart';
import 'package:sprinto/features/tasks/domain/entities/task.dart';
import 'package:sprinto/features/tasks/presentation/widgets/task_priority_ui.dart';
import 'package:sprinto/features/tasks/presentation/widgets/task_status_ui.dart';

/// A task row. Gestures: the checkbox toggles done; the status pill opens the
/// status picker; tapping the row edits it; long-pressing deletes it.
class TaskTile extends StatelessWidget {
  const TaskTile({
    required this.task,
    required this.onToggle,
    required this.onStatusTap,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onStatusTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final done = task.isDone;
    final priorityColor = task.priority.color(context.status);

    return GlassCard(
      onTap: onEdit,
      onLongPress: onDelete,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.x3,
        vertical: AppSpacing.x3,
      ),
      child: Row(
        children: <Widget>[
          _Checkbox(done: done, onTap: onToggle),
          const SizedBox(width: AppSpacing.x3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: (context.text.bodyLarge ?? const TextStyle()).copyWith(
                    decoration: done ? TextDecoration.lineThrough : null,
                    color: done
                        ? context.colors.onSurfaceVariant
                        : context.colors.onSurface,
                  ),
                  child: Text(
                    task.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 5),
                // Subordinate priority marker — a flag + label, not a pill.
                Row(
                  children: <Widget>[
                    Icon(Icons.flag_rounded, size: 12, color: priorityColor),
                    const SizedBox(width: 4),
                    Text(
                      task.priority.label,
                      style: context.text.bodySmall?.copyWith(
                        color: priorityColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.x2),
          // Tapping the pill opens the status picker (wins the tap over the
          // row's edit gesture; long-press still falls through to delete).
          GestureDetector(
            onTap: onStatusTap,
            behavior: HitTestBehavior.opaque,
            child: StatusPill(
              label: task.status.label,
              swatch: task.status.swatch(context.status),
              showDot: false,
            ),
          ),
        ],
      ),
    );
  }
}

class _Checkbox extends StatelessWidget {
  const _Checkbox({required this.done, required this.onTap});

  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(9),
          gradient: done ? Glass.accentGradient : null,
          border: done
              ? null
              : Border.all(color: context.colors.outline, width: 2),
          boxShadow: done
              ? <BoxShadow>[
                  BoxShadow(color: context.glass.glow, blurRadius: 12),
                ]
              : null,
        ),
        child: Center(
          child: AnimatedScale(
            scale: done ? 1 : 0,
            duration: const Duration(milliseconds: 260),
            // A subtle spring overshoot, per the design's check-pop.
            curve: Curves.easeOutBack,
            child: const Icon(
              Icons.check_rounded,
              size: 16,
              color: AppColors.white,
            ),
          ),
        ),
      ),
    );
  }
}
