import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sprinto/core/theme/app_spacing.dart';
import 'package:sprinto/core/theme/glass.dart';
import 'package:sprinto/core/widgets/glass_text_field.dart';
import 'package:sprinto/core/widgets/primary_button.dart';
import 'package:sprinto/features/projects/domain/entities/project.dart';
import 'package:sprinto/features/projects/presentation/cubit/projects_cubit.dart';
import 'package:sprinto/features/projects/presentation/widgets/project_status_ui.dart';

/// The values collected by [ProjectFormSheet].
class ProjectFormData {
  const ProjectFormData({
    required this.title,
    required this.description,
    required this.status,
  });

  final String title;
  final String description;
  final ProjectStatus status;
}

/// A glass bottom sheet for creating or editing a project (title, description,
/// status). Reused for both flows; the caller supplies [onSubmit], which returns
/// `null` on success or an error message to show inline.
class ProjectFormSheet extends StatefulWidget {
  const ProjectFormSheet({
    required this.heading,
    required this.submitLabel,
    required this.onSubmit,
    this.initial,
    super.key,
  });

  final String heading;
  final String submitLabel;
  final Future<String?> Function(ProjectFormData) onSubmit;

  /// Pre-fills the form when editing.
  final Project? initial;

  static Future<void> show(
    BuildContext context, {
    required String heading,
    required String submitLabel,
    required Future<String?> Function(ProjectFormData) onSubmit,
    Project? initial,
  }) {
    // Forward the Home-scoped cubit so the button's loading state (isMutating)
    // is observable inside the sheet.
    final cubit = context.read<ProjectsCubit>();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider<ProjectsCubit>.value(
        value: cubit,
        child: ProjectFormSheet(
          heading: heading,
          submitLabel: submitLabel,
          onSubmit: onSubmit,
          initial: initial,
        ),
      ),
    );
  }

  @override
  State<ProjectFormSheet> createState() => _ProjectFormSheetState();
}

class _ProjectFormSheetState extends State<ProjectFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late ProjectStatus _status;
  String? _error;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initial?.title);
    _descriptionController = TextEditingController(
      text: widget.initial?.description,
    );
    _status = widget.initial?.status ?? ProjectStatus.active;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _error = null);

    final error = await widget.onSubmit(
      ProjectFormData(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        status: _status,
      ),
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
              child: Form(
                key: _formKey,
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
                    Text(widget.heading, style: context.text.titleLarge),
                    const SizedBox(height: AppSpacing.x5),
                    GlassTextField(
                      controller: _titleController,
                      label: 'Title',
                      hint: 'Project name',
                      leadingIcon: Icons.folder_outlined,
                      textInputAction: TextInputAction.next,
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                          ? 'Enter a project title.'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.x4),
                    GlassTextField(
                      controller: _descriptionController,
                      label: 'Description',
                      hint: 'What is this project about?',
                      maxLines: 3,
                    ),
                    const SizedBox(height: AppSpacing.x5),
                    Text(
                      'STATUS',
                      style: context.text.labelMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x2),
                    _StatusSelector(
                      value: _status,
                      onChanged: (status) => setState(() => _status = status),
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
                    BlocSelector<ProjectsCubit, ProjectsState, bool>(
                      selector: (state) => state.isMutating,
                      builder: (context, isMutating) => PrimaryButton(
                        label: widget.submitLabel,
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
      ),
    );
  }
}

class _StatusSelector extends StatelessWidget {
  const _StatusSelector({required this.value, required this.onChanged});

  final ProjectStatus value;
  final ValueChanged<ProjectStatus> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (final status in ProjectStatus.values) ...<Widget>[
          if (status != ProjectStatus.values.first)
            const SizedBox(width: AppSpacing.x2),
          Expanded(
            child: _StatusChip(
              status: status,
              selected: status == value,
              onTap: () => onChanged(status),
            ),
          ),
        ],
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.status,
    required this.selected,
    required this.onTap,
  });

  final ProjectStatus status;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = status.swatch(context.status).foreground;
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
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(shape: BoxShape.circle, color: color),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  status.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: selected ? color : context.colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
