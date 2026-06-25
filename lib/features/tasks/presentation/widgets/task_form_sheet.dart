import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/theme/glass.dart';
import 'package:sprinto/core/widgets/glass_bottom_sheet.dart';
import 'package:sprinto/core/widgets/glass_text_field.dart';
import 'package:sprinto/core/widgets/primary_button.dart';
import 'package:sprinto/features/tasks/domain/entities/task.dart';
import 'package:sprinto/features/tasks/presentation/cubit/tasks_cubit.dart';
import 'package:sprinto/features/tasks/presentation/widgets/task_priority_ui.dart';

/// The values collected by [TaskFormSheet].
class TaskFormData {
  const TaskFormData({required this.title, required this.priority});

  final String title;
  final TaskPriority priority;
}

/// Create/edit form for a task (title + priority). Status is set elsewhere — on
/// create the server defaults it to pending; afterwards the checkbox and the
/// status picker own it. Reused for both flows via [onSubmit].
class TaskFormSheet extends StatefulWidget {
  const TaskFormSheet({
    required this.heading,
    required this.submitLabel,
    required this.onSubmit,
    this.initial,
    super.key,
  });

  final String heading;
  final String submitLabel;
  final Future<String?> Function(TaskFormData) onSubmit;

  /// Pre-fills the form when editing.
  final Task? initial;

  static Future<void> show(
    BuildContext context, {
    required String heading,
    required String submitLabel,
    required Future<String?> Function(TaskFormData) onSubmit,
    Task? initial,
  }) {
    final cubit = context.read<TasksCubit>();
    return showGlassSheet<void>(
      context,
      child: BlocProvider<TasksCubit>.value(
        value: cubit,
        child: TaskFormSheet(
          heading: heading,
          submitLabel: submitLabel,
          onSubmit: onSubmit,
          initial: initial,
        ),
      ),
    );
  }

  @override
  State<TaskFormSheet> createState() => _TaskFormSheetState();
}

class _TaskFormSheetState extends State<TaskFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late TaskPriority _priority;
  String? _error;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initial?.title);
    _priority = widget.initial?.priority ?? TaskPriority.medium;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _error = null);

    final error = await widget.onSubmit(
      TaskFormData(title: _titleController.text.trim(), priority: _priority),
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
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(widget.heading, style: context.text.titleLarge),
          const SizedBox(height: AppSpacing.x5),
          GlassTextField(
            controller: _titleController,
            label: 'Task title',
            hint: 'What needs doing?',
            leadingIcon: Icons.check_circle_outline_rounded,
            textInputAction: TextInputAction.done,
            validator: (value) => (value == null || value.trim().isEmpty)
                ? 'Enter a task title.'
                : null,
            onSubmitted: (_) => _submit(),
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
            onChanged: (priority) => setState(() => _priority = priority),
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
              label: widget.submitLabel,
              icon: widget.initial == null ? Icons.add_rounded : null,
              isLoading: isMutating,
              onPressed: _submit,
            ),
          ),
        ],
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
