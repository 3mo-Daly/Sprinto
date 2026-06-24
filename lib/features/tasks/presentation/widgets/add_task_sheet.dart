import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/theme/glass.dart';
import 'package:sprinto/core/widgets/glass_text_field.dart';
import 'package:sprinto/core/widgets/primary_button.dart';
import 'package:sprinto/features/tasks/domain/entities/task.dart';
import 'package:sprinto/features/tasks/presentation/cubit/tasks_cubit.dart';
import 'package:sprinto/features/tasks/presentation/widgets/task_priority_ui.dart';

/// The Add-task bottom sheet: collects a title + priority (status defaults to
/// pending server-side).
///
/// The add is non-optimistic: the button shows an inline spinner, then on
/// success the returned task is appended and the sheet closes; on failure the
/// sheet stays open and shows the error inline.
class AddTaskSheet extends StatefulWidget {
  const AddTaskSheet({super.key});

  /// Opens the sheet, forwarding the caller's [TasksCubit] into it.
  static Future<void> show(BuildContext context) {
    final cubit = context.read<TasksCubit>();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider<TasksCubit>.value(
        value: cubit,
        child: const AddTaskSheet(),
      ),
    );
  }

  @override
  State<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<AddTaskSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  TaskPriority _priority = TaskPriority.medium;
  String? _error;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _error = null);

    final error = await context.read<TasksCubit>().addTask(
      title: _titleController.text.trim(),
      priority: _priority,
    );
    if (!mounted) return;

    if (error == null) {
      Navigator.of(context).pop();
    } else {
      setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: ClipRRect(
        borderRadius: AppRadius.sheetRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: glass.blurSigma,
            sigmaY: glass.blurSigma,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: glass.surfaceStrong,
              borderRadius: AppRadius.sheetRadius,
              border: Border.all(color: glass.border),
            ),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.x5,
              AppSpacing.x3,
              AppSpacing.x5,
              AppSpacing.x5,
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: context.colors.outline,
                        borderRadius: AppRadius.pillRadius,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x5),
                  Text('Add task', style: context.text.titleLarge),
                  const SizedBox(height: AppSpacing.x5),
                  Form(
                    key: _formKey,
                    child: GlassTextField(
                      controller: _titleController,
                      label: 'Task title',
                      hint: 'What needs doing?',
                      leadingIcon: Icons.check_circle_outline_rounded,
                      textInputAction: TextInputAction.done,
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                          ? 'Enter a task title.'
                          : null,
                      onSubmitted: (_) => _submit(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x5),
                  Text(
                    'PRIORITY',
                    style: context.text.labelMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x2),
                  _PrioritySelector(
                    value: _priority,
                    onChanged: (priority) =>
                        setState(() => _priority = priority),
                  ),
                  if (_error != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.x3),
                    Text(
                      _error!,
                      style: context.text.bodySmall?.copyWith(
                        color: context.status.error.foreground,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.x5),
                  BlocSelector<TasksCubit, TasksState, bool>(
                    selector: (state) => state.isMutating,
                    builder: (context, isMutating) => PrimaryButton(
                      label: 'Add task',
                      icon: Icons.add_rounded,
                      isLoading: isMutating,
                      onPressed: _submit,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PrioritySelector extends StatelessWidget {
  const _PrioritySelector({required this.value, required this.onChanged});

  final TaskPriority value;
  final ValueChanged<TaskPriority> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (final priority in TaskPriority.values) ...<Widget>[
          if (priority != TaskPriority.values.first)
            const SizedBox(width: AppSpacing.x2),
          Expanded(
            child: _PriorityChip(
              priority: priority,
              selected: priority == value,
              onTap: () => onChanged(priority),
            ),
          ),
        ],
      ],
    );
  }
}

class _PriorityChip extends StatelessWidget {
  const _PriorityChip({
    required this.priority,
    required this.selected,
    required this.onTap,
  });

  final TaskPriority priority;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = priority.color(context.status);
    final glass = context.glass;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.buttonRadius,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? color.withValues(alpha: 0.14) : glass.surface,
            borderRadius: AppRadius.buttonRadius,
            border: Border.all(
              color: selected ? color : glass.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.flag_rounded,
                size: 14,
                color: selected ? color : context.colors.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                priority.label,
                style: context.text.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: selected ? color : context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
