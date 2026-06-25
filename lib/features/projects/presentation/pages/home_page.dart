import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sprinto/core/theme/app_colors.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/theme/glass.dart';
import 'package:sprinto/core/widgets/app_snackbar.dart';
import 'package:sprinto/core/widgets/async_state_view.dart';
import 'package:sprinto/core/widgets/empty_state.dart';
import 'package:sprinto/core/widgets/fade_slide_in.dart';
import 'package:sprinto/core/widgets/glass_filter_chip.dart';
import 'package:sprinto/core/widgets/gradient_fab.dart';
import 'package:sprinto/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:sprinto/features/projects/domain/entities/project.dart';
import 'package:sprinto/features/projects/presentation/cubit/projects_cubit.dart';
import 'package:sprinto/features/projects/presentation/widgets/project_card.dart';
import 'package:sprinto/features/projects/presentation/widgets/project_form_sheet.dart';
import 'package:sprinto/features/projects/presentation/widgets/project_status_ui.dart';
import 'package:sprinto/features/projects/presentation/widgets/projects_loading.dart';

/// The Home tab: the user's project list with client-side search + status
/// filtering, create (FAB), and pull-to-refresh.
///
/// The [ProjectsCubit] is provided by the route (scoped to this screen and
/// shared with the pushed details route). Search and filter are local UI state
/// applied over the cubit's already-loaded projects — no extra API calls.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchController = TextEditingController();
  ProjectStatus? _statusFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Project> _applyFilters(List<Project> projects) {
    final query = _searchController.text.trim().toLowerCase();
    return projects.where((project) {
      final matchesQuery =
          query.isEmpty ||
          project.title.toLowerCase().contains(query) ||
          project.description.toLowerCase().contains(query);
      final matchesStatus =
          _statusFilter == null || project.status == _statusFilter;
      return matchesQuery && matchesStatus;
    }).toList();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Hidden while the empty state (with its own CTA) shows; lifted above the
      // floating glass nav otherwise.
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
                    emptyBuilder: (context) => _Refreshable(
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
                    successBuilder: (_) => _ProjectsView(
                      filtered: _applyFilters(state.projects),
                      searchController: _searchController,
                      statusFilter: _statusFilter,
                      onSearchChanged: (_) => setState(() {}),
                      onSearchClear: () {
                        _searchController.clear();
                        setState(() {});
                      },
                      onStatusChanged: (status) =>
                          setState(() => _statusFilter = status),
                      onRefresh: cubit.loadProjects,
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
}

/// The success body: search field + status chips over the filtered list.
class _ProjectsView extends StatelessWidget {
  const _ProjectsView({
    required this.filtered,
    required this.searchController,
    required this.statusFilter,
    required this.onSearchChanged,
    required this.onSearchClear,
    required this.onStatusChanged,
    required this.onRefresh,
  });

  final List<Project> filtered;
  final TextEditingController searchController;
  final ProjectStatus? statusFilter;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSearchClear;
  final ValueChanged<ProjectStatus?> onStatusChanged;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPad),
          child: _SearchField(
            controller: searchController,
            onChanged: onSearchChanged,
            onClear: onSearchClear,
          ),
        ),
        const SizedBox(height: AppSpacing.x3),
        _StatusChips(value: statusFilter, onChanged: onStatusChanged),
        const SizedBox(height: AppSpacing.x3),
        Expanded(
          child: FadeSlideIn(
            child: RefreshIndicator(
              onRefresh: onRefresh,
              color: context.colors.primary,
              child: filtered.isEmpty
                  ? const _NoMatchView()
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screenPad,
                        AppSpacing.x1,
                        AppSpacing.screenPad,
                        AppSpacing.bottomNavInset,
                      ),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.x3),
                      itemBuilder: (_, index) =>
                          ProjectCard(project: filtered[index]),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
      decoration: BoxDecoration(
        color: glass.surfaceStrong,
        borderRadius: AppRadius.buttonRadius,
        border: Border.all(color: glass.border),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            Icons.search_rounded,
            size: 18,
            color: context.colors.onSurfaceVariant,
          ),
          const SizedBox(width: AppSpacing.x3),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              style: context.text.bodyMedium,
              cursorColor: context.colors.primary,
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: 'Search projects',
                hintStyle: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
          ),
          if (controller.text.isNotEmpty)
            GestureDetector(
              onTap: onClear,
              behavior: HitTestBehavior.opaque,
              child: Icon(
                Icons.close_rounded,
                size: 18,
                color: context.colors.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

class _StatusChips extends StatelessWidget {
  const _StatusChips({required this.value, required this.onChanged});

  final ProjectStatus? value;
  final ValueChanged<ProjectStatus?> onChanged;

  @override
  Widget build(BuildContext context) {
    final entries = <(String, ProjectStatus?)>[
      ('All', null),
      (ProjectStatus.active.label, ProjectStatus.active),
      (ProjectStatus.onHold.label, ProjectStatus.onHold),
      (ProjectStatus.completed.label, ProjectStatus.completed),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPad),
      child: Row(
        children: <Widget>[
          for (final (label, status) in entries) ...<Widget>[
            GlassFilterChip(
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

/// Shown when search/filter excludes everything — distinct from the
/// no-projects-at-all empty state, and without a create CTA.
class _NoMatchView extends StatelessWidget {
  const _NoMatchView();

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: <Widget>[
        const SizedBox(height: 72),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.search_off_rounded,
                size: 40,
                color: context.colors.onSurfaceVariant,
              ),
              const SizedBox(height: AppSpacing.x3),
              Text('No projects match', style: context.text.titleMedium),
              const SizedBox(height: AppSpacing.x1),
              Text(
                'Try a different search or filter.',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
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
