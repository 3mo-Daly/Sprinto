import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/theme/glass.dart';
import 'package:sprinto/core/widgets/glass_bottom_sheet.dart';
import 'package:sprinto/features/tasks/domain/entities/task.dart';
import 'package:sprinto/features/tasks/presentation/cubit/tasks_cubit.dart';
import 'package:sprinto/features/tasks/presentation/widgets/task_status_ui.dart';

/// A glass sheet to set a task's status (To do / In progress / Done).
///
/// Selecting a status applies it optimistically via [TasksCubit.updateStatus]
/// (the list flips instantly, rolling back on failure) and closes the sheet.
class TaskStatusSheet extends StatelessWidget {
  const TaskStatusSheet({required this.task, super.key});

  final Task task;

  static Future<void> show(BuildContext context, Task task) {
    final cubit = context.read<TasksCubit>();
    return showGlassSheet<void>(
      context,
      child: BlocProvider<TasksCubit>.value(
        value: cubit,
        child: TaskStatusSheet(task: task),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('Set status', style: context.text.titleLarge),
        const SizedBox(height: AppSpacing.x4),
        for (final status in TaskStatus.values)
          _StatusOption(
            status: status,
            selected: status == task.status,
            onTap: () {
              if (status != task.status) {
                unawaited(
                  context.read<TasksCubit>().updateStatus(task, status),
                );
              }
              Navigator.of(context).pop();
            },
          ),
      ],
    );
  }
}

class _StatusOption extends StatelessWidget {
  const _StatusOption({
    required this.status,
    required this.selected,
    required this.onTap,
  });

  final TaskStatus status;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = status.swatch(context.status).foreground;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.buttonRadius,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.x3,
            vertical: AppSpacing.x4,
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(shape: BoxShape.circle, color: color),
              ),
              const SizedBox(width: AppSpacing.x3),
              Text(status.label, style: context.text.bodyLarge),
              const Spacer(),
              if (selected)
                Icon(
                  Icons.check_rounded,
                  size: 20,
                  color: context.colors.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
