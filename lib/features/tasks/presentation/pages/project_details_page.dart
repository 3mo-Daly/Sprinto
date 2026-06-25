import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sprinto/core/theme/app_colors.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/theme/glass.dart';
import 'package:sprinto/core/widgets/app_snackbar.dart';
import 'package:sprinto/core/widgets/async_state_view.dart';
import 'package:sprinto/core/widgets/empty_state.dart';
import 'package:sprinto/core/widgets/glass_card.dart';
import 'package:sprinto/core/widgets/glass_confirm_dialog.dart';
import 'package:sprinto/core/widgets/gradient_fab.dart';
import 'package:sprinto/features/projects/domain/entities/project.dart';
import 'package:sprinto/features/projects/presentation/cubit/projects_cubit.dart';
import 'package:sprinto/features/projects/presentation/widgets/project_form_sheet.dart';
import 'package:sprinto/features/projects/presentation/widgets/project_summary.dart';
import 'package:sprinto/features/tasks/domain/entities/task.dart';
import 'package:sprinto/features/tasks/presentation/cubit/tasks_cubit.dart';
import 'package:sprinto/features/tasks/presentation/widgets/task_form_sheet.dart';
import 'package:sprinto/features/tasks/presentation/widgets/task_status_sheet.dart';
import 'package:sprinto/features/tasks/presentation/widgets/task_status_ui.dart';
import 'package:sprinto/features/tasks/presentation/widgets/task_tile.dart';
import 'package:sprinto/features/tasks/presentation/widgets/tasks_loading.dart';

/// Full-screen project details: the hero header plus the project's task list.
///
/// Reads the project live from the shared [ProjectsCubit] (by id) so edits made
/// here are reflected immediately, and scopes a [TasksCubit] for the task list.
class ProjectDetailsPage extends StatefulWidget {
  const ProjectDetailsPage({required this.projectId, super.key});

  final String projectId;

  @override
  State<ProjectDetailsPage> createState() => _ProjectDetailsPageState();
}

class _ProjectDetailsPageState extends State<ProjectDetailsPage> {
  /// `null` means "All"; otherwise filter the loaded tasks by this status.
  TaskStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final project = context.select<ProjectsCubit, Project?>(
      (cubit) => _findProject(cubit.state.projects),
    );

    // The project was just deleted from under us; the route is popping.
    if (project == null) return const SizedBox.shrink();

