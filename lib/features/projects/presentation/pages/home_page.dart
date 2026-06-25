import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sprinto/core/theme/app_colors.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/theme/glass.dart';
import 'package:sprinto/core/widgets/app_snackbar.dart';
import 'package:sprinto/core/widgets/async_state_view.dart';
import 'package:sprinto/core/widgets/empty_state.dart';
import 'package:sprinto/core/widgets/gradient_fab.dart';
import 'package:sprinto/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:sprinto/features/projects/presentation/cubit/projects_cubit.dart';
import 'package:sprinto/features/projects/presentation/widgets/project_card.dart';
import 'package:sprinto/features/projects/presentation/widgets/project_form_sheet.dart';
import 'package:sprinto/features/projects/presentation/widgets/projects_loading.dart';

/// The Home tab: the user's project list, with create (FAB) and pull-to-refresh.
///
/// The [ProjectsCubit] is provided by the route, so it is scoped to this screen
/// (and shared with the pushed details route).
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Hidden while the empty state (with its own "Create a project" CTA)
      // shows; lifted above the floating glass nav otherwise.
      floatingActionButton: BlocSelector<ProjectsCubit, ProjectsState, bool>(
        selector: (state) => state.viewStatus == ViewStatus.success,
        builder: (context, showFab) => showFab
            ? Padding(
                padding: const EdgeInsets.only(bottom: 76),
                child: GradientFab(
                  onPressed: () => _createProject(context),
                  tooltip: 'New project',
                ),
              )
            : const SizedBox.shrink(),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            const _HomeHeader(),
            Expanded(
              child: BlocConsumer<ProjectsCubit, ProjectsState>(
                // Refresh-with-data failure → one-shot snackbar (not the frame).
                listenWhen: (previous, current) =>
                    current.errorMessage != null &&
                    current.projects.isNotEmpty &&
                    previous.errorMessage != current.errorMessage,
                listener: (context, state) =>
                    AppSnackbar.showError(context, state.errorMessage!),
                builder: (context, state) {
                  final cubit = context.read<ProjectsCubit>();
                  return AsyncStateView(
                    status: state.viewStatus,
                    errorMessage: state.errorMessage,
                    onRetry: cubit.loadProjects,
                    loadingBuilder: (_) => const ProjectsLoading(),
                    emptyBuilder: (_) => _Refreshable(
                      onRefresh: cubit.loadProjects,
                      child: EmptyState(
                        icon: Icons.folder_open_rounded,
                        title: 'No projects yet',
                        message:
                            'Create a project to start tracking its '
                            'tasks in one calm place.',
                        actionLabel: 'Create a project',
                        onAction: () => _createProject(context),
                      ),
                    ),
                    successBuilder: (_) => RefreshIndicator(
                      onRefresh: cubit.loadProjects,
                      color: context.colors.primary,
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.screenPad,
                          AppSpacing.x2,
                          AppSpacing.screenPad,
                          AppSpacing.bottomNavInset,
                        ),
                        itemCount: state.projects.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.x3),
                        itemBuilder: (_, index) =>
                            ProjectCard(project: state.projects[index]),
                      ),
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

  void _createProject(BuildContext context) {
    final cubit = context.read<ProjectsCubit>();
    unawaited(
      ProjectFormSheet.show(
        context,
        heading: 'New project',
        submitLabel: 'Create',
        onSubmit: (data) => cubit.createProject(
          title: data.title,
          description: data.description,
          status: data.status,
        ),
      ),
    );
  }
}

/// Wraps a non-scrolling child so pull-to-refresh works on the empty frame.
class _Refreshable extends StatelessWidget {
  const _Refreshable({required this.onRefresh, required this.child});

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: context.colors.primary,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    final name = context.select<AuthCubit, String?>(
      (cubit) => cubit.state.user?.name,
    );
    final initials = context.select<AuthCubit, String>(
      (cubit) => cubit.state.user?.initials ?? '?',
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPad,
        AppSpacing.x2,
        AppSpacing.screenPad,
        AppSpacing.x4,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  _dateLabel().toUpperCase(),
                  style: context.text.labelMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.x1),
                Text(
                  '${_greeting()}, ${_firstName(name)}',
                  style: context.text.headlineMedium,
                ),
              ],
            ),
          ),
          _Avatar(initials: initials),
        ],
      ),
    );
  }

  String _firstName(String? name) {
    final trimmed = name?.trim() ?? '';
    if (trimmed.isEmpty) return 'there';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _dateLabel() {
    const weekdays = <String>[
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = <String>[
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final now = DateTime.now();
    return '${weekdays[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: Glass.accentGradient,
        boxShadow: <BoxShadow>[
          BoxShadow(color: context.glass.glow, blurRadius: 14),
        ],
      ),
      child: Text(
        initials,
        style: context.text.labelLarge?.copyWith(color: AppColors.white),
      ),
    );
  }
}