    return Scaffold(
      // Hidden while the empty state (with its own "Add a task" CTA) shows.
      floatingActionButton: BlocSelector<TasksCubit, TasksState, bool>(
        selector: (state) => state.viewStatus == ViewStatus.success,
        builder: (context, showFab) => showFab
            ? GradientFab(
                onPressed: () => _addTask(context),
                tooltip: 'Add task',
              )
            : const SizedBox.shrink(),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.x4,
                AppSpacing.x2,
                AppSpacing.x4,
                AppSpacing.x3,
              ),
              child: Row(
                children: <Widget>[
                  _GlassIconButton(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => context.pop(),
                  ),
                  const Spacer(),
                  _GlassIconButton(
                    icon: Icons.edit_outlined,
                    onTap: () => _editProject(context, project),
                  ),
                  const SizedBox(width: AppSpacing.x2),
                  _GlassIconButton(
                    icon: Icons.delete_outline_rounded,
                    iconColor: AppColors.statusError,
                    onTap: () => _deleteProject(context, project),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPad,
              ),
              child: Hero(
                tag: 'project-${project.id}',
                child: GlassCard(
                  strong: true,
                  padding: const EdgeInsets.all(AppSpacing.x5),
                  child: ProjectSummary(project: project, ringSize: 64),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.x4),
            _FilterChips(
              value: _filter,
              onChanged: (filter) => setState(() => _filter = filter),
            ),
            const SizedBox(height: AppSpacing.x3),
            Expanded(
              child: BlocConsumer<TasksCubit, TasksState>(
                // A failed mutation rolls back; surface it as a one-shot snackbar.
                listenWhen: (previous, current) =>
                    current.transientError != null &&
                    previous.transientError != current.transientError,
                listener: (context, state) =>
                    AppSnackbar.showError(context, state.transientError!),
                builder: (context, state) {
                  final cubit = context.read<TasksCubit>();
                  return AsyncStateView(
                    status: state.viewStatus,
                    errorMessage: state.errorMessage,
                    onRetry: cubit.loadTasks,
                    loadingBuilder: (_) => const TasksLoading(),
                    emptyBuilder: (_) => EmptyState(
                      icon: Icons.checklist_rounded,
                      title: 'No tasks yet',
                      message:
                          'Break this project down into tasks to start '
                          'tracking progress.',
                      actionLabel: 'Add a task',
                      onAction: () => _addTask(context),
                    ),
                    successBuilder: (_) => _TaskList(
                      tasks: _applyFilter(state.tasks),
                      onRefresh: cubit.loadTasks,
                      onToggle: cubit.toggleDone,
                      onStatusTap: (task) => _changeStatus(context, task),
                      onEdit: (task) => _editTask(context, task),
                      onDelete: (task) => _deleteTask(context, task),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Project? _findProject(List<Project> projects) {
    for (final project in projects) {
      if (project.id == widget.projectId) return project;
    }
    return null;
  }

  List<Task> _applyFilter(List<Task> tasks) {
    if (_filter == null) return tasks;
    return tasks.where((task) => task.status == _filter).toList();
  }

  // ---- Task actions ----

  void _addTask(BuildContext context) {
    final cubit = context.read<TasksCubit>();
    unawaited(
      TaskFormSheet.show(
        context,
        heading: 'Add task',
        submitLabel: 'Add task',
        onSubmit: (data) =>
            cubit.addTask(title: data.title, priority: data.priority),
      ),
    );
  }

  void _editTask(BuildContext context, Task task) {
    final cubit = context.read<TasksCubit>();
    unawaited(
      TaskFormSheet.show(
        context,
        heading: 'Edit task',
        submitLabel: 'Save',
        initial: task,
        onSubmit: (data) => cubit.editTask(
          taskId: task.id,
          title: data.title,
          priority: data.priority,
        ),
      ),
    );
  }

  void _changeStatus(BuildContext context, Task task) {
    unawaited(TaskStatusSheet.show(context, task));
  }

  Future<void> _deleteTask(BuildContext context, Task task) async {
    final cubit = context.read<TasksCubit>();
    final confirmed = await GlassConfirmDialog.show(
      context,
      title: 'Delete task?',
      message: '“${task.title}” will be permanently deleted.',
    );
    if (!confirmed) return;
    // Optimistic; rollback + snackbar handled by the BlocListener above.
    unawaited(cubit.deleteTask(task));
  }

  // ---- Project actions ----

  void _editProject(BuildContext context, Project project) {
    final cubit = context.read<ProjectsCubit>();
    unawaited(
      ProjectFormSheet.show(
        context,
        heading: 'Edit project',
        submitLabel: 'Save',
        initial: project,
        onSubmit: (data) => cubit.updateProject(
          id: project.id,
          title: data.title,
          description: data.description,
          status: data.status,
        ),
      ),
    );
  }

  Future<void> _deleteProject(BuildContext context, Project project) async {
    final cubit = context.read<ProjectsCubit>();
    final confirmed = await GlassConfirmDialog.show(
      context,
      title: 'Delete project?',
      message:
          '“${project.title}” and all its tasks will be permanently '
          'deleted.',
    );
    if (!confirmed || !context.mounted) return;
    // Awaited (non-optimistic) so the server has processed the delete before
    // Home refetches on return — the project can't reappear.
    final error = await cubit.deleteProject(project.id);
    if (!context.mounted) return;
    if (error == null) {
      context.pop();
    } else {
      AppSnackbar.showError(context, error);
    }
  }
}

class _TaskList extends StatelessWidget {
  const _TaskList({
    required this.tasks,
    required this.onRefresh,
    required this.onToggle,
    required this.onStatusTap,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Task> tasks;
  final Future<void> Function() onRefresh;
  final void Function(Task) onToggle;
  final void Function(Task) onStatusTap;
  final void Function(Task) onEdit;
  final void Function(Task) onDelete;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: context.colors.primary,
      child: tasks.isEmpty
          ? ListView(
              children: <Widget>[
                const SizedBox(height: 80),
                Center(
                  child: Text(
                    'No tasks in this filter.',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPad,
                AppSpacing.x2,
                AppSpacing.screenPad,
                AppSpacing.bottomNavInset,
              ),
              itemCount: tasks.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.x3),
              itemBuilder: (_, index) {
                final task = tasks[index];
                return TaskTile(
                  task: task,
                  onToggle: () => onToggle(task),
                  onStatusTap: () => onStatusTap(task),
                  onEdit: () => onEdit(task),
                  onDelete: () => onDelete(task),
                );
              },
            ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.value, required this.onChanged});

  final TaskStatus? value;
  final ValueChanged<TaskStatus?> onChanged;

  @override
  Widget build(BuildContext context) {
    final entries = <(String, TaskStatus?)>[
      ('All', null),
      (TaskStatus.pending.label, TaskStatus.pending),
      (TaskStatus.inProgress.label, TaskStatus.inProgress),
      (TaskStatus.done.label, TaskStatus.done),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPad),
      child: Row(
        children: <Widget>[
          for (final (label, status) in entries) ...<Widget>[
            _Chip(
              label: label,
              selected: status == value,
              onTap: () => onChanged(status),
            ),
            const SizedBox(width: AppSpacing.x2),
          ],
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.pillRadius,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.x4,
            vertical: AppSpacing.x2,
          ),
          decoration: BoxDecoration(
            gradient: selected ? Glass.accentGradient : null,
            color: selected ? null : glass.surfaceStrong,
            borderRadius: AppRadius.pillRadius,
            border: Border.all(
              color: selected ? Colors.transparent : glass.border,
            ),
          ),
          child: Text(
            label,
            style: context.text.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: selected
                  ? context.colors.onPrimary
                  : context.colors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassIconButton extends StatelessWidget {
  const _GlassIconButton({
    required this.icon,
    required this.onTap,
    this.iconColor,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: glass.surfaceStrong,
            border: Border.all(color: glass.border),
          ),
          child: Icon(
            icon,
            size: 20,
            color: iconColor ?? context.colors.onSurface,
          ),
        ),
      ),
    );
  }
}
